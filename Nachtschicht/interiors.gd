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
		divider()
		kitchen()
		upstairs()
		fixtures()
		decor()
		trim()
	var node=m.attach(y,key)
	node.basis=y.frame(s)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Match the usable space to the furniture without filling in the aisles.
	for a in [[23.,.711,4.09,4.32,1.39,1.24],[21.59,.66,-1.15,2.48,1.32,1.05],[25.02,1.29,-1.56,2.67,2.58,.59],[19.95,.87,4.18,.58,1.74,.57],[29.4,1.15,-1.175,1.39,2.3,1.27]]:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(a[3],a[4],a[5])
		col.transform=Transform3D(node.basis,y.at(s,a[0],a[2],a[1]))
		y.solid_body.add_child(col)
	y.light(y.at(s,19.95,4.18,1.71),"ffb256",.75,2.6)
	y.signboard(y.at(s,29.153,-.451,2.14),node.basis.z,"Glacier",.492,IVORY,"script")
	y.signboard(y.at(s,29.567,-.427,1.297),node.basis.z,"TEST  06",.238,INK,"mono")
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
			m.rod(foot+X*k*.05+U*.09,foot+X*k*.084,.056,GOLD,H.BRASS)
		m.box(p+X*k*1.969+U*.709,Vector3(.32,.68,1.232),accent,H.CLOTH,.14,I,.089)
		m.box(p+X*k*1.969+U*1.03,Vector3(.33,.077,1.24),WOOD,H.WOOD,.038,I,.016)
	for i in [-1,0,1]:
		var a=p+X*1.19*i
		m.box(a+U*.555-Z*.153,Vector3(1.183,.305,.919),cloth,H.CLOTH,.113,I,.061)
		m.box(a+U*.69-Z*.57,Vector3(1.08,.026,.028),IVORY,H.CLOTH,.009)
		m.box(a+U*.43-Z*.57,Vector3(1.08,.024,.024),IVORY,H.CLOTH,.008)
		m.box(a+U*1.112+Z*.248,Vector3(1.179,.855,.352),cloth,H.CLOTH,.129,Basis(X,.117),.081)
		for k in [-1,1]:
			m.cyl(a+X*.266*k+U*1.119+Z*.062,.031,.034,accent,H.CLOTH)
	for k in [-1,1]:
		var b=Basis(Z,-k*.23)*Basis(X,.28)
		var a=p+X*1.413*k+U*1.037-Z*.136
		m.box(a,Vector3(.668,.633,.25),contrast if k<0 else IVORY,H.CLOTH,.157,b,.099)
		m.box(a-b.z*.133,Vector3(.238,.238,.027),accent,H.CLOTH,.028,b*Basis(Z,.785))
	# Floor lamp with a tapered shade, brass ferrules & mid-century round walnut side table.
	var base=Vector3(19.95,0,4.18)
	m.cyl(base+U*.074,.321,.083,DARK,H.WOOD,V)
	m.rod(base,base+U*1.77,.035,GOLD,H.BRASS)
	m.turned(base,V,[[2.08,.24],[1.582,.396]],"ffc36a",H.LIGHT)
	for a in [1.587,2.079]: m.cyl(base+U*a,.405 if a<2 else .25,.033,GOLD,H.BRASS,V)
	# Round walnut side table tucked neatly around lamp post inside existing collider.
	m.cyl(base+U*.61,.34,.044,WOOD,H.WOOD,V,24,.012)
	m.ring(base+U*.61,.342,.325,.030,GOLD,H.BRASS,V,24)
	for j in 3:
		var ang=j*TAU/3.+.45
		var top=base+U*.59+Vector3(cos(ang)*.22,0,sin(ang)*.22)
		var tip=base+Vector3(cos(ang)*.31,0,sin(ang)*.31)
		m.rod(top,tip,.024,WOOD,H.WOOD,8)
		m.rod(tip.lerp(top,.20),tip,.026,GOLD,H.BRASS,8)
	# Retro 1950s black rotary telephone & ceramic coffee mug atop the side table.
	var ph=base+Vector3(.15,.635,-.14)
	m.box(ph+U*.052,Vector3(.16,.09,.15),INK,H.ENAMEL,.024,Basis(U,-.35),.014)
	m.cyl(ph+Vector3(-.02,.088,-.062),.044,.018,IVORY,H.DIAL,Basis(U,-.35)*Basis(X,.62),14)
	m.rod(ph+Vector3(-.06,.12,.01),ph+Vector3(.08,.12,.01),.021,INK,H.ENAMEL,10)
	for k in [-1,1]:
		m.cyl(ph+Vector3(.01+k*.07,.105,.01),.032,.038,INK,H.ENAMEL,V,12,.008)
	var mug=base+Vector3(-.16,.632,-.12)
	m.turned(mug,V,[[.095,.040],[.085,.042],[.005,.036]],contrast,H.ENAMEL,14,true)
	m.ring(mug+X*.042+U*.05,.026,.016,.012,contrast,H.ENAMEL,H.FRONT,12)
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
			m.rod(a+X*k*.065+U*.10,a+X*k*.1,.058,GOLD,H.BRASS)
		m.rod(p+U*1.443,p+U*2.087+X*k*.647,.016,STEEL,H.CHROME)
		m.cyl(p+U*2.092+X*k*.652,.024,.024,STEEL,H.CHROME,V,10)
		var knob=p+X*.861+U*1.14+Z*.589+X*k*.121
		m.cyl(knob,.101,.063,GOLD,H.BRASS)
		m.cyl(knob+Z*.031,.077,.022,INK,H.RUBBER)
		m.rod(knob+Z*.05,knob+Z*.05+U*.06,.009,IVORY,H.ENAMEL)
	# Dipole antenna base dome, dark speaker cloth backing & tabletop plant + mini photo frame.
	m.cyl(p+U*1.44,.095,.055,INK,H.ENAMEL,V,14,.012)
	m.box(p+Vector3(.856,.68,.548),Vector3(.48,.48,.018),"201b18",H.CLOTH)
	for i in 10: m.box(p+Vector3(.856,.46+.049*i,.562),Vector3(.45,.019,.027),GOLD,H.BRASS)
	var pot=p+Vector3(.88,1.43,.04)
	m.turned(pot,V,[[.16,.098,.80],[.135,.104],[.0,.068]],"b85f3e",H.PAINT,16)
	for j in 6:
		var ang=j*TAU/6.
		m.box(pot+U*.21+Vector3(cos(ang)*.05,0,sin(ang)*.05),Vector3(.06,.16,.042),MOSS,H.PAINT,.015,Basis(U,-ang)*Basis(Z,.45))
	m.box(p+Vector3(.56,1.56,-.16),Vector3(.20,.26,.022),WOOD,H.WOOD,.006,Basis(U,-.28)*Basis(X,-.16))
	m.box(p+Vector3(.56,1.56,-.148),Vector3(.16,.22,.010),IVORY,H.ENAMEL,.002,Basis(U,-.28)*Basis(X,-.16))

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

func divider():
	# Mid-century slatted walnut room divider replacing the old solid slab at x=27, z=-0.57.
	var p=Vector3(27.,0,-.57)
	# Slim walnut vertical uprights and lower credenza cabinet with cream sliding doors.
	for dz in [-1.36,-.45,.45,1.36]:
		m.box(p+U*1.61+Z*dz,Vector3(.22,3.22,.068),WOOD,H.WOOD,.012)
	m.box(p+U*.46,Vector3(.30,.72,2.80),WOOD,H.WOOD,.018,I,.008)
	for k in [-1,1]:
		m.rod(p+Vector3(-.10,.0,.88*k),p+Vector3(-.10,.12,.88*k),.022,GOLD,H.BRASS,8)
		m.rod(p+Vector3(.10,.0,.88*k),p+Vector3(.10,.12,.88*k),.022,GOLD,H.BRASS,8)
		m.box(p+Vector3(.155,.46,k*.64),Vector3(.03,.58,1.18),IVORY,H.ENAMEL,.008)
		m.box(p+Vector3(-.155,.46,k*.64),Vector3(.03,.58,1.18),IVORY,H.ENAMEL,.008)
		m.box(p+Vector3(.176,.46,k*.20),Vector3(.024,.12,.03),GOLD,H.BRASS,.006)
		m.box(p+Vector3(-.176,.46,k*.20),Vector3(.024,.12,.03),GOLD,H.BRASS,.006)
	# Open display shelves (y=1.24, 1.74, 2.24) and upper slatted walnut screen to ceiling.
	for h in [1.24,1.74,2.24]:
		m.box(p+U*h,Vector3(.28,.048,2.78),WOOD,H.WOOD,.008)
	for k in 9:
		var dz=-1.24+k*.31
		m.box(p+U*2.72+Z*dz,Vector3(.11,.98,.052),WOOD,H.WOOD,.008)
	# Ceramic vase, stacked hardcover books & miniature brass desk globe on open shelves.
	vase(p+Vector3(0,1.264,.90),contrast)
	for j in 3:
		m.box(p+Vector3(0,1.29+j*.042,-.92),Vector3(.20,.038,.28),[accent,ORANGE,IVORY][j],H.CLOTH,.006,Basis(U,.08*j))
	var gp=p+Vector3(0,1.98,.0)
	m.cyl(gp-U*.20,.075,.022,GOLD,H.BRASS,V,14)
	m.rod(gp-U*.19,gp-U*.12,.014,GOLD,H.BRASS,8)
	m.ring(gp,.148,.134,.016,GOLD,H.BRASS,Basis(Z,.38)*Basis(X,.2),22)
	m.turned(gp,V,[[.125,.02],[.105,.072],[.065,.110],[.0,.124],[-.065,.110],[-.105,.072],[-.125,.02]],"498d8b",H.ENAMEL,18)

func fixtures():
	# Mid-century brushed-brass Sputnik / frosted-dome ceiling chandeliers replacing flat rectangles.
	var pts=[Vector3(21.,3.22,2.),Vector3(28.,3.22,2.),Vector3(35.,3.22,4.),Vector3(23.,6.65,10.),Vector3(31.,6.65,10.)]
	for fp in pts:
		m.cyl(fp+U*.01,.15,.03,GOLD,H.BRASS,V,18,.006)
		m.rod(fp,fp-U*.26,.022,GOLD,H.BRASS,10)
		m.turned(fp-U*.26,V,[[.03,.05],[.01,.21],[-.035,.27],[-.08,.14],[-.10,.035]],"fff2d4",H.ENAMEL,20)
		m.cyl(fp-U*.37,.035,.04,GOLD,H.BRASS,V,12)
		for j in 6:
			var ang=j*TAU/6.
			var arm_end=fp-U*.22+Vector3(cos(ang)*.52,0,sin(ang)*.52)
			m.rod(fp-U*.26,arm_end,.012,GOLD,H.BRASS,6)
			m.cyl(arm_end,.050,.070,"ffe2a8",H.LIGHT,V,12,.018)

func decor():
	# Mid-century atomic abstract framed artwork over the sofa (facing -Z).
	var art=Vector3(23.,2.15,4.80)
	m.box(art,Vector3(3.92,1.28,.07),WOOD,H.WOOD,.016,I,.008)
	m.box(art-Z*.038,Vector3(3.72,1.08,.025),IVORY,H.PAINT,.006)
	for i in 5:
		var sx=-1.30+i*.65
		var col=[accent,contrast,ORANGE,GOLD,MOSS][i]
		m.box(art+Vector3(sx,0.06*(1 if i%2 else -1),-.058),Vector3(.38,.72,.018),col,H.PAINT,.01,Basis(Z,.24*(1 if i%2 else -1)))
	m.ring(art+Vector3(.18,.04,-.074),.34,.318,.014,GOLD,H.BRASS,H.FRONT,28)
	m.ring(art+Vector3(.18,.04,-.076),.42,.40,.012,INK,H.STEEL,Basis(Z,.65),28)
	for dp in [Vector3(-.18,.22,-.076),Vector3(.54,-.16,-.076),Vector3(.18,.04,-.076)]:
		m.cyl(art+dp,.048,.024,GOLD,H.BRASS,H.FRONT,12)
	# Brushed-brass sunburst wall clock on the east face of the divider (facing +X into kitchen).
	var clk=Vector3(27.16,2.02,-.52)
	for j in 12:
		var ang=j*TAU/12.
		var ln=.46 if j%2==0 else .33
		var ray_dir=Vector3(0,sin(ang),cos(ang))
		m.rod(clk+ray_dir*.16,clk+ray_dir*ln,.012 if j%2==0 else .008,GOLD,H.BRASS,6)
		m.cyl(clk+ray_dir*ln,.028 if j%2==0 else .020,.028,WOOD if j%2==0 else GOLD,H.WOOD if j%2==0 else H.BRASS,H.SIDE,10)
	m.cyl(clk,.21,.04,GOLD,H.BRASS,H.SIDE,22,.008)
	m.cyl(clk+X*.024,.175,.018,IVORY,H.ENAMEL,H.SIDE,20)
	m.rod(clk+X*.038,clk+X*.038+U*.125,.009,INK,H.STEEL,6)
	m.rod(clk+X*.038,clk+X*.038+Z*.085,.011,INK,H.STEEL,6)

func kitchen():
	var enamel="7cbbb0" if mint else "c54331"
	var p=Vector3(29.4,0,-1.175)
	# Fridge with vintage chrome script badge, door-split gasket & bottom vent grille.
	m.box(p+U*1.16,Vector3(1.357,2.284,1.255),enamel,H.ENAMEL,.18,I,.106)
	for j in 2:
		var a=p+U*(.837+j*1.093)+Z*.59
		m.box(a,Vector3(1.35,1.48-j*.823,.21),enamel,H.ENAMEL,.106,I,.071)
		m.rod(a+Vector3(.269,.11,.125),a+Vector3(.555,.11,.125),.042,STEEL,H.CHROME)
	m.box(p+U*1.58+Z*.698,Vector3(1.26,.024,.025),INK,H.RUBBER)
	m.box(p+Vector3(-.22,2.04,.704),Vector3(.42,.024,.024),STEEL,H.CHROME,.010)
	var memo=p+Vector3(.167,1.226,.716)
	m.box(memo,Vector3(.329,.421,.009),IVORY,H.CLOTH,.008)
	for j in 5: m.box(memo+Vector3(-.024,.012-j*.033,.008),Vector3(.211-.013*(j%3),.007,.005),INK,H.CLOTH)
	m.cyl(memo+U*.165+Z*.01,.039,.034,contrast,H.ENAMEL,I,16,.006)
	for j in 4:
		m.box(p+Vector3(-.351,1.22-.146*j,.709),Vector3(.219,.118,.023),[IVORY,contrast,GOLD,accent][j],H.PAINT,.017,I,0.,2)
	for i in 5:
		m.box(p+Vector3(0,.10+.024*i,.64),Vector3(1.06,.012,.03),INK,H.STEEL)
	# Retro round pastel kitchen wall clock mounted above the fridge.
	var kclk=Vector3(29.4,2.66,-1.78)
	m.cyl(kclk,.22,.06,enamel,H.ENAMEL,H.FRONT,22,.014)
	m.cyl(kclk+Z*.032,.18,.018,IVORY,H.ENAMEL,H.FRONT,20)
	m.rod(kclk+Z*.045,kclk+Z*.045+U*.12,.009,INK,H.STEEL,6)
	m.rod(kclk+Z*.045,kclk+Z*.045-X*.08,.011,INK,H.STEEL,6)
	# Glossy tiled backsplash and hanging cabinets.
	for i in 26:
		for j in 4:
			var c=enamel if (i+j*2)%7==1 else IVORY
			m.box(Vector3(30.799+i*.255,1.26+j*.207,-1.81),Vector3(.25,.203,.039),c,H.ENAMEL)
	for j in 6:
		var a=Vector3(31.23+j*1.088,2.461,-1.539)
		m.box(a,Vector3(1.082,.962,.596),WOOD,H.WOOD,.021)
		m.box(a+Z*.31,Vector3(1.057,.936,.072),enamel,H.ENAMEL,.043,I,.024)
		if j not in [1,2]:
			var h=a+Vector3(.432*(-1 if j%2 else 1),-.28,.378)
			m.rod(h,h+U*.213,.026,STEEL,H.CHROME)
			for dy in [0.,.213]: m.rod(h+U*dy,h+U*dy-Z*.044,.021,STEEL,H.CHROME,8)
		if j in [1,2]:
			# Display hutch with fluted backing and two open shelves.
			var shelf=a+Z*.363
			m.box(shelf,Vector3(.859,.757,.028),DARK,H.WOOD,.026)
			for k in range(-4,5): m.box(shelf+X*.089*k+Z*.018,Vector3(.009,.738,.013),WOOD,H.WOOD)
			for k in [-1,0,1]:
				m.box(shelf+U*.351*k+Z*.124,Vector3(.89,.038,.257),IVORY,H.ENAMEL,.014)
			for k in [-1,1]:
				m.box(shelf+X*k*.436+Z*.122,Vector3(.029,.738,.253),IVORY,H.ENAMEL,.01)
			for index in 3:
				var pos=shelf+X*(index-1)*.243+Z*.134
				for level in 3+index:
					m.cyl(pos-U*.308+U*.033*level,.108,.028,IVORY if level%2 else contrast,H.ENAMEL,V,16,.005)
				m.turned(pos,V,[[.228,.083],[.199,.079],[.054,.056],[.022,.059]],IVORY if index!=1 else accent,H.ENAMEL,14)
				m.ring(pos+U*.143+X*.078,.044,.032,.018,STEEL,H.ENAMEL,I,12)
		else:
			m.box(a+Z*.351,Vector3(.769,.768,.031),accent,H.ENAMEL,.054,I,.012)
			m.box(a+Z*.368,Vector3(.721,.716,.036),enamel,H.ENAMEL,.053,I,.013)
	# Lower cabinet toe-kick, beveled enamel doors/drawers & built-in 1950s oven (j==4 at x=35.582).
	m.box(Vector3(34.0,.06,-.69),Vector3(6.75,.12,.08),INK,H.RUBBER)
	for j in 6:
		var cx=31.23+j*1.088
		m.box(Vector3(cx,.58,-.680),Vector3(1.07,.90,.02),DARK,H.RUBBER)
		if j==4:
			# Built-in 1950s oven front with 5 stove knobs, viewing window, towel-bar handle & broiler drawer.
			m.box(Vector3(cx,.92,-.658),Vector3(1.02,.16,.05),STEEL,H.CHROME,.014,I,.008)
			for ki in range(-2,3):
				m.cyl(Vector3(cx+ki*.17,.92,-.626),.036,.024,STEEL,H.CHROME,H.FRONT,12)
				m.cyl(Vector3(cx+ki*.17,.92,-.612),.024,.020,INK,H.RUBBER,H.FRONT,10)
			m.box(Vector3(cx,.52,-.658),Vector3(1.02,.58,.055),enamel,H.ENAMEL,.024,I,.014)
			m.box(Vector3(cx,.53,-.626),Vector3(.66,.32,.024),"1c242b",H.GLASS,.022)
			m.ring(Vector3(cx,.53,-.624),.18,.15,.012,STEEL,H.CHROME,H.FRONT,12)
			m.rod(Vector3(cx-.34,.74,-.594),Vector3(cx+.34,.74,-.594),.018,STEEL,H.CHROME,10)
			m.box(Vector3(cx,.15,-.658),Vector3(1.02,.14,.05),enamel,H.ENAMEL,.016,I,.008)
		else:
			m.box(Vector3(cx,.45,-.658),Vector3(1.02,.64,.05),enamel,H.ENAMEL,.024,I,.014)
			m.box(Vector3(cx,.90,-.658),Vector3(1.02,.19,.05),enamel,H.ENAMEL,.020,I,.012)
			m.rod(Vector3(cx-.14,.90,-.615),Vector3(cx+.14,.90,-.615),.016,STEEL,H.CHROME,8)
			var hx=cx+(.34 if j%2==0 else -.34)
			m.rod(Vector3(hx,.56,-.615),Vector3(hx,.72,-.615),.016,STEEL,H.CHROME,8)
	# Recessed stainless-steel sink basin, curved gooseneck faucet & hot/cold cross handles.
	var sk=Vector3(33.1,1.148,-1.26)
	for side in [-1,1]:
		m.box(sk+U*.005+X*.475*side,Vector3(.07,.014,.74),STEEL,H.CHROME,.005)
		m.box(sk+U*.005+Z*.335*side,Vector3(.88,.014,.07),STEEL,H.CHROME,.005)
		m.box(sk-U*.048+X*.433*side,Vector3(.019,.117,.61),"899b9a",H.STEEL,.005)
		m.box(sk-U*.048+Z*.293*side,Vector3(.87,.117,.018),"899b9a",H.STEEL,.005)
	m.box(sk-U*.099,Vector3(.87,.012,.59),"56676d",H.STEEL)
	m.cyl(sk-U*.093,.051,.007,INK,H.RUBBER,V,14)
	m.ring(sk-U*.087,.063,.041,.012,STEEL,H.CHROME,V,14)
	var fp=Vector3(33.1,1.15,-1.56)
	var prev=fp
	for k in range(1,9):
		var t=k/8.0
		var next=Vector3(33.1,1.15+.30*sin(t*PI*.88)+t*.08,-1.56+t*.28)
		m.rod(prev,next,.022,STEEL,H.CHROME,10)
		prev=next
	for s in [-1,1]:
		m.cyl(fp+X*s*.16+U*.035,.032,.07,STEEL,H.CHROME,V,12)
		m.rod(fp+X*s*.16+U*.075-Z*.045,fp+X*s*.16+U*.075+Z*.045,.010,STEEL,H.CHROME,6)
		m.rod(fp+X*s*.16+U*.075-X*.045,fp+X*s*.16+U*.075+X*.045,.010,STEEL,H.CHROME,6)
	# Stovetop aligned over built-in oven (x=35.582) + kettle.
	m.box(Vector3(35.582,1.158,-1.266),Vector3(1.495,.036,.978),INK,H.ENAMEL,.02)
	for i in [-1,1]:
		for j in [-1,1]:
			m.ring(Vector3(35.582+i*.354,1.186,-1.266+j*.228),.184,.142,.019,STEEL,H.STEEL,V)
	var base=Vector3(35.224,1.200,-1.051)
	m.turned(base,V,[[.341,.113],[.301,.182],[.115,.223],[.0,.172]],contrast,H.ENAMEL)
	m.ring(base+U*.362,.171,.144,.048,INK,H.RUBBER)
	m.rod(base+X*.167+U*.202,base+X*.333+U*.328,.056,STEEL,H.CHROME)
	# Countertop 1950s props: chrome 2-slice toaster, enamel canisters & wooden cutting board + knife.
	var tp=Vector3(31.35,1.148,-1.18)
	m.box(tp+U*.095,Vector3(.30,.19,.18),STEEL,H.CHROME,.045,I,.024)
	for s in [-1,1]:
		m.box(tp+Vector3(s*.158,.065,0),Vector3(.04,.07,.12),INK,H.RUBBER,.014)
		m.box(tp+Vector3(0,.188,s*.036),Vector3(.20,.014,.024),INK,H.STEEL)
	m.box(tp+Vector3(.165,.11,.0),Vector3(.04,.018,.045),INK,H.RUBBER,.006)
	for ci in 3:
		var cp=Vector3(31.86+ci*.20,1.148,-1.48)
		var ch=.22-ci*.032
		m.turned(cp,V,[[ch,.058,.80],[ch-.02,.072],[.0,.072]],[IVORY,contrast,enamel][ci],H.ENAMEL,16)
		m.cyl(cp+U*(ch+.02),.020,.028,GOLD,H.BRASS,V,10)
	var cb=Vector3(34.38,1.164,-1.12)
	m.box(cb,Vector3(.52,.032,.36),WOOD,H.WOOD,.016,Basis(U,.12))
	m.box(cb+Vector3(.08,.024,.04),Vector3(.16,.008,.038),STEEL,H.CHROME,.004,Basis(U,-.35))
	m.box(cb+Vector3(-.08,.024,.08),Vector3(.12,.022,.028),DARK,H.WOOD,.006,Basis(U,-.35))

	kitchen_accessories(enamel)

func kitchen_accessories(enamel):
	# Extractor, grilles and a brass rail carrying the cookware.
	var hood=Vector3(35.582,1.925,-1.275)
	m.box(hood,Vector3(1.36,.138,1.051),STEEL,H.CHROME,.042,I,.022)
	m.box(hood+Z*.532,Vector3(1.348,.111,.025),INK,H.ENAMEL,.021)
	for i in 12:
		m.box(hood+Vector3(-.57+i*.058,0,.549),Vector3(.021,.071,.016),STEEL,H.STEEL,.006)
	for i in 3:
		m.cyl(hood+Vector3(.318+i*.104,0,.558),.028,.041,IVORY,H.ENAMEL,I,10)
	var rail=Vector3(34.266,1.869,-1.677)
	m.cyl(rail,.019,1.07,GOLD,H.BRASS,H.SIDE,12)
	for k in [-1,1]: m.cyl(rail+X*k*.51-Z*.059,.022,.146,GOLD,H.BRASS,I,10)
	for i in 4:
		var hook=rail+X*(i-1.5)*.212
		m.ring(hook-U*.031,.044,.034,.018,STEEL,H.CHROME,H.SIDE,12)
		m.rod(hook-U*.067,hook-U*.318,.018,WOOD,H.WOOD,8)
		if i<2:
			m.box(hook-U*.368,Vector3(.117,.156,.016),STEEL,H.CHROME,.033)
			for j in [-1,0,1]: m.box(hook-U*.368+X*j*.028+Z*.009,Vector3(.011,.09,.009),DARK,H.WOOD,.004)
		else:
			m.turned(hook-U*.362,I,[[.035,.034],[.018,.068],[-.016,.075],[-.055,.046]],GOLD,H.BRASS,14)
	# Ribbed milkshake blender, graduated glass jar, Bakelite lid and switches.
	var foot=Vector3(36.938,1.151,-1.29)
	m.turned(foot,V,[[.206,.108],[.16,.124],[.124,.164],[.037,.18],[.0,.172]],contrast,H.ENAMEL,20)
	m.cyl(foot+U*.213,.118,.043,STEEL,H.CHROME,V,20,.009)
	m.turned(foot,V,[[.537,.142],[.51,.134],[.278,.095],[.244,.087]],"80aca6",H.GLASS,10)
	for i in 8:
		var dir=Basis(U,i*TAU/8.).z
		m.rod(foot+U*.245+dir*.092,foot+U*.532+dir*.14,.007,STEEL,H.CHROME,5)
	m.cyl(foot+U*.55,.157,.045,INK,H.ENAMEL,V,20,.015)
	m.cyl(foot+U*.584,.055,.037,STEEL,H.CHROME,V,16,.009)
	m.ring(foot+X*.153+U*.413,.09,.067,.039,INK,H.ENAMEL,I,14)
	for k in range(-2,3): m.cyl(foot+Z*.164+U*.079+X*k*.034,.013,.043,IVORY if k!=2 else ORANGE,H.ENAMEL,I,8)
	# Fruit bowl on the left end and a folded striped tea towel under the sink.
	var bowl=Vector3(30.886,1.152,-1.037)
	m.turned(bowl,V,[[.145,.24],[.107,.229],[.032,.128],[.0,.107]],contrast,H.ENAMEL,22)
	m.ring(bowl+U*.146,.247,.225,.02,IVORY,H.ENAMEL,V,22)
	for j in 6:
		var fruit=bowl+Basis(U,j*TAU/5.).z*(.129 if j<5 else 0.)+U*(.179 if j<5 else .248)
		m.turned(fruit,V,[[.079,.023],[.048,.071],[.0,.083],[-.064,.052],[-.081,.021]],[ORANGE,MOSS,"c4361d","eda633"][j%4],H.ENAMEL,12)
		m.rod(fruit+U*.076,fruit+U*.108+X*.014,.007,DARK,H.WOOD,5)
	var bar=Vector3(33.406,.835,-.571)
	m.cyl(bar,.018,.794,STEEL,H.CHROME,H.SIDE,12)
	for k in [-1,1]: m.cyl(bar+X*k*.376-Z*.043,.019,.099,STEEL,H.CHROME,I,10)
	for j in 14:
		var at_x=bar+X*(j-6.5)*.031
		m.box(at_x-U*.191+Z*(.017+.009*sin(j*1.43)),Vector3(.034,.449,.023),IVORY if j not in [1,3,10,12] else contrast,H.CLOTH,.009)

func upstairs():
	# Sideboard on the landing. The west house has a record collection,
	# the east a row of vintage receivers with tuning dials.
	var p=Vector3(21.6,4.536,5.68)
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
	# Pleats on the window piers never cross the openings, with brass finials & low radiators.
	for x in [22.,28.,34.]:
		m.rod(Vector3(x-2.234,6.437,11.67),Vector3(x+2.234,6.437,11.67),.038,GOLD,H.BRASS)
		for k in [-1,1]:
			m.cyl(Vector3(x+k*2.29,6.437,11.67),.068,.08,GOLD,H.BRASS,H.SIDE,12,.025)
			m.box(Vector3(x+k*2.12,6.437,11.74),Vector3(.05,.09,.12),GOLD,H.BRASS,.01)
			for j in 8:
				m.box(Vector3(x+k*(1.847+.063*j),5.083,11.66+.055*(j%2)),Vector3(.092,2.645,.119),accent if j%2 else contrast,H.CLOTH,.041,I,.029,2)
	for rx in [19.2,25.0,31.0,36.8]:
		m.box(Vector3(rx,3.80,11.65),Vector3(1.12,.58,.14),IVORY,H.ENAMEL,.02)
		for ri in 9:
			m.box(Vector3(rx-.48+ri*.12,3.80,11.57),Vector3(.055,.54,.04),STEEL,H.STEEL,.012)
	# Framed mid-century Nevada test-site wall poster on the stairwell landing wall (facing +Z).
	var poster=Vector3(25.0,5.20,5.16)
	m.box(poster,Vector3(1.18,1.52,.05),WOOD,H.WOOD,.012)
	m.box(poster+Z*.028,Vector3(1.06,1.40,.016),IVORY,H.ENAMEL)
	m.box(poster+Vector3(0,-.24,.04),Vector3(.96,.72,.012),contrast,H.PAINT)
	m.cyl(poster+Vector3(0,.26,.042),.28,.014,ORANGE,H.PAINT,H.FRONT,20)
	m.box(poster+Vector3(0,-.52,.048),Vector3(.82,.09,.010),INK,H.ENAMEL)
	# A wall triptych facing the windows and a striped hall runner.
	for j in range(3):
		var a=Vector3(26.19+j*1.428,5.223,8.207)
		m.box(a,Vector3(1.252,1.613,.138),WOOD,H.WOOD,.026)
		m.box(a+Z*.074,Vector3(1.156,1.505,.045),IVORY,H.CLOTH)
		m.cyl(a+Z*.111+U*.22,.414,.021,[contrast,accent,ORANGE][j],H.PAINT)
		for k in range(5): m.box(a+Vector3(0,-.469+k*.11,.128),Vector3(1.,.061,.024),[accent,ORANGE,contrast][j],H.CLOTH)
	for i in range(3):
		m.box(Vector3(24.77,3.452+.003*i,9.94),Vector3(10.49-i*.218,.005,1.811-i*.182),[accent,IVORY,contrast][i],H.CLOTH)
	for i in 19: m.box(Vector3(20.31+.492*i,3.463,9.94),Vector3(.221,.005,1.134),accent,H.CLOTH,0.,Basis(U,.273))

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
