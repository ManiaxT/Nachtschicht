extends Node3D
const R = preload("res://rules.gd")
const Dockworks=preload("res://dockworks.gd")
const Armory=preload("res://armory.gd")
var layout=preload("res://crossings.gd").new()
var lanes=preload("res://routes.gd").new()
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
var mystery=preload("res://mystery.gd").new()
var power = false
var power_station=null
var rng=RandomNumberGenerator.new()
const YARD_SHADER=preload("res://shipyard.gdshader")
const SKY_SHADER=preload("res://sky.gdshader")
static var paint
static var cracks
var pipe_batches={}
var environment: Environment
var rain_emitters=[]
var winter=false
var night=false
var storm=false
var map_seed
var solid_body=StaticBody3D.new()
var edge_guard=StaticBody3D.new()

# Only the player collides with this extension above a low outside wall.
# Keep bullet rays, sight lines and the floor navigation grid unchanged.
func guard_edge(mid,frame,length,width,height=2.4):
	if not edge_guard.is_inside_tree():
		edge_guard.collision_layer=4
		edge_guard.collision_mask=0
		add_child(edge_guard)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(length,height,width)
	col.transform=Transform3D(frame,mid+Vector3.UP*(0.5+height*0.5))
	edge_guard.add_child(col)

func ground(p): return layout.ground(p)
func center(i): return layout.center(i)
func room(p): return layout.room(p,gates)
func start_room(): return START
func start_spawn(): return center(start_room())+Vector3(0,0.06,2)
func menu_camera(): return {"pos":center(start_room())+Vector3(-2.4,2.2,5.8),"rot":Vector3(-4.0,-19.0,0.0)}

func walk_surface(loc,next):
	var result=lanes.slide(loc,next)
	result.y=ground(result)
	return result

func angled(p,size,code,b,solid=false):
	if not batches.has(code): batches[code]=[]
	batches[code].append(Transform3D(b*Basis.from_scale(size),p))
	if solid:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=size
		col.transform=Transform3D(b,p)
		col.set_meta("finish_code",code)
		solid_body.add_child(col)

func casing_surface(hit):
	var collider=hit.collider
	if collider is CollisionObject3D:
		var owner_id=collider.shape_find_owner(hit.shape)
		var shape=collider.shape_owner_get_owner(owner_id)
		if shape and shape.has_meta("finish_code"):
			match shape.get_meta("finish_code"):
				STEEL,RUST,"40505b","28363e","272534": return "metal"
				"82503a","78432b","75513a": return "wood"
	if winter and not covered(room(hit.position)): return "soft"
	return "stone"

func material(code):
	if materials.has(code): return materials[code]
	var slab=code in ["485762","455259","586164"]
	var m
	if code=="28363e":
		m=ShaderMaterial.new()
		m.shader=preload("res://hatch.gdshader")
		m.set_shader_parameter("winter",winter)
		m.set_shader_parameter("patina",paint)
	elif slab or code in [CONCRETE,STEEL,"40505b",RUST,"253947","64704c","3e5040","202c2e","435663","9c6039","9c5030","44565b"]:
		m=ShaderMaterial.new()
		m.shader=YARD_SHADER
		m.set_shader_parameter("tint",Color(code))
		m.set_shader_parameter("floor_slab",slab)
		m.set_shader_parameter("rain",storm)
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
		c.set_meta("finish_code",code)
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
		mesh.radial_segments=18; mesh.rings=1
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
	return l

func atmosphere():
	var e=Environment.new()
	environment=e
	var sky=Sky.new()
	if paint==null:
		var noise=FastNoiseLite.new()
		noise.frequency=0.0105
		noise.fractal_octaves=6
		noise.fractal_gain=0.54
		var img=noise.get_seamless_image(1024,1024)
		img.generate_mipmaps()
		paint=ImageTexture.create_from_image(img)
	if cracks==null:
		var cell=FastNoiseLite.new()
		cell.noise_type=FastNoiseLite.TYPE_CELLULAR
		cell.cellular_return_type=FastNoiseLite.RETURN_DISTANCE2_SUB
		cell.frequency=0.018
		cell.fractal_octaves=2
		var cimg=cell.get_seamless_image(1024,1024)
		cimg.generate_mipmaps()
		cracks=ImageTexture.create_from_image(cimg)
	preload("res://workshop.gd").pattern=paint
	var sk=ShaderMaterial.new()
	sk.shader=SKY_SHADER
	sk.set_shader_parameter("wisps",paint)
	sk.set_shader_parameter("zenith",Color("040d20" if night else "0e3457"))
	sk.set_shader_parameter("horizon",Color("354966" if night else "ffa169"))
	sk.set_shader_parameter("clouds",Color("182a43" if night else "485466"))
	sk.set_shader_parameter("cover",0.56 if storm else 0.455)
	sk.set_shader_parameter("is_night",night)
	sky.sky_material=sk
	e.sky=sky
	e.background_mode=Environment.BG_SKY
	e.ambient_light_source=Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_sky_contribution=0.38 if night else 0.78
	e.ambient_light_color=Color("88b6d9" if night else "c3d7ee")
	e.ambient_light_energy=0.375 if night else 0.54
	e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	e.fog_enabled=true
	e.fog_light_color=Color("425c73" if night else ("7e99aa" if storm else "a9988c"))
	e.fog_density=.018 if storm else (.009 if night else .0058)
	e.fog_sky_affect=0.16
	e.tonemap_mode=Environment.TONE_MAPPER_AGX
	e.tonemap_white=5.5
	e.tonemap_exposure=1.08 if night else (1.04 if storm else .92)
	e.adjustment_enabled=true
	e.adjustment_contrast=1.10
	e.adjustment_saturation=1.12
	e.glow_enabled=true
	e.glow_intensity=.62 if night else .37
	e.glow_bloom=.06 if night else .021
	e.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		e.ssao_radius=1.02
		e.ssao_intensity=3.45
		e.ssao_power=1.74
		e.ssao_light_affect=.26
		e.ssr_max_steps=12
		e.ssr_depth_tolerance=.25
		e.volumetric_fog_density=.014 if storm else (.006 if night else .004)
		e.volumetric_fog_length=41.0
		e.volumetric_fog_albedo=Color("839bb5")
	var we=WorldEnvironment.new()
	we.environment=e
	add_child(we)
	var sun=DirectionalLight3D.new()
	sun.basis=Basis.looking_at(Vector3(.45,-.32,.83).normalized(),Vector3.UP)
	sun.light_color=Color("89beff" if night else "ffca91")
	sun.light_energy=1.03 if night else (1.21 if storm else 2.26)
	sun.shadow_enabled=true
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.directional_shadow_split_1=.08
		sun.directional_shadow_split_2=.22
		sun.directional_shadow_split_3=.50
		sun.directional_shadow_blend_splits=true
		sun.directional_shadow_max_distance=76
		sun.directional_shadow_fade_start=.82
		sun.shadow_normal_bias=.85
		sun.shadow_bias=.035
		sun.shadow_blur=1.4
	else:
		sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_split_1=.24
		sun.directional_shadow_max_distance=58
		sun.directional_shadow_fade_start=.78
		sun.shadow_normal_bias=1.65
		sun.shadow_bias=.095
		sun.shadow_blur=1.25
	add_child(sun)

var use_ssr=true
var use_vol_fog=true
var default_sky_mat=null

func apply_time_of_day(mode:int):
	if environment==null: return
	if default_sky_mat==null and environment.sky: default_sky_mat=environment.sky.sky_material
	var sun:DirectionalLight3D=null
	for n in get_children():
		if n is DirectionalLight3D: sun=n; break
	if mode==0:
		if default_sky_mat!=null and environment.sky: environment.sky.sky_material=default_sky_mat
		if winter:
			environment.ambient_light_color=Color("acc8f8")
			environment.ambient_light_energy=0.345
			environment.fog_light_color=Color("637ea2")
			environment.tonemap_exposure=0.895
			if sun:
				sun.basis=Basis.looking_at(Vector3(.72,-.67,1.).normalized(),Vector3.UP)
				sun.light_energy=1.35
				sun.light_color=Color("a3c8ff")
		else:
			var sk=environment.sky.sky_material as ShaderMaterial
			if sk and sk.shader==SKY_SHADER:
				sk.set_shader_parameter("zenith",Color("040d20" if night else "0e3457"))
				sk.set_shader_parameter("horizon",Color("354966" if night else "ffa169"))
				sk.set_shader_parameter("clouds",Color("182a43" if night else "485466"))
				sk.set_shader_parameter("source_dir",Vector3(-0.45,0.32,-0.83))
				sk.set_shader_parameter("is_night",night)
			environment.ambient_light_color=Color("88b6d9" if night else "c3d7ee")
			environment.ambient_light_energy=0.375 if night else 0.51
			environment.fog_light_color=Color("425c73" if night else ("7e99aa" if storm else "a9988c"))
			environment.tonemap_exposure=1.12 if night else (1.01 if storm else .824)
			if sun:
				sun.basis=Basis.looking_at(Vector3(.45,-.32,.83).normalized(),Vector3.UP)
				sun.light_color=Color("89beff" if night else "ffca91")
				sun.light_energy=1.03 if night else (1.21 if storm else 2.26)
		return
	var sk=ShaderMaterial.new()
	sk.shader=SKY_SHADER
	sk.set_shader_parameter("wisps",paint)
	sk.set_shader_parameter("cover",0.48 if mode==1 else 0.52)
	if mode==1:
		# Tag (Bright Daylight)
		sk.set_shader_parameter("zenith",Color("144e8c"))
		sk.set_shader_parameter("horizon",Color("d6c7a8"))
		sk.set_shader_parameter("clouds",Color("d4dde6"))
		sk.set_shader_parameter("source_dir",Vector3(-0.52,0.68,-0.52))
		sk.set_shader_parameter("is_night",false)
		environment.ambient_light_color=Color("cfe0f2")
		environment.ambient_light_energy=0.56
		environment.fog_light_color=Color("b6c4d1")
		environment.tonemap_exposure=0.84
		if sun:
			sun.basis=Basis.looking_at(Vector3(.52,-.68,.52).normalized(),Vector3.UP)
			sun.light_color=Color("ffebb8")
			sun.light_energy=2.05
	elif mode==2:
		# Abend (Golden Sunset)
		sk.set_shader_parameter("zenith",Color("181e42"))
		sk.set_shader_parameter("horizon",Color("ff7e42"))
		sk.set_shader_parameter("clouds",Color("5c3d4d"))
		sk.set_shader_parameter("source_dir",Vector3(-0.78,0.22,-0.58))
		sk.set_shader_parameter("is_night",false)
		environment.ambient_light_color=Color("b57e70")
		environment.ambient_light_energy=0.40
		environment.fog_light_color=Color("9e6b5c")
		environment.tonemap_exposure=0.90
		if sun:
			sun.basis=Basis.looking_at(Vector3(.78,-.22,.58).normalized(),Vector3.UP)
			sun.light_color=Color("ff9b52")
			sun.light_energy=1.55
	else:
		# Nacht (Starlit / Moonlit Night)
		if winter and default_sky_mat!=null:
			environment.sky.sky_material=default_sky_mat
		else:
			sk.set_shader_parameter("zenith",Color("040c1e"))
			sk.set_shader_parameter("horizon",Color("1e324d"))
			sk.set_shader_parameter("clouds",Color("122238"))
			sk.set_shader_parameter("source_dir",Vector3(-0.46,0.56,-0.68))
			sk.set_shader_parameter("is_night",true)
			environment.sky.sky_material=sk
		environment.ambient_light_color=Color("4b6b96")
		environment.ambient_light_energy=0.28
		environment.fog_light_color=Color("22354f")
		environment.tonemap_exposure=0.98
		if sun:
			sun.basis=Basis.looking_at(Vector3(.46,-.56,.68).normalized(),Vector3.UP)
			sun.light_color=Color("8ab8ff")
			sun.light_energy=0.72
		return
	environment.sky.sky_material=sk

func set_detail(high):
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		environment.ssao_enabled=high
		environment.ssr_enabled=high and use_ssr
		environment.volumetric_fog_enabled=high and use_vol_fog
	environment.glow_enabled=high
	var shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if high else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_tree().set_group("infected_geometry","cast_shadow",shadow)
	get_tree().set_group("infected_shadow","visible",high)
	for emitter in rain_emitters: emitter.visible=high

func rain_above(p):
	var rain=GPUParticles3D.new()
	rain.position=p+Vector3.UP*7.0
	rain.amount=820
	rain.lifetime=0.64
	rain.preprocess=0.65
	rain.visibility_aabb=AABB(Vector3(-16,-9,-16),Vector3(32,10,32))
	rain.visibility_range_end=32
	rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var emitter=ParticleProcessMaterial.new()
	emitter.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	emitter.emission_box_extents=Vector3(13.4,0.12,13.4)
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

func covered(i): return i in [1,4,6,11,13,15]
func ceiling(_i): return 5.85

func build(value):
	map_seed=value
	rng.seed=value
	night=rng.randf()<0.45
	storm=rng.randf()<0.33
	add_child(solid_body)
	atmosphere()
	rooms=shuffled([1,2,4,6,8,11,14])
	rooms.append_array(shuffled([0,3,7,12,15]))
	for i in 16: linked[i]=[]
	layout.build(self)
	for i in 16:
		var p=center(i)
		var area=(i+rooms[0])%3
		if storm and not covered(i): rain_above(p)
		for sign_x in [-1,1]:
			var drain=p+Vector3(sign_x*3.25,0.008,0)
			box(self,drain,Vector3(0.31,0.014,12.5),"10171c")
			for f in 61:
				box(self,drain+Vector3(0,0.012,0.2*(f-30)),Vector3(0.33,0.022,0.069),"3a484b")
		if covered(i):
			for side in [-3.6,3.6]:
				box(self,p+Vector3(side,5.37,0),Vector3(.32,.39,15),RUST)
				box(self,p+Vector3(side,5.15,0),Vector3(.21,.08,4.5),CYAN)
			light(p+Vector3.UP*3.6,"85eeff",1.9,7)
		for k in [-1,1]:
			var q=p+layout.courts.cover(i,k)
			var h=[1.06,1.52,2.4,2.91][(i+(2 if k>0 else 0))%4]
			box(self,q+Vector3.UP*h/2,Vector3(2.1,h,2.1),RUST if area==1 else STEEL,true)
			Dockworks.cargo(self,q,h)
			box(self,q+Vector3.UP*(h-0.18),Vector3(2.18,0.12,2.18),"ac895e")
		if i in [1,3,6,11,14]:
			# Short, oblique loading islands break up the wide aprons.
			var dir=1 if i in [1,6,14] else -1
			var base=p+Vector3(4.1,0,-4.1)*dir
			var frame=Basis(Vector3.UP,-PI/4.)
			angled(base+Vector3.UP*.58,Vector3(4.2,1.16,1.22),STEEL,frame,true)
			angled(base+Vector3.UP*1.17,Vector3(4.26,.14,1.3),RUST,frame)
			for k in range(-2,3):
				angled(base+frame.x*k*.8+Vector3.UP*.58,Vector3(.09,1.17,1.27),"c8894b",frame)
		decor(i,p,area)
	supplies(shuffled([5,10,13])[0])
	skyline()
	complete_map()

func supplies(power_room):
	# One rack per two sectors. The six rotating slots cover every long-gun family.
	var roster=[5,11,rng.randi_range(16,21),rng.randi_range(6,10),rng.randi_range(22,25),
		rng.randi_range(26,28),rng.randi_range(29,31),rng.randi_range(12,15)]
	var sites=[9,12,10,5,3,7,0,15]
	for i in 16:
		var pads=layout.courts.mounts[i]
		var side=0 if i in [0,2,4,7,9,10,13,15] else 2
		var face=pads[side]
		var f=rooms.find(i)
		var slot=sites.find(i)
		if slot>=0:
			var id=roster[slot]
			var price=750 if slot==0 else (1000 if slot==1 else 900+100*mini(16,id-5))
			Armory.mount(self,i,face,id,price)
		elif f>=0 and f<R.PERKS.size():
			station(face.p+face.normal*.89,"perk",f,R.PRICES[f],face.normal)
		var other=pads[2-side]
		var a=other.p+other.normal*1.52
		if i==power_room: station(a,"power",0,0)
		elif f in [10,11]: station(a,"bench",0,R.forge_price(0),other.normal)
	add_child(mystery)
	mystery.build(self,layout.courts.mounts[13][0])
	for i in [8,7]:
		Armory.supply(self,center(i)+Vector3(-7.65,0,3.1))
	for st in stations:
		if st.kind=="door" and power_room in st.pair and START in st.pair:
			st.price=600
			if not winter:
				st.label.text="STROM   /   600"
				st.back.text=st.label.text
			st.label.modulate=Color("71ffe2")
			st.back.modulate=Color("71ffe2")
			light(st.p+(center(START)-st.p).normalized()+Vector3.UP*2.7,"51ffc3",2.5,5)

var vapor_mesh: QuadMesh

func steam(p,width,height):
	if not vapor_mesh:
		vapor_mesh=QuadMesh.new()
		vapor_mesh.subdivide_depth=14
		var shader=ShaderMaterial.new()
		shader.shader=preload("res://vapor.gdshader")
		shader.set_shader_parameter("vapor",paint)
		shader.set_shader_parameter("smoke_tint",Color("668ab4" if night else "675862"))
		vapor_mesh.material=shader
	var emitter=MeshInstance3D.new()
	emitter.mesh=vapor_mesh
	emitter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emitter.position=p
	emitter.scale=Vector3(width,height,1.)
	emitter.custom_aabb=AABB(Vector3(-1.,-.12,-width),Vector3(3.,1.3,width*2.))
	add_child(emitter)
	rain_emitters.append(emitter)

func skyline():
	Dockworks.horizon(self)
	for i in 36:
		var a=i*TAU/36
		var q=Vector3(21,0,21)+Vector3(cos(a),0,sin(a))*rng.randf_range(162,185)
		var h=rng.randf_range(6,23)
		box(self,q+Vector3.UP*h/2,Vector3(7,h,7),"1e3542")
		if i%2==0:
			box(self,q+Vector3.UP*(h+2),Vector3(0.35,4,0.35),DARK)
			box(self,q+Vector3.UP*(h+4),Vector3(0.45,0.35,0.45),"!ff5636")
		box(self,q+Vector3.UP*h,Vector3(7.46,.32,7.46),DARK)
		box(self,q+Vector3(1.91,h+.74,1.21),Vector3(2.01,1.32,2.22),STEEL)
		for d in [Vector3.RIGHT,Vector3.BACK]:
			var normal=d*signf((Vector3(21,0,21)-q).dot(d))
			for row in 4:
				for x in 6:
					if (i*37+row*11+x*3)%7>2: continue
					var anchor=q+normal*3.51+normal.cross(Vector3.UP)*(x-2.5)*1.02
					box(self,anchor+Vector3.UP*(h-1.11-row*1.46),Vector3(.68,.56,.68)-normal.abs()*.6,"!df985d" if i%4==0 else "638a9a")

func complete_map():
	arrivals.build(self)
	bake()
	lanes.build(self)
	repath(START)

func decor(i,p,area):
	var pads=layout.courts.mounts[i]
	if not covered(i):
		var a=pads[3].p+Vector3.UP*6.2
		var b=pads[0].p+Vector3.UP*6.2
		for end in [a,b]:
			pipe(end-Vector3.UP*2.15,end+Vector3.UP*.43,.14,STEEL)
		for wire in [0,1]:
			var prev=a+Vector3.UP*wire*.27
			for j in range(1,17):
				var u=j/16.0
				var next=a.lerp(b,u)+Vector3.UP*(wire*.27-(1.4-wire*.2)*sin(PI*u))
				pipe(prev,next,.024,"151820")
				prev=next
				if j%3==0 and wire==0:
					pipe(next,next+Vector3.DOWN*.24,.04,DARK)
					pipe(next+Vector3.DOWN*.24,next+Vector3.DOWN*.35,.073,LAMP)
	if i==START:
		light(p+Vector3(-3.9,2.22,-2.62),"57ffec",3.1,5.9)
		light(p+Vector3(4,2.33,-2.72),"ff9556",3.4,6.1)
		light(p+Vector3(0,4.24,-5.7),"ff6630",5.2,6.4)
		light(p+Vector3(0,2.8,1.75),"a3d8ff",1.3,5.9)
	if area==2 and not covered(i):
		var q=pads[3].p-pads[3].normal*1.2
		pipe(q-Vector3.UP*3.75,q,.86,DARK)
		for k in 6:
			var start=q+Vector3.UP*k*2.5
			pipe(start,start+Vector3.UP*2.5,.7-k*.041,RUST if k%2==0 else "b9ac92")
			pipe(start,start+Vector3.UP*.14,.74-k*.041,DARK)
		var cap=q+Vector3.UP*15.0
		steam(cap+Vector3.UP*.22,11.,17.)
		pipe(cap,cap+Vector3.UP*.24,.92,STEEL)
		for k in 8:
			var d=Vector3.RIGHT.rotated(Vector3.UP,k*PI/4.)
			var post=cap+d*.83+Vector3.UP*.24
			pipe(post,post+Vector3.UP*.74,.036,DARK)
			pipe(post+Vector3.UP*.74,cap+d.rotated(Vector3.UP,PI/4.)*.83+Vector3.UP*.98,.032,RUST)
		pipe(cap,cap+Vector3.UP*.9,.44,DARK)
		pipe(cap+Vector3.UP*.88,cap+Vector3.UP*1.07,.42,"!ff4423")

func wall(i,j,axis,exit_only=false):
	var mid=layout.mouth(i,axis)
	var side=Vector3(axis.z,0,-axis.x)
	var wide=side.abs()
	var deep=axis.abs()
	for k in [-1,1]:
		var post=mid+side*k*2.39
		box(self,post+Vector3.UP*2.02,wide*.51+deep*.74+Vector3.UP*4.04,DARK,true)
		box(self,post+Vector3.UP*2.48,wide*.15+deep*.77+Vector3.UP*.84,LAMP)
		box(self,post+Vector3.UP*.7,wide*.57+deep*.93+Vector3.UP*1.4,STEEL)
		for v in [.5,.84,1.18]:
			box(self,post+Vector3.UP*v,wide*.58+deep*.94+Vector3.UP*.15,"d99634")
		for depth in [-1,1]:
			var rail=post+axis*depth*.394
			for s in [-1,1]:
				box(self,rail+side*s*.175+Vector3.UP*2.45,wide*.042+deep*.072+Vector3.UP*2.16,STEEL)
			for bar in 4:
				box(self,rail+Vector3.UP*(2.18+.19*bar),wide*.25+deep*.062+Vector3.UP*.026,DARK)
			for y in [1.54,3.12]:
				box(self,rail+Vector3.UP*y,wide*.51+deep*.104+Vector3.UP*.087,RUST)
	var top=ceiling(i) if covered(i) else 4.07
	for s in [-1,1]:
		var up=Vector3.UP
		var corner=mid+side*s*1.78+up*3.69
		for k in range(-2,3):
			var rib=corner+side*k*.23
			box(self,rib,wide*.086+deep*.812+up*.62,DARK)
		box(self,corner+up*.32,wide*1.27+deep*.85+up*.052,"c8894b")
		box(self,corner-up*.32,wide*1.27+deep*.85+up*.052,"c8894b")
		if not covered(i):
			var lamp=mid+side*s*2.37+up*4.07
			pipe(lamp,lamp+up*.13,.147,DARK)
			pipe(lamp+up*.13,lamp+up*.29,.108,"!ff4c29")
			pipe(lamp+up*.29,lamp+up*.35,.129,DARK)
	if i==START:
		light(mid-axis*.65+Vector3.UP*3.08,"ffac67",1.69,4.52)
	box(self,mid+Vector3.UP*(top+3.32)*.5,wide*5.22+deep*.74+Vector3.UP*(top-3.32),STEEL,true)
	box(self,mid+Vector3.UP*3.68,wide*1.84+deep*.81+Vector3.UP*.61,DARK)
	var lbl_id=text3(self,mid+Vector3.UP*3.68-axis*.42,"%02d"%(i+1),"ffbc78",.011)
	lbl_id.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	lbl_id.rotation.y=atan2(-axis.x,-axis.z)
	if exit_only: return
	if (i==8 and j==9) or (i!=START and j!=START and rng.randf()<0.42):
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
	for s in [-1,1]:
		var inner=side*s*1.91
		for h in [1.01,2.71]:
			box(gate,inner+Vector3.UP*h,wide*.35+deep*.46+Vector3.UP*.29,DARK)
			box(gate,inner+Vector3.UP*h,wide*.23+deep*.48+Vector3.UP*.046,"697675")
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

func station(p,kind,id,cost,normal=Vector3.BACK):
	if kind=="bench":
		var press=preload("res://forge.gd").new()
		add_child(press)
		var sign=press.build(self,p,normal)
		stations.append({"p":p,"kind":kind,"id":id,"price":cost,"label":sign,"machine":press,"normal":normal})
		return
	if kind=="perk":
		var machine=preload("res://dispenser.gd").new()
		add_child(machine)
		var status=machine.build(self,p,id,cost,normal)
		stations.append({"p":p,"kind":kind,"id":id,"price":cost,"label":status,"machine":machine})
		return
	assert(kind=="power")
	var txt="STROM"
	var color="!ff6843"
	var b=Basis(Vector3.UP,atan2(normal.x,normal.z))
	angled(p+b*Vector3.UP*0.65,Vector3(1.43,1.3,0.65),DARK,b,true)
	solid_body.get_child(-1).set_meta("ping",["station","Strom"])
	angled(p+b*Vector3.UP*0.21,Vector3(1.56,0.42,0.74),STEEL,b)
	angled(p+b*Vector3.UP*1.21,Vector3(1.49,0.075,0.71),color,b)
	angled(p+b*Vector3.UP*0.78,Vector3(0.9,0.38,0.68),STEEL,b)
	for s in [-1,1]:
		angled(p+b*Vector3(s*0.61,0.83,0),Vector3(0.063,0.77,0.71),"5c727c",b)
		angled(p+b*Vector3(s*0.61,0.82,0),Vector3(0.025,0.52,0.73),color,b)
	for v in 5:
		angled(p+b*Vector3(0,0.56+0.074*v,0),Vector3(0.86,0.04,0.72),DARK,b)
	angled(p+b*Vector3.UP*1.49,Vector3(1.2,0.36,0.53),STEEL,b)
	angled(p+b*Vector3.UP*1.51,Vector3(0.42,0.16,0.55),color,b)
	var lbl=text3(self,p+Vector3.UP*2.04,txt,color.substr(1),0.0061)
	power_station={"p":p,"kind":kind,"id":id,"price":cost,"label":lbl}
	stations.append(power_station)
	if kind=="power": light(p+b*Vector3(0,2.2,0.35),color.substr(1),2.1,5.5)

func unlock(st):
	lanes.open_gate(st.pair)
	var a=st.pair[0]
	var b=st.pair[1]
	linked[a].append(b)
	linked[b].append(a)
	stations.erase(st)
	gates.erase(Vector2i(a,b))
	st.node.collision_layer=0
	var tw=create_tween()
	if st.get("shutter",false):
		tw.set_parallel(true)
		tw.tween_property(st.node,"scale:y",0.04,0.45)
		tw.tween_property(st.node,"position:y",st.node.position.y+2.98,0.45)
	else:
		tw.tween_property(st.node,"position:y",st.node.position.y-5.7 if winter else -3.9,0.45)
	tw.finished.connect(st.node.queue_free)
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

func refresh_machines(perks,perk_tiers={},high_voltage=false):
	for st in stations:
		if st.kind=="perk":
			var tier=int(perk_tiers.get(st.id,1 if st.id in perks else 0))
			st.machine.refresh(power,st.id in perks,tier,high_voltage)
