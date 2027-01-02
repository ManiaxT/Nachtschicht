extends "res://titan_fittings.gd"

# Zone 02. The Overclock controls face the instruments on the north wall.
const Guns = preload("res://firearms.gd")
const Rules = preload("res://rules.gd")
const BENCH = Vector3(71.75,0,7.65)
const CYAN = "32e9ff"
const AMBER = "ff8722"
const COIL_IDLE = 0.38
const COIL_READY = 1.8
const COIL_PEAK = 4.1
const FLASH_SECONDS = 0.85
enum Trace { SCOPE, ARC, FIELD }
var traces=H.new()
var arc_mat: ShaderMaterial
var coil_lights: Array[OmniLight3D]=[]
var status_label: Label3D
var flash_time:=0.
var sample_rifle: Node3D
var rifle_rest: Transform3D
var hv_active:=false

func build(bunker):
	var parent=bunker.root
	# Rotate the entire island about its centre, including the rifle, lights,
	# glass and discharge ribbons. The symmetric collider stays in bunker space.
	var machine=Node3D.new()
	machine.name="Overclock"
	machine.transform=Transform3D(REAR,BENCH)
	parent.add_child(machine)
	bunker.solid(BENCH+UP*1.094,Vector3(4.86,2.188,1.92))
	bunker.body.get_child(-1).set_meta("ping",["station","Overclock-Schmiede"])
	coil_lights.clear()
	workstation(machine)
	inspection_bay(machine)
	mount(machine)
	arc_mat=instruments(machine,Vector3.ZERO)
	# Keep the remaining banks separate. Compatibility lights are budgeted per mesh.
	electronics(bunker)
	mount(parent)
	chamber(bunker)
	mount(parent)
	services()
	attach(parent)
	var floor_mesh=H.new()
	floor_mesh.box(Vector3(72.25,-.016,5.8),Vector3(27.5,.046,11.59),IRON)
	var floor_finish=ShaderMaterial.new()
	floor_finish.shader=preload("res://titan_lab_floor.gdshader")
	floor_finish.set_shader_parameter("floor_profile",C.profile(C.SEALED_CONCRETE))
	floor_finish.set_shader_parameter("pattern",H.pattern)
	floor_finish.set_shader_parameter("bench",Vector2(BENCH.x,BENCH.z))
	floor_mesh.attach(parent).material_override=floor_finish
	instruments(parent,BENCH)
	apply_state(false)
	return self

func instruments(parent,center):
	var screen=ShaderMaterial.new()
	screen.shader=preload("res://titan_instruments.gdshader")
	screen.set_shader_parameter("bench",center+UP*1.52)
	traces.attach(parent).material_override=screen
	glazing(parent)
	traces=H.new()
	glass=H.new()
	return screen

func trace(p:Vector3,w:float,h:float,kind:Trace,col:String,b=FRONT):
	var index=traces.verts.size()
	traces.ink(col,0)
	for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
		traces.tag=Vector2(2.*kind+uv.x,uv.y)
		traces.vertex(p+b.x*(uv.x-.5)*w+b.y*(.5-uv.y)*h,b.z)
	traces.indices.append_array(PackedInt32Array([index,index+1,index+2,index,index+2,index+3]))

func workstation(parent):
	var p=Vector3.ZERO
	box(p+UP*.12,Vector3(4.615,.239,1.75),DARK,RUBBER,.09,FRONT,.035)
	box(p+UP*.555,Vector3(4.83,.861,1.84),MINT,ENAMEL,.195,FRONT,.052)
	for h in [.212,.867]:
		box(p+UP*h,Vector3(4.865,.072,1.854),NICKEL,CHROME,.032,FRONT,.019)
	box(p+UP*1.008,Vector3(4.71,.172,1.81),MILK,ENAMEL,.066,FRONT,.031)
	box(p+UP*1.107,Vector3(3.836,.068,1.206),DARK,RUBBER,.03)
	box(p+UP*1.146,Vector3(3.31,.038,.764),JADE,PAINT,.015)
	for side in [-1,1]:
		var edge=p+X*side*1.746
		vents(edge+UP*.518+Z*.927,.878,7)
		vents(edge+UP*.518-Z*.927,.878,7,REAR)
		box(edge+UP*1.17+Z*.303,Vector3(.833,.061,.101),TUBE if side<0 else BULB,LIGHT,.03)
		var housing=p+X*side*2.091+UP*1.574
		box(housing,Vector3(.66,1.32,1.663),MINT,ENAMEL,.267,FRONT,.078)
		box(housing+Z*.824,Vector3(.515,.991,.116),NICKEL,CHROME,.216,FRONT,.025)
		box(housing+Z*.874,Vector3(.427,.895,.074),JADE,ENAMEL,.18)
		meter(housing+UP*.165+Z*.923,.181)
		for j in 3:
			cyl(housing+Vector3((j-1)*.111,-.164,.932),.04,.048,[TUBE,BULB,OXIDE][j],LIGHT,FRONT,10)
		cyl(housing-UP*.306+Z*.974,.085,.143,DARK,RUBBER,FRONT,14,.014)
		var coil=p+X*side*1.76+UP*1.634+Z*.076
		var field=CYAN if side<0 else AMBER
		side_cover(housing+X*side*.337,field,WEST if side<0 else SIDE)
		cyl(coil,.491,.384,GRAPHITE,STEEL,SIDE,36,.024)
		for i in 8:
			cyl(coil-X*side*(.06+i*.059),.466,.052,COPPER,BRASS,SIDE,32,.013)
		cyl(coil-X*side*.502,.455,.06,MILK,ENAMEL,SIDE,28,.014)
		cyl(coil-X*side*.544,.379,.079,GRAPHITE,STEEL,SIDE,28)
		ring(coil-X*side*.596,.32,.239,.045,field,LIGHT,SIDE,32)
		cyl(coil-X*side*.615,.161,.093,field,LIGHT,SIDE,20,.014)
		trace(p+X*side*1.015+UP*1.62+Z*.245,.67,.91,Trace.ARC,field)
		var light=local_light(parent,coil-X*side*.91+Z*.24,field,COIL_IDLE,1.37)
		light.omni_attenuation=0.62
		light.light_specular=0.18
		coil_lights.append(light)
		# The stock and barrel sit in separate insulated saddles.
		var foot=p+X*side*.657+Z*.076
		box(foot+UP*1.202,Vector3(.318,.114,.422),NICKEL,STEEL,.03)
		box(foot+UP*1.396,Vector3(.128,.318,.11),IRON,STEEL)
		box(foot+UP*1.51,Vector3(.176,.073,.291),DARK,RUBBER,.017)
		for k in [-1,1]:
			box(foot+UP*1.584+Z*k*.118,Vector3(.119,.177,.056),COPPER,BRASS,.021)
	# Enamel manufacturer's badge and instrument valves on the back rail.
	var face=p+UP*.537+Z*.95
	box(face,Vector3(2.346,.476,.089),GRAPHITE,ENAMEL,.224,FRONT,.023)
	box(face+Z*.055,Vector3(2.246,.381,.052),MILK,ENAMEL,.17)
	legend(parent,face+Z*.088,"OVERCLOCK",1.716,FRONT,DARK)
	var display=p+UP*.902+Z*.954
	box(display,Vector3(2.6,.221,.055),IRON,STEEL,.045)
	box(display+Z*.029,Vector3(2.54,.192,.019),"08161e",RUBBER,.036)
	status_label=legend(parent,display+Z*.043,"HOCHSPANNUNG BENÖTIGT",2.18,FRONT,"ff9d5c")
	status_label.outline_modulate=Color("071218")
	status_label.outline_size=5
	for s in [-1,1]:
		screw(face+X*1.014*s+Z*.085,.042)
	box(p+UP*1.482-Z*.649,Vector3(3.789,.907,.406),JADE,ENAMEL,.112)
	window_lid(p)
	for i in 5:
		var pos=p+X*(i-2)*.426-Z*.64+UP*1.988
		var h=.416 if i%2 else .337
		cyl(pos,.152,.147,DARK,RUBBER,VERTICAL,16)
		cyl(pos+UP*.063,.132,.066,COPPER,BRASS,VERTICAL,16)
		cyl(pos+UP*h*.58,.052,h,BULB,LIGHT,VERTICAL,12)
		glass.cyl(pos+UP*(h*.5+.09),.126,h+.084,MILK,H.GLASS,VERTICAL,18,.042)
		for s in [-1,1]:
			rod(pos+X*s*.088,pos+X*s*.088+UP*h,.014,COPPER,BRASS,6)
		cyl(pos+UP*(h+.047),.111,.05,NICKEL,CHROME,VERTICAL,16)
	# Use the actual display model from the weapon editor. No weapon, level or
	# inventory data from the player is read or changed by this demonstration.
	var gun=Rules.gun(Rules.NAMES.find("AK-47"))
	var rifle=Guns.model(parent,gun,true,"605f49",false)
	var span=Guns.bounds_z(gun)
	var factor=1.923/(span.y-span.x)
	rifle.name="Pruefmuster"
	rifle.add_to_group("titan_display")
	rifle.transform=Transform3D(SIDE.scaled(Vector3.ONE*factor),p+Vector3(-(span.x+span.y)*.5*factor,1.653,.076))
	sample_rifle=rifle
	rifle_rest=rifle.transform
	local_light(parent,p+Vector3(0,2.338,.672),"fff3d4",1.12,3.15).light_specular=.13

func side_cover(p,col,b):
	box(p,Vector3(1.207,.874,.064),GRAPHITE,ENAMEL,.135,b,.021)
	var hub=p+b.x*.186+b.z*.049
	cyl(hub,.349,.096,NICKEL,CHROME,b,28,.014)
	cyl(hub+b.z*.051,.306,.05,DARK,RUBBER,b,28)
	ring(hub+b.z*.086,.263,.216,.038,col,LIGHT,b,28)
	cyl(hub+b.z*.09,.158,.066,COPPER,BRASS,b,8,.014)
	vents(p-b.x*.351+b.z*.047,.276,9,b)
	vents(p-UP*1.022,.997,6,b)
	for s in [-1,1]:
		var line_base=p+b.x*s*.64
		cyl(line_base,.069,1.103,COPPER,BRASS,VERTICAL,12)
		for h in [-.521,.521]:
			cyl(line_base+UP*h,.088,.111,IRON,STEEL,VERTICAL,10)

func window_lid(p):
	# Open, raked glass hood. Side stays are pinned to the lower hinges.
	var hinge=p+Vector3(0,2.07,-.751)
	var b=Basis(X,.868)
	var mid=hinge+b.y*.79
	glass.box(mid,Vector3(3.874,1.536,.036),MILK,GLASS,.103,b)
	for k in [-1,1]:
		var end=mid+X*k*1.943
		rod(end-b.y*.797,end+b.y*.797,.047,NICKEL,CHROME,12)
		rod(end+b.y*.215,p+Vector3(1.967*k,2.188,.642),.032,IRON)
		cyl(hinge+X*k*1.895,.106,.227,COPPER,BRASS,SIDE,14)
		rod(mid-X*1.956+b.y*k*.79,mid+X*1.956+b.y*k*.79,.058,NICKEL,CHROME,12)
	var grip=mid+b.y*.79+b.z*.137
	for k in [-1,1]: rod(grip+X*.327*k,grip+X*.327*k-b.z*.137,.033,NICKEL)
	rod(grip-X*.362,grip+X*.362,.047,DARK,RUBBER)


# The operator's wall leaves the lane to the generator open across its full length.
func electronics(bunker):
	var wall=Vector3(BENCH.x,0,.91)
	bunker.solid(wall+UP*1.35,Vector3(14.86,2.7,1.31))
	box(wall+UP*.5,Vector3(14.79,1.,1.211),GRAPHITE,STEEL)
	for j in range(-2,3):
		var p=wall+X*j*2.332
		box(p+UP*.536+Z*.604,Vector3(2.283,.839,.101),JADE,PAINT,.048)
		for s in [-1,1]:
			box(p+UP*.736+Z*.677+X*s*.139,Vector3(.155,.052,.09),NICKEL,CHROME,.016)
		box(p+UP*1.014,Vector3(2.321,.122,1.472),MILK,ENAMEL,.035,FRONT,.013)
		box(p+UP*1.766-Z*.17,Vector3(2.327,1.444,.932),MINT,ENAMEL,.113,FRONT,.033)
		var crt=p+Vector3(-.351,1.813,.315)
		box(crt,Vector3(1.345,1.04,.179),MILK,ENAMEL,.136,FRONT,.039)
		box(crt+Z*.082,Vector3(1.237,.943,.111),DARK,RUBBER,.194,FRONT,.031)
		box(crt+Z*.118,Vector3(1.099,.796,.064),"0d3134",ENAMEL,.142)
		trace(crt+Z*.154,1.08,.785,Trace.SCOPE,["4fffa5","63ebff","ffd264"][abs(j)])
		var face=p+Vector3(.696,1.813,.309)
		box(face,Vector3(.68,1.179,.093),GRAPHITE,PAINT,.048)
		meter(face+UP*.254+Z*.053,.252)
		for s in [-1,1]:
			cyl(face+Vector3(s*.142,-.169,.087),.116,.122,NICKEL,STEEL,FRONT,14,.01)
			cyl(face+Vector3(s*.142,-.169,.138),.094,.093,DARK,RUBBER,FRONT,14,.01)
		vents(face-UP*.406+Z*.063,.524,3)
		var deck=Basis(X,-1.23)
		var keys=p+Vector3(0,1.143,.51)
		box(keys,Vector3(2.034,.414,.075),IRON,STEEL,.031,deck)
		for k in 13:
			var key=keys+X*(k-6)*.148
			box(key+deck.z*.043,Vector3(.093,.171,.067),[MILK,OXIDE,BULB,JADE][(k+j+4)%4],LIGHT if k%5==1 else ENAMEL,.012,deck,0.,2)
			cyl(key+deck.z*.058+deck.y*.14,.021,.033,TUBE if k%3 else OXIDE,LIGHT,deck,8)
	for s in [-1,1]:
		tape_drive(wall+X*6.618*s)
		local_light(bunker.root,wall+Vector3(s*3.47,2.674,.84),"86fde9",1.24,3.686)
	# Coolant pipes over the consoles turn down into two pressure manifolds.
	for h in [2.91,3.229,3.538]:
		for s in [-1,1]:
			var elbow=Vector3(BENCH.x+s*(8.07+(h-2.91)*1.13),h,.551)
			var col=COPPER if h<3. else IRON
			rod(Vector3(BENCH.x,h,.551),elbow,.108,col,STEEL,14)
			rod(elbow,elbow-UP*h,.108,col,STEEL,14)
			cyl(elbow,.15,.29,NICKEL,STEEL,VERTICAL,12)
			for i in 4:
				cyl(Vector3(BENCH.x+s*(.417+2.036*i),h,.551),.135,.098,JADE,PAINT,SIDE,12)
	for x in [63.33,80.17]:
		bunker.solid(Vector3(x,1.56,.54),Vector3(1.42,3.12,.59))
		handwheel(Vector3(x,1.307,.724),.277,FRONT,OXIDE)
		meter(Vector3(x,2.067,.693),.211)
	# A run of specimen cylinders stands by the west wall.
	for i in 3:
		var p=Vector3(59.717+i*.906,0,.942)
		bunker.solid(p+UP*1.216,Vector3(.84,2.432,.897))
		gas_bottle(p,OXIDE if i==1 else JADE)

func tape_drive(p):
	box(p+UP*1.494,Vector3(1.552,2.987,1.247),GRAPHITE,PAINT,.115,FRONT,.029)
	var front=p+Z*.638
	box(front+UP*2.092,Vector3(1.411,1.434,.083),MILK,ENAMEL,.063)
	for s in [-1,1]:
		var reel=front+UP*2.256+X*s*.328
		cyl(reel+Z*.066,.313,.117,IRON,STEEL,FRONT,24)
		cyl(reel+Z*.136,.288,.04,NICKEL,CHROME,FRONT,24)
		for i in 3:
			cyl(reel+Z*.16+UP.rotated(Z,i*TAU/3+.67*s)*.164,.085,.022,DARK,RUBBER,FRONT,12)
		cyl(reel+Z*.167,.066,.072,OXIDE,PAINT,FRONT,12)
		cyl(front+UP*1.704+Z*.072+X*s*.293,.073,.073,DARK,RUBBER)
	box(front+UP*1.651+Z*.084,Vector3(.59,.038,.045),DARK,RUBBER)
	vents(front+UP*.66,1.117,9)
	for i in 8:
		box(front+UP*1.19+X*(i-3.5)*.148,Vector3(.092,.077,.059),BULB if i%3 else TUBE,LIGHT)

func gas_bottle(p,col):
	cyl(p+UP*.936,.359,1.855,col,ENAMEL,VERTICAL,20,.115)
	for h in [.146,1.297,1.524]:
		cyl(p+UP*h,.37,.09,MILK,PAINT,VERTICAL,20)
	cyl(p+UP*1.904,.132,.284,COPPER,BRASS,VERTICAL,14)
	handwheel(p+UP*2.094,.195,VERTICAL,OXIDE)
	meter(p+Vector3(0,1.96,.144),.106)


func chamber(bunker):
	var p=Vector3(84.396,0,5.356)
	bunker.solid(p+UP*1.953,Vector3(2.62,3.906,2.486))
	cyl(p+UP*.286,1.22,.55,JADE,ENAMEL,VERTICAL,40,.075)
	cyl(p+UP*3.362,1.183,.557,MINT,ENAMEL,VERTICAL,40,.067)
	cyl(p+UP*3.828,.72,.518,IRON,STEEL,VERTICAL,28)
	for h in [.161,.586,3.04,3.469]:
		cyl(p+UP*h,1.229,.136,NICKEL,STEEL,VERTICAL,40,.018)
	for s in [-1,1]:
		var cap=p+UP*(1.813+s*1.098)
		cyl(cap,.93,.196,DARK,RUBBER,VERTICAL,32,.024)
		cyl(cap-UP*.084*s,.853,.123,CYAN,LIGHT,VERTICAL,32)
		cyl(cap-UP*.172*s,.56,.14,COPPER,BRASS,VERTICAL,24,.023)
		for j in 16:
			var dir=X.rotated(UP,j*TAU/16.)
			cyl(cap+dir*1.086,.064,.186,IRON,STEEL,VERTICAL,6)
		var rib=p+Z*.837*s+UP*1.81
		cyl(rib,.123,2.56,IRON,STEEL,VERTICAL,16)
		cyl(rib-X*.115,.045,2.182,TUBE,LIGHT,VERTICAL,10)
		for h in [-.839,.839]:
			cyl(rib+UP*h,.168,.192,COPPER,BRASS,VERTICAL,12)
		var tank=p+X*.394+Z*s*1.825
		bunker.solid(tank+UP*1.62,Vector3(1.235,3.24,1.191))
		cyl(tank+UP*1.479,.555,2.944,IRON,STEEL,VERTICAL,24,.118)
		cyl(tank+UP*1.602,.564,2.134,JADE,ENAMEL,VERTICAL,24)
		for h in [.544,2.623,2.765]:
			cyl(tank+UP*h,.586,.086,MILK,PAINT,VERTICAL,24)
		meter(tank+UP*2.206-X*.564,.25,WEST)
		box(tank+UP*1.304-X*.556,Vector3(.229,1.176,.126),DARK,PAINT,.071,WEST)
		for i in 9:
			box(tank+UP*(.844+.115*i)-X*.63,Vector3(.147,.073,.018),TUBE if i<6 else OXIDE,LIGHT if i<6 else PAINT,0.,WEST)
		cyl(tank+UP*3.162,.126,.583,COPPER,BRASS,VERTICAL,14)
		rod(tank+UP*3.367,tank+UP*3.367-Z*.977*s,.126,COPPER,BRASS,14)
		cyl(tank+UP*3.394,.167,.26,IRON,STEEL,VERTICAL,14)
	glass.cyl(p+UP*1.813,.818,2.25,MILK,GLASS,VERTICAL,40)
	box(p+Vector3(.844,1.812,0),Vector3(1.579,2.353,.185),GRAPHITE,STEEL,.057,WEST)
	trace(p-X*.097+UP*1.814,1.369,1.872,Trace.FIELD,CYAN,WEST)
	local_light(bunker.root,p-X*.492+UP*1.872,"44d9ff",2.63,4.145)
	caution(p-X*1.393+UP*.012,2.613,WEST*VERTICAL)
	for s in [-1,1]:
		var box_at=p+Z*s*3.488+X*.657
		bunker.solid(box_at+UP*1.32,Vector3(1.01,2.64,1.736))
		box(box_at+UP*1.32,Vector3(1.736,2.64,1.01),MINT,ENAMEL,.147,WEST,.069)
		var plate=box_at-X*.508+UP*1.713
		box(plate,Vector3(1.406,1.38,.116),MILK,ENAMEL,.075,WEST)
		for k in [-1,1]:
			meter(plate-X*.065+UP*.319+Z*k*.307,.248,WEST)
		handwheel(plate-X*.133-UP*.217,.35,WEST,OXIDE)
		vents(plate-UP*1.136,1.356,6,WEST)
		cage_lamp(box_at+UP*2.944+X*.451,WEST)

func inspection_bay(machine):
	# A marked inspection bay with both side aisles and the rear passage clear.
	for side in [-1,1]:
		var corner=Vector3(3.233*side,.017,0)
		box(corner,Vector3(.086,.015,3.196),MILK,PAINT)
		for k in [-1,1]:
			var end=corner+Vector3(-.69*side,0,1.553*k)
			box(end,Vector3(1.295,.015,.089),MILK,PAINT)
			box(end-X*.764*side,Vector3(.124,.015,.089),YELLOW,PAINT)
		var back=Vector3(1.43*side,.017,-1.558)
		caution(back,1.263,VERTICAL)
	local_light(machine,UP*3.-Z*1.872,"ffe3b4",1.6,6.15).light_specular=.18

func services():
	for x in [61.6,67.1,72.6,78.1,83.6]:
		var brace=Vector3(x,3.983,5.871)
		box(brace,Vector3(.156,.26,11.316),IRON,STEEL)
		box(brace-UP*.119,Vector3(.416,.04,11.316),JADE,STEEL)
	for z in [2.945,9.221]:
		for i in 3:
			var mid=Vector3(72.25,3.708,z+i*.196)
			cyl(mid,.075,26.914,IRON if i else COPPER,STEEL,SIDE,12)
		for x in [61.6,67.1,72.6,78.1,83.6]:
			box(Vector3(x,3.713,z+.196),Vector3(.169,.281,.651),JADE,STEEL)
	# Fluorescent banks hang below the ribs so the bulbs remain visible on approach.
	for x in [64.,71.75,79.5]:
		for z in [2.33,8.454]:
			var p=Vector3(x,3.52,z)
			for s in [-1,1]:
				cyl(p+X*1.403*s+UP*.28,.027,.574,IRON,STEEL,VERTICAL,8)
				cyl(p+Z*.144*s-UP*.104,.065,3.007,TUBE,LIGHT,SIDE,12)
				box(p+X*1.529*s-UP*.037,Vector3(.084,.243,.527),DARK,STEEL)
			box(p,Vector3(3.149,.128,.541),MILK,ENAMEL,.045)

func apply_state(hv:bool):
	hv_active=hv
	if not hv: flash_time=0.
	_set_charge(flash_time/FLASH_SECONDS)
	if status_label:
		status_label.text="XI–XX  ·  DUAL-ELEMENT" if hv else "HOCHSPANNUNG BENÖTIGT"
		status_label.modulate=Color("69ffb3") if hv else Color("ff9d5c")

func refresh_preview(g,oc_element:int,hv:bool):
	apply_state(hv)
	if coil_lights.size()>=2:
		var col_a=Rules.TINT[clampi(g.infusion,0,4)] if (g and g.level>0) else CYAN
		var col_b=Rules.TINT[clampi(oc_element,0,4)]
		coil_lights[0].light_color=Color(col_a)
		coil_lights[1].light_color=Color(col_b)

func strike(col_a:String,col_b:String):
	flash_time=FLASH_SECONDS
	if coil_lights.size()>=2:
		coil_lights[0].light_color=Color(col_a)
		coil_lights[1].light_color=Color(col_b)
	_set_charge(1.0)

func _set_charge(u:float):
	for light in coil_lights:
		light.light_energy=lerpf(COIL_READY if hv_active else COIL_IDLE,COIL_PEAK,u)
	if arc_mat:
		arc_mat.set_shader_parameter("powered",lerpf(.94 if hv_active else .08,1.95,u))
	if sample_rifle:
		# Lift off the two saddles and return to the exact rest transform.
		var lift=sin(PI*u)
		sample_rifle.transform=rifle_rest
		if u>0.0 and u<1.0:
			sample_rifle.position+=UP*.14*lift
			sample_rifle.rotate(X,0.17*lift*sin(TAU*u))

func tick(dt:float,hv:bool):
	if hv_active!=hv: apply_state(hv)
	if flash_time>0.:
		flash_time=maxf(0.,flash_time-dt)
		_set_charge(flash_time/FLASH_SECONDS)
