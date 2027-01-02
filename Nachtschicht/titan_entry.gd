extends "res://workshop.gd"
# Shared metalwork for the civil defence shelter, descent and wash room.
const C = preload("res://material_library.gd")
const DARK = "172e38"
const IRON = "465a60"
const CREAM = "f8eaca"
const YELLOW = "f5b634"
const OXIDE = "ba432b"
const SEA = "237b79"
const BULB = "ffce7e"
const TUBE = "acfff2"
const REAR = Basis(UP,PI)
const WEST = Basis(UP,-PI/2)

static func legend(parent,p,word,width,b=FRONT,col=CREAM):
	var label=lettering(parent,p,word,col,.003,"display",b)
	label.pixel_size=width/maxf(1.,label.font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x)
	label.visibility_range_end=32.
	return label

static func local_light(parent,p,col,power,reach):
	var lamp=OmniLight3D.new()
	lamp.position=p
	lamp.light_color=Color(col)
	lamp.light_energy=power
	lamp.omni_range=reach
	lamp.light_specular=.48
	lamp.distance_fade_enabled=true
	lamp.distance_fade_begin=18.
	lamp.distance_fade_length=6.
	parent.add_child(lamp)
	return lamp

func handwheel(p,r,b,col):
	ring(p,r,.86*r,.15*r,col,ENAMEL,b,24)
	for i in 3:
		var arm=b*Basis(Z,i*TAU/3)
		rod(p,p+arm.x*r*.92,.058*r,col,ENAMEL,6)
	cyl(p,.21*r,.25*r,IRON,STEEL,b,10)
	cyl(p+b.z*.15*r,.12*r,.1*r,CREAM,CHROME,b,6)

func cage_lamp(p,b):
	box(p,Vector3(.32,.54,.11),DARK,PAINT,.105,b,.02)
	cyl(p+b.z*.084,.111,.36,BULB,LIGHT,b*VERTICAL,12,.04)
	for j in [-1,0,1]:
		ring(p+b.z*.084+b.y*.12*j,.133,.119,.021,IRON,STEEL,b*VERTICAL,12)
	for k in [-1,1]:
		box(p+b.z*.196+b.x*.062*k,Vector3(.014,.39,.016),IRON,STEEL,0,b)

func caution(p,width,b=FRONT):
	box(p,Vector3(width,.145,.01),YELLOW,PAINT,0.,b)
	var count=floori(width/.23)
	for i in count:
		box(p+b.x*((i-(count-1)*.5)*.23)+b.z*.008,Vector3(.102,.115,.008),DARK,PAINT,0.,b*Basis(Z,.56))

func trefoil(p,r,b):
	cyl(p,r,.023,YELLOW,ENAMEL,b,40)
	ring(p+b.z*.012,r*.97,r*.89,.012,DARK,PAINT,b,40)
	cyl(p+b.z*.021,.13*r,.01,DARK,PAINT,b)
	ink(DARK,PAINT)
	for i in 3:
		var o=p+b.z*.025
		for j in 10:
			var a=b*X.rotated(Z,i*TAU/3+j*PI/30)
			var c=b*X.rotated(Z,i*TAU/3+(j+1)*PI/30)
			quad(o+a*.23*r,o+c*.23*r,o+c*.78*r,o+a*.78*r)

func shelter(town):
	# Mount everything relative to the angled front wall of the underground passage.
	var mount=Node3D.new()
	mount.name="Schutzraum"
	town.add_child(mount)
	mount.transform=Transform3D(town.frame(1),town.at(1,55.25,-12.76))
	# Civil defence medallion over the entrance, visible from the lawn.
	var outside=Vector3(-3.62,3.44,3.46)
	cyl(outside,.503,.21,DARK,PAINT,WEST,32,.02)
	trefoil(outside-X*.123,.459,WEST)
	for side in [-1,1]:
		var pier=Vector3(-2.992,0,3.46+side*2.755)
		box(pier+UP*.75,Vector3(1.34,1.39,.058),"3f605e",PAINT,0.,WEST)
		box(pier+UP*1.43-X*.045,Vector3(1.35,.067,.04),YELLOW,ENAMEL,0.,WEST)
		cage_lamp(pier+UP*2.34-X*.07,WEST)
		var back=Vector3(2.57,.58,3.46+side*2.59)
		box(back,Vector3(1.76,1.08,.06),"3f605e",PAINT,.04,WEST)
		box(back+UP*.5-X*.04,Vector3(1.76,.051,.035),YELLOW,ENAMEL,0,WEST)
		# Framed steel jambs, kept outside the 3.88 m opening.
		var edge=Vector3(2.105*side,1.43,.2)
		box(edge,Vector3(.33,2.86,.42),DARK,STEEL,.045,FRONT,.025)
		box(edge+Z*.218,Vector3(.238,2.72,.055),"658180",PAINT,.027,FRONT,.01)
		for j in 8:
			cyl(edge+UP*(j-3.5)*.347+Z*.257,.04,.027,CREAM,STEEL,FRONT,6)
		for y in [.18,1.03,2.76]:
			box(Vector3(side*2.105,y,.45),Vector3(.28,.11,.08),YELLOW,ENAMEL,.012)
		cage_lamp(Vector3(side*2.5,2.43,.185),FRONT)
		# Inset rail and low kick plate on the return to the lawn.
		box(Vector3(side*2.42,.39,.146),Vector3(.62,.67,.06),IRON,PAINT)
		box(Vector3(side*1.79,.051,.77),Vector3(.12,.015,1.18),YELLOW,PAINT)
	legend(mount,Vector3(2.518,2.1,1.08),"←  UG",.82,WEST,YELLOW)
	var vent=Vector3(2.555,2.38,5.86)
	box(vent,Vector3(1.42,.74,.1),DARK,PAINT,.08,WEST)
	for j in 8:
		box(vent+UP*(j-3.5)*.081-X*.067,Vector3(1.25,.04,.07),"7a9692",STEEL,0,WEST)
	box(Vector3(0,2.978,.524),Vector3(4.5,.426,.26),DARK,ENAMEL,.074,FRONT,.022)
	box(Vector3(0,2.94,.669),Vector3(1.48,.082,.043),BULB,LIGHT)
	for s in [-1,1]:
		for i in 3:
			box(Vector3(s*(1.38+i*.186),2.94,.663),Vector3(.106,.212,.015),YELLOW,ENAMEL,0.,Basis(Z,-s*.43))
	caution(Vector3(0,.053,.678),3.88,VERTICAL)
	var plate=Vector3(-2.54,1.46,.212)
	box(plate,Vector3(.49,.85,.155),DARK,PAINT,.047,FRONT,.018)
	box(plate+Z*.084,Vector3(.43,.75,.031),IRON,STEEL,.04)
	legend(mount,plate+Z*.108+UP*.278,"ZUGANG",.33)
	for i in 4:
		box(plate+Z*.107-UP*(.18+i*.038),Vector3(.25,.016,.018),DARK,RUBBER)
	var signal_light=MeshInstance3D.new()
	signal_light.mesh=SphereMesh.new()
	signal_light.scale=Vector3(.24,.24,.14)
	signal_light.position=plate+UP*.035+Z*.124
	signal_light.material_override=StandardMaterial3D.new()
	signal_light.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mount.add_child(signal_light)
	ring(plate+UP*.035+Z*.116,.151,.113,.063,CREAM,STEEL)
	local_light(mount,Vector3(0,2.45,1.27),"ffdb9c",1.6,4.2)
	attach(mount).material_override=C.exterior_material()
	return signal_light

# Both leaves use the same local origin as the gate. Offset the baked panels
# by the hinge position so the handle and lettering follow the moving steel.
func blast_leaf(pivot,side):
	var offset=pivot.position
	box(Vector3(.97*side,1.42,0),Vector3(1.94,2.84,.18),IRON,STEEL,.035)
	var center=Vector3(.961*side,1.43,.125)
	box(center,Vector3(1.887,2.735,.107),"455f61",C.LACQUER,.065,FRONT,.026)
	box(center+Z*.064,Vector3(1.596,2.4,.08),DARK,RUBBER,.18)
	box(center+Z*.085,Vector3(1.491,2.292,.09),"336061",C.LACQUER,.136,FRONT,.028)
	caution(center-UP*.78+Z*.142,1.375)
	for j in 7:
		for dx in [-.87,.87]:
			cyl(center+Vector3(dx,(j-3)*.396,.065),.035,.035,"afae92",STEEL,FRONT,6)
	for y in [.65,2.22]:
		var hinge=Vector3(side*1.71,y,.295)
		box(hinge,Vector3(.4,.212,.12),IRON,STEEL,.04)
		cyl(hinge+Z*.08,.093,.37,"95997e",BRASS,VERTICAL,12,.016)
	if side<0:
		var hub=Vector3(-.69,1.47,.35)
		cyl(hub-Z*.065,.518,.102,DARK,STEEL,FRONT,32,.02)
		cyl(hub,.434,.09,IRON,PAINT)
		for k in 4:
			var arm=Basis(Z,k*PI*.5)
			box(hub+arm.x*.374+Z*.027,Vector3(.59,.105,.067),"aeb5a8",STEEL,.017,arm)
	else:
		trefoil(Vector3(.929,1.82,.269),.392,FRONT)
	var skin=attach(pivot)
	skin.position=-offset
	skin.material_override=C.exterior_material()

func locking_wheel(pivot):
	handwheel(Vector3.ZERO,.359,FRONT,OXIDE)
	var wheel=attach(pivot)
	wheel.position=Vector3(-.69,1.47,.486)-pivot.position
	wheel.material_override=C.exterior_material()
	return wheel

func drainage(p,width,b=FRONT):
	# A recessed channel with a flush top. p is the centre of the bottom of the grate.
	box(p,Vector3(width,.015,.29),DARK,RUBBER,0,b)
	for k in [-1,1]:
		box(p+b.z*.154*k,Vector3(width,.022,.023),"92a7a5",STEEL,0,b)
	var n=ceili(width/.094)
	for i in n:
		box(p+UP*.007+b.x*((i+.5)*width/n-width*.5),Vector3(.037,.013,.26),IRON,STEEL,0,b)

func descent(parent,pitch,plane):
	# From the shelter to the turn, in bunker-local metres.
	var center=90.15
	for s in [-1,1]:
		var inner=plane+X*s*2.091
		box(inner+UP*.752,Vector3(.102,1.55,13.01),"31565d",PAINT,0,pitch)
		box(inner+UP*1.52,Vector3(.13,.072,13.01),YELLOW,ENAMEL,0,pitch)
		box(inner+UP*.145,Vector3(.143,.24,12.85),DARK,RUBBER,0,pitch)
		for j in 6:
			var foot=plane+X*s*1.827+pitch.z*((j-2.5)*2.46)
			rod(foot,foot+UP,.047,YELLOW,ENAMEL)
			box(foot+UP*.064,Vector3(.23,.135,.21),DARK,STEEL,0,pitch)
			rod(foot+UP*.78,foot+UP*.78+X*.22*s,.041,IRON)
		for h in [.56,1.]:
			var bar=plane+X*s*1.827+UP*h
			rod(bar-pitch.z*6.28,bar+pitch.z*6.28,.051 if h==1. else .03,YELLOW,ENAMEL)
		for j in 3:
			var base=inner+pitch.z*(4.68-j*4.68)
			var b=WEST if s==1 else SIDE
			cage_lamp(base+UP*1.96-X*s*.038,b)
			box(base+UP*.61-X*s*.06,Vector3(.39,.14,.026),DARK,STEEL,0,b)
			box(base+UP*.61-X*s*.08,Vector3(.297,.054,.03),BULB,LIGHT,0,b)
		# Utility pipes descend with the ramp, then continue over the landing.
		for d in [0.,.26]:
			var pipe=plane+X*(1.68-d)*s+UP*2.52
			var color="a75632" if d==0. else IRON
			rod(pipe-pitch.z*2.16,pipe+pitch.z*6.52,.083,color,STEEL,12)
			for k in 6:
				var p=pipe+pitch.z*(k*1.6-1.6)
				cyl(p,.106,.08,DARK,STEEL,pitch,12)
		for j in 3:
			var q=Vector3(center+s*2.056,0,22.17+j*3.43)
			box(q+UP*2.04,Vector3(.157,4.08,.25),IRON,PAINT)
			box(q+UP*1.6,Vector3(.168,.235,.259),YELLOW,ENAMEL)
			if j!=2:
				cage_lamp(q+UP*2.25-X*s*.11,WEST if s==1 else SIDE)
		for y in [1.01,1.31]:
			rod(Vector3(center+s*1.93,y,20.92),Vector3(center+s*1.93,y,29.45),.048,IRON)
		for i in 12:
			box(Vector3(center+s*1.51,.013,29.-i*.92),Vector3(.074,.01,.58),YELLOW,PAINT)
	for i in 3:
		local_light(parent,plane+UP*1.88+pitch.z*(4.68-i*4.68),"ffc483",2.3,4.)
	for i in 3:
		var q=plane+pitch.z*(.6+i*2.33)+UP*2.85
		box(q,Vector3(4.29,.17,.22),DARK,PAINT,0,pitch)
		box(q-UP*.115,Vector3(1.37,.047,.125),BULB,LIGHT,0,pitch)
	box(plane+pitch.z*2.28+UP*3.011,Vector3(4.31,.16,8.36),"3a5054",PAINT,0,pitch)
	drainage(Vector3(center,.012,29.24),4.09)
	# Paint arrows down the ramp. No changes to the continuous floor collider.
	for i in 3:
		var mark=plane+pitch.z*(4.9-i*.55)+pitch.y*.025
		for s in [-1,1]:
			box(mark+X*(s*.36),Vector3(.86,.011,.106),CREAM,PAINT,0,pitch*Basis(UP,-.48*s))
	var lip=Vector3(center,4.44,33.32)
	box(lip,Vector3(4.3,.83,.32),DARK,PAINT,.09)
	box(lip-UP*.12+Z*.18,Vector3(1.751,.062,.025),BULB,LIGHT)
	caution(lip-UP*.332+Z*.173,4.18)
	# Painted turn markers instead of a suspended name board.
	var turn=Vector3(89.3,1.83,13.55)
	for i in 3:
		for s in [-1,1]:
			box(turn+X*(i-1)*.92+UP*s*.33,Vector3(.899,.147,.011),YELLOW,PAINT,0.,Basis(Z,s*.86))
	for i in 2:
		cage_lamp(turn+X*(i*4.18-2.09)+UP*1.26,FRONT)
	for i in 4:
		for s in [-1,1]:
			box(Vector3(89.98-i*.69,.017,17.+s*.49),Vector3(.145,.012,1.15),YELLOW,PAINT,0,Basis(UP,s*.53))
	legend(parent,Vector3(92.28,2.45,17.),"AUSGANG  →",1.26,WEST)
	attach(parent)
