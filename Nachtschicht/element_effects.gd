extends RefCounted

const H=preload("res://workshop.gd")
const R=preload("res://rules.gd")
static var fire_mesh

const BURN_TIME=1.8
const FROST_BONUS=1.15

static func tick(z,dt,coop=null,game=null):
	# A card can refresh its own burn without extending the forge damage.
	if z.ember>0. or z.fire>0.:
		var forged=minf(dt,z.ember)*z.burn_dps
		var card=minf(dt,z.fire)*z.get("card_dps",0.)
		if coop:
			coop.damage_done(z.get("fire_owner",z.get("attacker",0)),z.hp,z.hp-forged)
			coop.damage_done(z.get("card_owner",z.get("attacker",0)),z.hp-forged,z.hp-forged-card)
		elif game:
			game.add_run_damage(z.hp,z.hp-forged-card)
		z.hp-=forged+card
		z.ember=maxf(0.,z.ember-dt)
		z.fire=maxf(0.,z.fire-dt)
		var flames=z.body.get_node_or_null("Embers")
		if flames:
			flames.position.y=.22 if z.crawl else 0.
			flames.visible=z.ember>0. or z.fire>0.
		if z.hp<=0:
			z.last_gun=z.burn_source if forged>=card else z.get("card_source",-1)
			z.last_head=false
			z.last_melee=false
			if coop:
				var owner=z.get("fire_owner" if forged>=card else "card_owner",z.get("attacker",0))
				if coop.playing and coop.actors.has(owner): coop.credit(z,owner)
	if z.rime>0.:
		z.rime=maxf(0.,z.rime-dt)
		if z.rime<=0.: z.ice.visible=false

static func extinguish(z):
	z.ember=0.
	z.fire=0.
	z.rime=0.
	var flames=z.body.get_node_or_null("Embers")
	if flames: flames.visible=false
	if z.get("ice",null)!=null: z.ice.visible=false

static func _ensure_flames(z):
	if not fire_mesh:
		fire_mesh=QuadMesh.new()
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://fire.gdshader")
		mat.set_shader_parameter("smoke",H.pattern)
		fire_mesh.material=mat
	var flames=z.body.get_node_or_null("Embers")
	if not flames:
		flames=Node3D.new()
		flames.name="Embers"
		z.body.add_child(flames)
		var pts=[Vector3(-.25,.04,-.09),Vector3(.22,.22,-.12),Vector3(.03,-.12,-.20)]
		for i in pts.size():
			var plume=MeshInstance3D.new()
			plume.mesh=fire_mesh
			plume.position=pts[i]
			plume.scale=Vector3(.95,.92,1.)
			plume.extra_cull_margin=1.
			plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			plume.set_instance_shader_parameter("seed",1.13+i*2.17+float(z.node.get_instance_id()%17)*.31)
			flames.add_child(plume)
	flames.scale=Vector3.ONE/sqrt(maxf(1.,z.scale))
	flames.position.y=.22 if z.crawl else 0.
	flames.visible=true

# Balance a single proc against a short burst. Use base cadence and pellet
# count so that a fast SMG or a shotgun is not penalised for low bullet damage.
static func effect_damage(game,g,gear=null):
	return R.damage(g,(gear.levels if gear else game.levels)[0])*sqrt(60.*.14*g.pellets/(g.delay*g.dmg))

static func ignite_card(z,dur,dps=18.,source=-1,owner=0):
	_ensure_flames(z)
	if z.fire<=0. or dps>=z.get("card_dps",0.):
		z.card_dps=dps
		z.card_source=source
		z.card_owner=owner
	z.fire=maxf(z.fire,dur)

static func freeze(z,level,power):
	z.rime=maxf(z.rime,(1.15+.03*level)*power)
	z.slow=maxf(z.slow,z.rime)
	if not z.has("ice"):
		var m=H.new()
		if not H.cache.has("rime"):
			for i in 12:
				var turn=Basis(Vector3.UP,i*TAU/12.)
				var b=turn*Basis(Vector3.RIGHT,-.9)
				var p=turn*Vector3(0,.29+.155*sin(i*1.72),.197)
				m.turned(p,b,[[.17+.05*cos(i),.001],[.053,.043],[-.04,.031]],"94ecff" if i%2 else "339bcc",H.LIGHT,5)
		z.ice=m.attach(z.body,"rime")
		if z.scale>1.1: z.ice.scale=Vector3(1.32,1.05,1.32)
	z.ice.visible=true

static func chest(z):
	return z.node.position+Vector3.UP*(.52 if z.crawl else 1.16)*z.scale

static func blast_targets(game,primary,radius,limit):
	var origin=chest(primary)
	var candidates=[]
	for target in game.enemies:
		if target==primary or target.hp<=0 or target.rising>0: continue
		var d=origin.distance_squared_to(chest(target))
		if d<=radius*radius: candidates.append([d,target])
	candidates.sort_custom(func(a,b): return a[0]<b[0])
	var space=game.get_world_3d().direct_space_state
	var targets=[primary]
	for pair in candidates:
		if targets.size()>=limit: break
		var trace=PhysicsRayQueryParameters3D.create(origin,chest(pair[1]),1)
		if pair[0]<.001 or space.intersect_ray(trace).is_empty():
			targets.append(pair[1])
	return targets

static func burst(game,g,z,gear=null):
	var cold=g.infusion==0
	var tier=floori(g.level/10.)
	var radius=(3.0 if cold else 2.5)+.5*tier
	var targets=blast_targets(game,z,radius,(4 if cold else 3)+tier)
	var power=(gear.career if gear else game.career).power(g.infusion)
	var damage=effect_damage(game,g,gear)*power
	for target in targets:
		if cold:
			freeze(target,g.level,power)
		else:
			_ensure_flames(target)
			target.ember=BURN_TIME
			target.burn_dps=damage*(.90 if target==z else .48)/BURN_TIME
			target.burn_source=g.id
		if target!=z:
			game.puff(chest(target),"!"+R.TINT[g.infusion],3)

static func arc(yard,start,end):
	var m=H.new()
	if not H.cache.has("arc_bolt"):
		var a=Vector3.ZERO
		for i in range(1,10):
			var t=i/9.
			var b=Vector3(0,0,-t)
			if i<9: b+=Vector3(sin(i*2.7)*.055,cos(i*3.4)*.075,0.)
			m.rod(a,b,.016,"e7deff",H.LIGHT,5)
			m.rod(a+Vector3.UP*.02,b+Vector3.UP*.02,.010,"8d4bff",H.LIGHT,5)
			if i%3==1: m.rod(b,b+Vector3(.04*sin(i),.08*cos(i),-.10),.008,"b099ff",H.LIGHT,5)
			a=b
	var bolt=m.attach(yard,"arc_bolt")
	var segment=end-start
	var dist=maxf(.05,segment.length())
	var up=Vector3.UP if absf(segment.normalized().y)<.9 else Vector3.RIGHT
	bolt.transform=Transform3D(Basis.looking_at(segment,up)*Basis.from_scale(Vector3(1.,1.,dist)),start)
	var tween=bolt.create_tween()
	tween.tween_interval(.14)
	tween.tween_callback(bolt.queue_free)

static func discharge(game,g,z,gear=null):
	var visited=[z]
	var origin=chest(z)
	var space=game.get_world_3d().direct_space_state
	var per_shot=effect_damage(game,g,gear)
	for hop in 2+floori(g.level/10.):
		var nearest=null
		var distance=4.5*4.5
		for other in game.enemies:
			if other.hp<=0 or other.rising>0 or other in visited: continue
			var to=chest(other)
			var d=origin.distance_squared_to(to)
			if d>=distance or d<.001: continue
			if not space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,to,1)).is_empty(): continue
			nearest=other
			distance=d
		if nearest==null: break
		visited.append(nearest)
		var dmg=per_shot*.95*pow(.82,hop)*(gear.career if gear else game.career).power(2)
		if not game.coop.playing: game.add_run_damage(nearest.hp,nearest.hp-dmg)
		nearest.hp-=dmg
		nearest.hurt=.16
		nearest.last_gun=g.id
		nearest.last_head=false
		nearest.last_melee=false
		arc(game.yard,origin,chest(nearest))
		origin=chest(nearest)

static func repel(game,g,z,dir,gear=null):
	var origin=chest(z)
	var radius=2.+.05*g.level
	var impact=effect_damage(game,g,gear)*.30
	for other in game.enemies:
		if other.hp<=0 or other.rising>0: continue
		var offset=chest(other)-origin
		if offset.length()>radius: continue
		if other!=z:
			var query=PhysicsRayQueryParameters3D.create(origin,chest(other),1)
			if not game.get_world_3d().direct_space_state.intersect_ray(query).is_empty(): continue
		if not other.boss:
			other.wind=0.
			other.delay=maxf(other.delay,.55)
		if other!=z:
			if not game.coop.playing: game.add_run_damage(other.hp,other.hp-impact)
			other.hp-=impact
			other.hurt=.16
			other.last_gun=g.id
			other.last_head=false
			other.last_melee=false
		var force=dir if other==z else offset.normalized()
		var hdir=Vector3(force.x,0,force.z)
		if hdir.length_squared()>.0001: hdir=hdir.normalized()
		other.push+=hdir*(gear.career if gear else game.career).power(3)*(8.+.4*g.level)*(.65 if other!=z else 1.)*(.3 if other.boss else 1.)
		other.push=other.push.limit_length(19.)
	var m=H.new()
	if not H.cache.has("shock_front"):
		m.ring(Vector3.ZERO,1.,.981,.035,R.TINT[3],H.LIGHT,H.VERTICAL,48)
		m.ring(Vector3.DOWN*.06,.84,.83,.021,"d8fff2",H.LIGHT,H.VERTICAL,48)
	var ripple=m.attach(game.yard,"shock_front")
	ripple.position=origin
	ripple.scale=Vector3.ONE*.15
	var tween=ripple.create_tween()
	tween.tween_property(ripple,"scale",Vector3(radius,.08,radius),.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(ripple,"scale:y",.001,.08)
	tween.tween_callback(ripple.queue_free)

static func sparks(game,point,dir):
	var m=H.new()
	if not H.cache.has("steel_sparks"):
		for i in 11:
			var d=Vector3(cos(i*2.39),sin(i*2.39),.25+.4*cos(i))*(.21+.023*i)
			m.rod(d*.51,d,.007,"ffe89c" if i%2 else "ff943c",H.LIGHT,5)
	var fan=m.attach(game.yard,"steel_sparks")
	fan.position=point-dir*.23
	var up=Vector3.UP if absf(dir.y)<.9 else Vector3.RIGHT
	fan.basis=Basis.looking_at(-dir.normalized(),up)
	fan.scale=Vector3.ONE*.3
	var tween=fan.create_tween()
	tween.tween_property(fan,"scale",Vector3.ONE*1.5,.085)
	tween.tween_property(fan,"scale",Vector3.ONE*.01,.04)
	tween.tween_callback(fan.queue_free)

# One shared combat timer prevents stacking through pellets, penetration or swaps.
const COOLDOWN=[2.,2.5,3.,3.5,2.]
static func inflict(game,g,z,dir,point,gear=null):
	game.puff(point-dir*.22,"!"+R.TINT[g.infusion],5)
	match g.infusion:
		0,1: burst(game,g,z,gear)
		2: discharge(game,g,z,gear)
		3: repel(game,g,z,dir,gear)
		4: sparks(game,point,dir)
