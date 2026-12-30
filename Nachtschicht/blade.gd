extends Node3D
# First person arm, glove and cutlery are built once and animated in camera space.
const A=preload("res://actors.gd")
const H=preload("res://workshop.gd")
const RUBBER="121b21"
const BRASS="db8436"
const REST=Vector3(0.321,-0.197,-0.52)
const REST_ROT=Vector3(-0.46,0.19,0.59)
var grip=Node3D.new()
var wrist=Node3D.new()
var cuff_node: MeshInstance3D
var sleeve: MeshInstance3D

func build(y):
	add_child(grip)
	add_child(wrist)
	add_edge(grip)
	build_handle(y)

static func add_edge(grip):
	var steel=StandardMaterial3D.new()
	steel.vertex_color_use_as_albedo=true
	steel.cull_mode=BaseMaterial3D.CULL_DISABLED
	steel.roughness=0.44
	steel.metallic=0.48
	steel.metallic_specular=0.27
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(steel)
	# Spine, raised central grind, bevel and edge, running from guard to tip.
	var sections=[
		[0.107, -0.035,-0.014,0.023,0.034],
		[0.157, -0.035,-0.014,0.023,0.034],
		[0.333, -0.035,-0.014,0.023,0.034],
		[0.395, -0.032,-0.016,0.012,0.024],
		[0.458, -0.030,-0.026,-0.021,-0.018]]
	var hues=[Color("425560").srgb_to_linear(),Color("a2b3bf").srgb_to_linear(),Color("dce6eb").srgb_to_linear()]
	for s in [-1,1]:
		var last=[]
		for row in sections:
			var strip=[]
			for i in 4:
				strip.append(Vector3(row[1+i],row[0],s*[0.004,0.011,0.005,0.0004][i]))
			if last:
				for i in 3:
					var v=[last[i],last[i+1],strip[i+1],last[i],strip[i+1],strip[i]]
					# SurfaceTool generates flat normals with clockwise winding.
					if s==1: v.reverse()
					for p in v:
						surface.set_color(hues[i])
						surface.add_vertex(p)
			last=strip
	surface.set_smooth_group(-1)
	surface.generate_normals()
	var blade=MeshInstance3D.new()
	blade.mesh=surface.commit()
	grip.add_child(blade)

func build_handle(y):
	A.part(y,grip,Vector3(0,0.101,0),Vector3(0.147,0.017,0.056),"323d40")
	A.part(y,grip,Vector3(0,0.083,0),Vector3(0.074,0.018,0.052),BRASS)
	A.part(y,grip,Vector3(-0.011,0.252,0),Vector3(0.009,0.166,0.022),"3a494e")
	for i in range(7):
		A.part(y,grip,Vector3(-0.034,0.144+0.013*i,0),Vector3(0.012,0.006,0.014),"455158").rotation.z=0.47
	A.cylinder(y,grip,Vector3(0,-0.032,0),0.032,0.029,0.219,RUBBER)
	A.cylinder(y,grip,Vector3(0,-0.145,0),0.035,0.035,0.021,"697675")
	A.cylinder(y,grip,Vector3(0,-0.126,0),0.034,0.034,0.009,BRASS)
	var hand=H.new()
	var guns=A.Guns
	if not H.cache.has("knife glove"):
		guns.glove_shell(hand,[
			[.064,-.047,.078,.040,.042],
			[.056,-.040,.054,.047,.052],
			[.046,-.024,.032,.042,.063],
			[.039,-.013,.008,.034,.065],
			[.032,-.010,-.018,.024,.059],
			[.026,-.010,-.027,.017,.050]
		],1)
		guns.knuckle_panel(hand,Vector3(.056,-.010,.020),Basis(Vector3.UP,1.18)*Basis(Vector3.FORWARD,PI*.5),.090)
		for i in 4:
			var h=.037-i*.031
			guns.digit(hand,[Vector3(.036,h,-.019),Vector3(.008,h,-.045),Vector3(-.031,h,-.034),Vector3(-.046,h,.003),Vector3(-.022,h,.039),Vector3(.009,h,.045)],.0172)
		guns.digit(hand,[Vector3(.053,-.035,.059),Vector3(.027,.008,.069),Vector3(-.014,.042,.058),Vector3(-.045,.044,.022)],.0205,[.031,.026,.021,.017])
	hand.attach(grip,"knife glove")
	var cuff=H.new()
	if not H.cache.has("knife cuff"):
		guns.cuff_band(cuff,Vector3.ZERO,Basis(Vector3.RIGHT,-PI*.5),false)
	cuff_node=cuff.attach(grip,"knife cuff")
	cuff_node.position=Vector3(.062,-.045,.065)
	cuff_node.scale=Vector3.ONE*1.22
	wrist.scale=Vector3.ONE*1.22
	visible=false

func set_fabric(fabric,design=-1):
	var key="knife sleeve/"+fabric+"/"+str(design)
	if not H.cache.has(key):
		var arm=H.new()
		A.Guns.tactical_cuff(arm,Vector3.ZERO,H.VERTICAL,.316,false,false,fabric,design)
		arm.finish_mesh(key)
	if not sleeve:
		sleeve=MeshInstance3D.new()
		sleeve.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wrist.add_child(sleeve)
	sleeve.mesh=H.cache[key]

func pose(t,side,stab,bob,slide):
	var home=REST+Vector3(cos(bob*0.5)*0.009,sin(bob)*0.014-slide*0.038,0)
	var pos=home
	var rot=REST_ROT
	if t>=0:
		var wind=smoothstep(0.0,0.22,t)
		var swing=smoothstep(0.22,0.60,t)
		var recover=smoothstep(0.64,1.0,t)
		var reach=sin(PI*swing)
		var a=Vector3(0.43*side,-0.065,-0.4)
		var b=Vector3(-0.34*side,-0.19,-0.44)
		var start_rot=Vector3(-0.33,0.1,side*0.25)
		var end_rot=Vector3(-0.85,0.4,side*1.35)
		if stab:
			a=Vector3(0.285,-0.22,-0.38)
			b=Vector3(0.035,-0.06,-0.86)
			start_rot=Vector3(-1.19,0.4,0.22)
			end_rot=Vector3(-1.48,0.08,0.14)
		pos=home.lerp(a,wind).lerp(b,swing)
		if not stab: pos.z-=0.285*reach
		rot=REST_ROT.lerp(start_rot,wind).lerp(end_rot,swing)
		pos=pos.lerp(home,recover)
		rot=rot.lerp(REST_ROT,recover)
	grip.position=pos
	grip.rotation=rot
	wrist.position=pos+grip.basis*Vector3(.062,-.045,.065)
	var toward=Vector3(0.38,-0.43,0.1)-wrist.position
	var dir=toward.normalized()
	wrist.quaternion=Quaternion(Vector3.UP,dir)
	wrist.scale.y=toward.length()/.316
	if cuff_node:
		cuff_node.quaternion=Quaternion(Vector3.UP,(grip.basis.inverse()*dir).normalized())
