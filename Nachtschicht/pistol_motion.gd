extends RefCounted
# Shared by the view model and the teammate model. All coordinates are local
# to the pistol, with -Z along the bore. The host only needs the phase and lock.
const INSERT=.69
const RELEASE=.89
# Grip and trigger coordinates are shared with the glove builder.
const GRIP=Vector3(0,0,.006)
const TRIGGER=Vector3(0,-.049,-.062)
const MAG_CONTACT=Vector3(.014,-.112,.003)
const SLIDE_CONTACT=Vector3(.010,.060,-.023)
const SUPPORT=Vector3(0,-.048,.002)
const RAIL=Vector3(0,-1,.245)
const WRIST=Vector3(-.043,-.064,.047)
const LOCK=.043
const H=preload("res://workshop.gd")

static func supported(g):
	return g.group==0 and g.style!="revolver" and not g.akimbo

# Build one shared skinned mesh per glove. Bone poses belong to each player.
static var rigs={}
var fingers=[]

func bind_digit(builder,first,points):
	fingers.append([first,builder.verts.size(),points])

func attach(m,parent,key):
	if not rigs.has(key):
		var bone_ids=PackedInt32Array()
		var weights=PackedFloat32Array()
		bone_ids.resize(m.verts.size()*4)
		weights.resize(m.verts.size()*4)
		for v in m.verts.size(): weights[v*4]=1.
		var joints=[Vector3.ZERO]
		var skin=Skin.new()
		skin.add_bind(0,Transform3D.IDENTITY)
		for finger in fingers:
			var pts=finger[2]
			var base=joints.size()
			for i in 3:
				joints.append(pts[i])
				skin.add_bind(base+i,Transform3D(Basis.IDENTITY,-pts[i]))
			# Blend across each hinge so knuckles stay closed as fingers open.
			for v in range(finger[0],finger[1]):
				var p=m.verts[v]
				for i in 3:
					var direction=(pts[i+1]-pts[maxi(0,i-1)]).normalized()
					var f=smoothstep(-.008,.009,(p-pts[i]).dot(direction))
					if f<=0.: break
					bone_ids[v*4]=base+i
					bone_ids[v*4+1]=0 if i==0 else base+i-1
					weights[v*4]=f
					weights[v*4+1]=1.-f
					if f<1.: break
		var raw=m.finish_mesh()
		var arrays=raw.surface_get_arrays(0)
		arrays[Mesh.ARRAY_BONES]=bone_ids
		arrays[Mesh.ARRAY_WEIGHTS]=weights
		var skinned=ArrayMesh.new()
		skinned.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		skinned.surface_set_material(0,raw.surface_get_material(0))
		H.cache[key]=skinned
		rigs[key]=[skin,joints]
	var hand=m.attach(parent,key)
	var skeleton=Skeleton3D.new()
	skeleton.name="Joints"
	hand.add_child(skeleton)
	var joints=rigs[key][1]
	for i in joints.size():
		var parent_index=0 if i%3==1 else i-1
		skeleton.add_bone("Palm" if i==0 else "Digit%d_%d"%[int((i-1)/3),int((i-1)%3)])
		if i>0:
			skeleton.set_bone_parent(i,parent_index)
			skeleton.set_bone_rest(i,Transform3D(Basis.IDENTITY,joints[i]-joints[parent_index]))
	skeleton.reset_bone_poses()
	hand.skeleton=NodePath("Joints")
	hand.skin=rigs[key][0]
	hand.extra_cull_margin=.1
	return hand

static func curl(skeleton,digit,angles):
	for j in 3:
		skeleton.set_bone_pose_rotation(1+digit*3+j,Quaternion(Vector3.UP,angles[j]))

static func lift(t):
	return smoothstep(.0,.21,t)*(1.-smoothstep(.80,1.,t))

static func align_wrist(root,trigger=false):
	var hand=root.get_node("TriggerHand" if trigger else "SupportHand")
	var arm=hand.get_node("Forearm")
	var frame=root.transform*hand.transform
	var wrist_pos=frame*arm.position
	var elbow=Vector3(.32 if trigger else -.29,minf(-.47,wrist_pos.y-.16),.05)
	var direction=(elbow-wrist_pos).normalized()
	arm.basis=frame.basis.inverse()*Basis(Quaternion(Vector3.BACK,direction))

static func pose(root,clip,slide,t,locked,variant,recoil,remote=false):
	var hand=root.get_node("SupportHand")
	# Avoid dirtying two skin palettes on every idle frame.
	var idle=t==0. and recoil==0.
	if idle and hand.has_meta("idle_lock") and hand.get_meta("idle_lock")==locked:
		slide.position.z=LOCK if locked else 0.
		return hand.transform*WRIST
	if idle: hand.set_meta("idle_lock",locked)
	elif hand.has_meta("idle_lock"): hand.remove_meta("idle_lock")
	var right=root.get_node("TriggerHand/Joints")
	var left=hand.get_node("Joints")
	var take=smoothstep(.04,.19,t)*(1.-smoothstep(.71,.91,t))
	var open=smoothstep(.01,.09,t)*(1.-smoothstep(.11,.20,t))+smoothstep(.70,.77,t)*(1.-smoothstep(.81,.95,t))
	var drop=smoothstep(.17,.335,t)*(1.-smoothstep(.46,INSERT,t))
	var away=smoothstep(.32,.42,t)*(1.-smoothstep(.46,.59,t))
	var settle=sin(PI*smoothstep(.66,.73,t))
	var thumb=float(locked)*smoothstep(.72,.80,t)*(1.-smoothstep(.90,.99,t))
	var pull=smoothstep(.80,.88,t)*(1.-smoothstep(RELEASE,.93,t))
	open+=smoothstep(.285 if locked else .37,.335 if locked else .41,t)*(1.-smoothstep(.435,.51,t))
	# Extract along the grip, then sweep to the pouch. In third person
	# keep the pouch within arm's reach instead of below the camera.
	var distance=.163*drop+(.048 if remote else .228)*away
	clip.position=RAIL*(distance-.004*settle)+Vector3(-.066,0,.026)*away
	if remote:
		clip.position+=Vector3(.022,0,.125)*away
	clip.rotation=Vector3(-.22*away,0,0)
	clip.exchange(t,locked,INSERT,remote)
	slide.position.z=LOCK*(1.-smoothstep(RELEASE,.932,t))+.019*pull if locked else recoil*.045
	var extended=.056 if variant==2 else (.033 if variant==3 else 0.)
	# Slide the fingers up the exposed tube after the floor plate clears.
	var contact=MAG_CONTACT+RAIL*extended
	var exposed=smoothstep(.018,.116,distance) if variant!=3 else 0.
	contact-=RAIL*.041*exposed
	if variant==3: contact.x=-.009
	# Guide the palm around the frame before closing on the release.
	var spread=sin(PI*take)
	hand.position=SUPPORT.lerp(clip.transform*contact,take)+Vector3(-.046,-.008,.006)*spread
	hand.basis=clip.basis*Basis(Vector3.UP,.15*spread)*Basis(Vector3.RIGHT,-.24*take)
	# Reach over the slide, pull it past the stop and release it.
	if locked:
		var grasp=smoothstep(INSERT,.80,t)*(1.-smoothstep(.89,.99,t))
		hand.position=hand.position.lerp(slide.transform*SLIDE_CONTACT,grasp)+Vector3(-.055,.024,0)*sin(PI*grasp)
		hand.rotation=hand.rotation.lerp(Vector3(.18,-.15,-.47),grasp)
		open=open*(1.-grasp)+.62*sin(PI*grasp)
		take*=1.-grasp
	open=clampf(open,0.,1.)
	var pinch=take*(1.-open)*(.42+.58*exposed) if variant!=3 else 0.
	for i in 4:
		curl(left,i,Vector3(.20,.36,.25)*open*(1.-.055*i)-Vector3(.12,.29,.30)*pinch)
	curl(left,4,Vector3(.14,.09,.04)*open-Vector3(.07,.06,.04)*pinch)
	curl(right,0,Vector3(-.20,-.26,-.44)*lift(t)+Vector3(.018,.035,.045)*recoil)
	right.set_bone_pose_rotation(4,Quaternion(Vector3.RIGHT,.32*thumb))
	right.set_bone_pose_rotation(5,Quaternion(Vector3.RIGHT,.21*thumb))
	return hand.transform*WRIST
