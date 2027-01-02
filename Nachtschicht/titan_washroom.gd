extends "res://titan_entry.gd"

const H=preload("res://workshop.gd")
const Rinse=preload("res://titan_rinse.gd")
const TILES=preload("res://titan_tiles.gdshader")
const BAY_CENTERS=[14.5,17.,19.5]
const SEAT_X=71.75
var tiles=H.new()

func build(bunker):
	var parent=bunker.root
	tiles.box(Vector3(72.25,-.016,17),Vector3(27.5,.052,10.8),IRON)
	tiles.box(Vector3(58.78,2.,17),Vector3(.101,4.,10.4),IRON)
	for s in [-1,1]:
		var z=17+s*5.12
		for span in [[60.13,2.7],[SEAT_X,6.42],[83.85,3.54]]:
			tiles.box(Vector3(span[0],2.,z),Vector3(span[1],4.,.106),IRON)
		bank(parent,bunker,s)
		for x in [65.,78.5]:
			lintel(x,s)
		var track=17+s*2.39
		box(Vector3(71.93,.014,track),Vector3(20.8,.005,.112),CREAM,PAINT)
		for i in 12:
			box(Vector3(62.49+i*1.72,.014,track-s*.19),Vector3(.64,.005,.063),SEA,ENAMEL)
		for i in 2:
			var y=3.78-i*.206
			var offset=17+s*3.94
			rod(Vector3(59.3,y,offset),Vector3(85.7,y,offset),.081,IRON if i==0 else "ac653e",STEEL)
			for j in 10:
				cyl(Vector3(60+j*2.74,y,offset),.105,.075,DARK,STEEL,SIDE,12)
	# Ribbed ceiling, suspended luminaires, clean clearances over all exits.
	for i in 8:
		box(Vector3(60.66+i*3.44,4.,17),Vector3(.187,.211,10.46),IRON,STEEL)
	for x in [63.,71.75,80.5]:
		for z in [15.,19.]:
			var p=Vector3(x,3.69,z)
			for s in [-1,1]:
				rod(p+X*s,p+X*s+UP*.44,.027,IRON)
				cyl(p+Z*s*.12,.058,2.38,TUBE,LIGHT,SIDE,10)
			box(p+UP*.098,Vector3(2.62,.133,.53),DARK,PAINT,.03)
			for end in [-1,1]:
				box(p+X*end*1.213,Vector3(.084,.18,.47),IRON,PAINT)
		local_light(parent,Vector3(x,3.13,17),"bcf6ff",2.4,6.3)
	showers(parent,bunker)
	var rinse=Rinse.new()
	wash_arch(parent,bunker,rinse)
	var mat=ShaderMaterial.new()
	mat.shader=TILES
	mat.set_shader_parameter("wall_profile",C.profile(C.TILE))
	mat.set_shader_parameter("floor_profile",C.profile(C.FLOOR_TILE))
	tiles.attach(parent).material_override=mat
	attach(parent)
	return rinse

func lintel(x,side):
	var b=FRONT if side<0 else REAR
	var p=Vector3(x,0,17+side*5.045)
	var col="32958f" if side<0 else "b96637"
	for s in [-1,1]:
		var post=p+X*(3.585*s)
		box(post+UP*1.7,Vector3(.17,3.4,.15),DARK,PAINT)
		for h in [.37,2.7]:
			box(post+UP*h+b.z*.079,Vector3(.171,.36,.065),col,ENAMEL)
		box(post+UP*2.94+b.z*.088,Vector3(.17,.067,.067),TUBE,LIGHT)
		box(p+X*2.605*s+UP*3.735,Vector3(1.46,.17,.12),col,ENAMEL,.04)
	box(p+UP*3.337,Vector3(7.23,.091,.25),DARK,PAINT)
	box(p+UP*3.39+b.z*.12,Vector3(5.74,.024,.027),col,LIGHT)
	box(p+Z*side*.339+UP*.02,Vector3(7.,.012,.22),col,ENAMEL)

func bank(parent,bunker,s):
	var b=FRONT if s<0 else REAR
	var base=Vector3(SEAT_X,0,17+4.74*s)
	var paint="438887" if s<0 else "4d7381"
	var group=base+UP*1.196
	box(group,Vector3(5.56,2.36,.588),DARK,STEEL,.066,b)
	box(base+UP*2.4,Vector3(5.64,.103,.685),IRON,PAINT,.025,b)
	bunker.solid(group,Vector3(5.56,2.4,.68))
	for i in 10:
		var face=base+b.x*((i-4.5)*.546)+b.z*.328
		var hue=paint if i%3 else ("32716e" if s<0 else "446372")
		box(face+UP*1.245,Vector3(.527,2.141,.07),hue,ENAMEL,.027,b,.012,2)
		for y in [.355,1.936]:
			for j in 4:
				box(face+UP*(y+j*.057)+b.z*.043,Vector3(.293,.024,.028),DARK,RUBBER,0,b)
		legend(parent,face+UP*1.727+b.z*.065,"%02d"%(i+1),.093,b,DARK).visibility_range_end=8.
		var catch=face+UP*1.24+b.x*.149+b.z*.061
		box(catch,Vector3(.083,.24,.046),IRON,STEEL,.016,b)
		cyl(catch+b.z*.039,.034,.057,CREAM,CHROME,b,8)
		box(face+UP*1.727+b.z*.047,Vector3(.227,.107,.023),CREAM,PAINT,0,b)
		for y in [.53,1.88]:
			cyl(face+UP*y-b.x*.248+b.z*.045,.019,.106,IRON,STEEL,VERTICAL,6)
	# One changing bench per original island, with a folded towel and a tin first-aid case.
	var seat=base+b.z*1.025
	bunker.solid(seat+UP*.261,Vector3(4.49,.522,.763))
	for i in 4:
		box(seat+UP*.481+b.z*(i-1.5)*.191,Vector3(4.5,.082,.177),"b87541",WOOD,.024,b,.009)
	for i in [-1,0,1]:
		var leg=seat+X*i*1.895
		box(leg+UP*.409,Vector3(.094,.071,.71),IRON,STEEL)
		for k in [-1,1]:
			var foot=leg+Z*k*.285
			rod(foot,foot+UP*.411,.047,DARK,STEEL)
			cyl(foot+UP*.046,.106,.066,IRON,STEEL,VERTICAL,10)
	for j in 3:
		box(seat-b.x*1.39+UP*(.58+j*.091),Vector3(.753,.106,.508),CREAM if j!=1 else "709da0",CLOTH,.047,b,.022)
	var kit=seat+b.x*1.45+UP*.726
	box(kit,Vector3(.56,.394,.326),OXIDE,ENAMEL,.056,b,.014)
	box(kit+UP*.095,Vector3(.569,.017,.333),DARK,RUBBER,0,b)
	box(kit+UP*.235,Vector3(.259,.067,.07),IRON,STEEL,.022,b)
	for k in [0,1]:
		box(kit+b.z*.168-UP*.026,Vector3(.21,.062,.007),CREAM,PAINT,0,b*Basis(Z,k*PI*.5))
	var board=base+UP*2.996+b.z*.119
	for k in [-1,1]:
		cage_lamp(board+X*k*2.344,b)
	local_light(parent,board+b.z*1.4-UP*.21,"ffbc77",2.85,4.35)

func showers(parent,bunker):
	# Three open stalls. Slim colliders on the dividers and service chase only.
	bunker.solid(Vector3(59.051,1.32,17),Vector3(.52,2.64,7.66))
	for i in 4:
		var divider=Vector3(60.056,1.3,13.25+i*2.5)
		tiles.box(divider,Vector3(2.47,2.6,.165),IRON)
		bunker.solid(divider,Vector3(2.47,2.6,.165))
		box(divider+UP*1.314,Vector3(2.492,.071,.206),DARK,STEEL)
		box(divider+X*1.244,Vector3(.037,2.61,.189),"77b3ad",ENAMEL)
	for i in BAY_CENTERS.size():
		var p=Vector3(59.,0,BAY_CENTERS[i])
		var col="a5bdbb"
		rod(p+UP*.24,p+UP*2.667,.05,col,CHROME,12)
		for y in [.33,1.95,2.475]:
			cyl(p+UP*y-X*.068,.089,.2,IRON,STEEL,SIDE,12)
		rod(p+UP*2.67,p+UP*2.67+X*.783,.045,col,CHROME,12)
		var nozzle=p+UP*2.52+X*.78
		cyl(nozzle+UP*.095,.057,.183,col,CHROME,VERTICAL)
		cyl(nozzle,.188,.104,IRON,STEEL,VERTICAL,20,.022)
		cyl(nozzle-UP*.047,.165,.029,col,CHROME,VERTICAL)
		var tap=p+UP*1.166
		rod(tap-Z*.398,tap+Z*.398,.053,col,CHROME)
		for k in [-1,1]:
			cyl(tap+Z*k*.356+X*.085,.056,.246,IRON,STEEL,SIDE,10)
			handwheel(tap+Z*k*.356+X*.209,.139,SIDE,OXIDE if k==1 else "2785ad")
		box(p+UP*1.423-Z*.799,Vector3(.267,.074,.432),IRON,STEEL)
		box(p+UP*1.516-Z*.8,Vector3(.141,.096,.212),CREAM,PAINT,.032)
		drainage(p+X*1.74+UP*.018,2.24,SIDE)
		box(p+UP*2.294-Z*.744,Vector3(.418,.377,.043),SEA,ENAMEL,.06,SIDE)
		legend(parent,p+UP*2.294-Z*.744+X*.034,"0%d"%(i+1),.259,SIDE)
		local_light(parent,p+UP*2.845+X*1.038,"c9fff8",1.4,3.37)
	# Fixtures hang from the partition caps, leaving the space above open.
	for z in BAY_CENTERS:
		box(Vector3(61.05,2.707,z),Vector3(.244,.119,2.51),IRON,STEEL)
		box(Vector3(61.05,2.635,z),Vector3(.133,.044,2.075),TUBE,LIGHT)
	# Supply and return manifolds above the stalls.
	for i in 2:
		var a=Vector3(59.093+i*.292,3.41,12.)
		rod(a,a+Z*10.,.098,IRON if i==0 else "af704a",STEEL)
		for z in BAY_CENTERS:
			cyl(Vector3(a.x,a.y,z),.139,.139,DARK,STEEL,FRONT,12)

func wash_arch(parent,bunker,rinse):
	# Fill both returns from the side-door jambs (x=82) to the entrance wall.
	# The inner faces line up with the seven-metre opening at z=13.5 and 20.5.
	for s in [-1,1]:
		var z=17+s*3.74
		var b=FRONT if s<0 else REAR
		var p=Vector3(Rinse.X_POS,1.56,z)
		var wall=Vector3(Rinse.X_POS,bunker.HEIGHT*.5,17+s*4.34)
		bunker.solid(wall,Vector3(3.88,bunker.HEIGHT,1.68))
		box(wall,Vector3(3.88,bunker.HEIGHT,1.65),IRON,PAINT)
		# A flush steel reveal joins the side nozzles to the entrance frame.
		var reveal=Vector3(85.57,1.56,17+s*3.494)
		box(reveal,Vector3(.54,3.12,.092),DARK,PAINT)
		cage_lamp(reveal+UP*1.142+b.z*.051,b)
		caution(reveal+b.z*.051,.52,b)
		# The inspection plate faces the changing room rather than the wall.
		var plate=Vector3(81.991,1.786,17+s*4.33)
		box(plate,Vector3(1.21,2.77,.074),DARK,PAINT,.069,WEST)
		trefoil(plate-X*.052,.355,WEST)
		for h in [-.98,.98]:
			caution(plate-X*.048+UP*h,1.09,WEST)
		box(p,Vector3(2.62,3.12,.448),DARK,PAINT,.059)
		box(p+b.z*.229,Vector3(2.21,2.77,.082),SEA,ENAMEL,.138,b,.026)
		for j in 3:
			var pipe=p+X*(j-1)*.52+b.z*.3
			rod(pipe-UP*1.251,pipe+UP*1.253,.043,CREAM,CHROME)
			for k in 4:
				cyl(pipe+UP*(k-1.5)*.605,.102,.136,IRON,STEEL,b,10)
				cyl(pipe+UP*(k-1.5)*.605+b.z*.074,.062,.021,DARK,RUBBER,b,10)
		for j in [-1,1]:
			var edge=p+X*j*1.24
			box(edge,Vector3(.516,3.22,.228),IRON,STEEL,.045,SIDE)
			box(edge+b.z*.282,Vector3(.113,2.58,.041),TUBE,LIGHT,0,b)
	var roof=Vector3(Rinse.X_POS,3.62,17)
	bunker.solid(roof,Vector3(2.842,1.,8.15),true)
	box(roof,Vector3(8.15,1.,2.842),DARK,PAINT,.059,SIDE)
	box(roof+X*1.717+UP*.11,Vector3(.6,.81,7.25),DARK,STEEL)
	for s in [-1,1]:
		var b=SIDE if s==1 else WEST
		var fascia=Vector3(Rinse.sign_x(s),3.7,17)
		for j in range(-5,6):
			box(fascia+X*s*.018+Z*j*.305,Vector3(.162,.314,.087),DARK if s>0 else IRON,STEEL,.015,b)
		for side in [-1,1]:
			box(fascia+Z*side*2.878+b.z*.061,Vector3(.986,.255,.051),DARK,STEEL,.065,b)
		drainage(Vector3(Rinse.X_POS+s*1.012,.021,17),6.879,SIDE)
		caution(Vector3(Rinse.X_POS+s*1.326,.024,17),6.91,SIDE*VERTICAL)
	for i in Rinse.HEADS:
		var head=Vector3(Rinse.X_POS,3.,Rinse.nozzle_z(i))
		cyl(head,.165,.154,YELLOW,ENAMEL,VERTICAL,12)
		cyl(head-UP*.085,.119,.035,IRON,STEEL,VERTICAL,12)
	for k in [-1,1]:
		box(roof+X*k*.69-UP*.512,Vector3(.177,.066,6.91),TUBE,LIGHT)
	rinse.install(parent)
