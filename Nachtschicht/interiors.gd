extends RefCounted

# Build one cached furnishing mesh in each house's local coordinate system.
const H=preload("res://workshop.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const V=H.VERTICAL
const WOOD="874d33"
const DARK="392424"
const INK="182632"
const GOLD="d69f52"
const IVORY="f7e6bc"
const STEEL="d3d9d4"
const ORANGE="ca542c"
const MOSS="447045"
var m=H.new()
var mint
var accent
var contrast

func install(y,s):
	mint=s<0
	accent="18706b" if mint else "943e2a"
	contrast="e5993a" if mint else "295267"
	var key="living room "+str(s)
	if not H.cache.has(key):
		seating()
		television()
		bookcase()
		kitchen()
		upstairs()
		trim()
	var node=m.attach(y,key)
	node.basis=y.frame(s)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Match the usable space to the furniture without filling in the aisles.
	for a in [[23.,.711,4.09,4.32,1.39,1.24],[21.59,.66,-1.15,2.48,1.32,1.05],[25.02,1.29,-1.56,2.67,2.58,.59],[19.95,.87,4.18,.58,1.74,.57],[29.4,1.15,-1.175,1.39,2.3,1.27]]:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(a[3],a[4],a[5])
		col.transform=Transform3D(node.basis,y.at(s,a[0],a[2],a[1]))
		y.solid_body.add_child(col)
	y.light(y.at(s,19.95,4.18,1.71),"ffb256",.75,2.6)
	y.signboard(y.at(s,21.345,-.509,.841),node.basis.z,"PLEASE STAND BY" if mint else "NO SIGNAL",1.01,"ffe6be","mono")

func seating():
	var p=Vector3(23.,0,4.09)
	var cloth="358e83" if mint else "ce6038"
	m.box(p+U*.315,Vector3(4.21,.226,1.195),WOOD,H.WOOD,.06,I,.029)
	m.box(p+U*.881+Z*.455,Vector3(4.19,1.095,.252),accent,H.CLOTH,.115,I,.061)
	for k in [-1,1]:
		for t in [-1,1]:
			var foot=p+X*k*1.854+Z*t*.46
			m.rod(foot+U*.25,foot+X*k*.084,.054,WOOD,H.WOOD)
		m.box(p+X*k*1.969+U*.709,Vector3(.32,.68,1.232),accent,H.CLOTH,.14,I,.089)
		m.box(p+X*k*1.969+U*1.03,Vector3(.33,.077,1.24),WOOD,H.WOOD,.038,I,.016)
	for i in [-1,0,1]:
		var a=p+X*1.19*i
		m.box(a+U*.555-Z*.153,Vector3(1.183,.305,.919),cloth,H.CLOTH,.113,I,.061)
		m.box(a+U*1.112+Z*.248,Vector3(1.179,.855,.352),cloth,H.CLOTH,.129,Basis(X,.117),.081)
		for k in [-1,1]:
			m.cyl(a+X*.266*k+U*1.119+Z*.062,.031,.034,accent,H.CLOTH)
	for k in [-1,1]:
		var b=Basis(Z,-k*.23)*Basis(X,.28)
		var a=p+X*1.413*k+U*1.037-Z*.136
		m.box(a,Vector3(.668,.633,.25),contrast if k<0 else IVORY,H.CLOTH,.157,b,.099)
		m.box(a-b.z*.133,Vector3(.238,.238,.027),accent,H.CLOTH,.028,b*Basis(Z,.785))
	# Floor lamp with a tapered shade and brass ferrules.
	var base=Vector3(19.95,0,4.18)
	m.cyl(base+U*.074,.321,.083,DARK,H.WOOD,V)
	m.rod(base,base+U*1.77,.035,GOLD,H.BRASS)
	m.turned(base,V,[[2.08,.24],[1.582,.396]],"ffc36a",H.LIGHT)
	for a in [1.587,2.079]: m.cyl(base+U*a,.405 if a<2 else .25,.033,GOLD,H.BRASS,V)
	# Woven rug, with contrasting borders and a row of nested diamonds.
	var rug=Vector3(22.76,.046,1.71)
	for i in 4:
		m.box(rug+U*.003*i,Vector3(5.58-i*.204,.005,3.01-i*.204),[accent,IVORY,contrast,accent][i],H.CLOTH)
	for i in range(-2,3):
		for j in 3:
			var size=.642-.18*j
			m.box(rug+X*.911*i+U*(.013+j*.003),Vector3(size,.004,size),[IVORY,accent,contrast][j],H.CLOTH,0.,Basis(U,.7854))

func television():
	var p=Vector3(21.59,0,-1.15)
	m.box(p+U*.832,Vector3(2.48,1.198,1.06),WOOD,H.WOOD,.115,I,.059)
	m.box(p+U*.846+Z*.533,Vector3(2.317,1.038,.052),DARK,H.WOOD,.072)
	var face=p+U*.849+Z*.569-X*.245
	m.box(face,Vector3(1.673,.929,.058),GOLD,H.BRASS,.184,I,.014)
	m.box(face+Z*.036,Vector3(1.584,.848,.048),"19393d",H.GLASS,.167,I,.022)
	for j in range(-3,4):
		m.box(face+Z*.063+X*j*.182+U*.168,Vector3(.181,.202,.008),[IVORY,GOLD,"53acb7",MOSS,"ae527b",ORANGE,"434d81"][j+3],H.ENAMEL)
	for j in 9: m.box(face+Z*.064-U*(.089+.025*j),Vector3(1.278,.009,.009),accent,H.ENAMEL)
	for k in [-1,1]:
		for t in [-1,1]:
			var a=p+X*k*1.007+Z*t*.351
			m.rod(a+U*.29,a+X*k*.1,.057,WOOD,H.WOOD)
		m.rod(p+U*1.443,p+U*2.087+X*k*.647,.016,STEEL,H.CHROME)
		var knob=p+X*.861+U*1.14+Z*.589+X*k*.121
		m.cyl(knob,.101,.063,GOLD,H.BRASS)
		m.cyl(knob+Z*.031,.077,.022,INK,H.RUBBER)
		m.rod(knob+Z*.05,knob+Z*.05+U*.06,.009,IVORY,H.ENAMEL)
	for i in 10: m.box(p+Vector3(.856,.46+.049*i,.562),Vector3(.45,.019,.027),GOLD,H.BRASS)

func bookcase():
	var p=Vector3(25.02,0,-1.56)
	m.box(p+U*1.312-Z*.243,Vector3(2.67,2.575,.076),DARK,H.WOOD)
	for i in [-1,0,1]: m.box(p+U*1.311+X*i*1.29,Vector3(.083,2.57,.571),WOOD,H.WOOD)
	for j in 6:
		var h=.117+j*.489
		m.box(p+U*h,Vector3(2.666,.067,.6),WOOD,H.WOOD)
		if j==5: break
		for k in [-1,1]:
			var a=p+U*(h+.034)+X*.65*k
			if (j+k*2)%3==0:
				vase(a,contrast)
				continue
			for i in 9:
				var tall=.284+.119*absf(sin(i*1.09+j*.56))
				var spine=a+X*(i-4)*.123+U*tall*.5
				m.box(spine,Vector3(.112,tall,.435),[accent,contrast,IVORY,ORANGE,"57434b"][posmod(i+k*j,5)],H.CLOTH,.014)
				m.box(spine+Z*.22+U*.063,Vector3(.11,.013,.012),GOLD,H.BRASS)

func vase(p,tint):
	m.turned(p,V,[[.349,.081],[.281,.064],[.201,.147],[.085,.152],[0.,.099]],tint,H.ENAMEL)
	m.ring(p+U*.346,.089,.056,.021,GOLD,H.BRASS,V)

func kitchen():
	var enamel="7cbbb0" if mint else "c54331"
	var p=Vector3(29.4,0,-1.175)
	m.box(p+U*1.16,Vector3(1.357,2.284,1.255),enamel,H.ENAMEL,.18,I,.106)
	for j in 2:
		var a=p+U*(.837+j*1.093)+Z*.59
		m.box(a,Vector3(1.35,1.48-j*.823,.21),enamel,H.ENAMEL,.106,I,.071)
		m.rod(a+Vector3(.269,.11,.125),a+Vector3(.555,.11,.125),.042,STEEL,H.CHROME)
	for j in 4:
		m.box(p+Vector3(-.351,1.22-.146*j,.709),Vector3(.219,.118,.023),[IVORY,contrast,GOLD,accent][j],H.PAINT,.017,I,0.,2)
	# Glossy tiled backsplash and hanging cabinets.
	for i in 26:
		for j in 4:
			var c=enamel if (i+j*2)%7==1 else IVORY
			m.box(Vector3(30.799+i*.255,1.26+j*.207,-1.81),Vector3(.25,.203,.039),c,H.ENAMEL)
	for j in 6:
		var a=Vector3(31.23+j*1.088,2.461,-1.539)
		m.box(a,Vector3(1.082,.962,.596),WOOD,H.WOOD,.021)
		m.box(a+Z*.31,Vector3(1.057,.936,.072),enamel,H.ENAMEL,.043,I,.024)
		var h=a+Vector3(.389*(-1 if j%2 else 1),-.28,.378)
		m.rod(h,h+U*.213,.026,STEEL,H.CHROME)
	# Sink, tap, hob and kettle.
	var tap=Vector3(33.1,1.235,-1.639)
	m.rod(tap,tap+U*.322,.03,STEEL,H.CHROME)
	m.rod(tap+U*.322,tap+U*.322+Z*.273,.031,STEEL,H.CHROME)
	m.box(tap+Z*.383+U*.073,Vector3(.84,.018,.668),"455562",H.STEEL,.009)
	m.box(Vector3(35.695,1.158,-1.266),Vector3(1.495,.041,.978),INK,H.ENAMEL)
	for i in [-1,1]:
		for j in [-1,1]:
			m.ring(Vector3(35.695+i*.354,1.191,-1.266+j*.228),.184,.142,.019,STEEL,H.STEEL,V)
	var base=Vector3(35.337,1.204,-1.051)
	m.turned(base,V,[[.341,.113],[.301,.182],[.115,.223],[.0,.172]],contrast,H.ENAMEL)
	m.ring(base+U*.362,.171,.144,.048,INK,H.RUBBER)
	m.rod(base+X*.167+U*.202,base+X*.333+U*.328,.056,STEEL,H.CHROME)

func upstairs():
	# Sideboard on the landing. The west house has a record collection,
	# the east a row of vintage receivers with tuning dials.
	var p=Vector3(21.6,4.55,5.68)
	for k in [-1,1]:
		var a=p+X*1.276*k
		m.box(a+U*.36,Vector3(.703,.766,.602),DARK,H.WOOD,.036,I,.014)
		for j in 2:
			var t=a+U*(.211+.339*j)+Z*.303
			m.cyl(t,.162,.055,INK,H.RUBBER)
			m.ring(t+Z*.027,.166,.143,.021,GOLD,H.BRASS)
			m.cyl(t+Z*.036,.069,.049,"594339",H.CLOTH)
	if mint:
		m.box(p+U*.08,Vector3(1.42,.156,.834),DARK,H.WOOD,.039)
		m.cyl(p+U*.17,.356,.036,INK,H.RUBBER,V)
		m.cyl(p+U*.197,.114,.019,ORANGE,H.PAINT,V)
		m.rod(p+Vector3(.545,.246,-.21),p+Vector3(.191,.246,.112),.031,STEEL,H.CHROME)
		for i in 3:
			var a=p+Vector3((i-1)*1.072,1.27,-.506)
			m.box(a,Vector3(.994,.994,.064),[IVORY,contrast,accent][i],H.PAINT)
			m.cyl(a+Z*.05,.415,.04,INK,H.RUBBER)
			m.cyl(a+Z*.08,.131,.035,[ORANGE,accent,GOLD][i],H.ENAMEL)
	else:
		for j in 2:
			var a=p+U*(.237+j*.466)
			m.box(a,Vector3(1.65,.447,.753),INK,H.STEEL,.049)
			m.box(a+Z*.38,Vector3(.964,.209,.029),"57aaa3",H.LIGHT)
			for k in [-1,1]: m.cyl(a+X*.637*k+Z*.39,.115,.121,STEEL,H.CHROME)
			for k in range(-9,10): m.box(a+X*.047*k+Z*.402,Vector3(.014,.093,.017),INK,H.STEEL)
		for k in [-1,1]: m.rod(p+U*.94,p+U*1.984+X*k*.757,.018,STEEL,H.CHROME)
	# Pleats on the window piers never cross the openings.
	for x in [22.,28.,34.]:
		m.rod(Vector3(x-2.234,6.437,11.67),Vector3(x+2.234,6.437,11.67),.038,GOLD,H.BRASS)
		for k in [-1,1]:
			for j in 8:
				m.box(Vector3(x+k*(1.847+.063*j),5.083,11.66+.055*(j%2)),Vector3(.092,2.645,.119),accent if j%2 else contrast,H.CLOTH,.041,I,.029,2)
	# A wall triptych facing the windows and a striped hall runner.
	for j in range(3):
		var a=Vector3(26.19+j*1.428,5.223,8.207)
		m.box(a,Vector3(1.252,1.613,.138),WOOD,H.WOOD,.026)
		m.box(a+Z*.074,Vector3(1.156,1.505,.045),IVORY,H.CLOTH)
		m.cyl(a+Z*.111+U*.22,.414,.021,[contrast,accent,ORANGE][j],H.PAINT)
		for k in range(5): m.box(a+Vector3(0,-.469+k*.11,.128),Vector3(1.,.061,.024),[accent,ORANGE,contrast][j],H.CLOTH)
	for i in range(3):
		m.box(Vector3(24.77,3.478+.003*i,9.94),Vector3(10.49-i*.218,.005,1.811-i*.182),[accent,IVORY,contrast][i],H.CLOTH)
	for i in 19: m.box(Vector3(20.31+.492*i,3.489,9.94),Vector3(.221,.005,1.134),accent,H.CLOTH,0.,Basis(U,.273))

func trim():
	# Base and crown mouldings, walnut panelling on the interior walls.
	for a in [[24.5,4.821,12.76,0],[31.5,8.19,12.86,3.45],[28.,-1.812,19.65,0],[28.,11.8,19.67,3.45]]:
		var p=Vector3(a[0],a[3],a[1])
		for h in [.146,3.108]:
			m.box(p+U*h,Vector3(a[2],.163,.126),WOOD,H.WOOD,.018)
			m.box(p+U*(h+.081),Vector3(a[2],.032,.142),IVORY,H.PAINT)
	for i in 18:
		m.box(Vector3(25.462+.68*i,3.966,8.171),Vector3(.652,.789,.051),WOOD,H.WOOD)
	m.box(Vector3(31.41,4.377,8.177),Vector3(12.81,.06,.142),DARK,H.WOOD)
