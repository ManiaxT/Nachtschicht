extends Node3D
const H=preload("res://workshop.gd")
const R=preload("res://rules.gd")
const D="101825"
const PANEL="163643"
const BRASS="d19751"
const EDGE="ffdb94"
const I=Basis.IDENTITY
const V=H.VERTICAL
const Z=Vector3.BACK
var shell
var rotor
var lamp=OmniLight3D.new()
var readout=[]
var charge=[]
var spin
var powered_state=false
var flash_time=0.0

func cabinet(m):
	# A naval induction press with ribbed copper columns and a recessed display.
	m.box(Vector3(0,.10,0),Vector3(2.06,.20,1.08),D,H.STEEL,.075,I,.03)
	m.box(Vector3(0,1.05,0),Vector3(1.81,1.96,.79),PANEL,H.ENAMEL,.18,I,.045)
	m.box(Vector3(0,.56,.41),Vector3(1.57,.79,.153),BRASS,H.BRASS,.087,I,.018)
	m.box(Vector3(0,.56,.44),Vector3(1.50,.73,.147),D,H.STEEL,.063,I,.017)
	for i in 9:
		m.box(Vector3(0,.33+.053*i,.525),Vector3(1.32,.027,.063),"49545b",H.STEEL,.01)
	for x in [-.54,0.,.54]:
		m.box(Vector3(x,.54,.56),Vector3(.028,.56,.039),BRASS,H.BRASS,.009)
	for y in [.18,.87,1.,2.01]:
		m.box(Vector3(0,y,0),Vector3(2.015,.057,1.095),BRASS,H.BRASS,.025,I,.012)
	m.box(Vector3(0,.94,.13),Vector3(2.06,.107,1.04),D,H.STEEL,.027,I,.014)
	m.box(Vector3(0,1.511,.407),Vector3(1.655,.998,.19),BRASS,H.BRASS,.089,I,.017)
	m.box(Vector3(0,1.52,.451),Vector3(1.59,.908,.15),"0a1119",H.RUBBER,.078,I,.015)
	m.box(Vector3(0,1.525,.487),Vector3(1.514,.824,.092),"091a24",H.DIAL,.066,I,.012)
	for y in [1.32,1.726]:
		m.box(Vector3(0,y,.536),Vector3(1.29,.005,.005),BRASS,H.BRASS)
	for s in [-1,1]:
		for y in [1.116,1.92]:
			m.screw(Vector3(s*.775,y,.503),.019)
		var x=s*.927
		m.cyl(Vector3(x,1.14,.323),.118,2.1,D,H.STEEL,V,24,.02)
		m.cyl(Vector3(x,1.49,.33),.105,.923,"e9ecc3",H.SWITCH,V)
		for j in 15:
			m.cyl(Vector3(x,1.076+j*.06,.33),.128,.032,"d2854a",H.BRASS,V,24,.005)
		for y in [.26,.82,1.,1.98,2.1]:
			m.cyl(Vector3(x,y,.328),.139,.083,BRASS,H.BRASS,V,24,.012)
		for j in 3:
			var width=.64-j*.113
			m.box(Vector3(s*(.29+width*.5),2.073+j*.070,.19),Vector3(width,.047,.124),BRASS,H.BRASS,.022)
		m.rod(Vector3(s*.93,.93,.575),Vector3(s*.86,.934,.69),.035,BRASS,H.BRASS)
		m.cyl(Vector3(s*.86,.934,.69),.059,.077,"cf5134",H.ENAMEL)
	m.cyl(Vector3(0,2.22,.10),.416,.377,D,H.STEEL,I,64,.03)
	m.ring(Vector3(0,2.22,.309),.413,.369,.076,BRASS,H.BRASS,I,64)
	m.ring(Vector3(0,2.22,.339),.36,.346,.021,EDGE,H.SWITCH,I,64)
	for i in 24:
		var b=Basis(Z,i*TAU/24.)
		m.box(Vector3(0,2.22,.35)+b.y*.39,Vector3(.019,.032,.019),EDGE,H.BRASS,.005,b)
	m.box(Vector3(0,2.1,.503),Vector3(1.66,.212,.123),D,H.ENAMEL,.043,I,.009)
	for y in [2.019,2.181]:
		m.box(Vector3(0,y,.571),Vector3(1.556,.009,.012),BRASS,H.BRASS)

func build(y,p,normal):
	position=p
	rotation.y=atan2(normal.x,normal.z)
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(2.12,2.22,1.155)
	shape.set_meta("ping",["station","Resonanzschmiede"])
	shape.transform=transform*Transform3D(I,Vector3(0,1.11,.05))
	y.solid_body.add_child(shape)
	var m=H.new()
	if not H.cache.has("forge"): cabinet(m)
	shell=m.attach(self,"forge")
	var wheel=H.new()
	if not H.cache.has("rotor"):
		for i in 8:
			var b=Basis(Z,i*TAU/8.)
			wheel.box(b.y*.211,Vector3(.044,.17,.036),BRASS,H.BRASS,.012,b)
			wheel.box(b.y*.232+Z*.022,Vector3(.019,.119,.018),EDGE,H.SWITCH,.006,b)
		wheel.ring(Vector3.ZERO,.162,.126,.055,BRASS,H.BRASS)
		wheel.cyl(Vector3.ZERO,.105,.041,"97fcff",H.SWITCH,I,8)
	rotor=wheel.attach(self,"rotor")
	rotor.position=Vector3(0,2.22,.37)
	H.lettering(self,Vector3(0,2.098,.574),"R E S O N A N Z S C H M I E D E",EDGE,.00132)
	for i in R.FORGE_MAX:
		var bar=H.new()
		if not H.cache.has("charge"):
			bar.box(Vector3.ZERO,Vector3(.045,.054,.021),"a06329",H.SWITCH,.007)
		var node=bar.attach(self,"charge")
		node.position=Vector3((i-9.5)*.064+(.018*floori(i/5.)-.027),.94,.654)
		charge.append(node)
	for ht in [1.847,1.632,1.431,1.202]:
		readout.append(H.lettering(self,Vector3(0,ht,.544),"",EDGE,.00128,"mono"))
	lamp.position=Vector3(0,1.98,1.02)
	lamp.omni_range=3.45
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=12
	lamp.distance_fade_length=6
	add_child(lamp)
	shell.set_instance_shader_parameter("current",.025)
	rotor.set_instance_shader_parameter("current",.025)
	lamp.light_energy=0.
	for bar_node in charge: bar_node.set_instance_shader_parameter("current",.02)
	return readout[0]

func _process(dt):
	if powered_state:
		rotor.rotate_z(dt*0.65)
	if flash_time>0.:
		flash_time=maxf(0.,flash_time-dt)
		lamp.light_energy=lerpf(.78 if powered_state else 0.,4.,flash_time/.65)

func hide_readout():
	for lbl in readout: lbl.visible=false

func line(i,word,color,size):
	var label=readout[i]
	label.text=word
	label.modulate=Color(color)
	label.pixel_size=minf(size,1.401/maxf(1.,label.font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x))

func refresh(powered,g,element,controls,max_level=R.FORGE_MAX):
	powered_state=powered
	for lbl in readout: lbl.visible=true
	var tint=R.TINT[element]
	var tc=Color(tint).srgb_to_linear()
	var tv=Vector3(tc.r,tc.g,tc.b)
	var full=g.level>=max_level
	var switching=full and element!=g.infusion
	var next=mini(g.level+1,max_level)
	var capped_normal=full and max_level<R.FORGE_MAX
	var nameplate=R.forge_name(g.id,element,g.level if (switching or full) else next,g.get("akimbo",false)).to_upper()
	shell.set_instance_shader_parameter("current",1. if powered else .025)
	shell.set_instance_shader_parameter("resonance",tv if powered else Vector3.ZERO)
	rotor.set_instance_shader_parameter("current",1.4 if powered else .025)
	rotor.set_instance_shader_parameter("resonance",tv if powered else Vector3.ZERO)
	lamp.light_color=Color(tint)
	if flash_time<=0.: lamp.light_energy=.78 if powered else 0.
	for i in charge.size():
		charge[i].set_instance_shader_parameter("current",4.1 if powered and i<g.level else .02)
		charge[i].set_instance_shader_parameter("resonance",tv if powered and i<g.level else Vector3.ZERO)
	if capped_normal:
		line(0,"STUFE %02d MAX   /   %s"%[max_level,nameplate],EDGE,.00155)
		line(1,("["+controls.label("mod")+"]  " if powered else "")+R.ELEMENTS[element].to_upper()+"  ·  "+R.ELEMENT_EFFECT[element],tint,.00153)
		line(2,"ELEMENT WECHSELN" if switching else "STUFE XI–XX AN OVERCLOCK-SCHMIEDE","c6dfef",.00118)
		var cap_cmd="["+controls.label("use")+"]  WECHSELN   %d P"%R.REINFUSE_PRICE if switching else "OVERCLOCK IM BUNKER"
		if not powered: cap_cmd="STROM EINSCHALTEN"
		line(3,cap_cmd,"fff2cf" if powered else "ff9163",.00161)
		return
	line(0,("MAXIMUM" if full else "STUFE %02d"%next)+"   /   "+nameplate,EDGE,.00155)
	line(1,("["+controls.label("mod")+"]  " if powered else "")+R.ELEMENTS[element].to_upper()+"  ·  "+R.ELEMENT_EFFECT[element],tint,.00153)
	line(2,"SCHADEN +20%  FEUERRATE +4%  MUN +10%" if not full else ("ELEMENT WECHSELN" if switching else "ALLE 20 STUFEN AKTIV"),"c6dfef",.00118)
	var command="["+controls.label("use")+"]  SCHMIEDEN   %d P"%R.forge_price(g.level)
	if switching: command="["+controls.label("use")+"]  WECHSELN   %d P"%R.REINFUSE_PRICE
	elif full: command="VOLL AUSGEBAUT"
	if not powered: command="STROM EINSCHALTEN"
	line(3,command,"fff2cf" if powered else "ff9163",.00161)

func strike():
	flash_time=.65
	if spin and spin.is_valid(): spin.kill()
	spin=create_tween()
	spin.tween_property(rotor,"rotation:z",rotor.rotation.z+PI*1.25,.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	lamp.light_energy=4.
