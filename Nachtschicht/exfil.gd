extends RefCounted

# Optional voluntary run extraction available every 5 rounds starting at Wave 15,
# plus the final TITAN-06 nuclear rocket exfil from Bunker Zone 04.
const BOSSES=["Taucher","Lotsin","Echogeber"]
const MIN_WAVE=15
const DURATION=60.0
const DURATION_NUKE=75.0
const COL_READY=Color("58e6b8")
const COL_ACTIVE=Color("ffbe48")
const COL_NUKE=Color("ff5636")

var available=false
var active=false
var won=false
var failed=false
var nuke_mode=false
var nuke_won=false
var nuke_failed_wave=-1
var duration_max=DURATION
var siren_cd=0.0
var timer=0.0
var spot=Vector3.ZERO
var station=null
var node:Node3D=null
var beam:MeshInstance3D=null
# Host only. One choice per living player. A new choice replaces the old one.
var votes={}
var vote_count=0
var nuke_vote_count=0
var vote_needed=1
var notice=""
var notice_time=0.0

func reset_run(g=null):
	clear(g)
	available=false
	active=false
	won=false
	failed=false
	nuke_mode=false
	nuke_won=false
	nuke_failed_wave=-1
	duration_max=DURATION
	siren_cd=0.0
	timer=0.0
	_reset_votes()
	notice=""
	notice_time=0.0

func clear(g=null):
	if g and nuke_mode: g.audio.stop_alarm()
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
	notice_time=0.0
	notice=""
	active=false
	failed=false
	nuke_mode=false
	duration_max=DURATION
	siren_cd=0.0
	timer=0.0
	_reset_votes()
	if g.coop.playing: vote_needed=_majority(g)
	if nuke_failed_wave!=g.wave: nuke_failed_wave=-1
	available=is_eligible(g.wave,g.sandbox_mode)
	if not available or not g.yard: return
	_build_beacon(g)
	if not g.testing:
		notice="EVAKUIERUNGS-FUNK BEREIT  ·  +50 % MARKEN & WAFFEN-XP"
		notice_time=3.2

func _build_beacon(g):
	spot=beacon_pos(g)
	if not g.fortress: spot.y=g.yard.ground(spot)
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

func _reset_votes():
	votes.clear()
	vote_count=0
	nuke_vote_count=0
	vote_needed=1

func _majority(g) -> int:
	var alive_n=0
	for id in g.coop.actors:
		if g.coop.alive(id): alive_n+=1
	return floori(alive_n*0.5)+1

func interact(g):
	if not available or active or failed: return
	if g.coop.playing: _request_vote(g,false)
	else: start_exfil(g)

func _request_vote(g,rocket:bool):
	if not g.coop.alive(g.coop.me): return
	if g.coop.host: receive_vote(g,g.coop.me,rocket)
	else: g.coop.send(1,["nuke_vote" if rocket else "exfil_vote",g.wave])

func receive_vote(g,peer_id:int,rocket:bool=false):
	if not g.coop.host or not g.coop.alive(peer_id): return
	if rocket:
		if not can_start_nuke(g): return
	elif not available or active or failed: return
	votes[peer_id]=rocket
	refresh_votes(g)
	if (nuke_vote_count if rocket else vote_count)<vote_needed: return
	if rocket:
		g.coop.broadcast(["nuke_start",DURATION_NUKE])
		start_nuke_exfil(g)
	else:
		g.coop.broadcast(["exfil_start",DURATION])
		start_exfil(g)

# A disconnect or a knockdown can invalidate a vote, but must never trigger a launch.
func refresh_votes(g):
	var need=_majority(g)
	if votes.is_empty() and vote_count==0 and nuke_vote_count==0 and need==vote_needed: return
	var rockets=0
	for id in votes.keys():
		if not g.coop.alive(id): votes.erase(id)
		elif votes[id]: rockets+=1
	var regular=votes.size()-rockets
	var quorum_changed=need!=vote_needed
	if regular!=vote_count or quorum_changed:
		g.coop.broadcast(["exfil_vote",regular,need])
		apply_vote_update(g,regular,need,false)
	if rockets!=nuke_vote_count or quorum_changed:
		g.coop.broadcast(["nuke_vote",rockets,need])
		apply_vote_update(g,rockets,need,true)

func apply_vote_update(g,cnt:int,need:int,rocket:bool):
	var previous=nuke_vote_count if rocket else vote_count
	if rocket: nuke_vote_count=cnt
	else: vote_count=cnt
	vote_needed=need
	var title="ATOMRAKETEN-START" if rocket else "EVAKUIERUNG"
	if cnt<=previous and not notice.begins_with(title+" ANGEFORDERT"): return
	notice="%s ANGEFORDERT  (%d / %d)"%[title,cnt,need]
	notice_time=2.6 if cnt>0 else 0.0
	if cnt>previous: g.audio.play_sfx("ping",1.04,0.85)

func _activate_beam(g):
	if g.yard and station!=null:
		g.yard.stations.erase(station)
		if g.interact==station: g.interact=null
		station=null
	if is_instance_valid(node):
		beam=_cyl(node,Vector3(0,12.0,0),0.26,24.0,_mat(COL_READY,0.2,0.0,2.1,0.34))

func start_exfil(g,duration:float=DURATION):
	if active: return
	_reset_votes()
	active=true
	nuke_mode=false
	available=false
	timer=duration
	duration_max=duration
	_activate_beam(g)
	g.audio.play_sfx("exfil",1.0,0.92)
	g.audio.play_sfx("roar",0.85,0.75)
	notice="EVAKUIERUNG AKTIV  ·  ALLE GEGNER IN %d S AUSSCHALTEN"%roundi(duration)
	notice_time=3.2
	if not g.coop.playing or g.coop.host:
		_build_ambush(g)

func can_start_nuke(g) -> bool:
	return g.town and g.yard and g.yard.bunker.active and g.is_high_voltage() and not active and not nuke_won and nuke_failed_wave!=g.wave and (not g.sandbox_mode or g.testing)

func interact_nuke(g):
	if not can_start_nuke(g):
		g.audio.play_sfx("ui_deny")
		return
	if g.coop.playing: _request_vote(g,true)
	else: start_nuke_exfil(g)

func start_nuke_exfil(g,duration:float=DURATION_NUKE):
	if active: return
	clear(g)
	active=true
	nuke_mode=true
	available=false
	failed=false
	timer=duration
	duration_max=duration
	siren_cd=4.8
	_reset_votes()
	g.audio.play_sfx("siren",1.0,0.95)
	notice="ATOMRAKETEN-START AKTIV  ·  SILO IN %d S SÄUBERN  ·  +100 %% BONUS"%roundi(duration)
	notice_time=4.0
	if g.town and g.yard and g.yard.bunker:
		g.yard.bunker.sync_machines(g.armor_tier,g.armor,true,0.0)
	if not g.coop.playing or g.coop.host:
		_build_ambush(g,true)

func _build_ambush(g,rocket:bool=false):
	# The ambush replaces the old queue. Keep one pending boss unless one is already alive.
	var extra=[]
	if not g.enemies.any(func(z): return z.hp>0.0 and z.boss):
		var pending=g.spawn_list.find_custom(func(kind): return kind in BOSSES)
		var rotation=g.wave if rocket else floori(g.wave/5.0)
		g.boss=g.spawn_list[pending] if pending>=0 else BOSSES[rotation%BOSSES.size()]
		extra.append(g.boss)
	var want=maxi(8,14+mini(10,int((g.wave-MIN_WAVE)/5)*2)-g.enemies.size())
	var pool=["Läufer","Kletterer","Brecher","Infizierter","Läufer","Zünder"]
	if rocket:
		want=maxi(14,18+mini(10,g.wave)-g.enemies.size())
		pool=["Läufer","Brecher","Kletterer","Zünder","Infizierter","Läufer","Brecher"]
	for i in want:
		extra.append(pool[i%pool.size()])
	g.spawn_list=extra
	var arrivals=g.yard.arrivals
	arrivals.next_warning=minf(arrivals.next_warning,arrivals.clock+(0.25 if rocket else 0.35))

func tick(g,dt:float):
	notice_time=maxf(0.0,notice_time-dt)
	if not active:
		if g.coop.playing and g.coop.host: refresh_votes(g)
		return
	timer=maxf(0.0,timer-dt)
	if nuke_mode:
		siren_cd-=dt
		if siren_cd<=0.0:
			siren_cd=4.8
			g.audio.play_sfx("siren",1.0,0.62)
	if is_instance_valid(beam):
		var pulse=0.85+0.25*sin(g.visual_time*6.5)
		beam.scale=Vector3(pulse,1.0,pulse)
	if (not g.coop.playing or g.coop.host) and timer<=0.0:
		var was_nuke=nuke_mode
		finish_exfil(g,false)
		if g.coop.playing and g.coop.host:
			g.coop.broadcast(["nuke_end" if was_nuke else "exfil_end",false])

func snapshot() -> Dictionary:
	return {"available":available,"active":active,"rocket":nuke_mode,"failed":failed,
		"lock_wave":nuke_failed_wave,"time":timer,"duration":duration_max,"siren":siren_cd,
		"regular_votes":vote_count,"rocket_votes":nuke_vote_count,"needed":vote_needed}

# Restore presentation without replaying launch sounds, votes or the host's spawns.
func restore(g,s:Dictionary):
	reset_run(g)
	available=s.available
	active=s.active
	nuke_mode=s.rocket
	failed=s.failed
	nuke_failed_wave=s.lock_wave
	timer=s.time
	duration_max=s.duration
	siren_cd=s.siren
	vote_count=s.regular_votes
	nuke_vote_count=s.rocket_votes
	vote_needed=s.needed
	if available or (active and not nuke_mode):
		_build_beacon(g)
		if active: _activate_beam(g)
	if g.town and g.yard.bunker.active:
		g.yard.bunker.sync_machines(g.armor_tier,g.armor,nuke_mode,1.0-timer/duration_max)

func finish_exfil(g,success:bool,was_nuke:bool=nuke_mode):
	if won or (not active and not success): return
	available=false
	active=false
	nuke_mode=false
	if is_instance_valid(beam): beam.queue_free()
	beam=null
	if was_nuke:
		g.audio.stop_alarm()
		if g.town and g.yard and g.yard.bunker:
			g.yard.bunker.sync_machines(g.armor_tier,g.armor,false,0.0)
		if success:
			won=true
			nuke_won=true
			g.cleared=maxi(g.cleared,g.wave)
			if not g.sandbox_mode:
				g.records[g.key_id()]=maxi(g.records.get(g.key_id(),0),g.cleared)
			if g.coop.playing:
				g.coop.phase="cutscene"
				g.coop.last_result=true
				g.coop.note="TITAN-Atomrakete gestartet  ·  +100 % Bonus!"
			g.start_nuke_cutscene()
		else:
			failed=true
			nuke_failed_wave=g.wave
			_reset_votes()
			notice="RAKETENSTART ABGEBROCHEN  ·  NÄCHSTE RUNDE ERNEUT MÖGLICH"
			notice_time=3.8
			g.audio.play_sfx("ui_deny",0.80,0.95)
		return
	if success:
		won=true
		g.cleared=maxi(g.cleared,g.wave)
		if not g.sandbox_mode:
			g.records[g.key_id()]=maxi(g.records.get(g.key_id(),0),g.cleared)
		g.audio.play_sfx("reward",1.05,0.95)
		g.audio.play_sfx("level_up",1.0,0.85)
		if g.coop.playing:
			g.coop.close_party("Evakuierung erfolgreich  ·  +50 % Bonus!")
		else:
			g.end_run()
	else:
		failed=true
		notice="EVAKUIERUNG GESCHEITERT  ·  WEITERKÄMPFEN!"
		notice_time=3.2
		g.audio.play_sfx("ui_deny",0.85,0.95)
