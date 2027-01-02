extends "res://titan_silo.gd"

# Exterior kit. The silo room and the flying vehicle share the same upper stage.
const HEIGHT = 17.0
const EDGE = 2.22
const TRAVEL = 4.80

func assembly(parent, title):
	mount(parent,title)
	var part=parent.get_child(-1)
	part.material_override=C.exterior_material()
	part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func vehicle():
	var body=Node3D.new()
	body.name="TITAN-06"
	var top=Node3D.new()
	body.add_child(top)
	top.position=UP*(HEIGHT-4.)-PIT
	rocket(top,false)
	for child in top.get_children():
		if child is Label3D: child.visibility_range_end=110.
	assembly(top,"Nase")
	turned(Vector3.ZERO,VERTICAL,[[7.09,1.52],[6.68,1.64],[1.56,1.64],[.83,1.46]],"eee6c9",ENAMEL,56)
	for h in [1.32,2.12,5.63,6.65,7.08]:
		cyl(UP*h,1.67 if h<7. else 1.56,.14,GRAPHITE if h<2.2 or h==6.65 else NICKEL,STEEL,VERTICAL,56,.025)
	turned(Vector3.ZERO,VERTICAL,[[1.25,1.47],[.70,1.53],[.64,1.43],[.38,.96],[.06,1.21],[0.,1.23]],DARK,STEEL,48)
	ring(UP*.09,1.25,1.13,.14,COPPER,STEEL,VERTICAL,40)
	for i in 4:
		var b=Basis(UP,TAU*i/4.)
		box(b.z*1.65+UP*4.44,Vector3(.195,4.41,.138),RED,ENAMEL,.04,b)
		var a=b.z*1.52+UP*1.05
		ink(RED,ENAMEL)
		var left=PackedVector3Array([a,a+b.z*1.52-UP*.48,a+b.z*1.52+UP*.56,a+UP*3.90])
		var right=PackedVector3Array()
		for j in 4:
			right.append(left[j]+b.x*.10)
			left[j]-=b.x*.10
		face(left,-b.x)
		right.reverse()
		face(right,b.x)
		right.reverse()
		bridge(left,right)
		box(a+b.z*1.52+UP*.05,Vector3(.124,1.08,.12),GRAPHITE,STEEL,.03,b)
		var side=b*Basis(UP,PI*.25)
		for j in 5:
			box(side.z*1.646+UP*(2.5+.146*j),Vector3(.60,.071,.04),DARK,STEEL,0.,side)
	assembly(body,"Unterstufe")
	return body

func platform(town,pos:Vector3):
	var pad=Node3D.new()
	pad.name="DesertSiloPad"
	pad.set_meta("omit_voxel_bake",true)
	pad.position=pos
	town.add_child(pad)
	box(UP*.11,Vector3(18.86,11.38,.22),"766f61",PAINT,.24,VERTICAL,.06)
	cyl(UP*.238,4.33,.034,"091318",RUBBER,VERTICAL,64)
	ring(UP*.29,4.29,3.98,.09,GRAPHITE,STEEL,VERTICAL,72)
	ring(UP*.302,3.94,3.86,.04,NICKEL,STEEL,VERTICAL,72)
	for j in 44:
		var b=Basis(UP,TAU*j/44.)
		cyl(b.z*4.13+UP*.34,.066,.035,NICKEL,STEEL,VERTICAL,8)
	var lights=[]
	var leaves=[]
	for s in [-1,1]:
		for z in [-4.78,-4.42]:
			box(UP*.30+Z*z*s,Vector3(18.9,.26,.18),DARK,STEEL,.03,VERTICAL,.04)
			box(UP*.403+Z*z*s,Vector3(18.85,.13,.04),NICKEL,STEEL,0.,VERTICAL)
		for j in 14:
			var at=Vector3(j*1.32-8.58,.29,s*5.25)
			box(at,Vector3(1.29,.54,.145),IRON,STEEL,.03,VERTICAL,.03)
			for k in 6:
				box(at+X*(k-2.5)*.178+UP*.075,Vector3(.10,.39,.02),DARK,RUBBER,0.,VERTICAL)
		for j in [-1,1]:
			var p=Vector3(s*5.56,.42,j*5.16)
			cyl(p,.29,.45,GRAPHITE,STEEL,VERTICAL,20,.02)
			cyl(p+UP*.37,.175,.34,SIGNAL,LIGHT,VERTICAL,24,.05)
			cyl(p+UP*.53,.20,.068,DARK,STEEL,VERTICAL,20)
			var lamp=local_light(pad,p+UP*.54,SIGNAL,0.,6.)
			lamp.distance_fade_enabled=false
			lights.append(lamp)
	assembly(pad,"Führung")
	for s in [-1,1]:
		var leaf=Node3D.new()
		pad.add_child(leaf)
		leaf.position=Vector3(s*EDGE,.59,0)
		leaves.append(leaf)
		box(Vector3.ZERO,Vector3(4.42,8.65,.35),GRAPHITE,STEEL,.11,VERTICAL,.05)
		for j in 5:
			var at=Z*((j-2)*1.70)+UP*.21+X*(s*.15)
			box(at,Vector3(3.92,1.62,.12),"526368",PAINT,.086,VERTICAL,.045)
			for k in [-1,1]:
				box(at+X*k*1.69+UP*.085,Vector3(.135,1.58,.10),IRON,STEEL,0.,VERTICAL,.035)
				for m in [-1,1]:
					cyl(at+X*k*1.69+Z*m*.60+UP*.15,.065,.044,NICKEL,STEEL,VERTICAL,6)
		for j in 6:
			box(UP*.325+Z*((j-2.5)*1.695)+X*(s*.15),Vector3(3.96,.14,.12),DARK,STEEL,.03,VERTICAL,.025)
		for j in 16:
			box(X*(-s*1.96)+UP*.22+Z*(j-7.5)*.52,Vector3(.398,.262,.064),YELLOW,PAINT,0.,Basis(UP,s*.47)*VERTICAL)
		trefoil(X*(s*.15)+UP*.28,.68,VERTICAL)
		legend(leaf,X*(s*.15)+UP*.285+Z*1.68,"TITAN" if s<0 else "06",2.09 if s<0 else 1.08,VERTICAL)
		assembly(leaf,"Panzerschott")
	return {"root":pad,"doors":leaves,"beacons":lights}

static func open_pad(pad:Dictionary,amount:float,pulse:float):
	if pad.is_empty(): return
	for i in pad.doors.size():
		pad.doors[i].position.x=(-1. if i==0 else 1.)*(EDGE+TRAVEL*amount)
	for light in pad.beacons:
		light.light_energy=pulse
