extends RefCounted

# Waiting enemies stay in the wave queue until the entry is safe to commit.
const WARNING = 1.25
const RISE = 1.10
const RELEASE = RISE + 0.37
const MAX_ACTIVE = 42
var hatches=[]
var clock=0.0
var next_warning=0.0
var waiting=0
var recent=[]

func build(yard):
	for room in 16:
		var center=yard.center(room)
		# Each sector has two diagonal entries. Keep the opposite corners
		# clear for vending machines, refill crates and the main routes.
		for s in [-1,1]:
			add_hatch(yard,room,center,Vector3(s*(2.61+.12*(room%3)),0,s*(7.6+.16*(room%4))))

func add_hatch(y,room,center,offset,yaw=null):
	var p=center+offset
	var root=Node3D.new()
	root.position=p
	y.add_child(root)
	if yaw!=null: root.rotation.y=yaw
	elif absf(offset.x)>absf(offset.z): root.rotation.y=PI/2
	var exit=center+Vector3(offset.x*.54,0,offset.z*.47)
	# Plates retract inside the frame. The floor stays walkable during the animation.
	y.box(root,Vector3.UP*0.035,Vector3(1.73,0.04,1.73),"080e13")
	var rim=y.BRASS if y.winter else "596169"
	var stud=y.IRON if y.winter else "d08732"
	var plates=[]
	for s in [-1,1]:
		var leaf=Node3D.new()
		root.add_child(leaf)
		leaf.position=Vector3(s*0.77,0.064,0)
		y.box(leaf,Vector3(-s*0.38,0,0),Vector3(0.75,0.018,1.52),"28363e")
		y.box(leaf,Vector3(-s*0.67,0.015,0),Vector3(0.043,0.017,1.38),rim)
		plates.append(leaf)
		for edge in [Vector3.RIGHT,Vector3.BACK]:
			var rail=edge*s*0.827+Vector3.UP*0.065
			var across=Vector3.BACK if edge==Vector3.RIGHT else Vector3.RIGHT
			y.box(root,rail,edge*0.1+across*1.72+Vector3.UP*0.05,rim)
			for k in [-3,-2,2,3]:
				y.box(root,rail+Vector3.UP*0.029+across*k*0.215,edge*0.102+across*0.104+Vector3.UP*0.01,stud)
	hatches.append({"room":room,"p":p,"exit":exit,"plates":plates,"root":root,
		"ready":0.0,"alarm":null,"age":0.0,"reserved":false})

func safe(p,player,forward):
	var delta=p-player
	delta.y=0
	var bearing=delta.normalized().dot(forward)
	var radius=10.0 if bearing < -0.8 else (7.0 if bearing<0 else 6.0)
	return delta.length_squared()>=radius*radius

func available(h,g,forward):
	if not g.yard.routes.has(h.room) or not safe(h.p,g.body.position,forward): return false
	for z in g.enemies:
		if h.p.distance_squared_to(z.node.position)<1.9: return false
	return true

func select_hatch(g,forward):
	var best=null
	var best_score=-INF
	for h in hatches:
		if h.ready>clock or h.alarm!=null or not available(h,g,forward): continue
		var delta=h.p-g.body.position
		var distance=delta.length()
		var alignment=forward.dot(delta.normalized())
		# Prefer approaches through already opened doors and short routes.
		var hops=g.yard.depth[h.room]
		var score=-absf(distance-13.0)-14.0*maxi(0,hops-1)+alignment*3.5+randf()*2.2
		# Keep local hatches in rotation as the courts and bridges get larger.
		if hops==0: score-=4.0
		# Spread successive warnings around the player, even in later waves.
		for point in recent:
			if point.distance_squared_to(h.p)<100.: score-=12.
			if (point-g.body.position).normalized().dot(delta.normalized())>.77: score-=6.
		if alignment < -0.8: score-=8.0
		if distance<8: score-=3.5
		if score>best_score:
			best=h
			best_score=score
	return best

func warn(h,g):
	recent.push_front(h.p)
	if recent.size()>2: recent.pop_back()
	waiting+=1
	h.reserved=true
	h.age=0.0
	h.alarm=OmniLight3D.new()
	h.alarm.position=Vector3.UP*0.52
	h.alarm.omni_range=3.0
	h.alarm.light_color=Color("ff4512")
	h.root.add_child(h.alarm)
	for s in [-1,1]:
		g.yard.box(h.alarm,Vector3(0,-0.422,s*0.82),Vector3(0.78,0.028,0.093),"!ff4512")
	g.audio.hatch(h.p)

func close(h):
	h.alarm.queue_free()
	h.alarm=null
	h.ready=clock+0.65
	for leaf in h.plates: leaf.scale.x=1.0

func tick(g,dt):
	clock+=dt
	var forward=-g.body.global_basis.z
	for h in hatches:
		if h.alarm==null: continue
		h.age+=dt
		var age=h.age-WARNING
		h.alarm.light_energy=2.8+1.8*sin(16*h.age)
		var opening=smoothstep(-0.45,0.0,age)*(1.0-smoothstep(RISE,RELEASE,age))
		for leaf in h.plates: leaf.scale.x=maxf(0.01,1.0-opening)
		if h.reserved and age>=0:
			waiting-=1
			h.reserved=false
			# The player may have turned or sprinted over during the warning.
			if g.spawn_list.is_empty() or not available(h,g,forward):
				close(h)
				next_warning=clock
				continue
			g.spawn_from(h)
		if age>=RELEASE: close(h)
	if clock<next_warning or g.spawn_list.size()<=waiting or g.enemies.size()+waiting>=MAX_ACTIVE: return
	var hatch=select_hatch(g,forward)
	if hatch==null:
		next_warning=clock+0.15
		return
	warn(hatch,g)
	next_warning=clock+maxf(0.23,0.64-0.032*g.wave)

func emerge(z,dt):
	z.rising=maxf(0,z.rising-dt)
	var t=1.0-z.rising/RISE
	var lift=smoothstep(0.0,1.0,t)
	var reach=sin(t*PI)
	preload("res://actors.gd").animate(z,dt)
	z.node.position.y=z.entry_y-1.98*z.scale*(1.0-lift)
	z.body.rotation.x-=reach*0.38
	for arm in z.arms: arm.rotation.x+=reach*1.24
	z.delay=0.55
	z.mark=z.node.position
