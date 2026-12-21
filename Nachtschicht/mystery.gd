extends Node3D
const H=preload("res://workshop.gd")
const R=preload("res://rules.gd")
const Guns=preload("res://firearms.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const V=H.VERTICAL
const OAK="764528"
const DARK="141c20"
const IRON="364147"
const BRASS="c18a41"
const COPPER="9c532f"
const FIRE="ffb64a"
const AURA="54e2fc"
const PRICE=950
const DURATION=2.16
const OFFER=12.
const CLOSE=.53
enum {IDLE, ROLLING, READY, CLOSING}
var phase=IDLE
var age=0.
var lid=Node3D.new()
var stage=Node3D.new()
var offer=-1
var quality=0
var candidate=-1
var label
var instruction
var countdown
var lamp=OmniLight3D.new()
var rays
var sparks
var preview
var sequence=[]
var loadouts={}
var random=RandomNumberGenerator.new()
var key_name=""
var readout=-1

func sunburst(m,o,r,b):
	m.cyl(o,r,.044,DARK,H.STEEL,b,48,.007)
	m.ring(o+b.z*.021,r*.982,r*.881,.025,BRASS,H.BRASS,b,56)
	m.ring(o+b.z*.03,r*.852,r*.828,.009,AURA,H.LIGHT,b,48)
	m.ring(o+b.z*.024,r*.68,r*.642,.02,BRASS,H.BRASS,b,48)
	for j in 24:
		var frame=b*Basis(Z,j*TAU/24.)
		var mark=o+frame.y*r*.747+b.z*.03
		m.box(mark,Vector3(.009,r*(.14 if j%3==0 else .068),.012),FIRE if j%3==0 else BRASS,H.BRASS,0.,frame)
	m.cyl(o+b.z*.031,r*.619,.013,"183d45",H.ENAMEL,b,40,.002)

func carcass(m):
	m.box(Vector3(0,.451,0),Vector3(2.237,.724,.958),DARK,H.RUBBER,.061,I,.018)
	for j in 5:
		var y=.213+.139*j
		m.box(Vector3(0,y,0),Vector3(2.263,.132,.985),OAK if j%2 else "6c3e22",H.WOOD,.012,I,.008)
	for y in [.115,.861]:
		m.box(Vector3(0,y,0),Vector3(2.366,.122,1.057),IRON,H.STEEL,.036,I,.014)
		for s in [-1,1]:
			m.box(Vector3(0,y+s*.049,0),Vector3(2.375,.014,1.064),BRASS,H.BRASS,.004,I,.003)
	for s in [-1,1]:
		var f=Basis(U,s*PI/2.)
		for k in [-1,1]:
			m.box(Vector3(s*1.019,.063,k*.365),Vector3(.292,.126,.284),DARK,H.RUBBER,.028,I,.012)
			m.box(Vector3(s*1.096,.494,k*.447),Vector3(.159,.773,.169),IRON,H.STEEL,.022,I,.01)
		for x in [.742,1.108]:
			var q=X*s*x
			m.box(q+U*.493,Vector3(.125,.757,1.039),DARK,H.STEEL,.014,I,.009)
			for k in [-1,1]:
				m.box(q+U*.49+X*k*.048,Vector3(.011,.745,1.046),BRASS,H.BRASS)
			for y in [.2,.314,.605,.765]: m.screw(q+Vector3(0,y,.533),.024,I,BRASS)
		for y in [.28,.703]:
			var point=Vector3(s*1.138,y,0)
			m.box(point,Vector3(.731,.047,.049),BRASS,H.BRASS,.01,f,.006)
		for k in [-1,1]:
			var q=Vector3(1.158*s,.559,k*.205)
			m.box(q,Vector3(.14,.155,.069),IRON,H.STEEL,.024,f,.005)
			m.cyl(q+f.z*.043,.048,.077,BRASS,H.BRASS,f,20,.003)
			m.rod(q+f.z*.068,q+f.z*.122-U*.138,.025,IRON)
		m.rod(Vector3(s*1.28,.421,-.22),Vector3(s*1.28,.421,.22),.036,DARK,H.RUBBER,18)
		for j in 3:
			for dir in [-1,1]:
				var p=Vector3(s*(.384+.086*j),.685,.513)
				m.box(p+U*dir*.042,Vector3(.114,.022,.021),BRASS,H.BRASS,.006,Basis(Z,-s*dir*.74),.004)
		var pin=Vector3(.914*s,.808,.53)
		m.box(pin,Vector3(.168,.289,.083),BRASS,H.BRASS,.026,I,.012)
		m.box(pin+Z*.044,Vector3(.113,.195,.057),DARK,H.STEEL,.011,I,.008)
		m.box(pin+Z*.069,Vector3(.068,.091,.028),COPPER,H.BRASS,.008,I,.006)
		m.cyl(pin+Z*.091,.02,.018,FIRE,H.LIGHT)
		m.cyl(pin-U*.084+Z*.059,.026,.172,BRASS,H.BRASS,H.SIDE,20,.002)
	var badge=Vector3(0,.704,.546)
	sunburst(m,badge,.257,I)
	var plate=Vector3(0,.298,.525)
	m.box(plate,Vector3(1.343,.286,.068),BRASS,H.BRASS,.043,I,.009,7)
	m.box(plate+Z*.037,Vector3(1.299,.251,.024),DARK,H.ENAMEL,.029,I,.005)
	for k in [-1,1]: m.screw(plate+Vector3(k*.602,0,.052),.016,I,BRASS)
	m.box(Vector3(0,.933,0),Vector3(2.278,.031,.978),AURA,H.LIGHT,.011)
	m.box(Vector3(0,.951,0),Vector3(2.164,.013,.88),"247d94",H.GLASS,.004)
	for k in range(-2,3):
		m.ring(Vector3(k*.39,.961,0),.168,.156,.016,AURA,H.LIGHT,V,28)

func cover(m):
	m.box(Vector3(0,.109,.502),Vector3(2.326,.188,1.041),IRON,H.STEEL,.036,I,.01)
	for k in 6:
		m.box(Vector3(0,.187,.085+.167*k),Vector3(2.265,.082,.162),OAK if k%2 else "844424",H.WOOD,.011,I,.006)
	for k in 2:
		var z=1.008*k
		m.box(Vector3(0,.057,z),Vector3(2.364,.086,.076),BRASS,H.BRASS,.019,I,.007)
	for s in [-1,1]:
		var hinge=Vector3(.762*s,.0,.004)
		m.cyl(hinge,.082,.267,DARK,H.STEEL,H.SIDE,24,.008)
		for x in [-1,1]: m.cyl(hinge+X*.106*x,.086,.037,BRASS,H.BRASS,H.SIDE,22,.006)
		for x in [.742,1.108]:
			m.box(Vector3(s*x,.154,.502),Vector3(.126,.207,1.072),IRON,H.STEEL,.013,I,.008)
			for k in [-1,1]: m.box(Vector3(s*x+.047*k,.253,.509),Vector3(.012,.017,1.055),BRASS,H.BRASS)
			for j in 5: m.screw(Vector3(x*s,.259,.07+.22*j),.018,V,BRASS)
			m.screw(Vector3(s*x,.159,1.042),.023,I,BRASS)
		m.box(Vector3(s*.911,.137,1.037),Vector3(.143,.148,.053),BRASS,H.BRASS,.016,I,.006)
		m.box(Vector3(s*.926,.0,.529),Vector3(.242,.03,.786),BRASS,H.BRASS,.014)
		for j in 8:
			m.box(Vector3(s*.926,-.018,.198+.092*j),Vector3(.179,.032,.039),DARK,H.STEEL,.006)
	for j in 3:
		sunburst(m,Vector3((j-1)*.471,.245,.502),.223 if j==1 else .166,V)
	# Upholstered lining on the inside of the lid.
	m.box(Vector3(0,.0,.491),Vector3(1.54,.034,.89),"173338",H.CLOTH,.008)
	for s in [-1,1]:
		for i in 4:
			var size=.694-.114*i
			m.box(Vector3(s*.548,-.02,.52),Vector3(size,.012,.014),BRASS,H.BRASS,0.,Basis(U,s*(.42+.2*i)))
	m.ring(Vector3(0,-.021,.524),.381,.366,.022,BRASS,H.BRASS,V,64)
	m.ring(Vector3(0,-.026,.524),.335,.33,.02,AURA,H.LIGHT,V,64)
	for j in 12:
		var b=Basis(U,TAU*j/12)
		m.box(Vector3(0,-.029,.524)+b.z*.25,Vector3(.014,.019,.101),BRASS,H.BRASS,0.,b)

func illusion():
	rays=MeshInstance3D.new()
	var sheet=QuadMesh.new()
	sheet.size=Vector2(2.23,2.7)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://aurora.gdshader")
	mat.set_shader_parameter("pattern",H.pattern)
	sheet.material=mat
	rays.mesh=sheet
	rays.position=Vector3(0,2.303,-.225)
	rays.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rays)
	sparks=GPUParticles3D.new()
	sparks.position=U*.99
	sparks.amount=55
	sparks.lifetime=1.77
	var emit=ParticleProcessMaterial.new()
	emit.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	emit.emission_box_extents=Vector3(.992,.01,.329)
	emit.direction=U
	emit.gravity=U*.11
	emit.initial_velocity_min=.32
	emit.initial_velocity_max=1.18
	emit.spread=15
	emit.scale_min=.51
	emit.scale_max=1.26
	var spark=QuadMesh.new()
	spark.size=Vector2(.013,.029)
	var light=StandardMaterial3D.new()
	light.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	light.albedo_color=Color(1.7,1.31,.45)
	spark.material=light
	sparks.process_material=emit
	sparks.draw_pass_1=spark
	sparks.emitting=false
	sparks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks)
	lamp.position=Vector3(0,1.282,.39)
	lamp.light_color=Color(AURA)
	lamp.omni_range=4.75
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=22
	lamp.distance_fade_length=6
	add_child(lamp)

func build(y,face):
	position=face.p+face.normal*1.52
	rotation.y=atan2(face.normal.x,face.normal.z)
	random.seed=y.map_seed+4159
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(2.455,1.18,1.144)
	shape.set_meta("ping",["station","Mystery Box"])
	shape.transform=transform*Transform3D(I,U*.59)
	y.solid_body.add_child(shape)
	var m=H.new()
	if not H.cache.has("arc case"): carcass(m)
	m.attach(self,"arc case")
	lid.position=Vector3(0,.944,-.502)
	add_child(lid)
	var top=H.new()
	if not H.cache.has("arc lid"): cover(top)
	top.attach(lid,"arc lid")
	for j in 3:
		H.lettering(lid,Vector3((j-1)*.471,.294,.502),"?","ffe6a5",.00367 if j==1 else .00265,"script",V)
	countdown=H.lettering(self,Vector3(0,.71,.594),"?","ffe9ac",.00421,"script")
	label=H.lettering(self,Vector3(0,.349,.58),"MYSTERY BOX","ffe0a6",.00147,"display")
	instruction=H.lettering(self,Vector3(0,.237,.58),str(PRICE)+" P","96ffef",.00127,"mono")
	add_child(stage)
	illusion()
	pose(0.)
	y.stations.append({"p":position,"kind":"mystery","id":0,"price":PRICE,"label":label,"box":self,"normal":face.normal})

func pose(open):
	lid.rotation.x=-1.795*open
	rays.visible=open>.03
	rays.scale.y=maxf(.01,open)
	rays.position.y=.953+1.35*open
	sparks.emitting=open>.65
	lamp.light_energy=.36+open*(1.9+.32*cos(age*8.))

func start(weapons,stations,key,wave=1):
	if phase!=IDLE: return false
	var pool=[]
	for id in range(5,32): pool.append(id)
	for g in weapons: pool.erase(g.id)
	for st in stations:
		if st.kind=="gun": pool.erase(st.id)
	if pool.is_empty(): return false
	sequence.clear()
	for i in mini(9,pool.size()):
		sequence.append(pool.pop_at(random.randi_range(0,pool.size()-1)))
	offer=sequence.back()
	quality=R.Augments.roll(random.randi_range(0,99),5+mini(6,floori(wave/5.)))
	age=0.
	phase=ROLLING
	key_name=key
	instruction.text=""
	label.text="MYSTERY BOX"
	instruction.text="•  •  •"
	return true

func show_gun(id):
	if id==candidate: return
	if preview: preview.free()
	candidate=id
	var gun=R.gun(id,loadouts.get(id,{}))
	preview=Guns.model(stage,gun,true)
	var b=Guns.bounds_z(gun)
	var total=maxf(.32,b.y-b.x)
	var scale_factor=1.61/total
	preview.scale=Vector3.ONE*scale_factor
	preview.rotation.y=PI/2
	preview.position.x=-(b.x+b.y)*.5*scale_factor

func close():
	if preview: preview.free()
	preview=null
	stage.visible=false
	candidate=-1
	offer=-1
	phase=CLOSING
	age=0.
	label.text="MYSTERY BOX"
	countdown.text="?"
	countdown.pixel_size=.00421
	instruction.text=""

func advance(dt,audio,key):
	if phase==IDLE: return
	age+=dt
	if phase==ROLLING:
		pose(smoothstep(0.,.48,age))
		if age<.38: return
		var t=clampf((age-.38)/(DURATION-.38),0.,1.)
		var i=mini(sequence.size()-1,int((1.-pow(1.-t,1.44))*sequence.size()))
		if candidate!=sequence[i]:
			show_gun(sequence[i])
			audio.play_sfx("box_tick",.86+i*.055)
		stage.visible=true
		stage.position=Vector3(0,.99+1.037*smoothstep(.35,1.14,age),.151)
		stage.rotation=Vector3(.12,.28*sin(5.*age),.07*cos(9.*age))
		if age<DURATION: return
		phase=READY
		age=0.
		readout=-1
		label.text=R.NAMES[offer].to_upper()
		audio.play_sfx("reward",.86)
	if phase==READY:
		pose(1.)
		stage.position=Vector3(0,2.028+.035*sin(age*2.65),.15)
		stage.rotation=Vector3(.125,.22*sin(1.63*age),-.036)
		var seconds=ceili(OFFER-age)
		if seconds!=readout or key!=key_name:
			key_name=key
			readout=seconds
			countdown.text=str(seconds)
			countdown.pixel_size=.00268 if seconds>=10 else .00341
			instruction.text="["+key+"]  NEHMEN  ·  "+R.Augments.NAMES[quality].to_upper()
			instruction.pixel_size=minf(.00123,.957/instruction.font.get_string_size(instruction.text,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x)
		if age>=OFFER: close()
	elif phase==CLOSING:
		pose(1.-smoothstep(.0,CLOSE,age))
		if age>=CLOSE:
			instruction.text=str(PRICE)+" P"
			instruction.pixel_size=.00127
			phase=IDLE
			audio.play_sfx("hatch",.8)
