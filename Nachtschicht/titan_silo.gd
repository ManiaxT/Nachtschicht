extends "res://titan_fittings.gd"

const PIT=Vector3(15.5,0,17.)
const DESK=Vector3(PIT.x,0,4.75)
const RED="cc3826"
const SIGNAL="ff4a26"

class SiloController:
	extends RefCounted
	var rocket_node: Node3D
	var base_rocket_pos := Vector3.ZERO
	var status_label: Label3D
	var alert_lights: Array[OmniLight3D] = []
	var ceiling: Array[StandardMaterial3D] = []
	var pit_light: OmniLight3D
	var pit_glow: MeshInstance3D
	var pit_mat: StandardMaterial3D
	var beacon_mat: StandardMaterial3D
	var phase_t := 0.0

	func apply_state(hv: bool, launch_active: bool, progress: float = 0.0):
		if is_instance_valid(status_label):
			if launch_active:
				status_label.text = "STARTSEQUENZ AKTIV"
				status_label.modulate = Color("ff5636")
			elif hv:
				status_label.text = "STARTBEREIT  ·  +100 %"
				status_label.modulate = Color("69ffb3")
			else:
				status_label.text = "HOCHSPANNUNG FEHLT"
				status_label.modulate = Color("ff9e52")
		if is_instance_valid(beacon_mat):
			beacon_mat.emission = Color("ff3218") if launch_active else (Color("5effa6") if hv else Color("ff9030"))
			beacon_mat.albedo_color = beacon_mat.emission
			beacon_mat.emission_energy_multiplier = 3.2 if launch_active else (1.5 if hv else 0.7)
		if launch_active:
			_alarm(progress)
			return
		for i in ceiling.size():
			ceiling[i].albedo_color=Color("ffdfaa") if hv else Color("cda579")
			alert_lights[i].light_energy=0.15 if hv else 0.0
		pit_light.light_energy=0.65 if hv else 0.18
		pit_mat.albedo_color=Color(1.0,0.45,0.12,0.14 if hv else 0.04)
		rocket_node.position=base_rocket_pos

	func _alarm(progress:float):
		# Three stages at 75, 50 and 20 s remaining. The moving ceiling lenses
		# stay visible even when the compatibility renderer culls a local light.
		var mid=smoothstep(.30,.37,progress)
		var final=smoothstep(.70,.77,progress)
		var sweep=phase_t*3.1+maxf(0.,progress-1.0/3.0)*75.0*1.1+maxf(0.,progress-11.0/15.0)*75.0*1.5
		var tint=Color("ff8235").lerp(Color("ff3521"),mid)
		for i in alert_lights.size():
			var pulse=pow(.5+.5*cos(sweep-i*PI*.5),2.0)
			alert_lights[i].light_energy=.26+pulse*(1.55+mid*.48+final*.46)
			ceiling[i].albedo_color=Color("85261c").lerp(tint,.25+.75*pulse)
		pit_light.light_energy=(1.35+progress*2.15+final*.75)*(.94+.06*sin(phase_t*14.0))
		pit_mat.albedo_color=Color(1.0,lerpf(.42,.71,progress),.14,lerpf(.22,.62,progress))
		beacon_mat.emission_energy_multiplier=1.5+(1.0+final*.7)*(.5+.5*sin(sweep))
		var amp=lerpf(.009,.042,progress)
		rocket_node.position=base_rocket_pos+Vector3(sin(phase_t*53.0),0.0,cos(phase_t*61.0))*amp

	func tick(dt: float, hv: bool, launch_active: bool, progress: float):
		phase_t+=dt
		if launch_active: _alarm(progress)
		elif hv: pit_light.light_energy=.65+.13*sin(phase_t*2.2)

func build(bunker):
	var root=bunker.root
	var ctl=SiloController.new()
	shaft(bunker,ctl)
	mount(root,"Schacht")
	var shaft_node=root.get_node("Schacht")
	var r_node=Node3D.new()
	r_node.name="Rakete"
	shaft_node.add_child(r_node)
	rocket(r_node)
	mount(r_node,"Rumpf")
	console(bunker)
	mount(root,"Startpult")
	glazing(root)
	structure(bunker)
	mount(root,"Silotraeger")
	supplies(bunker)
	mount(root,"Silolager")
	# Dynamic launch alarm lights, pit ignition glow & console status readout (all StandardMaterial3D).
	ctl.rocket_node=r_node
	ctl.base_rocket_pos=r_node.position
	ctl.beacon_mat=StandardMaterial3D.new()
	ctl.beacon_mat.albedo_color=Color("ff9030")
	ctl.beacon_mat.emission_enabled=true
	ctl.beacon_mat.emission=Color("ff9030")
	ctl.beacon_mat.emission_energy_multiplier=0.7
	var pole_mat=StandardMaterial3D.new()
	pole_mat.albedo_color=Color("2a343b")
	pole_mat.roughness=0.45
	pole_mat.metallic=0.78
	for j in 4:
		var ang=j*TAU/4.0+PI*0.25
		var pos=PIT+Vector3(cos(ang)*5.35,1.52,sin(ang)*5.35)
		# Steel mounting pedestal connecting warning beacon cleanly down to the safety guardrail.
		var stalk=MeshInstance3D.new()
		var sm=CylinderMesh.new()
		sm.top_radius=0.065; sm.bottom_radius=0.085; sm.height=0.58; sm.radial_segments=10
		sm.material=pole_mat
		stalk.mesh=sm
		stalk.position=pos-Vector3(0,0.34,0)
		stalk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(stalk)
		var base_cap=MeshInstance3D.new()
		var bcm=CylinderMesh.new()
		bcm.top_radius=0.14; bcm.bottom_radius=0.15; bcm.height=0.09; bcm.radial_segments=12
		bcm.material=pole_mat
		base_cap.mesh=bcm
		base_cap.position=pos-Vector3(0,0.08,0)
		base_cap.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(base_cap)
		var bulb=MeshInstance3D.new()
		var bm=CylinderMesh.new()
		bm.top_radius=0.11; bm.bottom_radius=0.12; bm.height=0.22; bm.radial_segments=14
		bm.material=ctl.beacon_mat
		bulb.mesh=bm
		bulb.position=pos+Vector3(0,0.06,0)
		bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(bulb)
		var cap=MeshInstance3D.new()
		var cm_cap=CylinderMesh.new()
		cm_cap.top_radius=0.125; cm_cap.bottom_radius=0.125; cm_cap.height=0.04; cm_cap.radial_segments=14
		cm_cap.material=pole_mat
		cap.mesh=cm_cap
		cap.position=pos+Vector3(0,0.18,0)
		cap.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(cap)
		var al=OmniLight3D.new()
		al.position=pos+Vector3(cos(ang)*0.6,0.3,sin(ang)*0.6)
		al.light_color=Color("ff3c20")
		al.light_energy=0.0
		al.omni_range=8.6
		al.light_specular=.14
		al.omni_attenuation=.64
		al.distance_fade_enabled=true
		al.distance_fade_begin=24.0
		al.distance_fade_length=8.0
		root.add_child(al)
		ctl.alert_lights.append(al)
	ctl.pit_mat=StandardMaterial3D.new()
	ctl.pit_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ctl.pit_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ctl.pit_mat.albedo_color=Color(1.0,0.45,0.12,0.04)
	var pg=MeshInstance3D.new()
	var cm=CylinderMesh.new()
	cm.top_radius=4.95; cm.bottom_radius=4.95; cm.height=0.18; cm.radial_segments=32; cm.rings=0
	cm.material=ctl.pit_mat
	pg.mesh=cm
	pg.position=PIT-UP*5.75
	pg.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pg)
	ctl.pit_glow=pg
	var pl=OmniLight3D.new()
	pl.position=PIT-UP*3.6
	pl.light_color=Color("ff7e28")
	pl.light_energy=0.25
	pl.omni_range=10.4
	pl.light_specular=.1
	pl.omni_attenuation=.76
	root.add_child(pl)
	ctl.pit_light=pl
	var lbl=Label3D.new()
	lbl.text="HOCHSPANNUNG FEHLT"
	lbl.position=DESK+Vector3(0.0,2.52,0.25)
	lbl.font_size=40
	lbl.pixel_size=0.0056
	lbl.modulate=Color("ff9e52")
	lbl.outline_size=10
	lbl.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	lbl.visibility_range_end=22.0
	lbl.visibility_range_end_margin=4.0
	root.add_child(lbl)
	ctl.status_label=lbl
	return ctl

func shaft(bunker,ctl:SiloController):
	var guard=CollisionShape3D.new()
	guard.shape=CylinderShape3D.new()
	guard.shape.radius=5.45
	guard.shape.height=4.12
	guard.position=PIT+UP*2.06
	bunker.body.add_child(guard)
	# The inner apron overlaps the circular cutout. The entire pit lies behind
	# the original guard collider and is excluded from pathfinding.
	cyl(PIT-UP*6.026,5.23,.152,"111921",RUBBER,VERTICAL,72)
	ring(PIT-UP*2.943,5.276,5.024,6.102,"172630",PAINT,VERTICAL,80)
	for h in [-5.,-3.48,-1.96,-.44]:
		ring(PIT+UP*h,5.108,4.676,.193,IRON,STEEL,VERTICAL,80)
		ring(PIT+UP*(h-.128),4.975,4.762,.053,"ec9231",LIGHT,VERTICAL,80)
	ring(PIT+UP*.071,5.555,4.94,.163,GRAPHITE,STEEL,VERTICAL,96)
	ring(PIT+UP*.144,5.18,5.07,.037,NICKEL,CHROME,VERTICAL,96)
	ring(PIT+UP*.012,9.25,9.117,.009,YELLOW,PAINT,VERTICAL,112)
	for j in 28:
		var b=Basis(UP,j*TAU/28)
		var post=PIT+b.z*5.352
		cyl(post+UP*.676,.05,1.119,YELLOW,ENAMEL,VERTICAL,10)
		cyl(post+UP*.226,.118,.168,IRON,STEEL,VERTICAL,8)
		if j%2==0:
			var guide=PIT+b.z*4.767
			box(guide-UP*3.,Vector3(.289,5.9,.285),IRON,STEEL,0.,b)
			box(guide-b.z*.152-UP*2.79,Vector3(.093,5.13,.052),COPPER,BRASS,0.,b)
			var join=PIT+b.z*3.13-UP*1.107
			box(join,Vector3(.352,.356,3.55),GRAPHITE,STEEL,0.,b)
			box(join+UP*.167,Vector3(.162,.056,3.5),YELLOW,PAINT,0.,b)
		if j%7==0:
			cyl(post+UP*1.255,.118,.177,GRAPHITE,PAINT,VERTICAL,12)
			cyl(post+UP*1.412,.104,.161,SIGNAL,LIGHT,VERTICAL,12,.026)
			local_light(bunker.root,PIT+b.z*3.272-UP*.785,"ff953a",1.1,3.8).light_specular=.14
		for k in [-1,1]:
			box(PIT+b.z*5.832+UP*.014+b.x*k*.177,Vector3(.162,.009,.473),YELLOW,PAINT,0.,b*Basis(UP,-.4))
	for h in [.627,1.18]:
		ring(PIT+UP*h,5.409,5.299,.097,YELLOW,ENAMEL,VERTICAL,96)
	# Concentric ceiling tracks leave the red tip visible all around the pit.
	for r in [3.1,5.472,7.867]:
		ring(PIT+UP*3.964,r+.164,r-.142,.244,IRON,STEEL,VERTICAL,96)
		ring(PIT+UP*3.827,r+.071,r-.064,.032,MILK,ENAMEL,VERTICAL,96)
	var lenses=H.new()
	for j in 12:
		var b=Basis(UP,j*TAU/12)
		var lamp=PIT+b.z*5.46+UP*3.672
		box(lamp,Vector3(1.46,.21,.478),GRAPHITE,PAINT,.048,b)
		lenses.box(lamp-UP*.115,Vector3(1.277,.067,.329),MILK,ENAMEL,0.,b)
		if j%3==2:
			var lens=StandardMaterial3D.new()
			lens.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			lenses.attach(bunker.root).material_override=lens
			ctl.ceiling.append(lens)
			lenses=H.new()
		if j%3==0:
			local_light(bunker.root,lamp-UP*.41,"ffd197",1.24,6.6).light_specular=.13

func rocket(parent, in_shaft=true):
	var white="eee6c9"
	turned(PIT,VERTICAL,[[2.505,1.146],[2.12,1.279],[.55,1.46],[-.44,1.52],[-5.92,1.52]],white,ENAMEL,72)
	turned(PIT,VERTICAL,[[3.994,.067],[3.885,.203],[3.366,.652],[2.898,.957],[2.489,1.15]],RED,ENAMEL,64)
	cyl(PIT+UP*2.506,1.17,.094,GRAPHITE,STEEL,VERTICAL,72)
	for h in [-4.3,-1.72,-.34,.455]:
		ring(PIT+UP*h,1.544 if h<0 else 1.49,1.39,.093,NICKEL,STEEL,VERTICAL,72)
	for j in 24:
		var b=Basis(UP,j*TAU/24)
		for k in 2:
			var h=.7+k*.335
			var r=1.46-(h-.55)*.115
			box(PIT+b.z*r+UP*h,Vector3(r*.265,.339,.022),DARK if (j+k)%2 else white,ENAMEL,0.,b*Basis(X,-.115))
		if j%6==0:
			legend(parent,PIT+b.z*1.356+UP*1.794,"06",.86,b*Basis(X,-.115),GRAPHITE)
			box(PIT+b.z*1.552-UP*2.84,Vector3(.22,5.686,.208),RED,ENAMEL,.041,b)
		cyl(PIT+b.z*1.169+UP*2.503,.028,.045,MILK,STEEL,b,6)
	if not in_shaft: return
	local_light(parent,PIT+Vector3(1.74,2.638,-2.16),"e6f4ff",.85,4.9).light_specular=.12
	local_light(parent,PIT+Vector3(-1.7,2.236,2.348),"ffcc87",.88,4.9).light_specular=.12

func console(bunker):
	var root=bunker.root
	bunker.solid(DESK+UP*.833,Vector3(4.,1.666,1.58))
	for k in [-1,1]:
		var side=DESK+X*k*1.36
		box(side+UP*.105,Vector3(.913,.21,1.248),DARK,STEEL,.049)
		box(side+UP*.51,Vector3(.684,.824,1.049),IRON,PAINT,.08)
		vents(side+UP*.494+Z*.528,.492,6)
		box(side+UP*.566-Z*.549,Vector3(.41,.429,.083),MILK,ENAMEL,.046)
		cable([side+UP*.688,side+Vector3(-.44*k,.371,-.16),side+Vector3(-.53*k,.082,-.241)],.062,DARK)
	var core=DESK+UP*.997
	box(core,Vector3(3.46,.344,1.53),GRAPHITE,STEEL,.094)
	var slope=Basis(X,-1.086)
	var p=DESK+Vector3(0,1.329,-.039)
	box(p,Vector3(3.772,1.482,.303),MILK,ENAMEL,.107,slope,.043)
	for k in [-1,1]:
		var cheek=p+X*k*1.852
		box(cheek,Vector3(.274,1.661,.472),RED,ENAMEL,.114,slope,.038)
		box(cheek+X*k*.145,Vector3(.036,1.396,.065),NICKEL,CHROME,0.,slope)
		for end in [-1,1]:
			screw(p+slope.z*.157+slope.y*end*.603+X*k*1.637,.03,slope)
	for d in [-1.33,-.738]:
		meter(p+Vector3(d,0,0)+slope.y*.279+slope.z*.195,.254,slope)
	for i in 6:
		var key=p-X*(1.524-i*.21)-slope.y*.299+slope.z*.187
		cyl(key,.076,.085,DARK,RUBBER,slope,12)
		rod(key,key+slope.z*.114+slope.y*.046,.023,NICKEL,CHROME,8)
		cyl(key+slope.z*.12+slope.y*.046,.04,.096,OXIDE if i==0 else GRAPHITE,ENAMEL,SIDE,10)
		box(key-slope.y*.183,Vector3(.121,.065,.043),TUBE if i<4 else BULB,LIGHT,.013,slope)
	var crt=p+slope.z*.236+X*.209
	cyl(crt,.58,.21,DARK,STEEL,slope,40,.028)
	ring(crt+slope.z*.109,.526,.457,.053,NICKEL,CHROME,slope,40)
	cyl(crt+slope.z*.124,.461,.043,"082c25",ENAMEL,slope,40)
	var display=MeshInstance3D.new()
	display.mesh=QuadMesh.new()
	display.mesh.size=Vector2(.896,.896)
	display.transform=Transform3D(slope,crt+slope.z*.148)
	display.material_override=ShaderMaterial.new()
	display.material_override.shader=preload("res://titan_radar.gdshader")
	display.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(display)
	var key=p+X*1.246+slope.z*.214-slope.y*.132
	box(key,Vector3(.741,.762,.106),GRAPHITE,PAINT,.069,slope)
	caution(key+slope.z*.067-slope.y*.291,.684,slope)
	cyl(key+slope.z*.104,.24,.093,IRON,STEEL,slope,24)
	cyl(key+slope.z*.181,.205,.117,"f12e1d",ENAMEL,slope,24,.036)
	glass.box(key+slope.z*.295,Vector3(.636,.592,.034),CREAM,GLASS,.063,slope)
	for k in [-1,1]:
		glass.box(key+slope.z*.174+X*k*.303,Vector3(.028,.591,.248),CREAM,GLASS,0.,slope)
		cyl(key+slope.z*.275+slope.y*.298+X*k*.207,.063,.151,NICKEL,CHROME,SIDE,12)
	var beacon=p+Vector3(1.32,.493,-.419)
	cyl(beacon,.178,.161,GRAPHITE,STEEL,VERTICAL,16)
	cyl(beacon+UP*.192,.132,.276,SIGNAL,LIGHT,VERTICAL,20,.059)
	for h in [.121,.268]: ring(beacon+UP*h,.143,.122,.021,IRON,STEEL,VERTICAL,20)
	local_light(root,beacon+UP*.103+Z*.193,"ff4833",1.02,1.43)
	box(core+Z*.769-UP*.058,Vector3(2.07,.312,.08),RED,ENAMEL,.048)
	legend(root,core+Z*.819-UP*.058,"RAKETENSTART",1.6)
	local_light(root,p+UP*1.451+Z*.57,"ffe8c8",.97,4.56).light_specular=.16
	bay_border(DESK,4.9,2.49,MILK)

func structure(bunker):
	for x in [6.8,26.8]:
		for z in [6.6,27.4]:
			var p=Vector3(x,0,z)
			bunker.solid(p+UP*2.06,Vector3(1.59,4.12,1.59))
			box(p+UP*2.06,Vector3(1.427,4.12,1.427),"78817c",C.CONCRETE,.075)
			for h in [.269,3.83]:
				box(p+UP*h,Vector3(1.618,.538,1.618),GRAPHITE,STEEL,.061)
			for h in [.626,1.195,3.519]:
				box(p+UP*h,Vector3(1.451,.099,1.451),YELLOW,PAINT)
			for b in [FRONT,REAR,WEST,SIDE]:
				var face=p+b.z*.719
				caution(face+UP*.916,1.337,b)
				if b.z.dot(PIT-p)>0:
					cage_lamp(face+UP*2.49,b)
					local_light(bunker.root,face+b.z*.474+UP*2.458,"ffbc69",1.25,3.67)
	for x in [2.26,6.8,26.8,29.418]:
		beam(Vector3(x,3.972,17.),33.53)
	for z in [3.,6.6,27.4,31.]:
		beam(Vector3(15.5,3.947,z),30.61,SIDE)
	for x in [.609,30.398]:
		for i in 3:
			cyl(Vector3(x,3.124+i*.257,17.),.108,33.52,COPPER if i==1 else IRON,STEEL,FRONT,14)
	for z in [.493,33.497]:
		for i in 3:
			cyl(Vector3(15.5,3.127+i*.257,z),.11,30.55,IRON if i else JADE,STEEL,SIDE,14)
		for j in 6:
			var b=FRONT if z<5. else REAR
			var w=Vector3(2.917+j*4.993,0,z)
			for s in [-1,1]:
				box(w+X*2.228*s+UP*1.892,Vector3(.191,3.82,.38),IRON,STEEL)
			box(w+UP*2.26,Vector3(3.783,.988,.136),GRAPHITE,STEEL,.036,b)
			vents(w+UP*2.26+b.z*.072,3.361,10,b)
			cage_lamp(w+UP*2.45-X*2.229+b.z*.21,b)

func supplies(bunker):
	for p in [Vector3(3.,0,4.62),Vector3(24.67,0,31.735),Vector3(4.,0,29.93)]:
		bunker.solid(p+UP*.767,Vector3(2.92,1.534,1.607))
		for k in [-1,1]: crate(p+X*k*.73,1.379,1.45,.807)
		crate(p+X*.618+UP*.843,1.329,1.307,.719,Basis(UP,.07))
		bay_border(p,3.446,2.18,MILK)
	for z in [10.26,23.74]:
		var cart=Vector3(1.517,0,z)
		bunker.solid(cart+UP*1.136,Vector3(1.349,2.272,2.971))
		box(cart+UP*.247,Vector3(1.233,.143,2.927),YELLOW,ENAMEL,.041)
		for s in [-1,1]:
			for k in [-1,1]:
				cyl(cart+Vector3(.498*k,.136,1.131*s),.153,.103,DARK,RUBBER,SIDE,12)
		for j in [-1,0,1]:
			var p=cart+Z*j*.871
			cyl(p+UP*1.189,.341,1.723,JADE if j else OXIDE,ENAMEL,VERTICAL,20,.13)
			cyl(p+UP*1.647,.349,.16,MILK,PAINT,VERTICAL,16)
			cyl(p+UP*2.101,.103,.196,COPPER,BRASS,VERTICAL,14)
			handwheel(p+UP*2.221,.133,VERTICAL,OXIDE)
		for h in [.788,1.382]:
			box(cart+UP*h+X*.367,Vector3(.068,.066,2.71),NICKEL,STEEL)
		for k in [-1,1]:
			cyl(cart+UP*.886+Z*k*1.332+X*.368,.048,1.252,IRON,STEEL,VERTICAL,10)
