extends RefCounted

# Host-authoritative 3D zombie power-up drops with deck fairness and pity timer.
enum { MAX_AMMO, DOUBLE_POINTS, INSTA_KILL, NUKE, ARMOR_PLATE }

const NAMES=["VOLLE MUNITION","DOPPELTE PUNKTE","SOFORT-KILL","ATOMBLITZ","PANZERPLATTE"]
const SUBS=[
	"Reserve & Magazine komplett aufgefüllt",
	"2× Punkte für 25 Sekunden",
	"Sofortiger Abschuss (inkl. Messer) · 20 s",
	"Druckwelle räumt die Karte · +400 Punkte",
	"+100 Rüstung nachgefüllt"
]
const COLORS=["54e88a","ffd24c","ff5a4a","ff9a3c","48b8ff"]
const DURATIONS=[0.0,25.0,20.0,0.0,0.0]
const MAX_PER_WAVE=4
const MIN_INTERVAL=10.0
const LIFE=24.0
const PICKUP_RADIUS=1.68

var drops=[]
var next_id=1
var bag=[]
var drops_this_wave=0
var kills_since_drop=0
var cooldown=0.0
var plate_cooldown=0.0
var double_time=0.0
var insta_time=0.0
var nuke_flash=0.0
var toast_text=""
var toast_sub=""
var toast_col=Color("ffd24c")
var toast_time=0.0

func reset_run():
	clear_drops()
	next_id=1
	bag=[]
	drops_this_wave=0
	kills_since_drop=0
	cooldown=0.0
	plate_cooldown=0.0
	double_time=0.0
	insta_time=0.0
	nuke_flash=0.0
	toast_text=""
	toast_sub=""
	toast_time=0.0

func on_wave():
	drops_this_wave=0

func clear_drops():
	for d in drops:
		if is_instance_valid(d.node): d.node.queue_free()
	drops.clear()

func point_multiplier() -> int:
	return 2 if double_time>0.0 else 1

func _draw_kind(g,boss_kill:bool) -> int:
	if boss_kill:
		var w=g.gun()
		if w and float(w.reserve)<g.capacity(w)*0.35:
			bag.erase(MAX_AMMO)
			return MAX_AMMO
	if bag.is_empty():
		bag=[MAX_AMMO,DOUBLE_POINTS,INSTA_KILL,NUKE]
		bag.shuffle()
	# Avoid nuking wave 1 point farming unless forced.
	if g.wave<=1 and bag[-1]==NUKE and bag.size()>1:
		var swap_i=bag.size()-2
		var tmp=bag[swap_i]
		bag[swap_i]=bag[-1]
		bag[-1]=tmp
	return int(bag.pop_back())

func maybe_drop(g,pos:Vector3,boss_kill:bool):
	if g.testing or not g.yard: return
	if g.coop.playing and not g.coop.host: return
	var needs_plate=g.armor_tier>0 and g.armor<float(g.R.ARMOR_MAX[g.armor_tier])
	if boss_kill:
		kills_since_drop=0
		var bkind=_draw_kind(g,true)
		force_drop(g,bkind,pos)
		if needs_plate:
			force_drop(g,ARMOR_PLATE,pos+Vector3(0.75,0,0))
		return
	if needs_plate and plate_cooldown<=0.0 and randf()<0.045:
		plate_cooldown=12.0
		force_drop(g,ARMOR_PLATE,pos)
		return
	kills_since_drop+=1
	if drops_this_wave>=MAX_PER_WAVE or cooldown>0.0: return
	var chance=0.055+0.008*maxf(0.0,float(kills_since_drop-10))
	if kills_since_drop<23 and randf()>=chance: return
	kills_since_drop=0
	drops_this_wave+=1
	cooldown=MIN_INTERVAL
	var kind=_draw_kind(g,false)
	force_drop(g,kind,pos)

func force_drop(g,kind:int,pos:Vector3) -> Dictionary:
	if not g.yard: return {}
	var floor_y=pos.y if g.fortress else g.yard.ground(pos)
	var spot=Vector3(pos.x,floor_y+0.82,pos.z)
	var id=next_id
	next_id+=1
	var drop=spawn_local(g,id,kind,spot)
	if g.coop.playing and g.coop.host:
		g.coop.broadcast(["pu_spawn",id,kind,spot])
	return drop

func spawn_local(g,id:int,kind:int,spot:Vector3) -> Dictionary:
	var root=Node3D.new()
	root.position=spot
	var spin=Node3D.new()
	root.add_child(spin)
	var col=Color(COLORS[kind])
	var mat=_emissive_mat(col,1.85,0.22,0.55)
	var dark_mat=_emissive_mat(col.darkened(0.68),0.25,0.45,0.75)
	var brass_mat=_emissive_mat(Color("f5cb6e"),0.75,0.26,0.85)
	match kind:
		MAX_AMMO:
			_add_box(spin,Vector3(0,0,0),Vector3(0.46,0.24,0.28),dark_mat)
			_add_box(spin,Vector3(0,0.06,0),Vector3(0.48,0.055,0.30),mat)
			for ci in 3:
				_add_cyl(spin,Vector3((ci-1)*0.11,0.20,0),0.036,0.18,brass_mat)
		DOUBLE_POINTS:
			_add_cyl(spin,Vector3.ZERO,0.28,0.08,mat,Vector3(PI*0.5,0,0))
			_add_box(spin,Vector3(-0.08,0,0),Vector3(0.055,0.22,0.12),dark_mat,Vector3(0,0,0.78))
			_add_box(spin,Vector3(-0.08,0,0),Vector3(0.055,0.22,0.12),dark_mat,Vector3(0,0,-0.78))
			_add_box(spin,Vector3(0.11,0,0),Vector3(0.06,0.24,0.12),brass_mat)
		INSTA_KILL:
			_add_box(spin,Vector3.ZERO,Vector3(0.24,0.24,0.24),mat,Vector3(0.78,0.78,0))
			_add_box(spin,Vector3.ZERO,Vector3(0.56,0.065,0.08),brass_mat,Vector3(0,0,0.62))
			_add_box(spin,Vector3.ZERO,Vector3(0.56,0.065,0.08),brass_mat,Vector3(0,0,-0.62))
		NUKE:
			_add_cyl(spin,Vector3.ZERO,0.14,0.42,dark_mat,Vector3(0,0,0.42))
			_add_box(spin,Vector3(-0.14,-0.15,0),Vector3(0.18,0.18,0.035),mat,Vector3(0,0,0.42))
			_add_box(spin,Vector3(-0.14,-0.15,0),Vector3(0.035,0.18,0.18),mat,Vector3(0,0,0.42))
			_add_cyl(spin,Vector3(0.06,0.08,0),0.17,0.065,mat,Vector3(0,0,0.42))
		ARMOR_PLATE:
			_add_box(spin,Vector3(0,0,0),Vector3(0.38,0.44,0.08),mat)
			_add_box(spin,Vector3(0,0.05,0.045),Vector3(0.28,0.28,0.025),dark_mat)
			_add_box(spin,Vector3(0,-0.14,0.0),Vector3(0.42,0.06,0.10),brass_mat)
			_add_box(spin,Vector3(0,0.16,0.0),Vector3(0.32,0.05,0.10),brass_mat)
	# Ground beacon halo ring so drops stay readable in clutter and night scenes.
	var halo=_add_cyl(root,Vector3(0,-0.76,0),0.64,0.024,_emissive_mat(col,1.45,0.4,0.1,0.52))
	halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lbl=Label3D.new()
	lbl.text=NAMES[kind]
	lbl.position=Vector3(0,0.56,0)
	lbl.font_size=34
	lbl.pixel_size=0.0052
	lbl.modulate=col.lightened(0.25)
	lbl.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	lbl.outline_size=8
	lbl.visibility_range_end=22.0
	lbl.visibility_range_end_margin=3.0
	root.add_child(lbl)
	var lamp=OmniLight3D.new()
	lamp.light_color=col
	lamp.light_energy=1.35
	lamp.omni_range=4.2
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=11.0
	lamp.distance_fade_length=4.0
	root.add_child(lamp)
	g.yard.add_child(root)
	g.audio.play_sfx("pu_spawn",1.0,0.68)
	var entry={"id":id,"kind":kind,"pos":spot,"node":root,"spin":spin,"life":LIFE,"age":0.0}
	drops.append(entry)
	return entry

static func _emissive_mat(col:Color,energy:float,rough:float,metal:float,alpha:float=1.0) -> StandardMaterial3D:
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(col.r,col.g,col.b,alpha)
	m.roughness=rough
	m.metallic=metal
	m.emission_enabled=true
	m.emission=col
	m.emission_energy_multiplier=energy
	if alpha<0.99:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func _add_box(parent:Node3D,pos:Vector3,sz:Vector3,mat:Material,rot:Vector3=Vector3.ZERO) -> MeshInstance3D:
	var mi=MeshInstance3D.new()
	var bm=BoxMesh.new()
	bm.size=sz
	bm.material=mat
	mi.mesh=bm
	mi.position=pos
	mi.rotation=rot
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

static func _add_cyl(parent:Node3D,pos:Vector3,r:float,h:float,mat:Material,rot:Vector3=Vector3.ZERO) -> MeshInstance3D:
	var mi=MeshInstance3D.new()
	var cm=CylinderMesh.new()
	cm.top_radius=r
	cm.bottom_radius=r
	cm.height=h
	cm.radial_segments=14
	cm.rings=0
	cm.material=mat
	mi.mesh=cm
	mi.position=pos
	mi.rotation=rot
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func tick(g,dt:float):
	cooldown=maxf(0.0,cooldown-dt)
	plate_cooldown=maxf(0.0,plate_cooldown-dt)
	double_time=maxf(0.0,double_time-dt)
	insta_time=maxf(0.0,insta_time-dt)
	nuke_flash=maxf(0.0,nuke_flash-dt*1.25)
	toast_time=maxf(0.0,toast_time-dt)
	var is_authority=not g.coop.playing or g.coop.host
	for i in range(drops.size()-1,-1,-1):
		var d=drops[i]
		d.age+=dt
		d.life-=dt
		if not is_instance_valid(d.node):
			drops.remove_at(i)
			continue
		if is_authority and d.life<=0.0:
			var expired_id=d.id
			d.node.queue_free()
			drops.remove_at(i)
			if g.coop.playing and g.coop.host:
				g.coop.broadcast(["pu_expire",expired_id])
			continue
		d.node.position.y=d.pos.y+sin(d.age*3.2)*0.11
		d.spin.rotation.y=d.age*2.15
		if d.life<6.0:
			var rate=14.0 if d.life<2.5 else 7.5
			d.node.visible=(int(d.age*rate)%2)==0
		else:
			d.node.visible=true
		if not is_authority: continue
		var collector=_find_collector(g,d.pos)
		if collector>=0:
			var did=d.id
			var kind=d.kind
			d.node.queue_free()
			drops.remove_at(i)
			if g.coop.playing and g.coop.host:
				g.coop.broadcast(["pu_take",did,kind,collector])
			collect(g,kind,collector)

func _find_collector(g,spot:Vector3) -> int:
	if not g.coop.playing:
		return g.coop.me if _in_reach(g.body.position,spot) else -1
	if g.coop.alive(g.coop.me) and _in_reach(g.body.position,spot):
		return g.coop.me
	for id in g.coop.actors:
		if id==g.coop.me or not g.coop.alive(id): continue
		if _in_reach(g.coop.actors[id].pos,spot): return id
	return -1

static func _in_reach(player_pos:Vector3,spot:Vector3) -> bool:
	var dx=player_pos.x-spot.x
	var dz=player_pos.z-spot.z
	if dx*dx+dz*dz>PICKUP_RADIUS*PICKUP_RADIUS: return false
	return absf((player_pos.y+0.8)-spot.y)<=1.9

func remove_by_id(id:int):
	for i in range(drops.size()-1,-1,-1):
		if drops[i].id==id:
			if is_instance_valid(drops[i].node): drops[i].node.queue_free()
			drops.remove_at(i)
			return

func collect(g,kind:int,collector_id:int=0):
	var mult=point_multiplier()
	match kind:
		MAX_AMMO:
			g.reload_time=0.0
			g.clear_dual_reload()
			for w in g.weapons:
				w.reserve=g.capacity(w)
				g.fill_gun(w)
				w.needs_cycle=false
			g.audio.play_sfx("pu_ammo",1.0,0.92)
		DOUBLE_POINTS:
			double_time=maxf(double_time,DURATIONS[DOUBLE_POINTS])
			g.audio.play_sfx("pu_double",1.0,0.90)
		INSTA_KILL:
			insta_time=maxf(insta_time,DURATIONS[INSTA_KILL])
			g.audio.play_sfx("pu_insta",1.0,0.92)
		ARMOR_PLATE:
			if g.armor_tier>0:
				var max_a=float(g.R.ARMOR_MAX[g.armor_tier])
				g.armor=minf(max_a,g.armor+g.R.ARMOR_PLATE_AMOUNT)
			g.audio.play_sfx("armor",1.0,0.92)
		NUKE:
			nuke_flash=1.0
			g.money+=400*mult
			g.audio.play_sfx("pu_nuke",1.0,0.98)
			if not g.coop.playing or g.coop.host:
				var cleared_ids=[]
				for z in g.enemies.duplicate():
					if z.hp<=0.0: continue
					if z.boss:
						var dmg=z.max*0.25
						g.secondary_damage(z,dmg,collector_id if collector_id else g.coop.me,-1)
						g.puff(g.Flux.chest(z),"!ffaa44",10)
					else:
						z.nuked=true
						z.direct_hit=false
						z.hp=0.0
						g.puff(g.Flux.chest(z),"!ffcf66",8)
						if g.coop.playing and z.has("net_id"):
							cleared_ids.append(z.net_id)
							g.coop.undead.erase(z.net_id)
						g.eliminate(z)
				if g.coop.playing and g.coop.host and not cleared_ids.is_empty():
					g.coop.broadcast(["pu_nuke_clear",cleared_ids])
	toast_text=NAMES[kind]
	toast_sub=SUBS[kind]
	if kind==NUKE and mult>1:
		toast_sub="Druckwelle räumt die Karte · +%d Punkte"%(400*mult)
	toast_col=Color(COLORS[kind])
	toast_time=2.65
	if g.hud: g.hud.queue_redraw()
