extends RefCounted

# Time-parametric particles keep jumps in the timeline and different frame rates in sync.
const UP = Vector3.UP
const SIDE = 32
static var turbulence: ImageTexture3D
var cloud_mat: ShaderMaterial
var vapor_mat: ShaderMaterial
var jet_mat: ShaderMaterial
var exhaust: MeshInstance3D
var stem: MultiMesh
var crown: MultiMesh
var mist: MultiMesh
var embers: MultiMesh
var debris: MultiMesh
var particles := []
var used := 0
var lobes := []
var shaft := []
var silo: Vector3
var ground: Vector3
var quality: int

static func noise_volume():
	if turbulence: return turbulence
	var rng=RandomNumberGenerator.new()
	rng.seed=1957
	var slices: Array[Image]=[]
	var data=PackedByteArray()
	data.resize(SIDE*SIDE)
	for z in SIDE:
		for i in data.size(): data[i]=rng.randi() & 255
		slices.append(Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_R8,data))
	turbulence=ImageTexture3D.new()
	turbulence.create(Image.FORMAT_R8,SIDE,SIDE,SIDE,false,slices)
	return turbulence

static func gas_material(shader:Shader) -> ShaderMaterial:
	var mat=ShaderMaterial.new()
	mat.shader=shader
	mat.set_shader_parameter("vapor",noise_volume())
	return mat

static func batch(parent:Node3D,mesh:Mesh,count:int,custom:=false) -> MultiMesh:
	var draw=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=custom
	mm.mesh=mesh
	mm.instance_count=count
	draw.multimesh=mm
	draw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(draw)
	return mm

func install(root,rocket,cloud,cap,high:bool):
	quality=2 if high else 1
	silo=rocket.position
	ground=cloud.position
	jet_mat=gas_material(preload("res://nuke_exhaust.gdshader"))
	var flare=QuadMesh.new()
	flare.size=Vector2(12.,17.)
	flare.center_offset=Vector3.DOWN*8.46
	flare.material=jet_mat
	exhaust=MeshInstance3D.new()
	exhaust.mesh=flare
	exhaust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exhaust.extra_cull_margin=6.
	rocket.add_child(exhaust)

	vapor_mat=gas_material(preload("res://nuke_vapor.gdshader"))
	var sheet=QuadMesh.new()
	sheet.size=Vector2(2.,2.)
	sheet.material=vapor_mat
	mist=batch(root,sheet,180*quality,true)
	mist.visible_instance_count=0
	mist.custom_aabb=AABB(Vector3(-165.,-22.,-234.),Vector3(315.,210.,310.))
	var rng=RandomNumberGenerator.new()
	rng.seed=502
	for i in 84*quality:
		particles.append(Vector4(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	embers=fragments(root,Color("ffb64b"))
	debris=fragments(root,Color("261b1a"))

	cloud_mat=gas_material(preload("res://nuke_cloud.gdshader"))
	cloud_mat.set_shader_parameter("origin",ground)
	var billow=SphereMesh.new()
	billow.radius=1.
	billow.height=2.
	billow.radial_segments=24 if high else 16
	billow.rings=14 if high else 10
	billow.material=cloud_mat
	rng.seed=622
	# Offset successive rings so the ascending cap rolls over its own rim.
	for ring in [[1,0.,3.,15.],[15,16.,-3.,8.5],[21,20.,2.8,7.8],[13,13.,8.4,8.5],[7,6.,11.,7.]]:
		var count=int(ring[0])
		for j in count:
			var a=TAU*(j+rng.randf())/count
			var offset=Vector3(cos(a),0.,sin(a))*ring[1]*rng.randf_range(.85,1.14)
			var radius=ring[3]*rng.randf_range(.75,1.26)
			var pos=offset+UP*(ring[2]+rng.randf_range(-2.,2.))
			var size=Vector3(1.19,.92,1.04)*radius
			lobes.append([pos,size])
			if count>1:
				for k in quality:
					var v=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.),rng.randf_range(-1.,1.)).normalized()
					lobes.append([pos+v*size*.86,size*rng.randf_range(.32,.54)])
	crown=batch(cap,billow,lobes.size())
	for i in 60:
		var a=i*2.4
		var offset=Vector3(cos(a),0.,sin(a))*rng.randf_range(.20,.80)
		shaft.append([offset,rng.randf_range(.77,1.09)])
	stem=batch(cloud,billow,shaft.size())

func fragments(parent:Node3D,color:Color):
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=color
	var piece=BoxMesh.new()
	piece.material=mat
	return batch(parent,piece,particles.size())

func scatter(t:float,blast:float):
	var hot=0
	var dark=0
	for i in particles.size():
		var seed4:Vector4=particles[i]
		var age=t-(2.22+seed4.x*1.35) if t<blast else t-(blast+2.67+1.24*seed4.x)
		if age<0. or age>1.3: continue
		var a=seed4.y*TAU
		var pos:Vector3
		var velocity:Vector3
		if t<blast:
			var radial=Vector3(cos(a),0.,sin(a))
			velocity=radial*(2.5+seed4.w*6.)+UP*(3.+seed4.z*6.)
			pos=silo+radial*2.8+UP*.5
		else:
			velocity=Vector3(8.*cos(a),4.+seed4.w*10.,22.+seed4.z*15.)
			pos=Vector3((seed4.y-.5)*33.,seed4.w*5.,-4.)
		pos+=velocity*age-UP*(7.*age*age)
		var fade=smoothstep(.0,.13,age)*(1.-smoothstep(.82,1.30,age))
		var size=fade*(.014+.033*seed4.w)
		if i%3==0 or t<blast:
			var basis=Basis.looking_at(velocity-UP*(14.*age))
			var stretched=Vector3(size,size,size*4.6)
			embers.set_instance_transform(hot,Transform3D(basis.scaled_local(stretched),pos))
			hot+=1
		else:
			var shape=Basis(Vector3(1.,.4,.1).normalized(),age*11.+a)
			debris.set_instance_transform(dark,Transform3D(shape.scaled_local(Vector3(2.,.65,4.)*size),pos))
			dark+=1
	embers.visible_instance_count=hot
	debris.visible_instance_count=dark

func puff(pos:Vector3,w:float,h:float,opacity:float,heat:float,seed_value:float,ash:float):
	if opacity<.012 or used>=mist.instance_count: return
	var axes=Basis.from_scale(Vector3(w,h,1.))
	mist.set_instance_transform(used,Transform3D(axes,pos))
	mist.set_instance_custom_data(used,Color(opacity,heat,seed_value,ash))
	used+=1

func launch(t:float,vehicle:Node3D):
	jet_mat.set_shader_parameter("clock",t)
	exhaust.visible=t>2.2
	# Jets of steam escape under the rails, followed by a low rolling dust bank.
	var count=26*quality
	for i in count:
		var a=i*2.4
		var u=maxf(0.,t-1.11-fmod(i*.519,1.92))
		var v=smoothstep(.0,.68,u)*(1.-smoothstep(1.04,3.54,u))
		var r=3.78+u*(2.15+sin(a)*.67)
		var pos=silo+Vector3(cos(a)*r,.47+u*(.5+.28*sin(6.*a)),sin(a)*r)
		puff(pos,1.45+u*1.93,.75+u*.88,v*.94,smoothstep(2.16,2.77,t)*maxf(0.,.86-.33*u),i*.173,.09)
	# Expanding exhaust along the actual path, oldest to youngest.
	var high=vehicle.position.y
	for i in 52*quality:
		var y=i*2.68/quality+(t-3.4)*1.8
		if y<0. or y>high-10.: continue
		var behind=high-y
		var r=minf(4.5,1.40+behind*.064)
		var pos=silo+drift(y)+Vector3(cos(i*2.1)*.43*r,y,sin(i*1.65)*r*.31)
		var alpha=smoothstep(10.,19.,behind)*(1.-smoothstep(70.,146.,behind))
		puff(pos,r*1.44,r*1.94,.86*alpha,1.-smoothstep(10.,21.,behind),i*.162,.04)

static func drift(y:float) -> Vector3:
	var d=maxf(y-15.,0.)
	return Vector3(.0033,0.,-.0012)*d*d

func detonation(dt:float,cap:Node3D):
	var rise=1.-pow(1.-clampf(dt/5.4,0.,1.),2.3)
	var height=10.+40.*rise
	var radius=.18+.90*(1.-exp(-.90*dt))
	cap.position.y=height
	cap.scale=Vector3(radius,radius*(.82+.13*rise),radius)
	cloud_mat.set_shader_parameter("age",dt)
	cloud_mat.set_shader_parameter("altitude",height)
	for i in lobes.size():
		var p:Vector3=lobes[i][0]
		var roll=dt*1.25+i*.87
		var pos=p+p.normalized()*(1.12*cos(roll))+UP*1.58*sin(roll)
		var r=lobes[i][1]*(1.+.118*cos(roll*.97))
		crown.set_instance_transform(i,Transform3D(Basis.from_scale(r),pos))
	for i in shaft.size():
		var f=float(i)/float(shaft.size())
		var u=fmod(f+dt*.095,1.)
		var width=5.1+3.6*pow(2.*u-1.,2.)
		var size=width*shaft[i][1]*(.50+.54*rise)
		var pos=shaft[i][0].rotated(UP,dt*.35)*radius*width+UP*(u*height)
		pos.x+=sin(u*6.28+dt*.83)*1.45
		stem.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(size,size*1.22,size)),pos))
	# Two fronts. The faster one becomes faint before the heavy dust rolls through town.
	for i in 62*quality:
		var a=TAU*i/(62.*quality)
		var r=5.+dt*22.3+2.7*sin(a*7.+dt)
		var offset=Vector3(cos(a),0.,sin(a))
		var h=(4.5+dt*1.0)*(1.+.30*sin(17.*a+dt))
		var pos=ground+r*offset+UP*(h*.39-.65)
		puff(pos,h*2.,h,.95*smoothstep(.05,.46,dt),.9*(1.-smoothstep(.0,2.4,dt)),i*.427,.94)
		var front=ground+(dt*33.+1.8)*offset+UP*1.48
		puff(front,11.,1.4+dt*.46,.74*(1.-smoothstep(2.35,3.24,dt)),.25,i*.762,.04)
	# Turbulent veil breaks up the silhouette at the edges of the hot cloud.
	for i in 32*quality:
		var a=i*2.4
		var r=(24.+sin(2.1*i)*3.)*radius
		var pos=ground+Vector3(cos(a)*r,height+sin(i*1.18+dt)*3.,sin(a)*r)
		puff(pos,10.*radius,9.*radius,.55,.49*(1.-smoothstep(1.,4.7,dt)),i*.385,1.)
	# Suspended sand stays between the houses after the leading edge has passed.
	var dust=smoothstep(3.49,4.76,dt)
	for i in 19*quality:
		var seed4:Vector4=particles[i]
		var pos=Vector3((seed4.x-.50)*54.+5.*(dust-.5),seed4.z*6.,seed4.w*20.-5.)
		puff(pos,14.,8.+seed4.y*5.,dust*.84,.0,seed4.w,1.)

func update(t:float,vehicle,cap,blast:float):
	used=0
	scatter(t,blast)
	vapor_mat.set_shader_parameter("clock",t)
	if t<blast:
		launch(t,vehicle)
	else:
		detonation(t-blast,cap)
	mist.visible_instance_count=used
