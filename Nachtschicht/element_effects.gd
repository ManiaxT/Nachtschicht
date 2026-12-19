extends RefCounted

const H=preload("res://workshop.gd")
const R=preload("res://rules.gd")
static var fire_mesh

static func tick(z,dt):
	if z.flux_delay>0.: z.flux_delay-=dt
	if z.ember>0.:
		z.hp-=minf(dt,z.ember)*z.burn_dps
		z.ember-=dt
		if z.hp<=0:
			z.last_gun=z.burn_source
			z.last_head=false
		if z.ember<=0: z.body.get_node("Embers").visible=false
	if z.slow<=0 and z.get("ice",null)!=null: z.ice.visible=false

static func ignite(z,g):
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
		for p in [Vector3(-.25,.04,-.09),Vector3(.22,.22,-.12),Vector3(.03,-.12,-.20)]:
			var plume=MeshInstance3D.new()
			plume.mesh=fire_mesh
			plume.position=p
			plume.scale=Vector3(.95,.92,1.)
			plume.extra_cull_margin=1.
			plume.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			flames.add_child(plume)
	flames.visible=true
	z.fire=maxf(z.fire,1.8)
	z.ember=1.8
	z.burn_dps=8.+g.level*5.
	z.burn_source=g.id

static func freeze(z,level):
	z.slow=maxf(z.slow,1.15+.065*level)
	if not z.has("ice"):
		var m=H.new()
		if not H.cache.has("rime"):
			for i in 12:
				var turn=Basis(Vector3.UP,i*TAU/12.)
				var b=turn*Basis(Vector3.RIGHT,-.9)
				var p=turn*Vector3(0,.29+.155*sin(i*1.72),.197)
				m.turned(p,b,[[.17+.05*cos(i),.001],[.053,.043],[-.04,.031]],"94ecff" if i%2 else "339bcc",H.LIGHT,5)
		z.ice=m.attach(z.body,"rime")
	z.ice.visible=true

static func chest(z):
	return z.node.position+Vector3.UP*(.52 if z.crawl else 1.16)*z.scale

static func arc(yard,start,end):
	var m=H.new()
	var a=Vector3.ZERO
	var segment=end-start
	for i in range(1,10):
		var b=segment*(i/9.)
		if i<9: b+=Vector3(randf_range(-.09,.09),randf_range(-.18,.18),randf_range(-.095,.095))
		m.rod(a,b,.018,"e7deff",H.LIGHT,5)
		m.rod(a+Vector3.UP*.025,b+Vector3.UP*.025,.011,"8d4bff",H.LIGHT,5)
		if i%3==1: m.rod(b,b+segment*.1+Vector3.UP*randf_range(-.25,.25),.009,"b099ff",H.LIGHT,5)
		a=b
	var bolt=m.attach(yard)
	bolt.position=start
	var tween=bolt.create_tween()
	tween.tween_interval(.14)
	tween.tween_callback(bolt.queue_free)

static func discharge(game,g,z):
	var visited=[z]
	var origin=chest(z)
	var space=game.get_world_3d().direct_space_state
	for hop in 1+floori(g.level/10.):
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
		nearest.hp-=R.damage(g,game.levels[0])*g.pellets*.42*pow(.8,hop)
		nearest.hurt=.16
		nearest.last_gun=g.id
		nearest.last_head=false
		arc(game.yard,origin,chest(nearest))
		origin=chest(nearest)

static func repel(game,g,z,dir):
	var origin=chest(z)
	var radius=2.+.05*g.level
	for other in game.enemies:
		if other.hp<=0 or other.rising>0: continue
		var offset=chest(other)-origin
		if offset.length()>radius: continue
		if other!=z:
			var query=PhysicsRayQueryParameters3D.create(origin,chest(other),1)
			if not game.get_world_3d().direct_space_state.intersect_ray(query).is_empty(): continue
		var force=dir if other==z else offset.normalized()*.65
		other.push+=Vector3(force.x,0,force.z)*(8.+.4*g.level)*(.3 if other.boss else 1.)
		other.push=other.push.limit_length(19.)
	var m=H.new()
	if not H.cache.has("shock_front"):
		m.ring(Vector3.ZERO,1.,.981,.035,R.TINT[3],H.LIGHT,H.VERTICAL,48)
		m.ring(Vector3.DOWN*.06,.84,.83,.021,"d8fff2",H.LIGHT,H.VERTICAL,48)
	var ripple=m.attach(game.yard,"shock_front")
	ripple.position=origin
	ripple.scale=Vector3.ONE*.15
	var tween=ripple.create_tween()
	tween.tween_property(ripple,"scale",Vector3(radius,.08,radius),.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(ripple.queue_free)

static func sparks(game,point,dir):
	var m=H.new()
	if not H.cache.has("steel_sparks"):
		for i in 11:
			var d=Vector3(cos(i*2.39),sin(i*2.39),.25+.4*cos(i))*(.21+.023*i)
			m.rod(d*.51,d,.007,"ffe89c" if i%2 else "ff943c",H.LIGHT,5)
	var fan=m.attach(game.yard,"steel_sparks")
	fan.position=point-dir*.23
	fan.basis=Basis(Quaternion(Vector3.FORWARD,dir))
	fan.scale=Vector3.ONE*.3
	var tween=fan.create_tween()
	tween.tween_property(fan,"scale",Vector3.ONE*1.5,.105)
	tween.tween_callback(fan.queue_free)

static func inflict(game,g,z,dir,point):
	# A shotgun volley or a burst can only trigger one effect per target and interval.
	if z.flux_delay>0.: return
	z.flux_delay=[.25,.25,.32,.46,.095][g.infusion]
	game.puff(point-dir*.22,"!"+R.TINT[g.infusion],5)
	match g.infusion:
		0: freeze(z,g.level)
		1: ignite(z,g)
		2: discharge(game,g,z)
		3: repel(game,g,z,dir)
		4: sparks(game,point,dir)
