extends Node3D
const R=preload("res://rules.gd")
const H=preload("res://workshop.gd")
const ENAMEL=["ba3824","087760","d88b21","186099","a31d42","673ba0","8e155c"]
const GLOW=["ff7838","39f6bb","ffcf52","58d5ff","ff5368","d69cff","ff5ce6"]
const EFFECT=["Schneller ziehen","Schneller nachladen","30 % kürzere Abklingzeit","Schneller heilen","+65 Leben","Einmal aufstehen","Nachlade-Schock & Element"]
const CREAM="f1d59d"
const CHROME="c3cdd0"
const GOLD="d19243"
const INK="10181e"
const UP=Vector3.UP
const X=Vector3.RIGHT
const FACE=Vector3.BACK
const FRONT=Basis.IDENTITY
# Shared by the dispenser's neon crest and the player's perk badges.
const SYMBOLS=[
	[[-.15,.095,-.055,0.,-.15,-.095],[.0,.095,.095,0.,.0,-.095]],
	[[-.13,-.053,-.14,.017,-.114,.09,-.049,.135,.021,.143,.094,.108,.139,.032],[.161,.115,.139,.025,.048,.057],[-.077,-.103,.081,-.103]],
	[[.069,.161,-.091,.002,.013,.002,-.067,-.152,.107,.041,-.00,.041,.069,.161]],
	[[-.176,.0,-.101,.0,-.047,.118,.023,-.113,.086,.0,.175,.0]],
	[[0.,.125,0.,-.125],[-.125,0.,.125,0.]],
	[[-.144,-.027,-.123,.062,-.06,.127,0.,.141,.064,.125,.116,.067,.145,-.027],[0.,-.137,0.,.06],[-.055,.0,0.,.06,.055,.0]],
	[[0.,.132,.076,0.,0.,-.132,-.076,0.,0.,.132],[-.155,0.,-.095,0.],[.095,0.,.155,0.],[-.122,.122,-.066,.066],[.066,-.066,.122,-.122],[-.122,-.122,-.066,-.066],[.066,.066,.122,.122]]
]
const V=H.VERTICAL
var index
var status
var bulb
var lamp
var bottle
var skin
var film=ShaderMaterial.new()
var variant_c=false
var powered=false
var owned=false
var c
var glow

func crest(m,p):
	# A fluted bezel and a neon symbol mounted above the light box.
	m.cyl(p,.304,.14,INK,H.STEEL,FRONT,48,.012)
	m.ring(p+FACE*.054,.308,.267,.076,CHROME,H.CHROME,FRONT,56)
	m.ring(p+FACE*.094,.274,.25,.016,GOLD,H.BRASS,FRONT,56)
	m.cyl(p+FACE*.079,.251,.032,c,H.ENAMEL,FRONT,56)
	m.ring(p+FACE*.099,.242,.233,.008,glow,H.SWITCH,FRONT,56)
	for k in 36:
		var b=Basis(FACE,k*TAU/36.)
		m.box(p+b.y*.304+FACE*.033,Vector3(.026,.018,.079),GOLD,H.BRASS,.006,b,.003)
	for line in SYMBOLS[index]:
		var radius=.035 if index==4 else .016
		for k in range(0,line.size(),2):
			var a=p+Vector3(line[k],line[k+1],.133)
			m.cyl(a,radius,.022,"ffe7a4",H.SWITCH,FRONT,12)
			if k>0:
				var b=p+Vector3(line[k-2],line[k-1],.133)
				m.rod(a,b,radius,"ffe7a4",H.SWITCH)
	for side in [-1,1]:
		for i in 3:
			var width=.359-.058*i
			var q=p+Vector3(side*(width*.5+.246),-.043-i*.055,.006)
			m.box(q,Vector3(width,.042,.062),CHROME,H.CHROME,.017,FRONT,.006)
			m.box(q+FACE*.032,Vector3(width-.024,.01,.004),glow,H.SWITCH,.004)
	if index==6:
		# Twin brass-and-plasma Tesla coil finials crowning the Funkenschlag dispenser!
		for side in [-1,1]:
			var base=p+Vector3(side*.46,-.01,-.18)
			m.cyl(base+UP*.09,.042,.18,INK,H.STEEL,V,16)
			for ring_i in 3:
				m.ring(base+UP*(.07+ring_i*.055),.072,.048,.014,"68f0ff" if ring_i==1 else GOLD,H.SWITCH if ring_i==1 else H.BRASS,V,20)
			m.cyl(base+UP*.22,.056,.052,CHROME,H.CHROME,V,16,.02)
		var top_coil=p+UP*.31
		m.cyl(top_coil+UP*.07,.048,.14,INK,H.STEEL,V,18)
		m.ring(top_coil+UP*.10,.095,.068,.018,"68f0ff",H.SWITCH,V,24)
		m.cyl(top_coil+UP*.18,.068,.064,GOLD,H.BRASS,V,20,.028)

func soda(m,p):
	# Slender returnable bottles with a shoulder, neck seal, crimped cap and enamel label.
	m.turned(p,V,[[.307,.022],[.293,.026],[.274,.022],[.239,.026],[.219,.032],
		[.201,.047],[.189,.051,.37],[.173,.052],[.14,.05],[.069,.049],[.04,.053],[.014,.054],[.004,.05,.35],[0.,.043]],c,H.GLASS,24)
	m.cyl(p+UP*.11,.0506,.086,CREAM,H.PAINT,V,24)
	m.cyl(p+UP*.109,.051,.062,c,H.ENAMEL,V,24)
	for h in [.024,.035,.16,.17,.265]: m.ring(p+UP*h,.054 if h<.2 else .028,.022,.004,glow,H.GLASS,V,20)
	m.cyl(p+UP*.304,.027,.02,GOLD,H.BRASS,V,20,.003)
	for j in 10:
		var b=Basis(UP,j*TAU/10.)
		m.box(p+UP*.298+b.z*.026,Vector3(.005,.012,.005),CREAM,H.BRASS,0.,b)
	m.cyl(p+Vector3(0,.11,.049),.023,.008,CREAM,H.PAINT,FRONT,16)
	m.box(p+Vector3(0,.11,.054),Vector3(.02,.02,.004),c,H.ENAMEL,.002,Basis(FACE,PI*.25))
	m.cyl(p+UP*.251,.026,.014,CREAM,H.PAINT,V,20)

func housing(m):
	m.box(Vector3(0,.116,0),Vector3(1.48,.232,.931),INK,H.RUBBER,.061,FRONT,.04)
	m.box(Vector3(0,1.235,0),Vector3(1.495,2.214,.909),c,H.ENAMEL,.212,FRONT,.059,10)
	m.box(Vector3(0,1.23,.43),Vector3(1.428,2.122,.095),CHROME,H.CHROME,.198,FRONT,.015,8)
	m.box(Vector3(0,1.23,.48),Vector3(1.392,2.09,.053),c,H.ENAMEL,.18,FRONT,.016,8)
	for s in [-1,1]:
		var b=Basis(UP,s*PI*.5)
		var seal=Vector3(s*.751,1.371,-.009)
		m.cyl(seal,.275,.02,CREAM,H.PAINT,b,32)
		m.cyl(seal+b.z*.011,.25,.008,c,H.ENAMEL,b,32)
		for j in range(3):
			m.box(seal-UP*(.384+.062*j),Vector3(.658-.113*j,.027,.017),CREAM,H.PAINT,.01,b)
		for j in range(6):
			var at=Vector3(.751*s,.38+.052*j,-.045)
			m.box(at,Vector3(.551,.035,.012),INK,H.RUBBER,.01,b)
			m.box(at+UP*.018,Vector3(.561,.018,.033),CHROME,H.CHROME,.007,b)
		for z in [-.349,.368]:
			m.box(Vector3(.747*s,1.181,z),Vector3(.035,1.804,.03),CHROME,H.CHROME,.013,b,.004)
		for x in [.65,.687]:
			m.box(Vector3(s*x,1.179,.507),Vector3(.011,1.504,.014),CREAM if x<.67 else GOLD,H.BRASS,.004)
		for j in 4:
			m.box(Vector3(s*.53,.45-.048*j,.512),Vector3(.15-j*.018,.016,.018),CHROME,H.CHROME,.007)
	for j in 2:
		m.box(Vector3(0,.098+j*.06,.469),Vector3(1.372,.031,.023),CHROME,H.CHROME,.011,FRONT,.003)
	# Ribbed amber glass sign with a curved chrome lip.
	var p=Vector3(0,1.943,.509)
	m.box(p,Vector3(1.352,.503,.092),INK,H.RUBBER,.135,FRONT,.016,8)
	m.box(p+FACE*.039,Vector3(1.326,.483,.063),CHROME,H.CHROME,.127,FRONT,.011,8)
	m.box(p+FACE*.068,Vector3(1.27,.42,.032),CREAM,H.SWITCH,.113,FRONT,.007,8)
	for side in [-1,1]:
		m.box(p+Vector3(side*.282,-.045,.086),Vector3(.492,.004,.002),c,H.PAINT)
		m.box(p+Vector3(side*.047,-.045,.087),Vector3(.015,.015,.003),c,H.PAINT,0.,Basis(FACE,PI*.25))
	m.box(p+Vector3(0,-.045,.088),Vector3(.023,.023,.003),c,H.PAINT,0.,Basis(FACE,PI*.25))
	crest(m,Vector3(0,2.465,.49))

func display_case(m):
	var q=Vector3(-.193,1.17,.515)
	m.box(q,Vector3(.847,.962,.055),CHROME,H.CHROME,.091,FRONT,.012,7)
	m.box(q+FACE*.028,Vector3(.792,.906,.026),INK,H.RUBBER,.073,FRONT,.005,7)
	m.box(q+FACE*.042,Vector3(.745,.86,.009),"142124",H.STEEL,.05)
	for j in 13:
		m.box(q+Vector3(.055*(j-6),0,.049),Vector3(.019,.758,.008),"30484c",H.STEEL,.004)
	for k in 2:
		var h=.801+.394*k
		m.box(Vector3(-.193,h,.63),Vector3(.756,.037,.164),CHROME,H.CHROME,.011,FRONT,.005)
		m.box(Vector3(-.193,h-.017,.712),Vector3(.696,.009,.006),glow,H.SWITCH,.004)
		for n in 4: soda(m,Vector3(-.455+n*.175,h+.022,.627))
		m.rod(Vector3(-.568,h+.083,.688),Vector3(.185,h+.083,.688),.009,GOLD,H.BRASS,12)
		m.box(Vector3(-.193,h+.365,.601),Vector3(.645,.014,.025),glow,H.SWITCH,.004)
	for j in [-1,1]:
		var pos=q+X*.393*j+FACE*.12
		m.box(pos,Vector3(.052,.873,.173),CHROME,H.CHROME,.024,FRONT,.01)
		m.box(pos+FACE*.091,Vector3(.018,.773,.016),c,H.ENAMEL,.008)
		m.box(q+UP*.432*j+FACE*.12,Vector3(.82,.05,.176),CHROME,H.CHROME,.017,FRONT,.008)
		for side in [-1,1]: m.screw(pos+Vector3(0,.41*side,.091),.012,FRONT,GOLD)

func window_glass():
	var q=Vector3(-.193,1.17,.515)
	var window=MeshInstance3D.new()
	var glass=QuadMesh.new()
	glass.size=Vector2(.748,.82)
	film.shader=preload("res://cabinet.gdshader")
	film.set_shader_parameter("grain",H.pattern)
	glass.material=film
	window.mesh=glass
	window.position=q+FACE*.201
	window.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(window)

func controls(m):
	var q=Vector3(.426,1.161,.528)
	m.box(q,Vector3(.361,.919,.061),CHROME,H.CHROME,.137,FRONT,.013,8)
	m.box(q+FACE*.029,Vector3(.318,.858,.057),INK,H.ENAMEL,.126,FRONT,.012,8)
	var coin=q+Vector3(0,.266,.067)
	m.ring(coin,.106,.091,.029,GOLD,H.BRASS,FRONT,36)
	m.cyl(coin,.09,.036,CHROME,H.CHROME,FRONT,40,.008)
	m.box(coin+FACE*.016,Vector3(.029,.116,.017),INK,H.RUBBER,.014)
	for s in [-1,1]:
		m.screw(coin+Vector3(s*.056,0,.019),.009)
		m.box(q+Vector3(.13*s,.003,.06),Vector3(.011,.269,.006),GOLD,H.BRASS,.005)
	var button=q+Vector3(0,-.045,.074)
	m.cyl(button,.115,.056,GOLD,H.BRASS,FRONT,40,.009)
	m.ring(button+FACE*.032,.097,.077,.022,CHROME,H.CHROME,FRONT,40)
	m.cyl(button+FACE*.036,.079,.023,INK,H.RUBBER,FRONT,40)
	var key=H.new()
	key.cyl(Vector3.ZERO,.068,.04,glow,H.SWITCH,FRONT,40,.012)
	bulb=key.attach(self,"button"+str(index),true)
	bulb.position=button+FACE*.057
	for j in 4:
		m.box(q+Vector3(0,-.33+.032*j,.062),Vector3(.121+.029*j,.015,.013),CHROME,H.CHROME,.006)
	# Recessed, dark collection tray. The next bottle rolls onto the lip.
	var slot=Vector3(0,.449,.533)
	m.box(slot,Vector3(.846,.33,.079),CHROME,H.CHROME,.108,FRONT,.013,7)
	m.box(slot+FACE*.046,Vector3(.793,.272,.056),INK,H.RUBBER,.083,FRONT,.012,7)
	m.box(slot+Vector3(0,-.124,.142),Vector3(.808,.047,.261),CHROME,H.CHROME,.022,FRONT,.008)
	m.box(slot+Vector3(0,-.101,.258),Vector3(.778,.039,.037),c,H.ENAMEL,.015,FRONT,.006)
	for k in 16:
		m.box(slot+Vector3((k-7.5)*.043,-.099,.158),Vector3(.018,.006,.118),INK,H.RUBBER,.002)
	for j in [-1,1]:
		m.screw(slot+Vector3(j*.389,0,.041),.015,FRONT,GOLD)

func build(y,p,id,value,normal):
	index=id
	position=p
	rotation.y=atan2(normal.x,normal.z)
	c=ENAMEL[id]
	glow=GLOW[id]
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(1.49,2.38,1.13)
	shape.set_meta("ping",["station",R.PERKS[id]])
	shape.transform=transform*Transform3D(FRONT,Vector3(0,1.19,.114))
	y.solid_body.add_child(shape)
	var m=H.new()
	var key="dispenser"+str(id)
	if not H.cache.has(key):
		housing(m)
		display_case(m)
	window_glass()
	controls(m)
	skin=m.attach(self,key)
	for side in [-1,1]:
		H.lettering(self,Vector3(side*.768,1.368,-.009),"Nº %02d"%(index+1),"ffdfa8",.00147,"script",Basis(UP,side*PI*.5))
	var title=H.lettering(self,Vector3(0,1.999,.598),R.PERKS[id],"401c17",.0022,"script")
	title.pixel_size=minf(.0022,1.143/title.font.get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x)
	var effect=H.lettering(self,Vector3(0,1.827,.598),EFFECT[id],"3d2c20",.00118)
	effect.pixel_size=minf(.00118,1.10/maxf(1.,effect.font.get_string_size(effect.text,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x))
	H.lettering(self,Vector3(.426,1.271,.594),str(value)+" P","ffdfa2",.000833,"mono")
	H.lettering(self,Vector3(.426,.969,.594),"0,33 L","ffe1b3",.00075,"mono")
	status=H.lettering(self,Vector3(0,.472,.615),"",glow,.00131,"mono")
	var drink=H.new()
	if not H.cache.has("drink"+str(id)): soda(drink,Vector3.ZERO)
	bottle=drink.attach(self,"drink"+str(id))
	bottle.rotation.z=PI*.5
	bottle.visible=false
	lamp=OmniLight3D.new()
	lamp.light_color=Color(glow)
	lamp.position=Vector3(-.2,1.34,1.075)
	lamp.omni_range=3.12
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=12
	lamp.distance_fade_length=6
	add_child(lamp)
	refresh(false,false)
	return status

func use_variant_c():
	# Power and button brightness belong to this dispenser alone, including
	# on OpenGL where both meshes may already have their own legacy overrides.
	var finish=preload("res://material_library.gd").material()
	skin.material_override=finish.duplicate()
	bulb.material_override=finish.duplicate()
	bottle.material_override=finish
	film.set_shader_parameter("clean",true)
	variant_c=true
	refresh(powered,owned)

func refresh(has_power,active,tier=0,overloaded=false):
	powered=has_power
	owned=active
	var eff_tier=tier if tier>0 else (1 if active else 0)
	var can_up=powered and overloaded and active and eff_tier<3
	var display_power=(1.42 if overloaded else .74) if powered else .025
	var button_power=(1.55 if overloaded else 1.3) if (powered and (not owned or can_up)) else .04
	if variant_c:
		skin.material_override.set_shader_parameter("switch_power",display_power)
		bulb.material_override.set_shader_parameter("switch_power",button_power)
	else:
		skin.set_instance_shader_parameter("current",display_power)
		bulb.set_instance_shader_parameter("current",button_power)
	lamp.light_energy=(1.65 if overloaded else .78) if powered else 0.
	lamp.omni_range=4.6 if (powered and overloaded) else 3.12
	if not powered:
		status.text="KEIN STROM"
	elif eff_tier>=3:
		status.text="ÜBERLADEN III"
	elif can_up:
		status.text="UPGRADE %s · %d P"%[["","II","III"][eff_tier],R.PERK_UPGRADE_PRICES[eff_tier]]
	elif owned:
		status.text="AKTIV"
	else:
		status.text="BEREIT"
	status.modulate=Color(glow if powered else "cc9467")

func dispense(tier=1,overloaded=false):
	refresh(true,true,tier,overloaded)
	bottle.visible=true
	bottle.position=Vector3(.153,.525,.622)
	var tween=create_tween()
	tween.tween_property(bulb,"position:z",bulb.position.z-.026,.078)
	tween.tween_property(bulb,"position:z",bulb.position.z,.116)
	tween.parallel().tween_property(bottle,"position",Vector3(.153,.403,.715),.192).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.tween_property(bottle,"position:z",.749,.18)
	tween.tween_interval(.47)
	tween.tween_property(bottle,"scale",Vector3.ONE*.01,.16)
	tween.tween_callback(func():
		bottle.visible=false
		bottle.scale=Vector3.ONE)
