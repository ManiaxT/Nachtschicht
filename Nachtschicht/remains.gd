extends RefCounted

# Cosmetic only. Bodies see static map geometry but neither the player,
# weapon rays nor other ragdolls. Physics never determines a kill.
const LIMIT=6
const LIFE=3.8
var active=[]

func reset():
	for root in active:
		if is_instance_valid(root): root.queue_free()
	active.clear()

func piece(root,joint,offset,radius,length,mass,size):
	var rigid=RigidBody3D.new()
	rigid.collision_layer=0
	rigid.collision_mask=1
	rigid.mass=mass
	rigid.angular_damp=3.2
	rigid.linear_damp=.95
	rigid.continuous_cd=true
	var col=CollisionShape3D.new()
	col.shape=CapsuleShape3D.new()
	col.shape.radius=radius*size
	col.shape.height=maxf(radius*2.,length)*size
	rigid.add_child(col)
	root.add_child(rigid)
	rigid.global_transform=Transform3D(joint.global_basis.orthonormalized(),joint.to_global(offset))
	for child in joint.get_children():
		if child is MeshInstance3D: child.reparent(rigid,true)
	return rigid

func connect_bones(root,parent,child,anchor,hinge=false,reverse=false):
	var link
	if hinge:
		link=HingeJoint3D.new()
		link.set_flag(HingeJoint3D.FLAG_USE_LIMIT,true)
		link.set_param(HingeJoint3D.PARAM_LIMIT_LOWER,-.55 if reverse else -1.35)
		link.set_param(HingeJoint3D.PARAM_LIMIT_UPPER,1.35 if reverse else .55)
	else:
		link=ConeTwistJoint3D.new()
		link.set_param(ConeTwistJoint3D.PARAM_SWING_SPAN,.85)
		link.set_param(ConeTwistJoint3D.PARAM_TWIST_SPAN,.55)
	root.add_child(link)
	link.global_transform=Transform3D(parent.global_basis*Basis(Vector3.UP,PI*.5) if hinge else parent.global_basis*Basis(Vector3.BACK,PI*.5),anchor)
	link.node_a=link.get_path_to(parent)
	link.node_b=link.get_path_to(child)

func drop(z):
	active=active.filter(func(n): return is_instance_valid(n) and not n.is_queued_for_deletion())
	if active.size()>=LIMIT: active.pop_front().queue_free()
	var root=Node3D.new()
	z.node.get_parent().add_child(root)
	active.append(root)
	var size=z.scale
	var chest=piece(root,z.body,Vector3(0,.27,-.015),.17,.71,22.,size)
	var skull=piece(root,z.head,Vector3.ZERO,.126,.31,5.,size)
	connect_bones(root,chest,skull,z.body.to_global(Vector3(0,.62,-.09)))
	var pushed=chest
	for i in 2:
		var thigh=piece(root,z.legs[i],Vector3.DOWN*.215,.092,.43,8.,size)
		var calf=piece(root,z.knees[i],Vector3(0,-.224,-.025),.081,.46,5.,size)
		connect_bones(root,chest,thigh,z.legs[i].global_position)
		connect_bones(root,thigh,calf,z.knees[i].global_position,true)
		if z.get("impact_zone",-1)==2+i: pushed=thigh
		if not z.arms[i].visible: continue
		var upper=piece(root,z.arms[i],Vector3.DOWN*.157,.074,.32,3.8,size)
		var lower=piece(root,z.elbows[i],Vector3.DOWN*.198,.056,.41,2.7,size)
		connect_bones(root,chest,upper,z.arms[i].global_position)
		connect_bones(root,upper,lower,z.elbows[i].global_position,true,true)
		if z.get("impact_zone",-1)==4+i: pushed=upper
	if z.get("last_head",false): pushed=skull
	# Start the whole skeleton at the same bounded speed. Impulses applied
	# before the first physics step can act on the default mass of a new body.
	var dir=z.get("impact_dir",z.node.global_basis.z).normalized()
	dir.y=clampf(dir.y,-.35,0.)
	var carry=Vector3(z.push.x,0.,z.push.z).limit_length(.45)
	var velocity=(dir*.48+carry)/size
	for part in root.get_children():
		if part is RigidBody3D: part.linear_velocity=velocity
	pushed.linear_velocity+=dir*(.55/size)
	chest.angular_velocity=Vector3.UP.cross(dir)*1.25
	root.reset_physics_interpolation()
	z.node.queue_free()
	var fade=root.create_tween()
	fade.tween_interval(LIFE-.55)
	fade.tween_method(func(amount):
		for child in root.get_children():
			if child is RigidBody3D:
				for mesh in child.get_children():
					if mesh is MeshInstance3D: mesh.transparency=amount
	,0.,1.,.55)
	fade.tween_callback(root.queue_free)
	return root
