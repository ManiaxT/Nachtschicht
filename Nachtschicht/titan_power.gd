extends "res://titan_fittings.gd"

const BASE=Vector3(44.75,0,8.)
const PETROL="266268"

var fuse_nodes: Array[MeshInstance3D]=[]
var fuse_core_mats: Array[StandardMaterial3D]=[]
var lever_pivot: Node3D
var flywheel_pivot: Node3D
var status_label: Label3D
var panel_light: OmniLight3D
var turbine_light: OmniLight3D
var spin_speed:=0.
var target_lever:=0.
var installed_count:=0
var hv_active:=false

func build(bunker):
	generator(bunker)
	turbine(bunker.root)
	mount(bunker.root,"Dynamo")
	glazing(bunker.root)
	switchboard(bunker)
	mount(bunker.root,"Schaltwand")
	utilities(bunker.root)
	mount(bunker.root,"Kraftwerk")
	apply_state(0,false)
	return self

func generator(bunker):
	var root=bunker.root
	var base=Vector3(44.75,0,8.75)
	var motor=base+Vector3(0,1.56,-.21)
	var green="22594e"
	var iron="233339"
	var copper="c07440"
	bunker.solid(Vector3(44.75,1.51,8.),Vector3(6.26,3.02,4.90))
	bunker.body.get_child(-1).set_meta("ping",["station","Bunker-Generator"])
	box(Vector3(44.75,.19,8.),Vector3(6.2,.38,4.9),iron,STEEL,.06)
	for x in [-2.7,-1.7,1.7,2.7]:
		box(base+Vector3(x,.48,0),Vector3(.32,.23,3.18),green,PAINT,.035)
		for z in [-1.35,1.35]:
			cyl(base+Vector3(x,.63,z),.086,.1,MILK,STEEL,VERTICAL,6)
	cyl(motor,1.13,5.64,green,ENAMEL,SIDE,48,.09)
	for x in [-2.68,-1.63,1.46,2.19]:
		ring(motor+Vector3.RIGHT*x,1.19,1.08,.12,iron,STEEL,SIDE,48)
	for i in 12:
		ring(motor+Vector3.RIGHT*(-2.54+.074*i),1.15,1.11,.048,copper,BRASS,SIDE,40)
	# Separate pivot for the spinning flywheel.
	flywheel_pivot=Node3D.new()
	flywheel_pivot.name="Schwungrad"
	flywheel_pivot.position=motor+Vector3.RIGHT*2.88
	root.add_child(flywheel_pivot)
	var fw=H.new()
	fw.cyl(Vector3.ZERO,1.19,.14,iron,RUBBER,SIDE,48)
	fw.ring(Vector3.ZERO,1.3,1.15,.28,YELLOW,ENAMEL,SIDE,48)
	for i in 12:
		var rot=Basis(Vector3.RIGHT,i*TAU/12)
		fw.box(Vector3.RIGHT*.1+rot.y*.67,Vector3(.07,.96,.095),IRON,STEEL,0.,rot)
	fw.cyl(Vector3.ZERO,.33,.32,YELLOW,ENAMEL,SIDE,24,.04)
	fw.attach(flywheel_pivot)
	for x in [-2.3,-1.74]:
		var elbow=base+Vector3(x,3.18,-.21)
		rod(elbow-Vector3.UP*.72,elbow,.16,iron,STEEL,20)
		rod(elbow,elbow+Vector3(0,.26,-.26),.16,iron,STEEL,20)
		rod(elbow+Vector3(0,.26,-.26),elbow+Vector3(0,.26,-1.18),.16,iron,STEEL,20)
		ring(elbow+Vector3(0,.26,-1.18),.19,.13,.09,IRON,STEEL,FRONT)
		cyl(elbow-Vector3.UP*.42,.23,.12,IRON,STEEL,VERTICAL)
	var panel=base+Vector3(0,1.44,1.26)
	box(panel-Vector3.BACK*.23,Vector3(3.12,1.65,.46),YELLOW,ENAMEL,.09)
	box(panel+Vector3(-.57,0,.01),Vector3(1.7,1.33,.06),iron,PAINT,.05)
	fuse_nodes.clear()
	fuse_core_mats.clear()
	for i in 3:
		var fuse=panel+Vector3(-1.1+.53*i,0,.21)
		# Empty socket clips stay visible; glowing cartridge toggles when inserted.
		glass.cyl(fuse,.137,.843,CREAM,GLASS,VERTICAL,20)
		for h in [-.32,.32]: ring(fuse+UP*h,.143,.119,.024,NICKEL,CHROME,VERTICAL,20)
		for side in [-1,1]:
			cyl(fuse+Vector3.UP*.46*side,.16,.18,copper,BRASS,VERTICAL)
			box(fuse+Vector3(0,.46*side,-.11),Vector3(.34,.18,.22),IRON,STEEL,.025)
		var core=MeshInstance3D.new()
		var cm=CylinderMesh.new()
		cm.top_radius=.064
		cm.bottom_radius=.064
		cm.height=.84
		cm.radial_segments=12
		core.mesh=cm
		core.position=fuse
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color("7d5222")
		core.material_override=mat
		core.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(core)
		fuse_nodes.append(core)
		fuse_core_mats.append(mat)
	var dial=panel+Vector3(.91,.34,.06)
	meter(dial,.333)
	var lever=panel+Vector3(.91,-.44,.05)
	box(lever,Vector3(.33,.54,.11),iron,RUBBER,.03)
	lever_pivot=Node3D.new()
	lever_pivot.name="Schalthebel"
	lever_pivot.position=lever
	root.add_child(lever_pivot)
	var lh=H.new()
	lh.rod(Vector3.ZERO,Vector3(0,.35,.29),.045,MILK,CHROME)
	lh.cyl(Vector3(0,.35,.29),.095,.36,"cb3525",ENAMEL,SIDE,16,.035)
	lh.attach(lever_pivot)
	box(panel+Vector3(0,1.,-.37),Vector3(1.95,.38,.15),iron,PAINT,.045)
	legend(root,panel+Vector3(0,1.,-.28),"GENERATOR",1.56)
	status_label=legend(root,panel+Vector3(0,.74,.035),"0 / 3 SICHERUNGEN",1.65,FRONT,"ffcb78")

func apply_state(installed:int,hv:bool):
	installed_count=clampi(installed,0,3)
	hv_active=hv
	target_lever=1.15 if hv else 0.
	for i in fuse_nodes.size():
		fuse_nodes[i].visible=i<installed_count
		fuse_core_mats[i].albedo_color=Color("ffdf68") if hv else Color("b07028")
	if status_label:
		status_label.text="HOCHSPANNUNG AKTIV" if hv else "%d / 3 SICHERUNGEN"%installed_count
		status_label.modulate=Color("69ffb3") if hv else Color("ffcb78")
	if panel_light:
		panel_light.light_color=Color("69f6ff") if hv else Color("ffb04d")
		panel_light.light_energy=2.8 if hv else 0.9
	if turbine_light:
		turbine_light.light_energy=3.2 if hv else 1.4

func tick(dt:float,hv:bool):
	hv_active=hv
	var goal_speed=8.5 if hv else 0.
	spin_speed=move_toward(spin_speed,goal_speed,dt*(4.2 if hv else 1.8))
	if flywheel_pivot and spin_speed>0.001:
		flywheel_pivot.rotate_x(dt*spin_speed)
	if lever_pivot:
		lever_pivot.rotation.x=move_toward(lever_pivot.rotation.x,target_lever,dt*4.5)

# Two parallel drums on a single skid, with a guarded flywheel at the east end.
func turbine(parent):
	var axle=BASE+Vector3(0,1.56,.54)
	for k in range(14):
		var b=Basis(X,k*TAU/14.)
		box(axle+b.y*1.14,Vector3(2.94,.09,.062),PETROL,ENAMEL,0.,b)
	for i in 12:
		var b=Basis(X,i*TAU/12.)
		box(axle+X*1.88+b.y*1.166,Vector3(.581,.065,.132),IRON,STEEL,.015,b)
	var hub=axle+X*3.073
	for r in [.43,.64,.85,1.06]:
		ring(hub,r,r-.022,.033,NICKEL,STEEL,SIDE,36)
	cyl(hub+X*.043,.182,.087,IRON,STEEL,SIDE,8)
	var back=BASE+Vector3(0,1.264,-1.519)
	cyl(back,.827,5.562,PETROL,ENAMEL,SIDE,36,.091)
	for i in 15:
		cyl(back+X*(i-7)*.268,.867,.064,JADE if i%4 else COPPER,STEEL,SIDE,24,.01)
	for k in [-1,1]:
		box(back+X*k*2.15-UP*.638,Vector3(.54,.42,1.49),IRON,STEEL,.052)
		cyl(back+X*k*2.793,.742,.115,YELLOW,ENAMEL,SIDE,28,.044)
		cyl(back+X*k*2.87,.536,.096,DARK,RUBBER,SIDE,24)
		vents(back+X*k*2.933,.687,11,SIDE if k==1 else WEST)
		rod(axle+X*k*1.8+UP*.926,back+X*k*1.8+UP*.46,.127,COPPER,BRASS,16)
		for j in 3:
			var start=BASE+Vector3(k*(1.281+j*.166),.943,1.85)
			cable([start,start+Vector3(.099*k,-.243,.254),start+Vector3(.453*k,-.415,.297),start+Vector3(.785*k,-.555,.28)],.046,DARK)
	for i in [-1,1]:
		var lug=BASE+Vector3(1.02*i,.386,2.38)
		box(lug,Vector3(.64,.136,.112),YELLOW,ENAMEL,.027)
		screw(lug+Z*.069,.055)
	for x in [-1.46,1.46]:
		for y in [-.704,.704]: screw(BASE+Vector3(x,1.44+y,2.023),.036)
	panel_light=local_light(parent,BASE+Vector3(-.6,1.57,2.616),"ffb04d",1.3,1.95)
	turbine_light=local_light(parent,BASE+Vector3(2.05,3.04,-.73),"c4f9ff",2.,5.6)
	bay_border(BASE,7.27,6.17,YELLOW)
	for k in [-1,1]: caution(BASE+Vector3(0,.013,k*3.084),3.7,VERTICAL)

func switchboard(bunker):
	var wall=Vector3(BASE.x,0,.91)
	bunker.solid(wall+UP*1.52,Vector3(18.,3.04,1.29))
	box(wall+UP*1.512,Vector3(17.968,3.024,1.162),GRAPHITE,STEEL,.044)
	for j in range(-4,5):
		var p=wall+X*j*1.981+Z*.591
		if abs(j)==4:
			cabinet(p-Z*.478,1.945,2.99,.975,OXIDE)
			vents(p+UP*2.473+Z*.076,1.457,6)
			vents(p+UP*.488+Z*.076,1.457,6)
			trefoil(p+UP*1.546+Z*.073,.365,FRONT)
			continue
		box(p+UP*1.575,Vector3(1.927,2.802,.118),PETROL,ENAMEL,.054)
		box(p+UP*2.278+Z*.076,Vector3(1.774,.957,.076),MILK,ENAMEL,.074)
		if j%2==0:
			for k in [-1,1]: meter(p+Vector3(k*.414,2.284,.134),.369)
		else:
			var bars=p+UP*2.284+Z*.129
			box(bars,Vector3(1.563,.69,.059),GRAPHITE,PAINT,.043)
			for i in 9:
				var pos=bars+X*(i-4)*.161
				box(pos+Z*.035,Vector3(.087,.507,.028),DARK,RUBBER)
				var h=.117+.053*((i*7+j+12)%7)
				box(pos+Z*.059-UP*(.25-h*.5),Vector3(.063,h,.033),TUBE if i<7 else BULB,LIGHT)
		for i in 5:
			var key=p+Vector3((i-2)*.325,1.337,.065)
			cyl(key+UP*.231,.066,.079,[BULB,TUBE,OXIDE][(i+j+3)%3],LIGHT,FRONT,10)
			box(key,Vector3(.184,.273,.086),DARK,PAINT,.018)
			var tip=key+Z*.141+UP*(.067 if (i+j)%3 else -.067)
			rod(key,tip,.027,NICKEL,CHROME,8)
			cyl(tip,.043,.125,OXIDE if i==4 else MILK,ENAMEL,SIDE,8)
		vents(p+UP*.644+Z*.074,1.456,6)
		box(p+UP*2.89+Z*.083,Vector3(1.643,.032,.054),TUBE,LIGHT)
	for k in [-1,1]:
		local_light(bunker.root,wall+Vector3(k*4.,2.83,1.85),"cff5ff",1.08,5.73).light_specular=.18
		var riser=Vector3(BASE.x+k*10.,0,.721)
		bunker.solid(riser+UP*1.64,Vector3(1.18,3.28,.922))
		for j in [-1,1]:
			var valve=riser+X*j*.297
			cyl(valve+UP*2.,.208,4.,IRON,STEEL,VERTICAL,18)
			for h in [.18,1.,2.34,3.71]: cyl(valve+UP*h,.252,.165,COPPER,BRASS,VERTICAL,16)
			handwheel(valve+UP*1.619+Z*.276,.246,FRONT,OXIDE)

func utilities(parent):
	for x in [34.7,39.66,44.75,49.84,54.8]:
		beam(Vector3(x,3.971,8.5),16.7)
	for z in [2.41,14.61]:
		for i in 3:
			var pipe=Vector3(44.75,3.619,z+.24*i)
			cyl(pipe,.109,27.12,COPPER if i==1 else IRON,STEEL,SIDE,12)
			for j in range(-2,3):
				cyl(pipe+X*j*5.04,.132,.096,MILK,PAINT,SIDE,12)
		for k in [-1,1]:
			pendant(parent,Vector3(44.75+k*5.,3.109,z+.3),JADE)
	for x in [40.91,48.59]:
		for z in [3.68,12.41]:
			drainage(Vector3(x,.01,z),6.065,SIDE)
	for x in [34.,39.4,44.75,50.1,55.55]:
		var wall=Vector3(x,2.666,16.664)
		cage_lamp(wall,REAR)
		box(wall-UP*1.24,Vector3(1.43,1.547,.143),IRON,PAINT,.056,REAR)
		vents(wall-UP*1.24-Z*.083,1.146,13,REAR)
	for i in 3:
		cyl(Vector3(44.75,2.88+i*.293,16.458),.116,26.99,PETROL if i==1 else IRON,STEEL,SIDE,14)
