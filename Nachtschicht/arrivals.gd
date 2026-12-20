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

const H=preload("res://workshop.gd")

func add_hatch(y,room,center,offset,yaw=null,style=""):
	var p=center+offset
	var root=Node3D.new()
	root.position=p
	y.add_child(root)
	if yaw!=null: root.rotation.y=yaw
	elif absf(offset.x)>absf(offset.z): root.rotation.y=PI/2
	var exit=center+Vector3(offset.x*.54,0,offset.z*.47)
	var plates=[]
	if style=="manhole":
		# 1950s Cast-Iron Municipal Sewer Manhole Cover ("Gullideckel") flush on asphalt/concrete!
		var fkey="nuke manhole ring"
		if not H.cache.has(fkey):
			var fm=H.new()
			fm.cyl(Vector3.UP*.014,.68,.024,"080c10",H.RUBBER,H.VERTICAL,24)
			fm.ring(Vector3.UP*.028,.80,.64,.044,"3e454b",H.STEEL,H.VERTICAL,24)
			for b in 8:
				var ba=b*TAU/8.
				fm.cyl(Vector3(cos(ba)*.72,.052,sin(ba)*.72),.028,.014,"2a3035",H.STEEL,H.VERTICAL,6)
			fm.finish_mesh(fkey)
		H.new().attach(root,fkey)
		var lkey="nuke manhole lid"
		if not H.cache.has(lkey):
			var lm=H.new()
			lm.cyl(Vector3.ZERO,.645,.034,"363d43",H.STEEL,H.VERTICAL,24,.008)
			lm.ring(Vector3.UP*.018,.59,.54,.012,"49525a",H.STEEL,H.VERTICAL,24)
			lm.ring(Vector3.UP*.018,.34,.29,.012,"49525a",H.STEEL,H.VERTICAL,20)
			for r in 8:
				var ra=r*TAU/8.
				lm.rod(Vector3(cos(ra)*.32,.018,sin(ra)*.32),Vector3(cos(ra)*.56,.018,sin(ra)*.56),.016,"282e33",H.STEEL,6)
			for k in [-1,1]:
				lm.box(Vector3(k*.42,.019,0),Vector3(.08,.012,.038),"0e1216",H.RUBBER)
			lm.finish_mesh(lkey)
		var lid=H.new().attach(root,lkey)
		lid.position=Vector3(0,.034,0)
		plates.append(lid)
	elif style=="cellar" or style=="floorboard":
		# Backyard Wooden Storm-Cellar / Crawlspace Hatch OR Flush Indoor Hardwood Trapdoor!
		var is_cellar=style=="cellar"
		var fkey="nuke "+style+" frame"
		if not H.cache.has(fkey):
			var fm=H.new()
			fm.box(Vector3.UP*.018,Vector3(1.56,.032,1.56),"090b0d",H.RUBBER)
			var c_frame="9e9586" if is_cellar else "6d4a31"
			var k_frame=H.PAINT if is_cellar else H.WOOD
			for s in [-1,1]:
				fm.box(Vector3(s*.83,.042,0),Vector3(.14,.082,1.80),c_frame,k_frame,.012)
				fm.box(Vector3(0,.042,s*.83),Vector3(1.54,.082,.14),c_frame,k_frame,.012)
			if is_cellar:
				# Organic soil & gravel berm tucked around the concrete storm-cellar collar.
				for d in 10:
					var da=d*TAU/10.+.3
					var dp=Vector3(cos(da)*1.04,.025,sin(da)*1.04)
					fm.smooth_ellipsoid(dp,Vector3(.26,.055,.22),"7c6244" if d%2==0 else "695138",H.CLOTH,Basis(Vector3.UP,da),8,4)
			fm.finish_mesh(fkey)
		H.new().attach(root,fkey)
		var lkey="nuke "+style+" leaf"
		if not H.cache.has(lkey):
			var lm=H.new()
			var c_wood="765038" if is_cellar else "8b6040"
			var c_trim="5d3d29" if is_cellar else "744e32"
			# Leaf extends from hinge at x=0 to x=+0.74 (mirrored by scale/rotation for left/right).
			lm.box(Vector3(.37,0,0),Vector3(.74,.036,1.50),c_wood,H.WOOD,.006)
			for p_i in 4:
				lm.box(Vector3(.10+p_i*.18,.020,0),Vector3(.014,.008,1.48),c_trim,H.WOOD)
			for hz in [-.46,.46]:
				lm.box(Vector3(.22,.024,hz),Vector3(.42,.016,.075),"24292e" if is_cellar else "c49a4c",H.STEEL if is_cellar else H.BRASS,.004)
			lm.ring(Vector3(.62,.028,0),.052,.034,.014,"24292e" if is_cellar else "d4a952",H.STEEL if is_cellar else H.BRASS,H.VERTICAL,10)
			lm.finish_mesh(lkey)
		for s in [-1,1]:
			var pivot=Node3D.new()
			root.add_child(pivot)
			pivot.position=Vector3(s*.76,.068,0)
			var leaf=H.new().attach(pivot,lkey)
			if s>0: leaf.rotation.y=PI
			plates.append(pivot)
	else:
		# Default industrial retracting hatch for Frostwacht & Harbor.
		y.box(root,Vector3.UP*0.035,Vector3(1.73,0.04,1.73),"080e13")
		var rim=y.BRASS if y.winter else "596169"
		var stud=y.IRON if y.winter else "d08732"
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
	hatches.append({"room":room,"p":p,"exit":exit,"plates":plates,"root":root,"style":style,
		"ready":0.0,"alarm":null,"age":0.0,"reserved":false})

func safe(p,player,forward):
	var delta=p-player
	delta.y=0
	var bearing=delta.normalized().dot(forward)
	var radius=10.0 if bearing < -0.8 else (7.0 if bearing<0 else 6.0)
	return delta.length_squared()>=radius*radius

func available(h,g,forward):
	if not g.yard.routes.has(h.room): return false
	if g.coop.playing:
		for id in g.coop.actors:
			var a=g.coop.actors[id]
			if g.coop.alive(id) and not safe(h.p,a.pos,-Basis(Vector3.UP,a.yaw).z): return false
	elif not safe(h.p,g.body.position,forward): return false
	for z in g.enemies:
		if h.p.distance_squared_to(z.node.position)<1.9: return false
	return true

func select_hatch(g,forward):
	var best=null
	var best_score=-INF
	var focus=g.body.position
	if g.coop.playing:
		var team=g.coop.actors.keys().filter(func(id): return g.coop.alive(id))
		if team.size()>0:
			var player=g.coop.actors[team[g.coop.spawn_index%team.size()]]
			focus=player.pos
			forward=-Basis(Vector3.UP,player.yaw).z
	for h in hatches:
		if h.ready>clock or h.alarm!=null or not available(h,g,forward): continue
		var delta=h.p-focus
		var distance=delta.length()
		var alignment=forward.dot(delta.normalized())
		# Prefer approaches through already opened doors and short routes.
		var hops=g.yard.depth[h.room] if not g.coop.playing else int(h.room!=g.yard.room(focus))
		var score=-absf(distance-13.0)-14.0*maxi(0,hops-1)+alignment*3.5+randf()*2.2
		# Keep local hatches in rotation as the courts and bridges get larger.
		if hops==0: score-=4.0
		# Spread successive warnings around the player, even in later waves.
		for point in recent:
			if point.distance_squared_to(h.p)<100.: score-=12.
			if (point-focus).normalized().dot(delta.normalized())>.77: score-=6.
		if alignment < -0.8: score-=8.0
		if distance<8: score-=3.5
		if score>best_score:
			best=h
			best_score=score
	return best

func warn(h,g):
	if g.coop.playing and g.coop.host:
		g.coop.broadcast(["warning",hatches.find(h)])
		g.coop.spawn_index+=1
	recent.push_front(h.p)
	if recent.size()>2: recent.pop_back()
	waiting+=1
	h.reserved=true
	h.age=0.0
	h.alarm=OmniLight3D.new()
	h.alarm.position=Vector3.UP*0.42
	h.alarm.omni_range=3.0
	h.alarm.distance_fade_enabled=true
	h.alarm.distance_fade_begin=14.0
	h.alarm.distance_fade_length=6.0
	var st=h.get("style","")
	h.alarm.light_color=Color("ff8c24") if st!="" else Color("ff4512")
	h.root.add_child(h.alarm)
	if st=="":
		for s in [-1,1]:
			g.yard.box(h.alarm,Vector3(0,-0.322,s*0.82),Vector3(0.78,0.028,0.093),"!ff4512")
	g.audio.hatch(h.p)

func close(h):
	h.alarm.queue_free()
	h.alarm=null
	h.ready=clock+0.65
	var st=h.get("style","")
	if st=="manhole":
		if h.plates.size()>0:
			h.plates[0].position=Vector3(0,.034,0)
			h.plates[0].rotation=Vector3.ZERO
	elif st=="cellar" or st=="floorboard":
		for leaf in h.plates: leaf.rotation.z=0.0
	else:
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
		var st=h.get("style","")
		if st=="manhole":
			if h.plates.size()>0:
				h.plates[0].position=Vector3(opening*1.12,.034+opening*.045,0)
				h.plates[0].rotation.z=-opening*.24
		elif st=="cellar" or st=="floorboard":
			for i in h.plates.size():
				var s=-1.0 if i==0 else 1.0
				h.plates[i].rotation.z=-s*opening*1.75
		else:
			for leaf in h.plates: leaf.scale.x=maxf(0.01,1.0-opening)
		if h.reserved and age>=0:
			waiting-=1
			h.reserved=false
			# The player may have turned or sprinted over during the warning.
			if g.coop.playing and not g.coop.host: continue
			if g.spawn_list.is_empty() or not available(h,g,forward):
				if g.coop.playing: g.coop.broadcast(["cancel",hatches.find(h)])
				close(h)
				next_warning=clock
				continue
			g.spawn_from(h)
		if age>=RELEASE: close(h)
	if g.coop.playing and not g.coop.host: return
	if clock<next_warning or g.spawn_list.size()<=waiting or g.enemies.size()+waiting>=MAX_ACTIVE: return
	var hatch=select_hatch(g,forward)
	if hatch==null:
		next_warning=clock+0.15
		return
	warn(hatch,g)
	next_warning=clock+maxf(0.23,0.64-0.032*g.wave)/(sqrt(g.coop.actors.size()) if g.coop.playing else 1.)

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
