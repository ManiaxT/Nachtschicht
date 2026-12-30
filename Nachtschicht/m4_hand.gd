extends Node3D
# Wrist-space Blender mesh. Each instance has its own pose, even for cached meshes.
const H=preload("res://workshop.gd")
const Style=preload("res://operator_style.gd")
const LOW=preload("res://m4_arms_low.res")
const HIGH=preload("res://m4_arms_high.res")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
static var cache={}
var joints=Skeleton3D.new()
var marker=Node3D.new()
var anchor
var poses
var grip
var left
var grip_curl=0.

func setup(parent,g,is_left,contact,fabric,high,glove_only=false,design=-1):
	left=is_left
	var side=0 if left else 1
	var under=g.atts.underbarrel
	grip=("post" if under==2 else "support") if left else "trigger"
	name="SupportHand" if left else "TriggerHand"
	parent.add_child(self)
	if left:
		position=Vector3(0,contact.y,contact.z)
		set_meta("grip_radius",contact.x)
	# Wrist frame at the current accessory, relative to the gameplay socket.
	if left and g.group==0:
		grip="brace"
		anchor=Transform3D(Basis(X,-.09),Vector3(-.052,-.049,.025))
	elif grip=="post":
		anchor=Transform3D(Basis(X,-.12),Vector3(-.037,-.052,.064))
	elif left:
		anchor=Transform3D(Basis(Y,-1.03)*Basis(X,-.15)*Basis(Z,1.51),Vector3(-.080,.000,.046))
		# Narrow wooden and angled fore-ends need a closer curl.
		if g.style!="m4": grip_curl=clampf((.029-contact.x)*23.,0.,.34)
		anchor.origin.x+=.45*(.029-contact.x)
		if under==1: anchor.origin.y-=.004
	else:
		anchor=Transform3D(Basis(X,.08),Vector3(.035,-.095,.055))
		if g.group==0: position=Vector3(0,0,.006)
		elif g.style=="p90": position=Vector3(0,-.009,-.114)
		elif g.style in ["pump","double_barrel","kar98"]: position=Vector3(0,.006,.014)
		elif g.group==1: position.z=.004
	marker.name="Forearm"
	marker.position=anchor.origin
	add_child(marker)
	joints.name="Joints"
	add_child(joints)
	joints.transform=anchor
	var asset=HIGH if high and not glove_only else LOW
	poses=asset.get_meta("poses"+str(side))
	var layout=asset.get_meta("layout"+str(side))
	var heads={}
	var skin=Skin.new()
	for bone in layout:
		var j=joints.get_bone_count()
		joints.add_bone(bone[0])
		var v=bone[2]
		var head=Vector3(v[0],v[1],v[2])*.001
		if j>0: joints.set_bone_parent(j,joints.find_bone(bone[1]))
		joints.set_bone_rest(j,Transform3D(Basis.IDENTITY,head-heads.get(bone[1],Vector3.ZERO)))
		skin.add_bind(j,Transform3D(Basis.IDENTITY,-head))
		heads[bone[0]]=head
	joints.reset_bone_poses()
	var key=[side,"glove" if glove_only else fabric,high,glove_only,design]
	if not cache.has(key):
		var arrays=asset.surface_get_arrays(side)
		if glove_only:
			# The body rig owns the sleeve. The glove ends at the first sleeve
			# vertex in the Blender generator. Keep the cuff on the body.
			var end=0
			for uv in arrays[Mesh.ARRAY_TEX_UV]:
				if uv.x==H.FATIGUES: break
				end+=1
			var idx=PackedInt32Array()
			for k in arrays[Mesh.ARRAY_INDEX]:
				if k>=end: break
				idx.append(k)
			if not high and end==836:
				# Keep all finger joints but omit the raised pads on distant gloves.
				# Ring offsets follow the low mesh in tools/build_m4_arms.py.
				idx.clear()
				glove_loft(idx,0,12,[0,3,5,7,9])
				glove_loft(idx,120,8,[0,1,2,3],true)
				for digit in 5: glove_loft(idx,296+108*digit,8,[0,2,4,6,8,10])
			arrays[Mesh.ARRAY_INDEX]=idx
			arrays[Mesh.ARRAY_TANGENT]=null
			for field in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
				arrays[field]=arrays[field].slice(0,end)
			for field in [Mesh.ARRAY_BONES,Mesh.ARRAY_WEIGHTS]:
				arrays[field]=arrays[field].slice(0,4*end)
		var colors=arrays[Mesh.ARRAY_COLOR]
		var tags=arrays[Mesh.ARRAY_TEX_UV]
		for i in colors.size():
			if tags[i].x==H.FATIGUES:
				colors[i]=Color(fabric)
				if design>=0: tags[i].x=Style.MATERIAL+design
		if design>=0:
			arrays[Mesh.ARRAY_TEX_UV]=tags
			arrays[Mesh.ARRAY_TEX_UV2]=Style.coordinates(arrays[Mesh.ARRAY_VERTEX],true)
		arrays[Mesh.ARRAY_COLOR]=colors
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(0,H.finish)
		if cache.size()>=48: cache.erase(cache.keys()[0])
		cache[key]=mesh
	var glove=MeshInstance3D.new()
	glove.name="Glove"
	glove.mesh=cache[key]
	glove.skin=skin
	glove.skeleton=NodePath("..")
	glove.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glove.extra_cull_margin=.85
	joints.add_child(glove)
	pose(0.,0.,0.)

# Bone order is the authored Blender layout. Blend in joint space, so the
# phalanges retain their length. The thumb has its own opposition track.
func pose(opening,hold,hook,opposition=0.,closure=0.,carry="box"):
	for j in range(4,23):
		var digit=(j-4)>>2
		var q=poses[grip][j]
		if grip_curl>0. and j<20: q=q.slerp(poses.shell[j],grip_curl)
		if hold>0.: q=q.slerp(poses[carry][j],hold)
		if hook>0.: q=q.slerp(poses.lever[j],hook)
		var release=smoothstep(.04*digit,.84+.04*digit,opening)
		q=q.slerp(poses.loose[j],release)
		if j>=20 and opposition>0.:
			# Pass behind the rear edge before closing. On release the pad
			# clears the edge before the wrist moves sideways again.
			var bend=smoothstep(.06*(j-20),1.,closure)
			q=q.slerp(poses["clear"][j].slerp(poses[carry][j],bend),opposition)
		joints.set_bone_pose_rotation(j,q)

func blend_pose(label,weight):
	for j in range(4,23):
		var q=joints.get_bone_pose_rotation(j)
		joints.set_bone_pose_rotation(j,q.slerp(poses[label][j],weight))

func trigger(pull,safe=0.,release=0.):
	# A short independent trigger squeeze on the three index phalanges.
	for j in 3:
		var q=poses.trigger[5+j]*Quaternion(Y,pull*[.06,.14,.08][j])
		joints.set_bone_pose_rotation(5+j,q.slerp(Quaternion.IDENTITY,safe))
		joints.set_bone_pose_rotation(20+j,poses.trigger[20+j]*Quaternion(X,release*[.19,.13,.06][j]))

func aim_sleeve(frame,elbow):
	var direction=(elbow-frame*marker.position).normalized()
	var axis=frame.basis*anchor.basis.z
	var bend=axis.angle_to(direction)
	if bend>deg_to_rad(65.):
		direction=axis.slerp(direction,deg_to_rad(65.)/bend)
	marker.basis=frame.basis.inverse()*Basis(Quaternion(Z,direction))
	sleeve()

func sleeve():
	var local=anchor.basis.inverse()*marker.basis
	var swing=Quaternion(Z,local.z)
	var twist=(swing.inverse()*local.get_rotation_quaternion()).normalized()
	if twist.w<0.: twist=-twist
	# Keep the cuff against the wrist and distribute pronation down the sleeve.
	var roll=clampf(2.*atan2(twist.z,twist.w),-1.6,1.6)
	joints.set_bone_pose_rotation(1,swing*Quaternion(Z,roll))
	joints.set_bone_pose_rotation(2,Quaternion.IDENTITY.slerp(swing,.86)*Quaternion(Z,roll*.66))

# Compose in wrist space. Swapping the accessory changes the rest pose but
# must not displace a loaded round, the magazine floor or the slide.
func contact_target(frame,offset,turn=Basis.IDENTITY):
	return frame*Transform3D(turn,offset)*anchor.affine_inverse()

func transfer(start,finish,u,clearance):
	var a=start*anchor
	var b=finish*anchor
	var angle=clampf(u+.42*u*(1.-u),0.,1.)
	transform=Transform3D(a.basis.slerp(b.basis,angle),
		a.origin.lerp(b.origin,u)+clearance*sin(PI*u))*anchor.affine_inverse()
	return sin(PI*u)

func magazine_target(floor_grip,half_width,narrow=false):
	var wrist=Vector3(-half_width-.019,.034,.040 if narrow else .049)
	return contact_target(floor_grip,wrist,Basis(X,.155))

func cradle_target(frame,edge,wide=false):
	var turn=Basis(Y,-1.03)*Basis(X,-.15)*Basis(Z,1.51)
	var offset=Vector3(-.080-edge,-.004 if wide else 0.,.046)
	return contact_target(frame,offset,turn)

func top_target(frame,half_width):
	# Reach from the left of the bridge and hook the fingers over the top.
	var turn=Basis(Y,-.66)*Basis(Z,-1.38)
	return contact_target(frame,Vector3(-half_width-.046,.036,.065),turn)

func lever_target(handle):
	var turn=Basis(Y,-.41)*Basis(X,.45)
	var wrist=Transform3D(turn,handle-turn*Vector3(.034,.024,-.092))
	return wrist*anchor.affine_inverse()

# Use alternate vertices from the original rings, preserving their skin weights.
static func glove_loft(indices,start,width,rows,reverse=false):
	var faces=PackedInt32Array()
	for i in range(1,rows.size()):
		var first=start+rows[i-1]*width
		var second=start+rows[i]*width
		for j in range(0,width,2):
			var k=(j+2)%width
			faces.append_array([second+k,second+j,first+j,first+k,second+k,first+j])
	var end=start+rows.back()*width
	for j in range(2,width-2,2):
		faces.append_array([start,start+j,start+j+2,end,end+j+2,end+j])
	if reverse: faces.reverse()
	indices.append_array(faces)
