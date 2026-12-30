extends Skeleton3D
# Bind translations are in Blender's exported Y-up frame. Set absolute joint
# targets in avatar space, then transfer each joint into its parent's space.
const SOURCE=preload("res://partner.res")
const Style=preload("res://operator_style.gd")
const H=preload("res://workshop.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const SIDE=[".L",".R"]
static var meshes={}
var frames={}
var indices={}
var parents={}
var rest={}
var body=MeshInstance3D.new()
var ankles=[Vector3.ZERO,Vector3.ZERO]
var knees=[Vector3.ZERO,Vector3.ZERO]
var shoulders=[Vector3.ZERO,Vector3.ZERO]
var elbows=[Vector3.ZERO,Vector3.ZERO]
var wrists=[Vector3.ZERO,Vector3.ZERO]
var travel=Vector3.FORWARD
var cycle=.0
var roll=.0
var sway=.0
var hip_basis=Basis.IDENTITY
var hip_origin=Vector3.ZERO
var foot_basis=[Basis.IDENTITY,Basis.IDENTITY]
var span=0.
var leg_a=0.
var leg_b=0.
var arm_a=0.
var arm_b=0.

func setup(owner_node,high):
	name="Anatomy"
	owner_node.add_child(self)
	var skin=Skin.new()
	for joint in SOURCE.get_meta("layout"):
		var key=joint[0]
		var parent=joint[1]
		var pos=Vector3(joint[2][0],joint[2][1],joint[2][2])
		var id=get_bone_count()
		indices[key]=id
		parents[key]=parent
		rest[key]=pos
		add_bone(key)
		if parent!="": set_bone_parent(id,indices[parent])
		set_bone_rest(id,Transform3D(Basis.IDENTITY,pos-rest.get(parent,Vector3.ZERO)))
		skin.add_bind(id,Transform3D(Basis.IDENTITY,-pos))
	reset_bone_poses()
	leg_a=rest["Thigh.L"].distance_to(rest["Shin.L"])
	leg_b=rest["Shin.L"].distance_to(rest["Foot.L"])
	arm_a=rest["Upper.L"].distance_to(rest["Forearm.L"])
	arm_b=rest["Forearm.L"].distance_to(rest["Hand.L"])
	span=arm_a+arm_b-.008
	body.name="Fatigues"
	body.skin=skin
	body.skeleton=NodePath("..")
	body.extra_cull_margin=.52
	var look=owner_node.outfit
	var key=[high,Style.pair(look,1),Style.pair(look,2),owner_node.web,owner_node.tint]
	if not meshes.has(key):
		var arrays=SOURCE.surface_get_arrays(int(high))
		var palette={1:owner_node.web,5:owner_node.tint}
		var points=arrays[Mesh.ARRAY_VERTEX]
		var joints=arrays[Mesh.ARRAY_BONES]
		var fabrics=[Color(Style.dye(look,1)),Color(Style.dye(look,2))]
		var kinds=[Style.MATERIAL+Style.pattern(look,1),Style.MATERIAL+Style.pattern(look,2)]
		arrays[Mesh.ARRAY_TEX_UV2]=Style.coordinates(points)
		var tags=arrays[Mesh.ARRAY_TEX_UV]
		var colors=arrays[Mesh.ARRAY_COLOR]
		for i in tags.size():
			var dye=int(tags[i].y)
			if dye==0:
				# The hip ring above the belt belongs to the jacket.
				var leg=points[i].y<.973 and joints[4*i] not in [indices["Forearm.L"],indices["Forearm.R"]]
				colors[i]=fabrics[int(leg)]
				tags[i].x=kinds[int(leg)]
			elif palette.has(dye): colors[i]=Color(palette[dye])
			tags[i].y=0.
		arrays[Mesh.ARRAY_COLOR]=colors
		arrays[Mesh.ARRAY_TEX_UV]=tags
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(0,H.finish)
		if meshes.size()>=48: meshes.erase(meshes.keys()[0])
		meshes[key]=mesh
	body.mesh=meshes[key]
	add_child(body)

func put(key,point,axes):
	var xf=Transform3D(axes,point)
	var parent=parents[key]
	var local=frames[parent].affine_inverse()*xf if parent!="" else xf
	frames[key]=xf
	set_bone_pose(indices[key],local)

# Analytic two-link solution with a pole in body space. Do not scale bones.
func hinge(a,b,pole,upper,lower):
	var dir=b-a
	var d=maxf(.0001,dir.length())
	dir/=d
	var across=clampf((upper*upper-lower*lower+d*d)/(2.*d),-upper,upper)
	var offset=pole.slide(dir)
	if offset.length_squared()<.00001: offset=X.slide(dir)
	return a+dir*across+offset.normalized()*sqrt(maxf(0.,upper*upper-across*across))

func limb(a,b):
	return Basis(Quaternion(-Y,(b-a).normalized()))

var climb=0.

func tread_height(stairs,index):
	if index<0: return 0.
	if index>=stairs.count: return stairs.count*stairs.rise
	return (index+.5)*stairs.rise+stairs.top

# Drive the feet by absolute distance on the flight. Alternating plants stay
# fixed on a tread even when the network interpolation speed varies.
func stair_foot(stairs,i,velocity,flat):
	var axis=stairs.axis
	var depth=stairs.run
	var foot=Vector3((2*i-1)*.121,0.,0.)-axis*.016
	var center=foot+axis*.016+Vector3.FORWARD*.065
	var d=(stairs.along+axis.dot(center))/depth-.5
	var walk=smoothstep(.04,.78,absf(velocity.dot(axis)))
	var anchor=floori((d-2*i+2.)/4.)*4+2*i
	var offset=d-anchor
	var start=anchor if offset>=0. else anchor-4
	var u=clampf((d-start-.80)/2.40,0.,1.)
	var contact=start+4.*smoothstep(.20,.80,u)
	var lift=sin(PI*u)
	var y=lerpf(tread_height(stairs,start),tread_height(stairs,start+4),smoothstep(.0,.82,u))
	y+=stairs.rise*lift*1.14
	# At a stop, bring the airborne boot down on the nearest step.
	var idle=roundi(d)
	contact=lerpf(idle,contact,walk)
	y=lerpf(tread_height(stairs,idle),y,walk)
	foot+=axis*((contact-d)*depth)
	# Keep the normal swing across the width of a stair. A turn must never
	# pull the inside boot across its partner or below the next nosing.
	var side=2*i-1
	var lateral=1.-smoothstep(.25,.85,absf(velocity.dot(axis)))
	foot+=lateral*(flat-Vector3(.121*side,.087,0)).slide(axis)
	foot.x=side*maxf(.094,side*foot.x)
	var reach=axis.dot(foot+Vector3.FORWARD*.065)+absf(axis.z)*.144+absf(axis.x)*.076
	var edge=floori((stairs.along+reach+.017)/depth)
	y=maxf(y,tread_height(stairs,edge))+lateral*maxf(0.,flat.y-.087)
	foot.y=.087+y-stairs.root_y
	return foot

func gait(velocity,dt,speed,run,slide,down,clock,stairs={}):
	var on_steps=not stairs.is_empty()
	var stair_weight=0.
	if on_steps:
		var margin=minf(stairs.along,stairs.count*stairs.run-stairs.along)
		stair_weight=smoothstep(-.55,-.08,margin)*(1.-slide)*(1.-down)
	climb=stair_weight*clampf(velocity.dot(stairs.axis),-1.,1.) if on_steps else 0.
	var stride=smoothstep(.04,1.3,speed)*(1.-slide)*(1.-down)
	if velocity.length()>.05:
		travel=travel.lerp(velocity.normalized(),1.-exp(-12.*dt)).limit_length(1.)
	# Match foot travel during the planted interval to the ground covered.
	var contact=lerpf(.57,.315,run)
	var length=lerpf(.54,.79,smoothstep(.2,3.8,speed))
	cycle=fposmod(cycle+dt*minf(2.85,speed*contact/length),1.)
	var beat=cycle*TAU
	if on_steps:
		beat=lerp_angle(beat,stairs.along*TAU/(4.*stairs.run),stair_weight)
	sway=sin(beat)*stride
	roll=cos(beat)*stride
	var height=.879+.003*sin(clock*2.9)-stride*(.041+.029*run+.022*cos(2.*beat-1.1))
	height=lerpf(lerpf(height,.277,slide),.498,down)
	hip_basis=Basis(Y,.133*sway)*Basis(Z,.045*roll)
	hip_origin=Vector3(-.022*roll,height,0)
	for i in 2:
		var s=2.*i-1.
		var phase=fposmod(cycle+.5*i,1.)
		var u=clampf((phase-contact)/(1.-contact),0.,1.)
		var swing=sin(PI*u)
		var along=.5-phase/contact if phase<=contact else smoothstep(0.,1.,u)-.5
		var delta=travel*(along*length*stride)
		# Keep the inside leg clear on lateral strides and crossovers.
		delta.x*=.56
		delta.x=s*maxf(-.018,delta.x*s)
		var point=Vector3(s*(.138-.033*stride),.087,s*.073*(1.-stride))+delta
		var pitch=stride*swing*(-.43+.75*u-run*.69*(1.-u))
		point.z+=run*stride*.118*swing*(1.-u)
		point.y+=stride*swing*(.116+.172*run)
		point.y=maxf(point.y,.087+maxf(-pitch*.207,pitch*.08))
		point=point.lerp(Vector3(.151*s,.092,-.651+.112*s),slide)
		point=point.lerp(Vector3(.183*s,.145,.265+.022*s),down)
		pitch=lerpf(lerpf(pitch,.51,slide),-1.19,down)
		point.y=maxf(point.y,.087*cos(pitch)+maxf(-sin(pitch)*.211,sin(pitch)*.081))
		if on_steps:
			point=point.lerp(stair_foot(stairs,i,velocity,point),stair_weight)
			pitch*=1.-stair_weight
		ankles[i]=point
		foot_basis[i]=Basis(Y,-.115*s*(1.-stair_weight))*Basis(X,pitch)
		var off=hip_basis*(rest["Thigh"+SIDE[i]]-rest.Pelvis)
		var planar=point-hip_origin-off
		planar.y=0.
		height=minf(height,point.y-off.y+sqrt(maxf(0.,pow(leg_a+leg_b-.004,2)-planar.length_squared())))
	hip_origin.y=height
	put("Root",Vector3.ZERO,Basis.IDENTITY)
	put("Pelvis",hip_origin,hip_basis)
	for i in 2:
		var suffix=SIDE[i]
		var start=hip_origin+hip_basis*(rest["Thigh"+suffix]-rest.Pelvis)
		var ankle=ankles[i]
		var pole=Vector3((i*2-1)*(.16+.18*slide+.11*down),.18+.65*slide-.65*down,-1.)
		var knee=hinge(start,ankle,pole,leg_a,leg_b)
		knees[i]=knee
		put("Thigh"+suffix,start,limb(start,knee))
		put("Shin"+suffix,knee,limb(knee,ankle))
		put("Foot"+suffix,ankle,foot_basis[i])
		put("Toe"+suffix,ankle+foot_basis[i]*(rest["Toe"+suffix]-rest["Foot"+suffix]),foot_basis[i])

func torso(chest,head):
	put("Spine",hip_origin+hip_basis*(rest.Spine-rest.Pelvis),hip_basis.slerp(chest.basis,.54))
	put("Chest",chest*(rest.Chest-rest.Pelvis),chest.basis)
	var skull=chest*head
	put("Neck",chest*(rest.Neck-rest.Pelvis),chest.basis.slerp(skull.basis,.45))
	put("Head",skull*(rest.Head-Vector3(0,1.642,-.054)),skull.basis)

func arms(chest,head,aim,barrel,grips,hands):
	torso(chest.transform,head.transform)
	var mount=chest.transform*aim.transform
	var pose=mount*barrel.transform
	for i in 2:
		var s=i*2-1
		var side=SIDE[i]
		var pivot=chest.transform*(rest["Clavicle"+side]-rest.Pelvis)
		var reach=pose*grips[i]
		var relaxed=chest.transform*(rest["Upper"+side]-rest.Pelvis)
		var lift=clampf((reach.y-relaxed.y)*.65,-.13,.26)
		var protract=.08+.55*smoothstep(.35,.68,relaxed.distance_to(reach))
		var axis=chest.basis*Basis(Y,s*protract)*Basis(Z,s*lift)
		put("Clavicle"+side,pivot,axis)
		shoulders[i]=pivot+axis*(rest["Upper"+side]-rest["Clavicle"+side])
	# Both hands belong to one rigid weapon. Move the weapon as a unit into
	# the shared reach volume instead of detaching a wrist or stretching a sleeve.
	for pass_id in 3:
		for i in 2:
			var line=pose*grips[i]-shoulders[i]
			if line.length()>span: pose.origin+=line.limit_length(span)-line
	barrel.position=mount.affine_inverse()*pose.origin
	for i in 2:
		var side=SIDE[i]
		var start=shoulders[i]
		var wrist=pose*grips[i]
		var pole=Vector3((i*2-1)*.84,-1.,.32)
		var elbow=hinge(start,wrist,pole,arm_a,arm_b)
		elbows[i]=elbow
		wrists[i]=wrist
		put("Upper"+side,start,limb(start,elbow))
		put("Forearm"+side,elbow,limb(elbow,wrist))
		# Follow the animated glove frame, including pump, magazine and knife.
		# A mirrored second pistol changes handedness, never bone scale.
		var socket=hands[i]
		var axes=Basis.IDENTITY
		while socket!=barrel:
			axes=socket.basis*axes
			socket=socket.get_parent()
		if axes.determinant()<0.: axes.x=-axes.x
		put("Hand"+side,wrist,pose.basis*axes.orthonormalized()*Basis(X,PI*.5))
