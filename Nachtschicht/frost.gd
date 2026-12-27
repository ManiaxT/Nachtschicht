extends "res://yard.gd"

const NAMES=["Westturm","Kapelle","Zinnen","Sternwarte","Tannengang","Torhaus","Galerie","Ostturm","Zwinger","Burghof","Schmiede","Ostwall","Ossuarium","Gruft","Eiskeller","Zisterne"]
const STONE="636678"
const TRIM="98939a"
const SHALE="393d50"
const PAVE="74788a"
const TILE="494756"
const TIMBER="78432b"
const ICE="c6d9eb"
const BRASS="b88b49"
const IRON="272534"
const RED="8d2138"
const FIRE=preload("res://fire.gdshader")
const STANDARD=preload("res://standard.gdshader")
var flames=[]
var flags=[]
var pennons=[]
const MASON=preload("res://masonry.gdshader")
const POLAR=preload("res://polar.gdshader")
const OPEN=[Vector2i(2,3),Vector2i(5,6),Vector2i(8,9),Vector2i(12,13),Vector2i(14,15),Vector2i(0,1),Vector2i(9,10),Vector2i(7,11),Vector2i(8,12),Vector2i(9,13)]
const COVERED=[1,6,10,12,13,14,15]
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var decor_rng=RandomNumberGenerator.new()
var cones={}
var cones_noshadow={}
var alpine=preload("res://alpine.gd").new()
var orbit=[]
var firelights=[]
var flame_time=0.

func _process(dt):
	flame_time+=dt
	var camera=get_viewport().get_camera_3d()
	if camera and environment.glow_enabled:
		for lamp in firelights:
			var p=lamp.position
			if camera.global_position.distance_squared_to(p)>625.: continue
			var phase=flame_time+p.x*1.7+p.z*.61
			lamp.light_energy=2.46+.28*sin(phase*13.)+.19*sin(phase*21.)+.14*cos(phase*5.)
	elif not environment.glow_enabled:
		for lamp in firelights:
			if lamp.light_energy!=2.46: lamp.light_energy=2.46
	if power:
		for n in orbit.size():
			orbit[n].rotate_y(dt*(0.11+0.07*n))

func globe(at,r,c):
	var b=MeshInstance3D.new()
	var ball=SphereMesh.new()
	ball.radius=r
	ball.height=2*r
	ball.material=material(c)
	b.mesh=ball
	b.position=at
	add_child(b)
	return b

func court_origin(): return Vector2.ZERO

func material(code):
	if not code in [STONE,TRIM,SHALE,PAVE,TILE,TIMBER,BRASS,IRON,ICE,RED,"344254","447773"]: return super.material(code)
	if materials.has(code): return materials[code]
	var m=ShaderMaterial.new()
	m.shader=MASON
	m.set_shader_parameter("tint",Color(code))
	m.set_shader_parameter("patina",paint)
	m.set_shader_parameter("cracks",cracks)
	m.set_shader_parameter("court_center",court_origin())
	m.set_shader_parameter("outside",code==PAVE)
	m.set_shader_parameter("paving",code in [PAVE,TILE])
	m.set_shader_parameter("planks",code==TIMBER)
	m.set_shader_parameter("forging",code==BRASS or code==IRON)
	var kind=0
	if code=="344254": kind=1
	elif code=="447773": kind=2
	elif code==ICE: kind=3
	elif code==RED: kind=4
	m.set_shader_parameter("surface_kind",kind)
	materials[code]=m
	return m

func build(value):
	winter=true
	layout.winter=true
	map_seed=value
	rng.seed=value
	decor_rng.seed=44291
	night=true
	add_child(solid_body)
	atmosphere()
	var polar=ShaderMaterial.new()
	polar.shader=POLAR
	polar.set_shader_parameter("wisps",paint)
	environment.sky.sky_material=polar
	environment.ambient_light_color=Color("acc8f8")
	environment.ambient_light_energy=0.345
	environment.tonemap_exposure=0.895
	environment.glow_intensity=0.52
	environment.glow_bloom=0.028
	environment.fog_density=0.0058
	environment.volumetric_fog_density=.0042
	environment.volumetric_fog_anisotropy=.53
	environment.fog_light_color=Color("637ea2")
	for node in get_children():
		if node is DirectionalLight3D:
			node.basis=Basis.looking_at(Vector3(.72,-.67,1.).normalized(),U)
			node.light_energy=1.35
			node.light_color=Color("a3c8ff")
	# Place relays, upgrade benches and perks in consistent locations (room 1 holds Funkenschlag).
	rooms=[4,8,2,11,14,6,1,7,12,3,10,15,13,0,5]
	for i in 16: linked[i]=[]
	layout.build(self)
	for i in 16: room_details(i)
	supplies(5)
	skyline()
	for group_pair in [[cones,true],[cones_noshadow,false]]:
		var table=group_pair[0]
		var shadows=group_pair[1]
		for code in table:
			var mesh=CylinderMesh.new()
			mesh.top_radius=0.0
			mesh.bottom_radius=1.0
			mesh.height=1.0
			mesh.radial_segments=18
			mesh.rings=1
			mesh.material=material(code)
			var m=MultiMesh.new()
			m.transform_format=MultiMesh.TRANSFORM_3D
			m.mesh=mesh
			m.instance_count=table[code].size()
			for n in m.instance_count: m.set_instance_transform(n,table[code][n])
			var draw=MultiMeshInstance3D.new()
			draw.multimesh=m
			if not shadows: draw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(draw)
		table.clear()
	alpine.finish(self)
	cloth_and_fire(flags,STANDARD,"silk",true,true)
	cloth_and_fire(pennons,preload("res://pennon.gdshader"),"silk",true,false)
	cloth_and_fire(flames,FIRE,"smoke",false,false)
	complete_map()

func cloth_and_fire(transforms,shader,uniform_name,is_cloth,cast_shadow=true):
	var mat=ShaderMaterial.new()
	mat.shader=shader
	mat.set_shader_parameter(uniform_name,paint)
	var sheet=QuadMesh.new()
	if is_cloth:
		sheet.subdivide_width=29
		sheet.subdivide_depth=17
	sheet.material=mat
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=sheet
	batch.instance_count=transforms.size()
	for n in batch.instance_count: batch.set_instance_transform(n,transforms[n])
	var node=MultiMeshInstance3D.new()
	node.multimesh=batch
	node.extra_cull_margin=3.0
	if not cast_shadow: node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func fire(p,w,h):
	flames.append(Transform3D(Basis.from_scale(Vector3(w,h,1)),p))

func cone(base,radius,h,c,shadow=true):
	var table=cones if shadow else cones_noshadow
	if not table.has(c): table[c]=[]
	table[c].append(Transform3D(Basis.from_scale(Vector3(radius,h,radius)),base +U*h*0.5))

func covered(i): return i in COVERED
func ceiling(i): return 8.9 if i==1 else 6.15

const LIFTS=[Vector2i(6,7),Vector2i(13,14)]

func rotunda(p,r,h,code):
	var col=CollisionShape3D.new()
	col.shape=CylinderShape3D.new()
	col.shape.radius=r
	col.shape.height=h
	col.position=p+U*h*0.5
	solid_body.add_child(col)
	pipe(p,p+U*h,r,code)

func island(p,r,kind):
	rotunda(p,r,0.93,SHALE)
	pipe(p+U*0.17,p+U*0.28,r*1.04,TRIM)
	pipe(p+U*0.87,p+U*0.98,r*1.045,BRASS)
	pipe(p+U*0.98,p+U,0.94*r,TILE if kind==2 else ICE)
	for j in 10:
		var frame=Basis(U,TAU*(j+.5)/10)
		var point=p+frame.z*(r*.958)+U*.571
		angled(point,Vector3(.34,.34,.046),TRIM,frame*Basis(Z,PI/4))
		angled(point+frame.z*.032,Vector3(.251,.251,.061),BRASS,frame*Basis(Z,PI/4))
		angled(point+frame.z*.069,Vector3(.123,.123,.034),IRON,frame*Basis(Z,PI/4))
		var ledge=p+frame.z*(r*.964)
		angled(ledge+U*.315,Vector3(.628*r,.053,.084),BRASS,frame)
	if kind==0:
		# A frozen fountain with an illuminated central jet.
		pipe(p+U,p+U*1.045,r*0.89,"548699")
		pipe(p+U,p+U*1.96,0.3,TRIM)
		pipe(p+U*1.84,p+U*2.08,r*0.58,TRIM)
		pipe(p+U*2.037,p+U*2.087,r*.60,BRASS)
		pipe(p+U*1.704,p+U*1.847,r*.35,SHALE)
		pipe(p+U*1.148,p+U*1.29,r*.296,BRASS)
		globe(p+U*2.39,0.255,"!5fbbb9")
		for n in 2:
			var band=TorusMesh.new()
			band.inner_radius=.332
			band.outer_radius=.364
			band.material=material(BRASS)
			var hoop=MeshInstance3D.new()
			hoop.mesh=band
			hoop.position=p+U*2.39
			hoop.rotation=Vector3(1.02,0,n*1.91)
			add_child(hoop)
		for n in 14:
			var dir=Vector3(cos(n*TAU/14),0,sin(n*TAU/14))
			var prev=p+dir*0.19+U*2.22
			cone(p+dir*r*.559+U*2.047,.048,-.19-.11*sin(n*4.31),"8dc9e1")
			pipe(p+dir*r*.84+U*1.043,p+dir*r*.84+U*1.062,.116,"87bcce")
			for i in range(1,9):
				var t=i/8.0
				var next=p+dir*lerpf(0.19,r*0.84,t)+U*(2.22+0.9*t-2.068*t*t)
				pipe(prev,next,0.027,"8ed7e2")
				prev=next
		light(p+U*2.53,"56d8ff",2.5,5)
	elif kind==1:
		pine(p+U,4.7)
	elif kind==2:
		rotunda(p+U,r*0.69,4.87,STONE)
		for y in [1.23,1.66,4.72,5.04]:
			pipe(p+U*y,p+U*(y+0.19),r*0.82,TRIM)
		for s in [-1,1]: torch(p+X*s*(0.69*r)+U*2.7,X*s)
	else:
		for n in 7:
			var dir=Vector3(cos(n*TAU/7),0,sin(n*TAU/7))
			var q=p+dir*r*0.47+U
			fire(q,.83,1.24+.44*cos(n*4.2))
		light(p+U*1.9,"ff7325",2.3,5)

func lift_grilles(origin):
	for key in LIFTS:
		if gates.has(key): unlock(gates[key])
	repath(origin)

func wall(i,j,axis,exit_only=false):
	var side=Vector3(axis.z,0,-axis.x)
	var w=side.abs()
	var d=axis.abs()
	var mid=layout.mouth(i,axis)
	var diff=absf(center(i).y-center(j).y)
	var vault=covered(i)
	var open_route=Vector2i(mini(i,j),maxi(i,j)) in OPEN
	var low=open_route and not vault and i!=3
	var height=ceiling(i) if vault else (2.1 if low else 4.12)
	for s in [-1,1]:
		var q=mid+side*s*2.39
		box(self,q+U*height*.5,w*.61+d*1.05+U*height,TRIM,true)
		for y in [.24,height-.37]:
			box(self,q+U*y,w*.74+d*1.13+U*.27,SHALE)
		box(self,q+U*height,w*.79+d*1.18+U*.13,ICE)
		if low: beacon(q+U*(height+.08))
	if low:
		if not exit_only:
			linked[i].append(j)
			linked[j].append(i)
		return
	var top=mid+U*3.13
	# Recess the spandrels above indoor doors so the ceiling meets the arch.
	arch(top,axis,side,2.15,0.42,1.04)
	# Bars in the fanlight let the sky show through above the timber doors.
	for n in range(-5,6):
		var h=sqrt(4.44-pow(n*0.38,2))
		box(self,top+side*n*0.38+U*h*0.5,w*0.052+U*h+d*0.075,IRON)
	box(self,top,w*4.32+d*0.67+U*0.2,TIMBER)
	if vault:
		box(self,mid+U*(height+4.72)*.5,w*4.38+d*.7+U*(height-4.72),STONE)
		if i==1: rose(mid-axis*.39+U*7.02,axis,side,1.29)
		for s in [-1,1]:
			for n in 6:
				var dist=1.265+.15*n
				var rise=sqrt(maxf(0.,2.05*2.05-dist*dist))
				box(self,top+side*s*dist+U*(2.25+rise)*.5,w*.156+d*.59+U*(2.25-rise),SHALE)
	for s in [-1,1]:
		for t in [-1,1]:
			var face=mid+side*s*2.36+axis*t*0.59+U*2.27
			torch(face,axis*t)
	for s in [-1,1]:
		var post=mid+side*s*2.39
		for h in [.56,.69,3.04,3.26]:
			box(self,post+U*h,w*.734+U*.082+d*1.164,BRASS if h in [.69,3.04] else SHALE)
		for f in [-1,1]:
			var plate=post+axis*f*.546+U*1.19
			pipe(plate-U*.45,plate+U*.45,.072,SHALE)
			pipe(plate+axis*f*.052-U*.3,plate+axis*f*.052+U*.3,.032,BRASS)
	if i==5 and j==9:
		dial(top+Z*0.37+U*0.87,0.93)
	if exit_only: return
	if Vector2i(i,j) in OPEN:
		linked[i].append(j)
		linked[j].append(i)
		return
	var price=600 if i==START or j==START else (1000 if diff>0 else 800)
	var gate=StaticBody3D.new()
	gate.position=mid
	add_child(gate)
	box(gate,U*1.45,w*4.23+d*0.32+U*3.42,TIMBER,true)
	for k in [-1,1]:
		for y in [0.38,1.38,2.79]:
			box(gate,U*y+side*k*1.04,w*2.02+d*0.39+U*0.155,IRON)
			for x in [0.32,1.83]:
				box(gate,U*y+side*k*x,w*0.075+U*0.075+d*0.425,BRASS)
		box(gate,side*k*0.09+U*1.54,w*0.097+d*0.41+U*3.08,IRON)
		box(gate,side*k*0.32+U*1.12,w*0.13+d*0.56+U*0.21,BRASS)
	box(gate,U*1.98,w*3.28+d*0.48+U*0.55,IRON)
	for s in [-1,1]:
		box(gate,U*(1.98+s*0.255),w*3.29+d*0.5+U*0.028,BRASS)
	var labels=[]
	for k in [-1,1]:
		var nameplate=NAMES[j if k<0 else i].to_upper()+"   /   "+str(price)
		var lbl=text3(gate,U*1.98+axis*0.277*k,nameplate,"ffe7ab",0.0065)
		lbl.billboard=BaseMaterial3D.BILLBOARD_DISABLED
		lbl.double_sided=false
		lbl.rotation.y=atan2(axis.x*k,axis.z*k)
		labels.append(lbl)
	# Gate hardware stays on the moving leaves.
	var pull=TorusMesh.new()
	pull.inner_radius=.103
	pull.outer_radius=.135
	pull.rings=18
	pull.ring_segments=6
	pull.material=material(BRASS)
	for depth in [-1,1]:
		for half in [-1,1]:
			var handle=MeshInstance3D.new()
			handle.mesh=pull
			handle.transform=Transform3D(Basis(side,axis,-U),U*1.007+axis*.273*depth+side*.32*half)
			gate.add_child(handle)
	var st={"p":mid,"kind":"door","id":0,"price":price,"pair":[i,j],"node":gate,"label":labels[0],"back":labels[1]}
	if Vector2i(i,j) in LIFTS:
		for lbl in labels: lbl.text="NETZTOR  /  STROM"
	else: stations.append(st)
	gates[Vector2i(i,j)]=st

func dial(pos,r):
	pipe(pos-Z*0.13,pos,r,IRON)
	for i in 48:
		var frame=Basis(Z,i*TAU/48.0)
		angled(pos+frame.y*r+Z*0.04,Vector3(0.135*r,0.072,0.13),BRASS,frame)
		angled(pos+frame.y*(r*0.86)+Z*0.035,Vector3(0.032,0.146 if i%4==0 else 0.058,0.054),"!ffca79" if i%4==0 else BRASS,frame)
	for i in 8:
		var frame=Basis(Z,i*PI/4)
		var spike=0.72 if i%2==0 else 0.48
		var point=pos+frame.y*spike*r+Z*0.057
		for k in [-1,1]:
			pipe(point,pos+(frame.y+frame.x*k)*0.141*r+Z*0.057,0.024,BRASS)
	pipe(pos,pos+Z*0.096,r*0.158,"!71ebef")

func arch(origin,axis,side,r,b,span,snow_cap=true):
	for n in 17:
		var a=(n+0.5)*PI/17.0
		var up=U*sin(a)+side*cos(a)
		var pos=origin+up*r
		var frame=Basis(up.cross(axis),up,axis)
		for depth in [-1,1]:
			var jewel=pos+axis*depth*(span*.5+.016)
			angled(jewel-up*b*.36,Vector3((r-.02)*.183,.045,.04),BRASS,frame)
			if n%2==0:
				angled(jewel,Vector3(.108,.108,.051),BRASS,frame*Basis(Z,PI*.25))
				angled(jewel+axis*depth*.035,Vector3(.057,.057,.032),IRON,frame*Basis(Z,PI*.25))
		angled(pos,Vector3((r+0.15)*0.187,b if n!=8 else b*1.5,span),TRIM if n%2==0 else STONE,frame)
		angled(pos+up*(b*0.55+0.04),Vector3((r+b)*0.188,0.105,span*1.03),ICE if (snow_cap and n>2 and n<14) else SHALE,frame)

func rose(at,axis,side,r):
	for n in 24:
		var a=TAU*n/24
		var up=U*cos(a)+side*sin(a)
		var basis=Basis(up.cross(axis),up,axis)
		angled(at+up*r,Vector3(r*0.286,0.23,0.33),TRIM,basis)
		angled(at+up*r*0.66,Vector3(r*0.128,r*0.43,0.06),"!ff8031" if n%2 else "!71bbc5",basis)
		angled(at+up*r*0.36,Vector3(0.13,0.23,0.08),BRASS,basis)
	pipe(at-axis*0.01,at-axis*0.12,r*0.21,"!ffcb74")

func torch(at,normal):
	var p=at+normal*0.22
	pipe(at-U*0.47,p,0.055,TIMBER)
	pipe(p-U*0.09,p+U*0.065,0.128,IRON)
	pipe(p+U*0.05,p+U*0.11,0.152,BRASS)
	var side=normal.cross(U)
	pipe(at-normal*.15-U*.46,at+normal*.026-U*.46,.129,IRON)
	pipe(at+normal*.026-U*.46,at+normal*.058-U*.46,.064,BRASS)
	for j in 6:
		var ray=side.rotated(U,j*TAU/6)
		pipe(p+ray*.112,p+ray*.158+U*.21,.014,IRON)
	fire(p+U*.084,.74,.934)
	firelights.append(light(p+normal*0.37+U*0.37,"ff8c39",2.46,5.25))

func pennant(p,normal):
	var side=Vector3(normal.z,0,-normal.x)
	pipe(p-side*0.85,p+side*0.85,0.038,BRASS)
	for k in [-1,1]:
		var end=p+side*.746*k
		pipe(end-normal*.32,end,.034,IRON)
		pipe(end+side*.056*k,end+side*.145*k,.064,BRASS)
	flags.append(Transform3D(Basis(side,U,normal),p))

func pine(p,h):
	pipe(p,p+U*h*.44,h*.016,TIMBER)
	pipe(p+U*h*.44,p+U*h*.724,h*.009,TIMBER)
	pipe(p+U*h*.724,p+U*h*.975,h*.004,TIMBER)
	alpine.plant(p,h)

func snow(p):
	var flakes=GPUParticles3D.new()
	flakes.position=p+U*7.9
	flakes.amount=1450
	flakes.lifetime=5.9
	flakes.preprocess=5.9
	flakes.visibility_aabb=AABB(Vector3(-17,-12,-17),Vector3(34,13,34))
	flakes.visibility_range_end=31
	flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var emit=ParticleProcessMaterial.new()
	emit.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	emit.emission_box_extents=Vector3(13.9,0.12,13.9)
	emit.gravity=Vector3(0,-0.13,0)
	emit.direction=Vector3(0.13,-1,0.04)
	emit.spread=12.0
	emit.initial_velocity_min=1.15
	emit.initial_velocity_max=1.75
	emit.scale_min=0.38
	emit.scale_max=1.4
	flakes.process_material=emit
	var flake=QuadMesh.new()
	flake.size=Vector2(0.041,0.041)
	var crystal=StandardMaterial3D.new()
	crystal.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	crystal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	crystal.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	crystal.albedo_color=Color(0.91,0.96,1.0,0.87)
	var tex=GradientTexture2D.new()
	tex.width=16
	tex.height=16
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(0.5,0.5)
	tex.fill_to=Vector2(0.0,0.5)
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	crystal.albedo_texture=tex
	flake.material=crystal
	flakes.draw_pass_1=flake
	rain_emitters.append(flakes)
	add_child(flakes)

func turret(p,r,h,solid=false):
	if solid:
		var col=CollisionShape3D.new()
		col.shape=CylinderShape3D.new()
		col.shape.radius=r
		col.shape.height=h
		col.position=p+U*h*0.5
		solid_body.add_child(col)
	pipe(p,p+U*h,r,STONE)
	for level in [0.26,0.63,0.9,0.95]:
		pipe(p+U*level*h,p+U*(level*h+0.25),r*1.065,TRIM)
	for n in 10:
		var a=TAU*(n+0.5)/10
		var face=Vector3(sin(a),0,cos(a))
		var frame=Basis(U,a)
		for y in [0.46,0.78]:
			var q=p+face*r*0.963+U*(h*y)
			angled(q,Vector3(0.46,h*0.164,0.16),SHALE,frame)
			angled(q+face*0.095,Vector3(0.224,h*0.129,0.04),"!ffb65c" if n%4 else IRON,frame)
			angled(q+face*0.126,Vector3(0.38,0.071,0.055),IRON,frame)
			angled(q+face*.12,Vector3(.032,h*.134,.039),IRON,frame)
			for k in [-1,1]:
				angled(q+U*k*h*.069+face*.095,Vector3(.421,.071,.19),TRIM,frame)
				angled(q+U*k*h*.037+face*.126,Vector3(.283,.048,.045),IRON,frame)
	pipe(p+U*h,p+U*(h+0.22),r*1.29,TIMBER)
	cone(p+U*(h+0.22),r*1.34,4.0*r,"344254")
	cone(p+U*(h+0.92),r*1.12,3.34*r,ICE)
	var tip=p+U*(h+4.22*r)
	pipe(tip,tip+U*2.5,0.055,BRASS)
	cone(tip+U*2.5,0.133,0.36,BRASS)
	pennons.append(Transform3D(Basis.IDENTITY,tip+U*1.86))
	for j in 10:
		var frame=Basis(U,j*TAU/10.)
		var eave=p+U*(h+.42)+frame.z*r*1.30
		pipe(eave,tip+U*.06,.042,IRON)
		angled(p+U*(h-.26)+frame.z*r*1.026,Vector3(r*.26,.65,.37),SHALE,frame)
		angled(p+U*(h-.092)+frame.z*r*1.077,Vector3(r*.324,.14,.42),BRASS,frame)
	for y in [.29,.66]:
		var at=p+U*(h+.56+y*r*3.66)
		pipe(at,at+U*.122,r*1.28*(1.-y),SHALE)

func vaulted(i,p):
	var height=ceiling(i)
	var c=p+U*(height-0.44)
	for k in [-1,1]:
		for t in [-1,1]:
			var foot=p+layout.courts.cover(i,k)
			if k==t:
				pipe(foot,foot+U*(height-1.6),0.66,STONE)
				for y in [.14,.54,height-2.7,height-2.19]:
					pipe(foot+U*y,foot+U*(y+.22),.84,TRIM)
			else:
				var pad=layout.courts.mounts[i][0 if k>0 else 2]
				foot=pad.p+pad.normal*.28
			var last=foot+U*3.26
			for n in range(1,11):
				var u=n*PI/20
				var next=c+(foot-p)*cos(u)+U*(3.26-height+.44)*(1.-sin(u))
				pipe(last,next,.21,TRIM)
				last=next
	var q=p+U*(height-1.93)
	pipe(c+U*0.44,q,0.061,IRON)
	for n in 16:
		var pt=q+Vector3(cos(n*PI/8),0,sin(n*PI/8))*1.13
		var next=q+Vector3(cos((n+1)*PI/8),0,sin((n+1)*PI/8))*1.13
		pipe(pt,next,0.083,BRASS)
		if n%2==0:
			pipe(q+U*0.89,pt,0.023,IRON)
			pipe(pt,pt+U*0.24,0.055,"ffe6ba")
			fire(pt+U*0.237,.235,.293)
	light(q-U*0.37,"ffac58",8.8,9.3)
	if i>=12:
		for k in [-1,1]:
			var alcove=p+layout.courts.cover(i,k)
			for s in 7:
				var pos=alcove+Vector3(cos(s*0.898),0,sin(s*0.898))*0.97
				var h=decor_rng.randf_range(0.36,0.72)
				pipe(pos,pos+U*h,0.065,"f3dcac")
				fire(pos+U*h,.22,.33)
			light(alcove+U*1.06,"ff7d32",2.3,4.0)
		light(p+U*2.65,"3789bb",1.3,6.0)

# Lancets sit within the existing wall footprint. A shared mesh carries the
# glass, with protruding stone hoods, metal mullions and a stepped sill.
var glass={}
func lancet(p,normal,size,amber):
	var side=Vector3(normal.z,0,-normal.x)
	var basis=Basis(side,U,normal)
	if not glass.has(amber):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://glass.gdshader")
		mat.set_shader_parameter("patina",paint)
		mat.set_shader_parameter("amber",amber)
		var pane=QuadMesh.new()
		pane.size=Vector2(1.0,1.78)
		pane.material=mat
		glass[amber]=pane
	var window=MeshInstance3D.new()
	window.mesh=glass[amber]
	# Scale glass offset with window size so the SHALE backing box never buries tall Gothic lancets.
	var glass_off=.015*size+.012
	var bar_off=.034*size+.014
	window.transform=Transform3D(basis.scaled(Vector3.ONE*size),p+U*.89*size+normal*glass_off)
	add_child(window)
	angled(p+U*size*.89,Vector3(1.12,1.82,.020)*size,SHALE,basis)
	angled(p+U*size*.555+normal*(bar_off+.012*size),Vector3(.044,1.11,.085)*size,IRON,basis)
	angled(p-U*.04*size+normal*.057*size,Vector3(1.41,.138,.31)*size,TRIM,basis)
	angled(p+U*1.831*size,Vector3(1.35,.122,.27)*size,TRIM,basis)
	angled(p+U*1.756*size+normal*.034*size,Vector3(1.22,.058,.182)*size,BRASS,basis)
	for s in [-1,1]:
		var edge=p+side*.543*s*size
		angled(edge+U*.9*size,Vector3(.103,1.74,.19)*size,TRIM,basis)
		angled(edge-U*.167*size,Vector3(.162,.143,.24)*size,SHALE,basis)
		angled(edge+U*1.61*size,Vector3(.15,.168,.251)*size,SHALE,basis)
		var peak=p+(U*1.668+side*s*.195)*size+normal*bar_off
		var knee=p+(U*1.34+side*s*.459)*size+normal*bar_off
		pipe(knee,peak,.033*size,BRASS)
		pipe(peak,p+U*1.36*size+normal*bar_off,.028*size,BRASS)
		pipe(knee,edge+U*.1*size+normal*bar_off-side*s*.084*size,.023*size,BRASS)

func beacon(p):
	pipe(p,p+U*.07,.203,IRON)
	pipe(p+U*.065,p+U*.38,.131,"!ffb655")
	pipe(p+U*.38,p+U*.43,.196,BRASS)
	cone(p+U*.43,.221,.162,SHALE)
	pipe(p+U*.576,p+U*.644,.037,BRASS)
	for n in 4:
		var pos=p+X.rotated(U,n*PI/2+.63)*.13
		pipe(pos+U*.07,pos+U*.39,.018,IRON)

func room_details(i):
	var p=center(i)
	if i in COVERED:
		vaulted(i,p)
	else:
		snow(p)
		for k in [-1,1]:
			var q=p+layout.courts.cover(i,k)
			if i in [0,3,7]:
				rotunda(q,0.94,1.98,STONE)
				turret(q,0.96,9.1 if k==1 else 12.35)
			else:
				pine(q,decor_rng.randf_range(4.5,7.3))

	# Additional monuments and braziers create local loops off the main axes.
	if i in [2,4,6,8,11,13,14]:
		var dir=1 if i in [4,6,8,13] else -1
		var point=p+Vector3(dir*4.2,0,-dir*3.85)
		island(point,1.22,2 if covered(i) else (0 if i==4 else 3))
	for k in [-1,1]:
		var q=p+layout.courts.cover(i,k)
		rotunda(q,0.86,0.68,SHALE)
		box(self,q+U*0.28,Vector3(1.84,0.56,1.84),SHALE,true)
		box(self,q+U*0.59,Vector3(1.96,0.1,1.96),TRIM if i in COVERED else ICE)
		box(self,q+U*.141,Vector3(1.93,.112,1.93),TRIM)
		box(self,q+U*.493,Vector3(1.88,.056,1.88),BRASS)
		if i not in COVERED:
			pipe(q+U*.64,q+U*.692,.899,ICE)
	if i==5:
		for k in [-1,1]:
			var q=layout.mouth(i,Z)+Vector3(k*3.4,0,1.68)
			pipe(q-U*12,q+U*.02,1.24,SHALE)
			turret(q,1.19,5.6 if k<0 else 6.85)
			pennant(q+Z*1.34+U*3.38,Z)
	if i==9:
		light(p+U*4.0,"8aabff",1.1,7)
		light(p-X*4.5+U*2,"ff8537",1.6,6)

	if i==3:
		# Brass orrery suspended over the observatory platform.
		var hub=p+U*5.7
		for n in 3:
			var system=Node3D.new()
			system.position=hub
			add_child(system)
			orbit.append(system)
			var frame=Node3D.new()
			system.add_child(frame)
			frame.rotation=Vector3(0.55+0.59*n,n*1.3,0.31*n)
			var r=1.96+n*0.21
			var ring=MeshInstance3D.new()
			var band=TorusMesh.new()
			band.inner_radius=r-0.041
			band.outer_radius=r+0.041
			band.material=material(BRASS)
			ring.mesh=band
			frame.add_child(ring)
			for j in 4:
				var pos=Vector3(cos(j*PI/2),0,sin(j*PI/2))*r
				var planet=globe(hub,0.126 if j>0 else 0.21,"!66cde2" if j>0 else "!ffb751")
				planet.reparent(frame,false)
				planet.position=pos
		globe(hub,0.48,"!ffc782")
		light(hub,"66dfff",4.2,9)
		for s in [-1,1]:
			var column=layout.mouth(i,X*s)+Z*2.39
			pipe(column+U*2.7,column+U*5.87,0.145,IRON)
			globe(column+U*5.93,0.22,BRASS)
			pipe(column+U*5.75,hub,0.045,BRASS)
	if i==10:
		for s in [-1,1]:
			var q=p+layout.courts.cover(i,s)+U*.68
			for k in range(10):
				var t=TAU*k/10
				var at=q+Vector3(sin(t),0,cos(t))*0.84
				fire(at,1.08,decor_rng.randf_range(.9,1.97))
			light(q+U*1.8,"ff5615",6.4,6.0)
	if i in [14,15]:
		for k in 70:
			var q=p+Vector3(decor_rng.randf_range(-6.3,6.3),5.68,decor_rng.randf_range(-6.3,6.3))
			cone(q,decor_rng.randf_range(0.07,0.34),-decor_rng.randf_range(0.32,1.92),"8dc9e1")
		light(p+U*3.74,"45cfff",2.4,7)
	if i==1 or i==10:
		for s in [-1,1]:
			box(self,p+Vector3(0,0.014,2.1*s),Vector3(2.62,0.025,4.2),RED)
			for t in [-1,1]:
				box(self,p+Vector3(t*1.2,0.032,2.1*s),Vector3(0.033,0.012,4.14),BRASS)

func skyline():
	var origin=Vector3(14,0,21)
	# Watchtowers above the valley, outside the playable footprint.
	for n in 5:
		var face=X.rotated(U,n*TAU/5.+.37)
		var base=origin+face*155.-U*11.
		var tangent=face.cross(U)
		var frame=Basis(tangent,U,-face)
		angled(base+U*16.,Vector3(26.,32.,12.),STONE,frame)
		angled(base+U*32.,Vector3(26.4,.48,12.5),ICE,frame)
		for j in range(-4,5):
			for row in 2:
				var at=base+tangent*j*2.62+U*(22.+row*5.)-face*6.06
				angled(at,Vector3(.88,2.1,.2),IRON,frame)
				angled(at-face*.11,Vector3(.47,1.76,.11),"!ffac57" if (n+j+row)%3 else SHALE,frame)
		for s in [-1,1]:
			turret(base+tangent*s*13.,2.72,35.+s*2.1)
		turret(base+face*2.,3.18,42.+4.*sin(n*3.7))
	for i in 85:
		var a=TAU*i/85
		var p=origin+Vector3(cos(a),0,sin(a))*decor_rng.randf_range(157,181)-U*6
		if i%13==0: turret(p,2.3,decor_rng.randf_range(15.0,25.0))
		else: pine(p,decor_rng.randf_range(14.0,28.5))
