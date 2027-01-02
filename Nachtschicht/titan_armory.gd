extends "res://titan_fittings.gd"

const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const TABLE=Vector3(71.75,0,26.45)
const ARMOR=Vector3(78.55,0,32.916)
const BLUE="285c9b"
const NAVY="163758"
const RUST="bf532e"
const OLIVE="626843"
var tier_mats: Array[StandardMaterial3D]=[]
var armor_light: OmniLight3D
var armor_status: Label3D
var bench_light: OmniLight3D
var armor_flash:=0.
var bench_flash:=0.

func build(bunker):
	workbench(bunker)
	mount(bunker.root,"Waffenbank")
	armor_station(bunker)
	mount(bunker.root,"Ruestungsstation")
	storage(bunker)
	mount(bunker.root,"Arsenal")
	for x in [61.,67.,73.,79.,85.]:
		beam(Vector3(x,3.98,28.2),11.23)
	for i in 3:
		cyl(Vector3(72.25,3.514,30.64+i*.223),.093,27.,IRON if i else COPPER,STEEL,SIDE,12)
	for x in [64.32,71.75,78.55]:
		pendant(bunker.root,Vector3(x,3.064,30.095),RUST,BULB,.84,4.7)
	mount(bunker.root,"Depotlicht")
	apply_armor_state(0,0.,0.)
	return self

# Reuse display meshes from the gun editor. No pickups or inventory hooks.
func exhibit(parent,model,p,length,rot):
	var gun=Rules.gun(Rules.NAMES.find(model))
	var rifle=Guns.model(parent,gun,true,"605f49",false)
	var span=Guns.bounds_z(gun)
	var factor=length/(span.y-span.x)
	rifle.name="Exponat_"+model.replace(" ","")
	rifle.add_to_group("titan_display")
	rifle.transform=Transform3D(rot.scaled(Vector3.ONE*factor),p-rot.z*(span.x+span.y)*.5*factor)

func workbench(bunker):
	var root=bunker.root
	var p=TABLE
	bunker.solid(p+UP*.548,Vector3(5.65,1.096,1.81))
	bunker.body.get_child(-1).set_meta("ping",["station","Waffen-Werkbank"])
	bench_light=local_light(root,p+UP*2.15,"ffdf9d",1.0,4.2)
	for k in [-1,1]:
		var base=p+X*k*1.939
		box(base+UP*.487,Vector3(1.386,.967,1.548),GRAPHITE,STEEL,.045)
		for s in [-1,1]:
			var b=REAR if s<0 else FRONT
			var face=base+b.z*.773
			for i in 3:
				var d=face+UP*(.24+.275*i)
				box(d,Vector3(1.307,.242,.067),RUST,C.LACQUER,.023,b)
				box(d+b.z*.065,Vector3(.533,.044,.094),NICKEL,CHROME,.016,b)
				box(d+b.z*.037+b.x*.47,Vector3(.181,.077,.025),MILK,PAINT,0.,b)
		vents(base+X*k*.699+UP*.54,1.055,7,SIDE if k>0 else WEST)
		pendant(root,base+UP*2.813,JADE,"ffe5ad",1.94,4.65)
	box(p+UP*.263,Vector3(2.617,.176,1.343),IRON,STEEL)
	box(p+UP*.951,Vector3(5.578,.105,1.742),GRAPHITE,STEEL,.037)
	box(p+UP*1.035,Vector3(5.65,.135,1.803),"bb7e47",WOOD,.045,FRONT,.013)
	var top=p+UP*1.109
	box(top,Vector3(3.35,.017,1.433),JADE,RUBBER)
	for i in 12:
		box(top+Vector3((i-5.5)*.258,.011,-.66),Vector3(.018,.006,.064),MILK,PAINT)
	exhibit(root,"Kar98k",top+Vector3(-.233,.106,-.183),2.64,Basis(UP,-.13)*SIDE*Basis(Z,PI/2))
	exhibit(root,"Colt M1911",top+Vector3(.398,.077,.383),.495,Basis(UP,.34)*WEST*Basis(Z,PI/2))
	# Bench vice clamped to the western end.
	var vice=top-X*2.178-Z*.19
	cyl(vice+UP*.065,.308,.136,IRON,STEEL,VERTICAL,20)
	box(vice+UP*.222,Vector3(.496,.251,.681),BLUE,ENAMEL,.09)
	for k in [-1,1]:
		box(vice+UP*.358+Z*k*.224,Vector3(.447,.271,.161),BLUE,ENAMEL,.035)
		box(vice+UP*.496+Z*k*.209,Vector3(.485,.083,.194),NICKEL,STEEL,.01)
	cyl(vice+UP*.252-Z*.47,.075,.366,IRON,STEEL,FRONT,16)
	rod(vice+Vector3(-.223,.116,-.627),vice+Vector3(.223,.387,-.627),.027,NICKEL,CHROME)
	ammo_box(top+X*2.17+Z*.237,FRONT)
	for j in 2:
		for i in 6:
			var q=top+Vector3(1.926+i*.083,0,-.478+j*.094)
			cyl(q+UP*.087,.032,.183,"bd8c42",BRASS,VERTICAL,10)
			turned(q,VERTICAL,[[.247,.006],[.192,.024],[.166,.026]],COPPER,BRASS,10)
	bay_border(TABLE,6.287,2.77,MILK)

func ammo_box(p,b):
	box(p+UP*.19,Vector3(.899,.376,.441),OLIVE,PAINT,.038,b)
	box(p+UP*.385,Vector3(.934,.066,.477),"81844c",PAINT,.023,b)
	for k in [-1,1]:
		box(p+b.x*.318*k+UP*.318+b.z*.243,Vector3(.092,.161,.043),IRON,STEEL,0.,b)
		rod(p+b.x*k*.148+UP*.406,p+b.x*k*.148+UP*.483,.019,NICKEL,STEEL,8)
	rod(p-b.x*.16+UP*.488,p+b.x*.16+UP*.488,.026,DARK,RUBBER,10)
	for i in 3:
		box(p+b.z*.224+UP*(.149+i*.049),Vector3(.269-i*.039,.019,.01),YELLOW,PAINT,0.,b)

func armor_station(bunker):
	var root=bunker.root
	var p=ARMOR
	bunker.solid(p+UP*1.497-Z*.193,Vector3(3.096,2.994,1.752))
	bunker.body.get_child(-1).set_meta("ping",["station","Rüstungsstation"])
	box(p+UP*.127,Vector3(2.957,.238,1.358),NAVY,STEEL,.077)
	box(p+UP*1.531,Vector3(3.088,2.868,1.342),BLUE,ENAMEL,.246,REAR,.077,6)
	box(p+UP*1.57-Z*.647,Vector3(2.869,2.54,.133),NICKEL,CHROME,.175,REAR,.026)
	box(p+UP*1.57-Z*.687,Vector3(2.786,2.465,.139),MILK,ENAMEL,.139,REAR,.017)
	var fascia=p+UP*2.563-Z*.766
	legend(root,fascia+X*.18-Z*.012,"RÜSTUNGSSTATION",2.032,REAR,NAVY)
	var badge=fascia-X*1.115-Z*.019
	cyl(badge,.192,.046,BLUE,ENAMEL,REAR,6)
	for i in 3:
		for k in [-1,1]:
			box(badge+Vector3(k*.05,.079-i*.063,-.027),Vector3(.113,.029,.009),MILK,PAINT,0.,Basis(Z,k*.403))
	# Recessed navy backing with side rails and an articulated vest on a hanger.
	var bay=p+Vector3(-.367,1.488,-.763)
	box(bay,Vector3(1.874,1.75,.081),NAVY,ENAMEL,.089,REAR)
	box(bay-Z*.039,Vector3(1.676,1.565,.046),"0c242f",RUBBER,.052,REAR)
	box(bay+UP*.762-Z*.107,Vector3(1.298,.066,.106),TUBE,LIGHT,.018)
	var vest=bay-Z*.158
	cyl(vest-UP*.113,.046,1.245,NICKEL,STEEL,VERTICAL,14)
	for k in [-1,1]:
		var strap=vest+X*k*.283
		box(strap+UP*.414,Vector3(.198,.461,.132),"585d49",CLOTH,.066,REAR*Basis(Z,k*.224))
		box(strap+UP*.488-Z*.086,Vector3(.18,.093,.058),COPPER,BRASS,.018)
		var bar=bay+X*k*.742-Z*.105
		cyl(bar,.036,1.369,NICKEL,CHROME,VERTICAL,12)
		for h in [-.297,.257]:
			box(bar+UP*h-X*k*.102,Vector3(.321,.091,.156),IRON,STEEL,.017)
			box(bar+UP*h-X*k*.231,Vector3(.096,.161,.182),YELLOW,ENAMEL,.017)
	# Faceted overlapping chest plates wrap towards the shoulders.
	for i in 4:
		var w=[.885,1.078,1.003,.892][i]
		var y=.305-.221*i
		var col=["94a6aa","667e88","566b74","435965"][i]
		for k in [-1,1]:
			var tilt=Basis(UP,-.211*k)
			box(vest+Vector3(k*w*.246,y,-.101),Vector3(w*.511,.258,.108),col,STEEL,.046,tilt,.013)
			cyl(vest+Vector3(k*w*.395,y+.047,-.128),.022,.03,MILK,CHROME,REAR,8)
	box(vest-UP*.493-Z*.115,Vector3(1.038,.169,.175),"514636",CLOTH,.024)
	box(vest-UP*.493-Z*.217,Vector3(.214,.142,.051),NICKEL,STEEL,.021)
	var rack=bay+X*1.34
	box(rack,Vector3(.694,1.698,.088),NAVY,PAINT,.041,REAR)
	tier_mats.clear()
	for i in 3:
		var plate=rack+UP*(.572-.328*i)-Z*.115
		box(plate,Vector3(.542,.266,.127),"9cb0b7",STEEL,.077,REAR*Basis(X,-.24),.03)
		box(plate-UP*.146-Z*.051,Vector3(.595,.041,.219),COPPER,BRASS,.012)
		var ind=MeshInstance3D.new()
		var cm=CylinderMesh.new()
		cm.top_radius=.051
		cm.bottom_radius=.051
		cm.height=.056
		cm.radial_segments=12
		ind.mesh=cm
		ind.transform=Transform3D(REAR*Basis(X,PI*.5),bay+UP*(-1.019)+X*(i-1)*.139-Z*.015)
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color("1b2c36")
		ind.material_override=mat
		ind.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(ind)
		tier_mats.append(mat)
	var lever=rack-UP*.518-Z*.114
	cyl(lever,.139,.128,IRON,STEEL,REAR,16)
	rod(lever,lever+Vector3(.067,.141,-.215),.041,NICKEL,CHROME)
	cyl(lever+Vector3(.067,.141,-.215),.068,.339,OXIDE,ENAMEL,SIDE,16,.014)
	for k in [-1,1]: vents(p+Vector3(k*.926,.465,-.765),.515,3,REAR)
	armor_light=local_light(root,vest+UP*.387-Z*1.12,"a4f3ff",.43,2.43)
	armor_light.light_specular=.09
	armor_status=legend(root,p+UP*2.26-Z*.78,"PANZERUNG I–III",1.48,REAR,"a4f3ff")
	armor_status.pixel_size=minf(armor_status.pixel_size,.0022)
	caution(p-Z*1.247+UP*.015,3.208,VERTICAL)

func storage(bunker):
	var root=bunker.root
	var lockers=Vector3(64.53,0,33.205)
	bunker.solid(lockers+UP*1.381,Vector3(7.409,2.762,1.017))
	for j in 8:
		var door=lockers+X*(j-3.5)*.923
		cabinet(door,.924,2.724,.971,RUST if j%3 else OXIDE,REAR)
		vents(door+UP*2.26-Z*.54,.581,5,REAR)
		vents(door+UP*.48-Z*.54,.581,4,REAR)
		box(door+UP*1.889-Z*.537,Vector3(.327,.153,.015),CREAM,PAINT,0.,REAR)
		legend(root,door+UP*1.885-Z*.552,"A%02d"%(j+1),.206,REAR,GRAPHITE).visibility_range_end=13.
	for i in 3:
		var p=Vector3(69.71+2.598*i,0,33.17)
		bunker.solid(p+UP*1.336,Vector3(2.58,2.673,1.092))
		cabinet(p,2.56,.801,.972,JADE,REAR)
		box(p+UP*1.723+Z*.262,Vector3(2.561,1.927,.439),"51412e",WOOD,.039)
		box(p+UP*2.677,Vector3(2.616,.121,.916),IRON,STEEL,.041)
		box(p+UP*2.601-Z*.284,Vector3(2.243,.046,.167),BULB,LIGHT,.02)
		for j in 2:
			var rack=p+UP*(1.353+.706*j)
			for k in [-1,1]:
				box(rack+X*k*.697,Vector3(.1,.387,.58),GRAPHITE,STEEL,.021)
				box(rack+X*k*.697-UP*.108-Z*.291,Vector3(.109,.201,.077),COPPER,BRASS,.017)
			exhibit(root,["Remington 870","Kar98k","Browning 725"][(i+j)%3],rack-Z*.202,2.135,WEST)
		local_light(root,p+UP*2.349-Z*.604,"ffcc8f",1.09,2.588)
	var supplies=Vector3(82.857,0,32.947)
	bunker.solid(supplies+UP*.961,Vector3(4.451,1.928,1.54))
	for j in range(-1,2):
		var stack=supplies+X*j*1.479
		crate(stack,1.389,1.424,.767,REAR)
		if j!=0: crate(stack+UP*.812,1.371,1.397,.729,REAR)
		ammo_box(stack+UP*(.809 if j==0 else 1.58),REAR)

func apply_armor_state(tier:int,current_armor:float,max_armor:float):
	for i in tier_mats.size():
		tier_mats[i].albedo_color=Color("48c8ff") if i<tier else Color("1b2c36")
	if armor_light and armor_flash<=0.:
		armor_light.light_color=Color("48c8ff") if tier>0 else Color("a4f3ff")
		armor_light.light_energy=1.35 if tier>0 else 0.43
	if armor_status:
		if tier<=0:
			armor_status.text="BEREIT · 1500 P"
			armor_status.modulate=Color("a4f3ff")
		elif tier>=3 and current_armor>=max_armor-.1:
			armor_status.text="STUFE III · VOLL"
			armor_status.modulate=Color("69ffb3")
		else:
			var roman=["","I","II","III"][clampi(tier,0,3)]
			armor_status.text="STUFE %s · %d/%d"%[roman,roundi(current_armor),roundi(max_armor)]
			armor_status.modulate=Color("48c8ff")

func flash_armor():
	armor_flash=.55
	if armor_light:
		armor_light.light_color=Color("72dcff")
		armor_light.light_energy=4.2

func flash_workbench(hex_col:String):
	bench_flash=.65
	if bench_light:
		bench_light.light_color=Color(hex_col)
		bench_light.light_energy=4.8

func tick(dt:float):
	if armor_flash>0.:
		armor_flash=maxf(0.,armor_flash-dt)
		if armor_light:
			armor_light.light_energy=lerpf(1.35,4.2,armor_flash/.55)
	if bench_flash>0.:
		bench_flash=maxf(0.,bench_flash-dt)
		if bench_light:
			bench_light.light_energy=lerpf(1.0,4.8,bench_flash/.65)
			if bench_flash<=0.: bench_light.light_color=Color("ffdf9d")
