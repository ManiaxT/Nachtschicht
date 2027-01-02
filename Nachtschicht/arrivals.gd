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

static func breach(root,plates,paved,variant):
	# A fixed lip of torn sod surrounds two crumbling banks. Local randomness
	# keeps the terrain identical for peers without consuming gameplay RNG.
	var key="breach/%d/%d"%[int(paved),variant]
	var rng=RandomNumberGenerator.new()
	rng.seed=177+variant
	var frame=H.new()
	var earth=["36271d","473728","513820","63492e","422d1e"]
	if not H.cache.has(key):
		frame.smooth_ellipsoid(Vector3.UP*.009,Vector3(.68,.012,.61),"140f0b",H.RUBBER,Basis.IDENTITY,24,4)
		var inner=[]
		var outer=[]
		for i in 32:
			var radial=Vector3.RIGHT.rotated(Vector3.DOWN,i*TAU/32.)
			var radial_size=.91+.13*sin(i*.62+variant)+.09*cos(i*1.41)
			var edge=radial*(radial_size+rng.randf_range(-.05,.15))
			inner.append(radial*.61+Vector3.UP*.035)
			outer.append(edge+Vector3.UP*.004)
			var b=Basis(Vector3.UP,-i*TAU/32.)
			var col=earth[rng.randi_range(0,4)]
			frame.smooth_ellipsoid(radial*(.47+.28*radial_size)+Vector3.UP*.01,Vector3(rng.randf_range(.14,.28),rng.randf_range(.03,.094),.18),col,H.CLOTH,b,6,3)
			for j in 3:
				var stone=edge*rng.randf_range(.85,1.21)
				var size=rng.randf_range(.014,.055)
				frame.smooth_ellipsoid(stone,Vector3(size,size*.72,size*1.25),col,H.CLOTH,b,5,3)
			if paved and i in [3,6,18,22,25]:
				var tilt=b*Basis(Vector3.BACK,rng.randf_range(-.34,-.13))*Basis(Vector3.UP,rng.randf_range(-.58,.58))
				frame.box(radial*rng.randf_range(.74,1.)+Vector3.UP*.056,Vector3(rng.randf_range(.21,.43),.071,rng.randf_range(.17,.43)),"beac8e",H.PAINT,.019,tilt,.008)
			else:
				if i%3!=0:
					frame.smooth_ellipsoid(edge*.94,Vector3(.17,rng.randf_range(.043,.093),.21),"646831" if i%2 else "505925",H.CLOTH,b,6,3)
				for j in 4:
					var foot=edge+b.z*rng.randf_range(-.11,.11)
					var tip=foot+Vector3.UP*rng.randf_range(.055,.175)+radial*.06
					frame.rod(foot,tip,.01,"707334" if j%2 else "525927",H.CLOTH,4)
		frame.ink("513523",H.CLOTH)
		frame.bridge(outer,inner)
		frame.finish_mesh(key)
	H.new().attach(root,key)
	for s in [-1,1]:
		var bank_key=key+"/"+str(s)
		var bank=H.new()
		if not H.cache.has(bank_key):
			for i in 7:
				var z=(i-3)*.153
				var w=sqrt(.41-z*z)
				var p=Vector3(s*(w*.5-.69)+.063*sin(i*1.9),.012,z)
				bank.smooth_ellipsoid(p,Vector3(w*.48,rng.randf_range(.044,.094),.16),earth[rng.randi_range(0,4)],H.CLOTH,Basis.IDENTITY,7,3)
				for j in 4:
					var lump=p+Vector3(w*rng.randf_range(-.38,.38),.047,rng.randf_range(-.06,.06))
					bank.smooth_ellipsoid(lump,Vector3(.13,.041,.087)*rng.randf_range(.55,1.32),earth[rng.randi_range(0,4)],H.CLOTH,Basis.IDENTITY,5,3)
		var leaf=bank.attach(root,bank_key)
		leaf.position.x=s*.69
		plates.append(leaf)

static func access_panel(root,plates,style):
	var wood=style=="floorboard"
	var shelter=style=="shelter"
	var frame_key="access/"+style
	var leaf_key=frame_key+"/leaf"
	var frame=H.new()
	if not H.cache.has(frame_key):
		frame.box(Vector3.UP*.041,Vector3(1.42,.012,1.52),"100e0c",H.RUBBER)
		for s in [-1,1]:
			var trim="523627" if wood else "303535"
			var material=H.WOOD if wood else H.STEEL
			frame.box(Vector3(.73*s,.05,0),Vector3(.07,.035,1.62),trim,material,.005)
			frame.box(Vector3(0,.05,.78*s),Vector3(1.42,.035,.06),trim,material,.005)
			if not wood:
				for i in 9:
					frame.box(Vector3((i-4)*.154,.043,.867*s),Vector3(.082,.005,.108),"d9a441",H.PAINT,0.,Basis(Vector3.UP,.46))
		frame.finish_mesh(frame_key)
		var leaf=H.new()
		if wood:
			for i in 4:
				leaf.box(Vector3(.086+i*.171,0,0),Vector3(.168,.026,1.488),"865839" if i%2 else "754832",H.WOOD,.002)
		else:
			leaf.box(Vector3(.343,0,0),Vector3(.681,.026,1.48),"405349" if shelter else "454949",H.STEEL,.006)
			for j in 13:
				var z=(j-6)*.102
				if shelter:
					leaf.box(Vector3(.30,.017,z),Vector3(.45,.014,.024),"637366",H.STEEL,.006)
				else:
					leaf.box(Vector3(.315,.014,z),Vector3(.45,.004,.046),"11181a",H.RUBBER,.002)
		for s in [-1,1]:
			leaf.box(Vector3(.107,.019,.54*s),Vector3(.21,.015,.05),"393632",H.STEEL,.004)
			leaf.cyl(Vector3(.155,.03,.54*s),.013,.009,"a48a61",H.BRASS,H.VERTICAL,8)
		leaf.box(Vector3(.595,.016,0),Vector3(.094,.012,.193),"1f2222",H.STEEL,.006)
		leaf.rod(Vector3(.595,.033,-.079),Vector3(.595,.033,.079),.016,"b89355" if wood or shelter else "788382",H.STEEL,8)
		leaf.finish_mesh(leaf_key)
	var surround=frame.attach(root,frame_key)
	if shelter: surround.material_override=preload("res://material_library.gd").exterior_material()
	for s in [-1,1]:
		var pivot=Node3D.new()
		root.add_child(pivot)
		pivot.position=Vector3(s*.692,.059,0)
		var leaf=H.new().attach(pivot,leaf_key)
		if shelter: leaf.material_override=surround.material_override
		if s>0: leaf.rotation.y=PI
		plates.append(pivot)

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
	elif style in ["soil","path"]:
		breach(root,plates,style=="path",posmod(roundi(p.x*3.+p.z),5))
	elif style in ["floorboard","service","shelter"]:
		access_panel(root,plates,style)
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
	if absf(p.y-player.y)>2.5: return true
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
		# Keep bunker waves spawning underground and outdoor waves on the surface.
		var focus_under=focus.y<-2.0
		var hatch_under=h.p.y<-2.0
		if focus_under:
			score+=20.0 if hatch_under else -18.0
		elif hatch_under:
			score-=24.0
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
	if h.get("bunker",false) or h.p.y<-2.0:
		h.alarm.light_cull_mask=1<<8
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
	elif st in ["floorboard","service","shelter"]:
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
		elif st in ["floorboard","service","shelter"]:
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
	var limit=g.coop.ACTIVE[g.coop.wave_size-1] if g.coop.playing else MAX_ACTIVE
	if clock<next_warning or g.spawn_list.size()<=waiting or g.enemies.size()+waiting>=limit: return
	var hatch=select_hatch(g,forward)
	if hatch==null:
		next_warning=clock+0.15
		return
	warn(hatch,g)
	next_warning=clock+maxf(0.23,0.64-0.032*g.wave)/(sqrt(g.coop.wave_size) if g.coop.playing else 1.)

func emerge(z,dt):
	z.rising=maxf(0,z.rising-dt)
	var t=1.0-z.rising/RISE
	var lift=smoothstep(0.0,1.0,t)
	var reach=sin(t*PI)
	preload("res://actors.gd").animate(z,dt,0.)
	z.node.position.y=z.entry_y-1.98*z.scale*(1.0-lift)
	z.body.rotation.x-=reach*0.38
	for i in 2:
		var pull=sin(PI*smoothstep(.04+i*.11,.91+i*.08,t))
		z.arms[i].rotation.x+=pull*1.52
		z.elbows[i].rotation.x+=pull*.31
	z.delay=0.55
	z.mark=z.node.position
