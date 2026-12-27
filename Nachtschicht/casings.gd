extends RefCounted

# Cosmetic world-space debris. No physics bodies or gameplay hitboxes.
# Recycle the oldest mesh on rapid fire instead of dropping the next ejection.
const H=preload("res://workshop.gd")
const LIMIT=16
const DOWN_PORTS=["p90","ksg"]
const MANUAL=["revolver","double_barrel"]
var pool=[]
var next=0
var rng=RandomNumberGenerator.new()
var ray=PhysicsRayQueryParameters3D.new()
var delay=0.

func _init():
	ray.collision_mask=1

func reset():
	pool.clear()
	next=0
	delay=0.

static func brass(group):
	var key="brass/%d"%group
	if H.cache.has(key): return H.cache[key]
	var m=H.new()
	var shell=group==2
	var r=.0115 if shell else (.0056 if group<2 else .0067)
	var h=.032 if shell else (.011 if group<2 else .023)
	var color="c89445"
	m.turned(Vector3.ZERO,H.VERTICAL,[[h,r],[h-.002,r],[-h*.7,r],[-h,r]],"a22a20" if shell else color,H.BRASS,12)
	m.cyl(Vector3.DOWN*(h-.002),r*1.1,.005,color,H.BRASS,H.VERTICAL,14)
	m.cyl(Vector3.UP*(h+.0004),r*.84,.001,"11151a",H.RUBBER,H.VERTICAL,12)
	return m.finish_mesh(key)

func shot(game,g,left):
	if g.group==6: return
	if g.style in MANUAL:
		var key="spent_l" if left else "spent_r"
		g[key]=mini(6 if g.style=="revolver" else 2,g.get(key,0)+1)
	elif g.style in ["pump","ksg"]:
		delay=minf(.42,game.R.shot_delay(g,game.levels[8])/game.augments.fire_rate())*.38
	else:
		emit(game,g,left)

func empty_chambers(game,g,left):
	var key="spent_l" if left else "spent_r"
	for n in g.get(key,0): emit(game,g,left,n)
	g[key]=0

func emit(game,g,left,index=0):
	var model=game.left_parts[0] if left else game.held
	var side=-1. if g.style=="pkm" else 1.
	var port=Vector3(.034*side,.018,-.115)
	var launch=Vector3(side*rng.randf_range(1.7,2.4),rng.randf_range(.85,1.48),.25)
	if g.group==0: port=Vector3(.021,.017,-.082)
	if g.style in DOWN_PORTS:
		port=Vector3(0,-.091,.066)
		launch=Vector3(.25,-1.7,-.28)
	elif g.style=="double_barrel":
		port=model.get_node("Action").transform*Vector3(0,.018-index*.032,-.202)
		launch=Vector3(-1.+1.8*index,.94,.33)
	elif g.style=="revolver":
		port=Vector3(-.081,-.026,-.058)
		launch=Vector3(rng.randf_range(-1.,-.28),rng.randf_range(-.53,.28),.25)
	elif g.style in ["ram7","aug_smg"]:
		port.z=.077

	# Undo only the miniature first-person model's scale. Mirroring the
	# complete basis also mirrors the port and trajectory for the left hand.
	var axis=model.global_basis.orthonormalized()
	var eye=game.cam.global_position
	var origin=eye+(model.global_position-eye)/game.view_model.scale.y+axis*port
	var state=game.get_world_3d().direct_space_state
	ray.from=eye
	ray.to=origin
	var wall=state.intersect_ray(ray)
	if wall: origin=wall.position+wall.normal*.018
	if next==pool.size():
		var obj=MeshInstance3D.new()
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		game.yard.add_child(obj)
		pool.append({"obj":obj})
	var c=pool[next]
	next=(next+1)%LIMIT
	c.obj.mesh=brass(g.group)
	c.obj.global_position=origin
	c.obj.rotation=Vector3(.95,.3,.2)
	c.obj.reset_physics_interpolation()
	c.obj.show()
	c.velocity=axis*launch+game.body.velocity*.48
	c.spin=Vector3(rng.randf_range(9.,19.),-6.,side*14.)
	c.life=2.2
	c.hits=0
	c.shell=g.group==2

func tick(game,dt):
	if delay>0.:
		delay=maxf(0.,delay-dt)
		if delay<=0.:
			emit(game,game.gun(),false)
			game.audio.play_sfx("pump",1.,.72)
	if pool.is_empty(): return
	var state=game.get_world_3d().direct_space_state
	for c in pool:
		if not c.obj.visible: continue
		c.life-=dt
		if c.life<=0.:
			c.obj.hide()
			continue
		if c.hits>=3: continue
		ray.from=c.obj.global_position
		ray.to=ray.from+c.velocity*dt+Vector3.DOWN*4.905*dt*dt
		c.velocity.y-=9.81*dt
		c.obj.rotation+=c.spin*dt
		var hit=state.intersect_ray(ray)
		if not hit:
			c.obj.global_position=ray.to
			continue
		var floor_hit=hit.normal.y>.55
		c.obj.global_position=hit.position+hit.normal*(.012 if c.shell else .007)
		var material=game.yard.casing_surface(hit)
		if c.hits==0:
			var distance=game.cam.global_position.distance_to(hit.position)
			var impact_speed=absf(c.velocity.dot(hit.normal))
			var volume=.45*clampf(1.-distance/8.,0.,1.)*clampf(impact_speed/5.,.25,1.)
			if volume>.01:
				game.audio.play_sfx(("hull_" if c.shell else "case_")+material,1.,volume)
		c.velocity=c.velocity.bounce(hit.normal)*(.13 if material=="soft" else .32)
		c.spin*=.48
		if floor_hit:
			c.hits+=1
			if c.velocity.length()<.48 or material=="soft": c.hits=3
			if c.hits>=3: c.obj.rotation.x=PI*.5
