extends SceneTree
# Replay remote snapshots without a renderer or network connection.
const Avatar=preload("res://teammate.gd")
const Rules=preload("res://rules.gd")
var failures=0
var samples=0
var max_gap=0.
var max_stretch=0.
var min_knee=1.
var min_clearance=1.
var min_surface=1.

func _initialize():
	run.call_deferred()

func check(ok,msg):
	if ok: return
	if failures<10: printerr(msg)
	failures+=1

func measure(op,label):
	var rig=op.anatomy
	samples+=1
	for i in 2:
		var side=rig.SIDE[i]
		var hand=op.guns[1-i].get_node("TriggerHand") if op.dual else op.guns[0].find_child("TriggerHand" if i==1 else "SupportHand",true,false)
		var wrist=rig.frames["Hand"+side].origin
		if op.blade.visible: hand=op.knife_hands[i].get_parent()
		var gap=wrist.distance_to(op.to_local(hand.joints.global_position))
		var direction=op.global_basis*rig.frames["Hand"+side].basis.y
		check(direction.dot(hand.joints.global_basis.z)>.9999,"wrist orientation "+label)
		max_gap=maxf(max_gap,gap)
		check(gap<.001,str("wrist ",label," ",side," ",gap))
		for pair in [["Upper","Forearm"],["Forearm","Hand"],["Thigh","Shin"],["Shin","Foot"]]:
			var a=pair[0]+side
			var b=pair[1]+side
			var dist=rig.frames[a].origin.distance_to(rig.frames[b].origin)
			var stretch=absf(dist-rig.rest[a].distance_to(rig.rest[b]))
			max_stretch=maxf(max_stretch,stretch)
			check(stretch<.0005,str("length ",label," ",b," ",stretch))
		var knee=rig.knees[i].y
		min_knee=minf(knee,min_knee)
		check(knee>.066,str("knee ",label," ",knee))
		var foot=rig.frames["Foot"+side]
		for z in [-.209,.080]:
			var clearance=(foot*Vector3(0,-.086,z)).y
			min_clearance=minf(min_clearance,clearance)
			check(clearance>-.002,str("sole ",label," ",clearance))
	check(rig.ankles[1].x-rig.ankles[0].x>.16,"boots "+label)
	check(rig.elbows[1].x-rig.elbows[0].x>.13,"elbows "+label)
	check(rig.frames.size()==22 and rig.frames.Head.is_finite(),"skeleton "+label)

# Deform every vertex on sampled frames, including pads and boot soles.
func surface(op,arrays,label):
	var rig=op.anatomy
	var poses=[]
	for key in rig.indices:
		poses.append(rig.frames[key]*rig.body.skin.get_bind_pose(rig.indices[key]))
	var points=arrays[Mesh.ARRAY_VERTEX]
	var weights=arrays[Mesh.ARRAY_WEIGHTS]
	var bones=arrays[Mesh.ARRAY_BONES]
	var lowest=INF
	for i in points.size():
		var h=0.
		for k in range(i*4,i*4+4):
			if weights[k]>0.: h+=(poses[bones[k]]*points[i]).y*weights[k]
		lowest=minf(lowest,h)
	min_surface=minf(min_surface,lowest)
	check(lowest>-.001,str("floor ",label," ",lowest))

# Preserve contact at the right shoulder but keep the stock out of the
# central chest and head. These are inner volumes, not a cloth collision solver.
func stock_clearance(op,p,id):
	var stock=[]
	var gun=op.guns[0]
	for part in gun.find_children("*","MeshInstance3D",true,false):
		if not part.is_visible_in_tree() or not part.mesh or part.name=="Glove": continue
		var local=gun.global_transform.affine_inverse()*part.global_transform
		for point in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var v=local*point
			if v.z>.05: stock.append(v)
	check(not stock.is_empty(),"no stock "+str(id))
	for angle in [-1.,0.,.4,1.]:
		p.pitch=angle
		op.tick(p,.04)
		var xf=op.aim.transform*op.barrel.transform
		var nearest=INF
		var skull=INF
		for v in stock:
			var pos=xf*v
			nearest=minf(nearest,((pos-Vector3(0,.35,0))/Vector3(.138,.142,.13)).length())
			skull=minf(skull,pos.distance_to(op.head.position))
		check(nearest>=1. and skull>.11,str("stock ",id," ",angle," ",nearest," ",skull))

func simulate(op,high):
	var p={"out":false,"pos":Vector3.ZERO,"down":0.,"yaw":0.,"pitch":0.,"flags":0,"hp":100.}
	for id in 37:
		var gun=Rules.gun(id%32,{"stock":4 if id>=32 else 0,"underbarrel":0 if high else 2})
		op.equip(gun)
		for frame in 62:
			var progress=clampf((frame-4)/50.,0.,1.)
			p.flags=4+128+(roundi(progress*255)<<8)+(1<<16) if progress>0 and progress<1 else (1<<22)
			if frame==1: op.fire()
			p.pitch=.68*sin(frame*.14)
			op.tick(p,.04)
			measure(op,str(id,"/",frame))
		await process_frame
	p.flags=1<<22
	for id in [11,24,16]:
		op.equip(Rules.gun(id))
		stock_clearance(op,p,id)
	var arrays=op.anatomy.body.mesh.surface_get_arrays(0)
	for j in 450:
		p.flags=(1<<23 if j<100 else (1 if j<145 else (32 if j<220 else 0)))
		p.yaw=1.6*smoothstep(185.,238.,j)
		p.pitch=.17*sin(.07*j)
		p.pos+=(Vector3.FORWARD*.116 if j<150 else (Vector3.RIGHT*.069 if j<277 else Vector3.ZERO))
		p.down=1. if j>303 and j<385 else 0.
		if j>405 and j<435: p.flags=8|64
		if j==177: op.fire()
		if j==210: p.hp-=25
		op.tick(p,.02)
		if j==210: check(op.flinch>0.,"hit")
		measure(op,str("motion/",j))
		if j%5==0: surface(op,arrays,str(j))
		for key in ["Hand.L","Head","Foot.R"]:
			check(op.anatomy.get_bone_global_pose(op.anatomy.indices[key]).origin.distance_to(op.anatomy.frames[key].origin)<.0001,"skin "+key)

func run():
	for high in [false,true]:
		for look in Avatar.HELMETS.size():
			var op=Avatar.new()
			root.add_child(op)
			op.build(1,"",Vector3i(look,look%Avatar.SUITS.size(),look%5),high)
			op.equip(Rules.gun(16))
			var tris=0
			for n in op.find_children("*","MeshInstance3D",true,false):
				if n.is_visible_in_tree() and (not op.barrel.is_ancestor_of(n) or n.name=="Glove"):
					tris+=n.mesh.get_faces().size()/3
			print("high=",high," outfit=",look," body+gear+gloves=",tris)
			check(tris<=(12000 if high else 5000),"budget")
			if look==0: await simulate(op,high)
			op.free()
	print(samples," poses, max wrist gap (mm) ",max_gap*1000.," length error (mm) ",max_stretch*1000.,
		" min knee/sole y (m) ",min_knee," / ",min_clearance," mesh min ",min_surface," failures ",failures)
	quit(1 if failures else 0)
