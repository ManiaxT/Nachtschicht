extends RefCounted

# Optional voluntary run extraction available every 5 rounds starting at Wave 15.
const MIN_WAVE=15
const DURATION=60.0
const COL_READY=Color("58e6b8")
const COL_ACTIVE=Color("ffbe48")

var available=false
var active=false
var won=false
var failed=false
var timer=0.0
var spot=Vector3.ZERO
var station=null
var node:Node3D=null
var beam:MeshInstance3D=null
var votes={}
var vote_count=0
var vote_needed=1
var notice=""
var notice_time=0.0

func reset_run(g=null):
	clear(g)
	available=false
	active=false
	won=false
	failed=false
	timer=0.0
	votes.clear()
	vote_count=0
	vote_needed=1
	notice=""
	notice_time=0.0

func clear(g=null):
	if g and g.yard and station!=null:
		g.yard.stations.erase(station)
		if g.interact==station: g.interact=null
	station=null
	if is_instance_valid(node): node.queue_free()
	node=null
	beam=null

func is_eligible(wave:int,sandbox:bool) -> bool:
	return not sandbox and wave>=MIN_WAVE and wave%5==0

func beacon_pos(g) -> Vector3:
	if g.town: return Vector3(-4.2,0.0,-14.2)
	if g.fortress: return g.yard.center(0)+Vector3(0.0,0.0,-2.5)
	return g.yard.center(9)+Vector3(2.8,0.0,2.2)

func on_wave(g):
	clear(g)
	active=false
	failed=false
	timer=0.0
	votes.clear()
	vote_count=0
	vote_needed=1
	available=is_eligible(g.wave,g.sandbox_mode)
	if not available or not g.yard: return
	spot=beacon_pos(g)
	if not g.fortress: spot.y=g.yard.ground(spot)
	_build_beacon(g)
	if not g.testing:
		notice="EVAKUIERUNGS-FUNK BEREIT  ·  +50 % MARKEN & WAFFEN-XP"
		notice_time=3.2

func _build_beacon(g):
	node=Node3D.new()
	node.position=spot
	var case_mat=_mat(Color("34463e"),0.48,0.35)
	var metal_mat=_mat(Color("8a969e"),0.30,0.82)
	var glow_mat=_mat(COL_READY,0.22,0.20,1.9)
	_box(node,Vector3(0,0.44,0),Vector3(0.46,0.88,0.34),case_mat)
	_box(node,Vector3(0,0.92,0),Vector3(0.50,0.10,0.38),metal_mat)
	_box(node,Vector3(0,0.72,0.18),Vector3(0.30,0.16,0.03),glow_mat)
	_cyl(node,Vector3(0.16,1.38,0),0.016,0.92,metal_mat)
	_cyl(node,Vector3(0.16,1.86,0),0.055,0.09,glow_mat)
	var lbl=Label3D.new()
	lbl.text="EVAKUIERUNG  ·  +50 % BONUS"
	lbl.position=Vector3(0,1.52,0)
	lbl.font_size=34
	lbl.pixel_size=0.0046
	lbl.modulate=COL_READY.lightened(0.2)
	lbl.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	lbl.outline_size=8
	lbl.visibility_range_end=24.0
	lbl.visibility_range_end_margin=4.0
	node.add_child(lbl)
	var lamp=OmniLight3D.new()
	lamp.position=Vector3(0,1.35,0)
	lamp.light_color=COL_READY
	lamp.light_energy=1.35
	lamp.omni_range=4.8
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=12.0
	lamp.distance_fade_length=4.0
	node.add_child(lamp)
	g.yard.add_child(node)
	station={"kind":"exfil","p":spot,"price":0,"id":0,"label":lbl,"room":g.yard.room(spot)}
	g.yard.stations.append(station)

static func _mat(col:Color,rough:float,metal:float,emit:float=0.0,alpha:float=1.0) -> StandardMaterial3D:
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(col.r,col.g,col.b,alpha)
	m.roughness=rough
	m.metallic=metal
	if emit>0.0:
		m.emission_enabled=true
		m.emission=col
		m.emission_energy_multiplier=emit
	if alpha<0.99:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func _box(parent:Node3D,pos:Vector3,sz:Vector3,mat:Material) -> MeshInstance3D:
	var mi=MeshInstance3D.new()
	var bm=BoxMesh.new()
	bm.size=sz
	bm.material=mat
	mi.mesh=bm
	mi.position=pos
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _cyl(parent:Node3D,pos:Vector3,r:float,h:float,mat:Material) -> MeshInstance3D:
	var mi=MeshInstance3D.new()
	var cm=CylinderMesh.new()
	cm.top_radius=r
	cm.bottom_radius=r
	cm.height=h
	cm.radial_segments=12
	cm.rings=0
	cm.material=mat
	mi.mesh=cm
	mi.position=pos
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func interact(g):
	if not available or active or failed: return
	if g.coop.playing:
		if g.coop.host:
			receive_vote(g,g.coop.me)
		else:
			if votes.has(g.coop.me): return
			votes[g.coop.me]=true
			g.coop.send(1,["exfil_vote"])
			g.audio.play_sfx("ping",1.08,0.8)
		return
	start_exfil(g)

func receive_vote(g,peer_id:int):
	if not available or active or failed: return
	votes[peer_id]=true
	var alive_n=0
	for id in g.coop.actors:
		if g.coop.alive(id): alive_n+=1
	vote_needed=maxi(1,ceili(float(alive_n)*0.5))
	vote_count=votes.size()
	g.coop.broadcast(["exfil_vote",vote_count,vote_needed])
	if vote_count>=vote_needed:
		g.coop.broadcast(["exfil_start",DURATION])
		start_exfil(g)
	else:
		notice="EVAKUIERUNG ANGEFORDERT  (%d / %d)"%[vote_count,vote_needed]
		notice_time=2.4
		g.audio.play_sfx("ping",1.08,0.8)

func apply_vote_update(g,cnt:int,need:int):
	vote_count=cnt
	vote_needed=need
	notice="EVAKUIERUNG ANGEFORDERT  (%d / %d)"%[cnt,need]
	notice_time=2.4
	g.audio.play_sfx("ping",1.08,0.8)

func start_exfil(g,duration:float=DURATION):
	if active: return
	active=true
	available=false
	timer=duration
	if g.yard and station!=null:
		g.yard.stations.erase(station)
		if g.interact==station: g.interact=null
		station=null
	if is_instance_valid(node):
		beam=_cyl(node,Vector3(0,12.0,0),0.26,24.0,_mat(COL_READY,0.2,0.0,2.1,0.34))
	g.audio.play_sfx("exfil",1.0,0.92)
	g.audio.play_sfx("roar",0.85,0.75)
	notice="EVAKUIERUNG AKTIV  ·  ALLE GEGNER IN %d S AUSSCHALTEN"%roundi(duration)
	notice_time=3.2
	if not g.coop.playing or g.coop.host:
		_build_ambush(g)

func _build_ambush(g):
	var has_boss=false
	for z in g.enemies:
		if z.hp>0.0 and z.boss: has_boss=true; break
	if not has_boss:
		for k in g.spawn_list:
			if k in ["Taucher","Lotsin","Echogeber"]: has_boss=true; break
	var extra=[]
	if not has_boss:
		var bkind=["Taucher","Lotsin","Echogeber"][(g.wave/5)%3]
		extra.append(bkind)
		g.boss=bkind
	var want=maxi(8,14+mini(10,int((g.wave-MIN_WAVE)/5)*2)-g.enemies.size())
	var pool=["Läufer","Kletterer","Brecher","Infizierter","Läufer","Zünder"]
	for i in want:
		extra.append(pool[i%pool.size()])
	g.spawn_list=extra
	g.yard.arrivals.next_warning=minf(g.yard.arrivals.next_warning,g.yard.arrivals.clock+0.35)

func tick(g,dt:float):
	notice_time=maxf(0.0,notice_time-dt)
	if not active: return
	timer=maxf(0.0,timer-dt)
	if is_instance_valid(beam):
		var pulse=0.85+0.25*sin(g.visual_time*6.5)
		beam.scale=Vector3(pulse,1.0,pulse)
	if (not g.coop.playing or g.coop.host) and timer<=0.0:
		finish_exfil(g,false)
		if g.coop.playing and g.coop.host:
			g.coop.broadcast(["exfil_end",false])

func finish_exfil(g,success:bool):
	if not active and not success: return
	active=false
	if is_instance_valid(beam): beam.queue_free()
	beam=null
	if success:
		won=true
		g.cleared=maxi(g.cleared,g.wave)
		if not g.sandbox_mode:
			g.records[g.key_id()]=maxi(g.records.get(g.key_id(),0),g.cleared)
		g.audio.play_sfx("reward",1.05,0.95)
		g.audio.play_sfx("level_up",1.0,0.85)
		if g.coop.playing:
			g.coop.last_result=true
			g.coop.note="Evakuierung erfolgreich  ·  +50 % Bonus!"
		g.end_run()
	else:
		failed=true
		notice="EVAKUIERUNG GESCHEITERT  ·  WEITERKÄMPFEN!"
		notice_time=3.2
		g.audio.play_sfx("ui_deny",0.85,0.95)
