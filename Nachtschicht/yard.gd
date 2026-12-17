extends Node3D
const R = preload("res://rules.gd")
const Armory=preload("res://armory.gd")
const S = 14
const START = 9
const STEEL = "334651"
const CONCRETE = "64757a"
const RUST = "ae5128"
const LAMP = "!ff8946"
const CYAN = "!67ffd8"
const DARK = "162833"
var materials = {}
var boxes = {}
var batches = {}
var stations = []
var gates = {}
var linked = {}
var routes = {}
var opened = []
var depth = {}
var arrivals=preload("res://arrivals.gd").new()
var rooms = []
var power = false
var rng=RandomNumberGenerator.new()
const YARD_SHADER=preload("res://shipyard.gdshader")
const SKY_SHADER=preload("res://sky.gdshader")
static var paint
var pipe_batches={}
var environment: Environment
var rain_emitters=[]
var winter=false
var night=false
var storm=false
var map_seed
var solid_body=StaticBody3D.new()

func ground(_p): return 0.0

func center(i):
	return Vector3(i%4*S,0,floori(i/4.0)*S)

func room(p):
	return clampi(roundi(p.x/S),0,3)+4*clampi(roundi(p.z/S),0,3)

func material(code):
	if materials.has(code): return materials[code]
	var slab=code in ["485762","455259","586164"]
	var m
	if slab or code in [CONCRETE,STEEL,"40505b",RUST,"253947"]:
		m=ShaderMaterial.new()
		m.shader=YARD_SHADER
		m.set_shader_parameter("tint",Color(code))
		m.set_shader_parameter("floor_slab",slab)
		m.set_shader_parameter("metal",not slab and code!=CONCRETE)
		m.set_shader_parameter("patina",paint)
		m.set_shader_parameter("water_level",0.555 if storm else 0.483)
	else:
		m=StandardMaterial3D.new()
		var col=Color(code.trim_prefix("!"))
		m.albedo_color=col
		m.roughness=0.71
		if code.begins_with("!"):
			m.emission_enabled=true
			m.emission=col
			m.emission_energy_multiplier=2.1
		elif code in ["29333a","5c727c","697675","323d40","c8894b","17212a","7c542e","db8436"]:
			m.metallic=0.64
			m.roughness=0.31
			m.emission_enabled=true
			m.emission=col
			m.emission_energy_multiplier=0.11
	materials[code]=m
	return m

func box(parent,pos,sz,code,solid=false):
	if parent==self:
		if not batches.has(code): batches[code]=[]
		batches[code].append(Transform3D(Basis.from_scale(sz),pos))
	else:
		var b=MeshInstance3D.new()
		if not boxes.has(code):
			var mesh=BoxMesh.new()
			mesh.material=material(code)
			boxes[code]=mesh
		b.mesh=boxes[code]
		b.scale=sz
		b.position=pos
		parent.add_child(b)
	if solid:
		var c=CollisionShape3D.new()
		c.shape=BoxShape3D.new()
		c.shape.size=sz
		(parent if parent is StaticBody3D else solid_body).add_child(c)
		c.position=pos

# A single draw batch per material for railings, conduit and hanging cables.
func pipe(a,b,r,code):
	if not pipe_batches.has(code): pipe_batches[code]=[]
	var v=b-a
	var basis=Basis(Quaternion(Vector3.UP,v.normalized()))*Basis.from_scale(Vector3(r,v.length(),r))
	pipe_batches[code].append(Transform3D(basis,(b+a)*0.5))

func bake():
	for color in pipe_batches:
		var mesh=CylinderMesh.new()
		mesh.top_radius=1.0; mesh.bottom_radius=1.0; mesh.height=1.0
		mesh.radial_segments=10; mesh.rings=1
		mesh.material=material(color)
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=mesh
		m.instance_count=pipe_batches[color].size()
		for i in m.instance_count: m.set_instance_transform(i,pipe_batches[color][i])
		var draw=MultiMeshInstance3D.new()
		draw.multimesh=m
		add_child(draw)
	pipe_batches.clear()
	for code in batches:
		var mesh=BoxMesh.new()
		mesh.material=material(code)
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=mesh
		m.instance_count=batches[code].size()
		for i in m.instance_count: m.set_instance_transform(i,batches[code][i])
		var draw=MultiMeshInstance3D.new()
		draw.multimesh=m
		add_child(draw)
	batches.clear()

func text3(parent,pos,txt,colour="f9e6bb",size=0.007):
	var lbl=Label3D.new()
	lbl.text=txt
	lbl.position=pos
	lbl.font_size=42
	lbl.pixel_size=size
	lbl.modulate=Color(colour)
	lbl.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	lbl.outline_size=9
	lbl.visibility_range_end=18
	lbl.visibility_range_end_margin=3
	parent.add_child(lbl)
	return lbl

func light(pos,code,energy,reach):
	var l=OmniLight3D.new()
	l.position=pos
	l.light_color=Color(code)
	l.light_energy=energy
	l.omni_range=reach
	l.distance_fade_enabled=true
	l.distance_fade_begin=18
	l.distance_fade_length=6
	add_child(l)

func atmosphere():
	var e=Environment.new()
	environment=e
	var sky=Sky.new()
	if paint==null:
		var noise=FastNoiseLite.new()
		noise.frequency=0.021
		noise.fractal_octaves=5
		var img=noise.get_seamless_image(512,512)
		img.generate_mipmaps()
		paint=ImageTexture.create_from_image(img)
	var sk=ShaderMaterial.new()
	sk.shader=SKY_SHADER
	sk.set_shader_parameter("wisps",paint)
	sk.set_shader_parameter("zenith",Color("061525" if night else "17415b"))
	sk.set_shader_parameter("horizon",Color("476789" if night else "ffb977"))
	sk.set_shader_parameter("clouds",Color("182a43" if night else "485466"))
	sk.set_shader_parameter("cover",0.56 if storm else 0.455)
	sk.set_shader_parameter("is_night",night)
	sky.sky_material=sk
	e.sky=sky
	e.background_mode=Environment.BG_SKY
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("88b6d9" if night else "c3d7ee")
	e.ambient_light_energy=0.48 if night else 0.62
	e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	e.fog_enabled=true
	e.fog_light_color=Color("425c73" if night else ("7e99aa" if storm else "bb9073"))
	e.fog_density=0.024 if storm else 0.013
	e.fog_sky_affect=0.16
	e.tonemap_mode=Environment.TONE_MAPPER_ACES
	e.tonemap_exposure=1.18
	e.glow_enabled=true
	e.glow_intensity=0.62
	e.glow_bloom=0.06
	e.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		e.ssao_radius=1.2
		e.ssao_intensity=2.3
		e.ssr_max_steps=32
		e.volumetric_fog_density=0.014 if storm else 0.006
		e.volumetric_fog_length=41.0
		e.volumetric_fog_albedo=Color("839bb5")
	var we=WorldEnvironment.new()
	we.environment=e
	add_child(we)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-21,28,0)
	sun.light_color=Color("89beff" if night else "ffbc7a")
	sun.light_energy=0.86 if night else 2.45
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=50
	sun.shadow_blur=1.6
	add_child(sun)

func set_detail(high):
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		environment.ssao_enabled=high
		environment.ssr_enabled=high
		environment.volumetric_fog_enabled=high
	environment.glow_enabled=high
	for emitter in rain_emitters: emitter.visible=high

func rain_above(p):
	var rain=GPUParticles3D.new()
	rain.position=p+Vector3.UP*7.0
	rain.amount=360
	rain.lifetime=0.64
	rain.preprocess=0.65
	rain.visibility_aabb=AABB(Vector3(-8,-9,-8),Vector3(16,10,16))
	rain.visibility_range_end=32
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var emitter=ParticleProcessMaterial.new()
	emitter.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	emitter.emission_box_extents=Vector3(6.7,0.12,6.7)
	emitter.direction=Vector3(0.13,-1,0)
	emitter.spread=1.5
	emitter.initial_velocity_min=10.4
	emitter.initial_velocity_max=12
	rain.process_material=emitter
	var streak=BoxMesh.new()
	streak.size=Vector3(0.008,0.176,0.008)
	var water=StandardMaterial3D.new()
	water.albedo_color=Color(0.65,0.85,1.0,0.36)
	water.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	streak.material=water
	rain.draw_pass_1=streak
	rain_emitters.append(rain)
	add_child(rain)

func shuffled(items):
	for i in range(items.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var temp=items[i]
		items[i]=items[j]
		items[j]=temp
	return items

func build(value):
	map_seed=value
	rng.seed=value
	night=rng.randf()<0.45
	storm=rng.randf()<0.33
	add_child(solid_body)
	atmosphere()
	for i in 16:
		linked[i]=[]
		if i!=START: rooms.append(i)
	shuffled(rooms)
	for i in 16:
		var p=center(i)
		var area=(i+rooms[0])%3
		if storm and (area!=0 or i==START): rain_above(p)
		box(self,p+Vector3.DOWN*0.16,Vector3(14,0.32,14),["485762","455259","586164"][area],true)
		for sign_x in [-1,1]:
			var drain=p+Vector3(sign_x*3.25,0.008,0)
			box(self,drain,Vector3(0.31,0.014,12.5),"10171c")
			for f in 61:
				box(self,drain+Vector3(0,0.012,0.2*(f-30)),Vector3(0.33,0.022,0.069),"3a484b")
		if area==0 and i!=START:
			box(self,p+Vector3.UP*5.25,Vector3(14,0.35,14),STEEL)
			for side in [-3.6,3.6]:
				box(self,p+Vector3(side,4.88,0),Vector3(0.3,0.36,14),RUST)
				box(self,p+Vector3(side,4.63,0),Vector3(0.2,0.08,4.5),CYAN)
			light(p+Vector3.UP*3.6,"85eeff",1.9,7)
		if i%4==0: wall(i,-1,Vector3.LEFT)
		if i<4: wall(i,-1,Vector3.FORWARD)
		wall(i,i+1 if i%4<3 else -1,Vector3.RIGHT)
		wall(i,i+4 if i<12 else -1,Vector3.BACK)
		for k in [-1,1]:
			var q=p+Vector3(k*5.45,0,k*5.45)
			var h=1.5 if k==1 else 2.4
			box(self,q+Vector3.UP*h/2,Vector3(2.1,h,2.1),RUST if area==1 else STEEL,true)
			for off in [-0.9,0.9]:
				box(self,q+Vector3(off,h/2,0),Vector3(0.12,h+0.07,2.16),DARK)
			box(self,q+Vector3.UP*(h-0.18),Vector3(2.18,0.12,2.18),"ac895e")
		decor(p,area)
	supplies(shuffled([5,8,10,13])[0])
	skyline()
	complete_map()

func supplies(power_room):
	var ids=[]
	for id in range(5,32):
		if id not in [5,11]: ids.append(id)
	ids.append_array([6,9,12,16,19])
	# Pair the halves of the sorted roster, then use the shuffled room order.
	# The largest class has fewer than 15 entries so a room always offers a choice.
	ids.sort()
	for i in 16:
		var p=center(i)
		var f=rooms.find(i)
		if i==START:
			Armory.mount(self,i,1,5,750)
			Armory.mount(self,i,-1,11,1000)
		else:
			for side in [1,-1]:
				var id=ids[f+(15 if side<0 else 0)]
				Armory.mount(self,i,side,id,900+100*mini(16,id-5))
			var a=p+Vector3(4.25,0,-3.45)
			if f<6: station(a,"perk",f,R.PRICES[f])
			elif f<9: station(a,"radio",f-6,0)
			elif f==9: station(a,"tower",0,0)
			elif f<12: station(a,"bench",0,2500)
	for i in [8,7]:
		Armory.supply(self,center(i)+Vector3(-3.85,0,3.2))
	station(center(power_room)+Vector3(-3.7,0,-2.5),"power",0,0)
	for st in stations:
		if st.kind=="door" and power_room in st.pair and START in st.pair:
			st.price=600
			if not winter:
				st.label.text="STROM   /   600"
				st.back.text=st.label.text
			st.label.modulate=Color("71ffe2")
			st.back.modulate=Color("71ffe2")
			light(st.p+(center(START)-st.p).normalized()+Vector3.UP*2.7,"51ffc3",2.5,5)

func skyline():
	for i in 36:
		var a=i*TAU/36
		var q=Vector3(21,0,21)+Vector3(cos(a),0,sin(a))*rng.randf_range(45,68)
		var h=rng.randf_range(6,23)
		box(self,q+Vector3.UP*h/2,Vector3(7,h,7),"1e3542")
		if i%2==0:
			box(self,q+Vector3.UP*(h+2),Vector3(0.35,4,0.35),DARK)
			box(self,q+Vector3.UP*(h+4),Vector3(0.45,0.35,0.45),"!ff5636")
		for x in 3:
			box(self,q+Vector3(0,h-1-x,0),Vector3(7.05,0.32,7.05),STEEL if i%4 else "!efa574")

func complete_map():
	arrivals.build(self)
	bake()
	repath(START)

func decor(p,area):
	# Pipe runs sit beyond the collision plane of the walkway.
	for k in [-1,1]:
		var base=p+Vector3(k*6.43,0,-6.43)
		pipe(base,base+Vector3.UP*5.2,0.19,"435663")
		for height in [0.35,1.4,2.9,4.8]:
			var band=base+Vector3.UP*height
			pipe(band,band+Vector3.UP*0.105,0.221,"9c6039")
		var run=p+Vector3(k*6.51,4.17,0)
		pipe(run+Vector3.FORWARD*7,run+Vector3.BACK*7,0.124,"9c5030")
		pipe(run+Vector3.FORWARD*7+Vector3.UP*0.25,run+Vector3.BACK*7+Vector3.UP*0.25,0.072,"384957")
		for u in [-5,-2,2,5]:
			box(self,run+Vector3(0,-0.27,u),Vector3(0.32,0.69,0.11),DARK)
	if area!=0 or room(p)==START:
		for wire in [0,1]:
			var prev=p+Vector3(-6.85,6.1+wire*0.27,-6.8)
			for j in range(1,13):
				var u=j/12.0
				var next=p+Vector3(-6.85+13.7*u,6.1+wire*0.27-(1.4-wire*0.2)*sin(PI*u),-6.8)
				pipe(prev,next,0.024,"151820")
				prev=next
				if j%3==0 and j!=12 and wire==0:
					pipe(next,next+Vector3.DOWN*0.24,0.04,DARK)
					pipe(next+Vector3.DOWN*0.24,next+Vector3.DOWN*0.35,0.073,LAMP)
	if room(p)==START:
		light(p+Vector3(-3.9,2.22,-2.62),"57ffec",3.1,5.9)
		light(p+Vector3(4,2.33,-2.72),"ff9556",3.4,6.1)
		light(p+Vector3(0,4.24,-5.7),"ff6630",5.2,6.4)
		light(p+Vector3(0,2.8,1.75),"a3d8ff",1.3,5.9)
	for k in [-1,1]:
		var q=p+Vector3(k*6.85,0,6.85)
		var h=rng.randf_range(5.5,8.5)
		box(self,q+Vector3.UP*h/2,Vector3(0.58,h,0.58),STEEL)
		box(self,q+Vector3.UP*h,Vector3(0.42,0.18,0.42),LAMP)
	if area==2 and room(p)!=START:
		var q=p+Vector3(-6.4,0,-6.45)
		for k in 6: box(self,q+Vector3.UP*(1.25+k*2.5),Vector3(2,2.5,2),RUST if k%2==0 else "b9ac92")
		box(self,q+Vector3.UP*15.3,Vector3(2.6,0.6,2.6),LAMP)
		box(self,q+Vector3.UP*15.85,Vector3(2.9,0.55,2.9),DARK)
	if area==1:
		for k in 3:
			box(self,p+Vector3(-6.65+k*0.43,5.6,0),Vector3(0.38,0.44,14),RUST if k!=1 else STEEL)

func wall(i,j,axis):
	var mid=center(i)+axis*7
	var side=Vector3(axis.z,0,-axis.x)
	var wide=side.abs()
	var deep=axis.abs()
	var wallheight=4.5 if j<0 else 3.65
	for k in [-1,1]:
		var b=mid+side*k*4.68
		box(self,b+Vector3.UP*wallheight/2,wide*4.65+deep*0.44+Vector3.UP*wallheight,CONCRETE,true)
		box(self,b+Vector3.UP*0.42,wide*4.67+deep*0.51+Vector3.UP*0.84,STEEL)
		box(self,b+Vector3.UP*0.96,wide*4.67+deep*0.52+Vector3.UP*0.12,RUST)
		box(self,b+Vector3.UP*(wallheight-0.24),wide*4.67+deep*0.62+Vector3.UP*0.22,DARK)
		box(self,mid+side*k*2.37+Vector3.UP*2.02,wide*0.28+deep*0.74+Vector3.UP*4.04,DARK,true)
		box(self,mid+side*k*2.37+Vector3.UP*2.48,wide*0.1+deep*0.77+Vector3.UP*0.84,LAMP if j>=0 else RUST)
	box(self,mid+Vector3.UP*3.65,wide*4.7+deep*0.74+Vector3.UP*0.65,STEEL,true)
	for k in [-1,1]:
		var housing=mid+side*k*4.68
		for off in [-1.4,0,1.4]:
			var strut=housing+side*off+Vector3.UP*1.95
			box(self,strut,wide*0.115+deep*0.59+Vector3.UP*2.88,STEEL)
		for h in [1.32,1.52]:
			var run=housing+Vector3.UP*h
			pipe(run-side*2.1,run+side*2.1,0.29 if h<1.4 else 0.263,DARK)
		var top=housing+Vector3.UP*(wallheight+0.07)
		for spacing in [-2,0,2]:
			var rail=top+side*spacing
			pipe(rail,rail+Vector3.UP*0.89,0.043,"a05d32")
		for h in [0.4,0.88]:
			pipe(top+Vector3.UP*h-side*2.03,top+Vector3.UP*h+side*2.03,0.036,"c18143")
		box(self,housing+Vector3.UP*2.65,wide*1.26+deep*0.55+Vector3.UP*0.78,DARK)
		for v in 6:
			box(self,housing+Vector3.UP*(2.36+v*0.11),wide*1.17+deep*0.63+Vector3.UP*0.048,STEEL)
		box(self,mid+side*k*2.41+Vector3.UP*0.7,wide*0.41+deep*0.93+Vector3.UP*1.4,STEEL)
		for v in [0.5,0.84,1.18]:
			box(self,mid+side*k*2.41+Vector3.UP*v,wide*0.42+deep*0.94+Vector3.UP*0.15,"d99634")
	box(self,mid+Vector3.UP*3.7,wide*1.84+deep*0.81+Vector3.UP*0.22,DARK)
	box(self,mid+Vector3.UP*3.68,wide*1.66+deep*0.83+Vector3.UP*0.086,"!ffbc78")
	if j<0:
		box(self,mid+Vector3.UP*2.1,wide*4.6+deep*0.35+Vector3.UP*4.2,DARK,true)
		for y in range(10): box(self,mid+Vector3.UP*(0.25+y*0.32),wide*4.48+deep*0.45+Vector3.UP*0.16,STEEL)
		return
	if i!=START and j!=START and rng.randf()<0.42:
		linked[i].append(j)
		linked[j].append(i)
		return
	var cost=rng.randi_range(3,7)*200
	if START in [i,j]: cost=600 if j==START else 1000
	var gate=StaticBody3D.new()
	gate.position=mid
	add_child(gate)
	box(gate,Vector3.UP*1.72,wide*4.5+deep*0.32+Vector3.UP*3.42,"253947",true)
	for k in range(-4,5):
		box(gate,side*k*0.5+Vector3.UP*1.7,wide*0.065+deep*0.39+Vector3.UP*3.26,STEEL)
	for y in [0.3,2.92]:
		box(gate,Vector3.UP*y,wide*4.5+deep*0.46+Vector3.UP*0.18,RUST)
	for k in range(-5,6):
		box(gate,side*k*0.395+Vector3.UP*0.43,wide*0.18+deep*0.49+Vector3.UP*0.15,"d69b47")
	box(gate,Vector3.UP*2.25,wide*3.25+deep*0.55+Vector3.UP*0.56,DARK)
	var lbl=text3(gate,Vector3.UP*2.25,"SCHOTT   /   "+str(cost),"ffd197",0.008)
	lbl.no_depth_test=false
	# Labels sit on both faces of a sliding gate.
	lbl.position-=axis*0.35
	var back=text3(gate,Vector3.UP*2.25+axis*0.35,lbl.text,"ffd197",0.008)
	# Keep both signs flush with the gate when approaching from a side hatch.
	for face in [lbl,back]:
		face.billboard=BaseMaterial3D.BILLBOARD_DISABLED
		face.double_sided=false
		face.rotation.y=atan2(face.position.x,face.position.z)
	var st={"p":mid,"kind":"door","id":0,"price":cost,"pair":[i,j],"node":gate,"label":lbl,"back":back}
	stations.append(st)
	gates[Vector2i(i,j)]=st

func station(p,kind,id,cost):
	var txt=""
	var color=CYAN
	match kind:
		"perk": txt=R.PERKS[id].to_upper(); color="!d996ff"
		"power": txt="STROM"; color="!ff6843"
		"radio": txt="FUNK   /   "+["A","B","C"][id]; color="!8fbcff"
		"tower": txt="SENDEMAST"; color="!8fbcff"
		"bench": txt="WERKBANK"; color="!7fb6ff"
	box(self,p+Vector3.UP*0.65,Vector3(1.43,1.3,0.65),DARK,true)
	box(self,p+Vector3.UP*0.21,Vector3(1.56,0.42,0.74),STEEL)
	box(self,p+Vector3.UP*1.21,Vector3(1.49,0.075,0.71),color)
	box(self,p+Vector3.UP*0.78,Vector3(0.9,0.38,0.68),STEEL)
	for s in [-1,1]:
		box(self,p+Vector3(s*0.61,0.83,0),Vector3(0.063,0.77,0.71),"5c727c")
		box(self,p+Vector3(s*0.61,0.82,0),Vector3(0.025,0.52,0.73),color)
	for v in 5:
		box(self,p+Vector3(0,0.56+0.074*v,0),Vector3(0.86,0.04,0.72),DARK)
	box(self,p+Vector3.UP*1.49,Vector3(1.2,0.36,0.53),STEEL)
	box(self,p+Vector3.UP*1.51,Vector3(0.42,0.16,0.55),color)
	var lbl=text3(self,p+Vector3.UP*2.04,txt,color.substr(1),0.0061)
	stations.append({"p":p,"kind":kind,"id":id,"price":cost,"label":lbl})
	if kind in ["power","bench"]: light(p+Vector3.UP*2.2,color.substr(1),2.1,5.5)

func unlock(st):
	var a=st.pair[0]
	var b=st.pair[1]
	linked[a].append(b)
	linked[b].append(a)
	stations.erase(st)
	gates.erase(Vector2i(a,b))
	st.node.collision_layer=0
	create_tween().tween_property(st.node,"position:y",st.node.position.y-5.7 if winter else -3.9,0.45).finished.connect(st.node.queue_free)
	repath(a)

func repath(target):
	opened=[target]
	routes={target:target}
	depth={target:0}
	var cursor=0
	while cursor<opened.size():
		var a=opened[cursor]
		cursor+=1
		for b in linked[a]:
			if not routes.has(b):
				routes[b]=a
				depth[b]=depth[a]+1
				opened.append(b)

func path_target(pos,end):
	var a=room(pos)
	if a==room(end) or not routes.has(a): return end
	var c=center(a)
	var dir=(center(routes[a])-c).normalized()
	var along=(pos-c).dot(dir)
	var lateral=(pos-c)-dir*along
	if lateral.length()>1.62: return c+dir*clampf(along,-3.2,4.6)
	return c+dir*8.6
