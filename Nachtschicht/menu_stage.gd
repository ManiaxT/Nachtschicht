extends RefCounted

# Atmospheric 3D main menu vistas (flickering distributed lights, moody camera drift)
# and the 4-player 3D co-op lobby squad stage.
const Avatar=preload("res://teammate.gd")
const H=preload("res://workshop.gd")
const R=preload("res://rules.gd")

const LOBBY_YAW=-0.24
const SQUAD_SLOTS=[
	Vector2(-0.36,4.55),
	Vector2(0.46,5.02),
	Vector2(1.28,4.60),
	Vector2(2.10,5.08),
]

var root:Node3D
var hero
var hero_key=[]
var menu_lights=[]
var key_light:OmniLight3D
var rim_light:OmniLight3D
var fill_light:OmniLight3D
var squad={}
var squad_pads={}
var squad_keys={}
var clock=0.0
var mode=""
var built_yard_id=0
var mood_key=[]
var lights_built_loc=-1

func reset():
	if is_instance_valid(root): root.queue_free()
	root=null
	hero=null
	hero_key=[]
	menu_lights.clear()
	key_light=null
	rim_light=null
	fill_light=null
	squad.clear()
	squad_pads.clear()
	squad_keys.clear()
	mode=""
	built_yard_id=0
	mood_key=[]
	lights_built_loc=-1

func _make_light(col_hex,energy,reach):
	var l=OmniLight3D.new()
	l.light_color=Color(col_hex)
	l.light_energy=energy
	l.omni_range=reach
	root.add_child(l)
	return l

func _ensure_root(g):
	if not g or not g.yard: return false
	var yid=g.yard.get_instance_id()
	if is_instance_valid(root) and built_yard_id==yid: return true
	reset()
	built_yard_id=yid
	root=Node3D.new()
	root.name="MenuStage"
	root.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	g.yard.add_child(root)
	key_light=_make_light("ffe4c2",3.8,6.8)
	rim_light=_make_light("74d8ef",4.8,6.8)
	fill_light=_make_light("6c9bc2",1.2,7.2)
	key_light.visible=false
	rim_light.visible=false
	fill_light.visible=false
	return true

func _cam_frame(yaw):
	var fwd=Vector3(-sin(yaw),0.0,-cos(yaw))
	var right=Vector3(cos(yaw),0.0,-sin(yaw))
	return [fwd,right]

func _ground_pos(g,pos):
	return Vector3(pos.x,g.yard.ground(pos),pos.z)

func _squad_spot(g,slot):
	var cam_origin=g.yard.center(9)+Vector3(-1.45,0.0,4.45)
	var basis=_cam_frame(LOBBY_YAW)
	var off=SQUAD_SLOTS[clampi(slot,0,SQUAD_SLOTS.size()-1)]
	return _ground_pos(g,cam_origin+basis[0]*off.y+basis[1]*off.x)

func _face_camera(pos,cam_pos,turn=-0.26):
	var d=cam_pos-pos
	return atan2(-d.x,-d.z)+turn

func _clear_menu_lights():
	for item in menu_lights:
		if is_instance_valid(item.light): item.light.queue_free()
		if item.bulb and is_instance_valid(item.bulb): item.bulb.queue_free()
	menu_lights.clear()
	lights_built_loc=-1

func _add_flicker_light(pos,col_hex,base_e,reach,kind,phase,_bulb_r=0.0):
	var l=OmniLight3D.new()
	l.position=pos
	l.light_color=Color(col_hex)
	l.light_energy=base_e
	l.omni_range=reach
	root.add_child(l)
	menu_lights.append({
		"light":l,
		"bulb":null,
		"mat":null,
		"col":Color(col_hex),
		"base":base_e,
		"kind":kind,
		"phase":phase,
	})

func _flicker_factor(kind,t,p) -> float:
	match kind:
		"fault":
			# Failing electrical streetlamp/fluorescent: mostly on, with sudden erratic sputters & blackouts.
			var cyc=fmod(t*0.72+p,4.6)
			if cyc>3.55 and cyc<3.72: return 0.06
			if cyc>3.78 and cyc<3.87: return 0.14
			if cyc>4.18 and cyc<4.30: return 0.04
			var hum=0.86+0.14*sin(t*29.0+p*7.0)*sin(t*11.3+p*3.1)
			return clampf(hum,0.08,1.15)
		"fire":
			# Organic unstable torch / brazier / dying ember glow.
			var f=0.82+0.20*sin(t*7.8+p)+0.13*sin(t*16.4+p*2.3)+0.09*cos(t*24.1+p*1.7)
			return clampf(f,0.38,1.25)
		"beacon":
			# Slow ominous emergency/industrial red warning beacon pulse.
			var b=0.5+0.5*sin(t*2.15+p)
			return 0.08+0.92*pow(b,3.2)
		"hazard":
			# Broken vehicle hazard / civil-defense blinker.
			var h=fmod(t*1.35+p,1.0)
			return 1.0 if h<0.42 else 0.06
		"lightning":
			# Rare distant storm lightning glint in the overcast sky.
			var c=fmod(t+p,7.8)
			if c>6.9 and c<7.02: return 1.0
			if c>7.10 and c<7.19: return 0.62
			return 0.0
		_:
			# Subtle slow atmospheric mist light drift.
			return 0.72+0.28*sin(t*1.15+p)

func _build_menu_lights(g):
	if lights_built_loc==g.location and not menu_lights.is_empty(): return
	_clear_menu_lights()
	lights_built_loc=g.location
	var anchor=g.yard.center(9)
	if g.fortress:
		# FROSTWACHT V2: bridge outpost & SEKTOR 12 gatehouse vista with right-foreground fire barrel, checkpoint flood & red gate beacons.
		_add_flicker_light(Vector3(5.6,2.1,46.2),"ff7628",6.2,14.5,"fire",0.4,0.0)
		_add_flicker_light(Vector3(-4.8,3.4,44.8),"64d8ff",4.2,14.0,"fault",1.9,0.0)
		_add_flicker_light(Vector3(-2.4,7.0,27.8),"ff3124",5.8,16.5,"beacon",0.8,0.0)
		_add_flicker_light(Vector3(2.4,7.0,27.8),"ff3124",5.8,16.5,"beacon",3.9,0.0)
		_add_flicker_light(Vector3(0.0,3.2,29.5),"ffaa4c",4.6,15.0,"fire",2.2,0.0)
		_add_flicker_light(Vector3(0.0,3.4,19.0),"5aaeff",4.8,18.0,"breath",1.1,0.0)
	elif g.winter:
		# FROSTWACHT: flickering torchlight at the stone archway, stuttering cold security flood,
		# distant parapet red alarm beacon & eerie icy glow behind the battlements.
		_add_flicker_light(anchor+Vector3(-3.8,2.9,-4.2),"ff8538",5.2,13.5,"fire",0.4,0.0)
		_add_flicker_light(anchor+Vector3(3.4,3.4,-2.6),"60e4ff",4.8,14.5,"fault",1.7,0.09)
		_add_flicker_light(anchor+Vector3(7.6,5.8,-8.8),"ff3a2e",5.6,15.0,"beacon",0.9,0.14)
		_add_flicker_light(anchor+Vector3(5.2,2.4,0.8),"ffa84f",3.6,11.5,"fire",2.6,0.0)
		_add_flicker_light(anchor+Vector3(-0.6,2.8,-11.5),"5aaeff",4.4,18.0,"breath",1.1,0.0)
		_add_flicker_light(anchor+Vector3(-8.2,4.2,-7.5),"ff6c2c",4.0,13.0,"fault",3.4,0.08)
	elif g.location==1:
		# NUKETOWN: deserted 1957 Nevada cul-de-sac at nightfall — sputtering overhead streetlight
		# above the Comet car, flickering house porch & interior TV glow, Civil Defense red tower beacon,
		# broken bus/truck hazard blinker in the mist.
		_add_flicker_light(anchor+Vector3(1.6,5.2,-2.2),"ffae4c",6.2,16.5,"fault",0.8,0.11)
		_add_flicker_light(anchor+Vector3(8.2,2.8,-4.6),"ffb65c",4.6,13.5,"fault",2.9,0.0)
		_add_flicker_light(anchor+Vector3(9.4,5.4,-6.2),"5ee6dc",3.4,11.0,"fire",1.4,0.0)
		_add_flicker_light(anchor+Vector3(-4.2,9.2,-15.5),"ff382c",6.5,20.0,"beacon",0.3,0.18)
		_add_flicker_light(anchor+Vector3(-2.6,1.6,-8.6),"ff822e",4.2,11.5,"hazard",2.1,0.08)
		_add_flicker_light(anchor+Vector3(3.4,2.6,-14.8),"66a6ff",3.8,17.0,"breath",0.6,0.0)
		_add_flicker_light(anchor+Vector3(-6.2,2.4,-2.4),"ff6b2a",3.2,10.5,"fire",3.7,0.0)
	else:
		# HAFEN: rain-swept midnight industrial harbor — failing sodium dock lamp, blinking cyan ballast
		# lamp, red crane warning beacon high in the fog, distant warehouse glow & subtle storm lightning.
		_add_flicker_light(anchor+Vector3(2.8,4.6,-2.4),"ff9b3a",5.8,15.5,"fault",0.5,0.11)
		_add_flicker_light(anchor+Vector3(-3.4,3.2,-4.6),"58e6dc",4.4,13.5,"fault",2.3,0.09)
		_add_flicker_light(anchor+Vector3(6.8,7.4,-10.2),"ff352c",6.0,18.0,"beacon",1.2,0.15)
		_add_flicker_light(anchor+Vector3(-7.0,2.8,-7.8),"ff7c2e",4.2,13.5,"fire",3.1,0.0)
		_add_flicker_light(anchor+Vector3(1.2,2.4,-11.8),"4ec4d8",4.0,16.5,"breath",1.9,0.0)
		_add_flicker_light(anchor+Vector3(0.0,13.0,-10.0),"9ec8ff",7.5,38.0,"lightning",4.2,0.0)

func _tick_menu_lights(t):
	for item in menu_lights:
		var fac=_flicker_factor(item.kind,t,item.phase)
		item.light.light_energy=item.base*fac
		if item.bulb and item.mat:
			var vis=fac>0.12
			item.bulb.visible=vis
			if vis:
				var c:Color=item.col
				item.mat.albedo_color=Color(minf(1.0,c.r*(0.45+0.75*fac)),minf(1.0,c.g*(0.45+0.75*fac)),minf(1.0,c.b*(0.45+0.75*fac)),1.0)

func _vista_pose(g):
	var anchor=g.yard.center(9)
	if g.fortress:
		return {"pos":Vector3(-0.4,2.15,55.8),"yaw":0.10,"pitch":2.8,"fov":62.0}
	if g.winter:
		return {"pos":anchor+Vector3(-2.6,2.15,6.0),"yaw":-0.34,"pitch":-3.8,"fov":52.0}
	elif g.location==1:
		return {"pos":anchor+Vector3(-2.0,2.25,5.6),"yaw":-0.24,"pitch":-5.0,"fov":50.0}
	return {"pos":anchor+Vector3(-2.4,2.25,5.6),"yaw":-0.34,"pitch":-3.6,"fov":52.0}

func _squad_pad_mesh(color_hex,ready,key_name):
	# Subtle grounded status plinth bar under each squad operator in the 4-player co-op lobby.
	var m=H.new()
	if not H.cache.has(key_name):
		var w=0.66 if ready else 0.56
		m.box(Vector3(0.0,0.008,0.0),Vector3(w,0.010,0.62),"12181e",H.RUBBER,0.012,H.FRONT,0.003,2)
		m.box(Vector3(0.0,0.014,0.30),Vector3(w,0.010,0.026),color_hex,H.LIGHT)
		if ready:
			for sx in [-w*0.5,w*0.5]:
				m.box(Vector3(sx,0.013,0.0),Vector3(0.018,0.008,0.44),color_hex,H.LIGHT)
	return m.attach(root,key_name)

func _apply_menu_mood(g):
	if not g or not g.yard or not g.yard.environment: return
	var key=[built_yard_id,g.location,g.time_of_day]
	if mood_key==key: return
	mood_key=key
	var env:Environment=g.yard.environment
	var sun:DirectionalLight3D=null
	for n in g.yard.get_children():
		if n is DirectionalLight3D:
			sun=n
			break
	if g.time_of_day==0:
		# Dark, tense "Nachtschicht" atmosphere so distributed flickering lights sculpt each map.
		if g.location==1:
			# Nuketown: eerie post-dusk nightfall so flickering streetlight, porch glow & tower beacon stand out.
			g.yard.apply_time_of_day(3)
			env.ambient_light_color=Color("3b4e6e")
			env.ambient_light_energy=0.14
			env.fog_enabled=true
			env.fog_density=0.024
			env.fog_light_color=Color("121a28")
			env.fog_sky_affect=0.14
			env.tonemap_exposure=0.92
			env.glow_intensity=0.68
			env.glow_bloom=0.055
			if sun:
				sun.light_color=Color("7ea4d8")
				sun.light_energy=0.40
		elif g.winter:
			# Frostwacht: deep midnight arctic mist beneath the northern lights.
			env.ambient_light_color=Color("426596")
			env.ambient_light_energy=.42 if g.fortress and RenderingServer.get_current_rendering_method()=="gl_compatibility" else .13
			env.fog_enabled=true
			env.fog_density=0.025
			env.fog_light_color=Color("0e1b30")
			env.fog_sky_affect=0.12
			env.tonemap_exposure=0.92
			env.glow_intensity=0.68
			env.glow_bloom=0.050
			if sun:
				sun.light_color=Color("79a8ef")
				sun.light_energy=0.42
		else:
			# Hafen: pitch-slate stormy midnight harbor in rain and fog.
			g.yard.apply_time_of_day(3)
			env.ambient_light_color=Color("35546c")
			env.ambient_light_energy=0.12
			env.fog_enabled=true
			env.fog_density=0.029
			env.fog_light_color=Color("0c1824")
			env.fog_sky_affect=0.16
			env.tonemap_exposure=0.95
			env.glow_intensity=0.70
			env.glow_bloom=0.055
			if sun:
				sun.light_color=Color("6fa2cc")
				sun.light_energy=0.36
		env.adjustment_enabled=true
		env.adjustment_contrast=1.14
		env.adjustment_saturation=0.90
	else:
		# Respect explicit Tageszeit selection while keeping soft atmospheric fog depth.
		env.fog_enabled=true
		env.fog_density=maxf(env.fog_density,0.015)
		env.adjustment_enabled=true
		env.adjustment_contrast=1.10

func _build_weapon(g,wid,camo_idx,loadout=null):
	var clean_id=clampi(int(wid),0,R.NAMES.size()-1)
	var atts=loadout if loadout is Dictionary else g.weapon_loadout(clean_id)
	var w=R.gun(clean_id,atts)
	w.camo=clampi(int(camo_idx),0,g.Arsenal.CAMOS.size()-1)
	return w

func _pose_operator(op,pos,yaw,t,ready,seed_phase,inspect_amt=0.0):
	var breathe=sin(t*1.65+seed_phase)
	var sway=sin(t*0.72+seed_phase*1.3)
	var look_yaw=sin(t*0.46+seed_phase*2.1)*(0.10 if ready else 0.19)
	var flags=1<<22
	if not ready: flags|=1<<23
	if inspect_amt>0.01: flags|=clampi(int(inspect_amt*127.0),0,127)<<24
	var pose={
		"out":false,
		"pos":pos,
		"yaw":yaw+sway*0.030,
		"pitch":-0.05+breathe*0.022 if ready else -0.16+breathe*0.025,
		"flags":flags,
		"down":0.0
	}
	op.position=pos
	op.rotation.y=pose.yaw
	op.tick(pose,0.016)
	op.chest.position.y+=breathe*0.008
	op.chest.rotation.y+=sway*0.032
	op.head.rotation.y=look_yaw
	op.head.rotation.x+=0.025+breathe*0.015
	op.legs[0].rotation.z=-0.08
	op.legs[1].rotation.z=0.08
	op.pose_arms()

func _clear_squad():
	for id in squad:
		if is_instance_valid(squad[id]): squad[id].queue_free()
	for id in squad_pads:
		if is_instance_valid(squad_pads[id]): squad_pads[id].queue_free()
	squad.clear()
	squad_pads.clear()
	squad_keys.clear()

func _sync_squad(g):
	var roster=g.coop.roster
	for id in squad.keys():
		if not roster.has(id):
			if is_instance_valid(squad[id]): squad[id].queue_free()
			if is_instance_valid(squad_pads.get(id)): squad_pads[id].queue_free()
			squad.erase(id)
			squad_pads.erase(id)
			squad_keys.erase(id)
	for id in roster:
		var m=roster[id]
		var slot=clampi(int(m.slot),0,3)
		var is_me=id==g.coop.me
		var wid=g.starter if is_me else int(m.get("weapon",0))
		var camo_idx=g.weapon_camo(wid) if is_me else int(m.get("camo",0))
		var atts=g.weapon_loadout(wid) if is_me else {}
		var ready=bool(m.ready)
		var key=[slot,m.outfit,wid,camo_idx,ready,atts.duplicate()]
		if squad.has(id) and is_instance_valid(squad[id]) and squad_keys.get(id)==key:
			continue
		if squad.has(id) and is_instance_valid(squad[id]): squad[id].queue_free()
		if squad_pads.has(id) and is_instance_valid(squad_pads[id]): squad_pads[id].queue_free()
		var op=Avatar.new()
		root.add_child(op)
		op.build(slot,"",m.outfit)
		op.badge.hide()
		op.equip(_build_weapon(g,wid,camo_idx,atts))
		var spot=_squad_spot(g,slot)
		op.position=spot
		squad[id]=op
		var bar_hex="52e5d4" if ready else Avatar.COLORS[slot]
		var pad=_squad_pad_mesh(bar_hex,ready,"stage_squad_pad_"+bar_hex+("_r" if ready else "_w"))
		pad.position=spot
		pad.rotation.y=LOBBY_YAW
		squad_pads[id]=pad
		squad_keys[id]=key

func sync(g,dt=0.0):
	if not g or not g.yard: return
	var want="off"
	if g.state=="menu": want="vista"
	elif g.state=="lobby" and not g.coop.preview:
		want="squad" if g.coop.phase=="room" else "vista"
	if want=="off":
		if is_instance_valid(root): root.visible=false
		return
	if not _ensure_root(g): return
	root.visible=true
	_apply_menu_mood(g)
	clock+=dt
	var switched=want!=mode
	if switched:
		mode=want
		if mode=="vista":
			_clear_squad()
		else:
			_clear_menu_lights()
	for z in g.enemies:
		if is_instance_valid(z.node):
			z.node.visible=false
	if mode=="vista":
		key_light.visible=false
		rim_light.visible=false
		fill_light.visible=false
		_build_menu_lights(g)
		var sample_t=clock if not g.testing else (2.4+clock)
		_tick_menu_lights(sample_t)
		var vp=_vista_pose(g)
		var drift_x=0.18*sin(clock*0.18)
		var drift_y=0.05*sin(clock*0.31)
		g.body.position=vp.pos+Vector3(drift_x,drift_y,0.0)
		g.cam_eye_y=0.0
		g.cam.position=Vector3.ZERO
		g.cam.rotation=Vector3(deg_to_rad(vp.pitch)+0.009*sin(clock*0.24),vp.yaw+0.048*sin(clock*0.19),0.0)
		g.cam.fov=vp.fov
		if switched:
			g.body.reset_physics_interpolation()
			g.cam.reset_physics_interpolation()
	else:
		var anchor=g.yard.center(9)
		var basis=_cam_frame(LOBBY_YAW)
		var fwd=basis[0]
		var right=basis[1]
		g.body.position=anchor+Vector3(-1.45,0.3,4.45)
		g.cam_eye_y=1.18
		g.cam.position=Vector3.UP*g.cam_eye_y
		g.cam.rotation=Vector3(deg_to_rad(-1.2),LOBBY_YAW+0.015*sin(clock*0.24),0.0)
		g.cam.fov=50.0
		if switched:
			g.body.reset_physics_interpolation()
			g.cam.reset_physics_interpolation()
		_sync_squad(g)
		var cam_pos=g.body.position+g.cam.position
		var center_spot=_squad_spot(g,1)
		key_light.visible=true
		rim_light.visible=true
		fill_light.visible=true
		key_light.position=center_spot-fwd*1.2-right*0.8+Vector3.UP*2.6
		rim_light.position=center_spot+fwd*1.6+right*1.5+Vector3.UP*2.1
		rim_light.light_color=Color("74d8ef")
		fill_light.position=center_spot-fwd*2.0-right*1.8+Vector3.UP*1.5
		for id in squad:
			var op=squad[id]
			if not is_instance_valid(op) or not g.coop.roster.has(id): continue
			var m=g.coop.roster[id]
			var slot=clampi(int(m.slot),0,3)
			var spot=_squad_spot(g,slot)
			var yaw=_face_camera(spot,cam_pos,-0.14+0.10*slot)
			_pose_operator(op,spot,yaw,clock,bool(m.ready),float(slot)*1.65,0.0)

func slot_screen_pos(g,id,height=1.94):
	if not g or not g.cam or not squad.has(id) or not is_instance_valid(squad[id]):
		return Vector2(-999,-999)
	var world=squad[id].global_position+Vector3.UP*height
	var local=g.cam.to_local(world)
	if local.z>=-0.05: return Vector2(-999,-999)
	return g.cam.unproject_position(world)-g.hud.ui_offset
