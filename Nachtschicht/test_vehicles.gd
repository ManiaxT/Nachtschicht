extends RefCounted

# Street vehicles face local +Z. One shared mesh per paint scheme, with
# simpler separate collision for the engine, cab and trailer.
const H=preload("res://workshop.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const GOLD="ffb516"
const BLACK="181d21"
const CHROME="ced7da"
const RED="b73528"
const WHITE="eee6ce"
const GLASS="304a5b"

static func place(y,p,angle,model):
	var b=Basis(U,angle)
	var m=H.new()
	var key="nevada "+model
	var shapes
	var labels=[]
	match model:
		"bus":
			shapes=[[0,1.81,-.73,2.77,3.04,9.82],[0,.925,4.92,2.47,1.44,1.66]]
			if not H.cache.has(key): bus(m)
			labels=[[Vector3(0,3.027,4.225),Z,"SCHOOL BUS",1.58,BLACK],[Vector3(0,3.014,-5.70),-Z,"SCHOOL BUS",1.57,BLACK]]
			for k in [-1,1]:
				labels.append([Vector3(k*1.429,1.606,-.73),k*X,"CLARK COUNTY   •   SCHOOL DISTRICT",4.66,BLACK])
		"truck":
			shapes=[[0,2.38,2.78,3.12,3.54,.16],[0,1.62,4.09,2.85,2.83,2.34],[0,1.,6.38,2.48,1.67,2.32]]
			if not H.cache.has(key): truck(m)
			for k in [-1,1]:
				for z in [-5.76,1.04]:
					shapes.append([k*1.49,2.08,z,.195,4.14,3.68])
					labels.append([Vector3(k*1.659,2.86,z),k*X,"WESTWARD",2.99,WHITE])
					labels.append([Vector3(k*1.657,2.34,z),k*X,"MOVING  &  STORAGE",2.41,"ffdf99"])
				for z in [-5.7,2.06]:
					shapes.append([k*1.282,.514,z,.492,1.028,2.45])
				shapes.append([k*1.49,3.957,DOOR_Z,.181,.38,WIDTH])
			shapes.append([0,4.217,DOOR_Z,3.23,.155,10.55])
			shapes.append([0,BED*.5,DOOR_Z,3.12,BED,10.48])
			y.light(p+b*Vector3(0,3.38,DOOR_Z),"ffe6c4",.82,4.7)
		_:
			shapes=[[0,.64,0,2.24,1.03,5.93],[0,1.42,-.19,1.92,.59,2.79]]
			if model=="ivory": shapes=[[0,.537,0,2.24,.89,5.93],[0,1.13,1.14,1.957,.39,.117]]
			if not H.cache.has(key): sedan(m,{"aqua":"2c9d91","rose":"bd5749","ivory":"e2d5a5"}[model],model=="ivory")
	var car=m.attach(y,key)
	car.transform=Transform3D(b,p)
	car.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for a in shapes:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(a[3],a[4],a[5])
		col.transform=car.transform*Transform3D(I,Vector3(a[0],a[1],a[2]))
		y.solid_body.add_child(col)
		if model=="truck" and a[1]==BED*.5:
			col.set_meta("deck",true)
			continue
		if a[1]>3.5: continue
		y.mark(col.position,col.shape.size,b,"bd8348" if model=="bus" else "839498")
	for a in labels: y.signboard(p+b*a[0],b*a[1],a[2],a[3],a[4])

static func wheels(m,half,r,axles):
	for z in axles:
		m.cyl(Vector3(0,r,z),r*.32,half*2,BLACK,H.STEEL,H.SIDE)
		for s in [-1,1]:
			var p=Vector3(half*s,r,z)
			m.cyl(p,r,r*.65,BLACK,H.RUBBER,H.SIDE,28,r*.072)
			p+=X*s*r*.326
			m.cyl(p,r*.587,.032,CHROME,H.CHROME,H.SIDE,24,.009)
			m.cyl(p+X*s*.024,r*.48,.044,"42464b",H.STEEL,H.SIDE)
			m.cyl(p+X*s*.061,r*.241,.075,CHROME,H.CHROME,H.SIDE,16,.018)
			for j in 8:
				var a=j*TAU/8
				m.cyl(p+X*s*.049+(U*cos(a)+Z*sin(a))*r*.37,.026,.041,CHROME,H.CHROME,H.SIDE,7)

static func nose(m,z,c):
	m.box(Vector3(0,1.18,z-.82),Vector3(1.69,1.02,1.75),c,H.ENAMEL,.248,I,.086)
	m.box(Vector3(0,1.09,z+.062),Vector3(1.32,.964,.125),CHROME,H.CHROME,.14,I,.026)
	m.box(Vector3(0,1.09,z+.133),Vector3(1.21,.86,.036),BLACK,H.STEEL,.094)
	for j in 10: m.box(Vector3(0,.728+.081*j,z+.164),Vector3(1.131,.031,.039),CHROME,H.CHROME,.014)
	m.box(Vector3(0,.478,z+.074),Vector3(2.82,.278,.303),BLACK,H.RUBBER,.061,I,.029)
	m.box(Vector3(0,.484,z+.236),Vector3(.581,.201,.021),WHITE,H.ENAMEL,.03)
	for s in [-1,1]:
		m.box(Vector3(s*1.031,1.08,z-.84),Vector3(.718,.693,1.81),c,H.PAINT,.218,I,.097)
		m.cyl(Vector3(s*1.056,1.128,z+.083),.194,.126,CHROME,H.CHROME)
		m.cyl(Vector3(s*1.056,1.128,z+.149),.143,.029,"ffe5ac",H.LIGHT)
		m.box(Vector3(s*1.06,.801,z+.098),Vector3(.279,.096,.044),"ff6b0e",H.ENAMEL,.04)

static func bus(m):
	m.box(Vector3(0,1.974,-.73),Vector3(2.82,2.89,9.86),GOLD,H.PAINT,.332,I,.083)
	m.box(Vector3(0,3.266,-.73),Vector3(2.858,.356,9.88),WHITE,H.ENAMEL,.175,I,.055)
	for s in [-1,1]:
		for h in [.772,1.347,1.863,2.855]:
			m.box(Vector3(s*1.418,h,-.73),Vector3(.068,.102,9.741),BLACK,H.RUBBER,.026)
		for j in 10:
			var p=Vector3(s*1.411,2.369,-5.034+j*.954)
			m.box(p,Vector3(.044,.873,.872),BLACK,H.RUBBER,.016)
			m.box(p+X*s*.023,Vector3(.038,.781,.793),GLASS,H.GLASS,.015)
			m.box(p+X*s*.04+U*.088,Vector3(.029,.044,.82),CHROME,H.CHROME)
			m.box(p-U*1.314,Vector3(.02,.412,.903),"e3950c",H.ENAMEL)
		for j in 5: m.box(Vector3(s*1.399,2.989,-5.28+j*2.276),Vector3(.04,.087,.19),"ff7018",H.LIGHT)
		var mirror=Vector3(s*1.716,2.19,4.433)
		m.rod(Vector3(s*1.27,2.82,4.1),mirror+U*.197,.033,BLACK)
		m.rod(Vector3(s*1.27,1.84,4.12),mirror-U*.197,.033,BLACK)
		m.box(mirror,Vector3(.231,.572,.119),BLACK,H.RUBBER,.096)
		for z in [4.21,-5.67]:
			var f=signf(z)
			m.box(Vector3(s*.619,2.297,z),Vector3(1.226,1.07,.062),BLACK,H.RUBBER,.116)
			m.box(Vector3(s*.619,2.297,z+f*.036),Vector3(1.132,.961,.057),GLASS,H.GLASS,.082)
			for j in range(2):
				m.cyl(Vector3(s*(.966+.229*j),3.006,z),.107,.11,BLACK,H.RUBBER)
				m.cyl(Vector3(s*(.966+.229*j),3.006,z+.067*f),.084,.03,"e42f13" if j else "ff730e",H.ENAMEL)
		for h in [.962,1.34]: m.cyl(Vector3(s*1.132,h,-5.692),.128,.061,RED,H.ENAMEL)
		m.rod(Vector3(s*.19,1.847,4.289),Vector3(s*.975,2.2,4.289),.019,BLACK)
	m.box(Vector3(0,.49,-5.72),Vector3(2.844,.259,.26),BLACK,H.RUBBER,.062)
	nose(m,5.739,GOLD)
	wheels(m,1.242,.562,[-3.29,4.517])

# The cargo lip sits below the apex of an ordinary jump.
const BED=.64
const REAR=-7.6
const DOOR_Z=-2.36
const HALF=1.56
const WIDTH=3.12
const TRUCK_POS=Vector3(3.26,0,-4.25)
const YAW=.245
const CAR_POS=Vector3(1.37,0,15.45)

static func cargo_height(q):
	return BED if absf(q.x)<=HALF and q.z>=REAR and q.z<=2.88 else 0.

# Enemies step up just before crossing a threshold. Only their animated
# foot position is adjusted. The player collides with the vertical lip.
static func climbing_height(q):
	var distance=INF
	if absf(q.x)<HALF and q.z<REAR+1.: distance=REAR-q.z
	elif absf(q.z-DOOR_Z)<WIDTH*.5: distance=absf(q.x)-HALF
	else: return cargo_height(q)
	var progress=smoothstep(-.84,.23,-distance)
	return BED*progress+.21*sin(progress*PI)

static func truck(m):
	m.box(Vector3(0,.36,-.6),Vector3(2.51,.243,13.74),BLACK,H.STEEL,.091)
	m.box(Vector3(0,.87,4.42),Vector3(2.51,.561,3.24),BLACK,H.STEEL,.11)
	m.box(Vector3(0,.458,REAR),Vector3(3.12,.298,.13),BLACK,H.RUBBER,.052)
	for j in 10:
		m.box(Vector3((j-4.5)*.298,.564,REAR-.073),Vector3(.289,.103,.033),GOLD if j%2 else BLACK,H.ENAMEL)
	m.box(Vector3(0,BED-.091,DOOR_Z),Vector3(3.12,.182,10.48),"76553d",H.WOOD)
	m.box(Vector3(0,4.217,DOOR_Z),Vector3(3.23,.155,10.55),WHITE,H.PAINT,.06)
	m.box(Vector3(0,2.38,2.78),Vector3(3.12,3.54,.16),"818887",H.STEEL)
	for j in 13:
		m.box(Vector3(0,4.1,-7.42+j*.843),Vector3(3.1,.094,.084),CHROME,H.STEEL)
	for j in range(-5,6):
		m.box(Vector3(.26*j,BED+.002,DOOR_Z),Vector3(.014,.007,10.44),"352923",H.WOOD)
	for z in [-5.7,.89]:
		m.box(Vector3(0,4.,z),Vector3(.19,.084,1.42),"fff2ce",H.LIGHT)
	for s in [-1,1]:
		# The livery ends at the jambs instead of spanning the open doors.
		for z in [-5.76,1.04]:
			m.box(Vector3(s*1.479,2.37,z),Vector3(.162,3.55,3.68),"bac3bc",H.SATIN)
			for j in 20:
				m.box(Vector3(s*1.562,.882+.165*j,z),Vector3(.048,.059,3.63),CHROME,H.CHROME,.021)
			m.box(Vector3(s*1.606,2.682,z),Vector3(.06,1.56,3.466),RED,H.ENAMEL)
			for h in [1.97,3.39]: m.box(Vector3(s*1.64,h,z),Vector3(.019,.046,3.35),WHITE,H.ENAMEL)
			for k in [-1,1]:
				m.box(Vector3(s*1.5,2.64,z+1.79*k),Vector3(.247,3.035,.112),CHROME,H.STEEL)
			for h in [1.48,2.33,3.17]:
				m.box(Vector3(s*1.38,h,z),Vector3(.061,.155,3.62),"8b6344",H.WOOD)
			for j in 5: m.box(Vector3(s*1.564,1.226,z-1.42+.71*j),Vector3(.052,.08,.68),WHITE if j%2 else RED,H.PAINT)
		m.box(Vector3(s*1.498,3.957,DOOR_Z),Vector3(.181,.38,3.12),"9ca6a6",H.STEEL)
		for z in [-5.7,2.06]:
			m.box(Vector3(s*1.282,.817,z),Vector3(.492,.424,2.45),BLACK,H.STEEL,.056)
		for j in 10:
			m.box(Vector3(s*1.563,.552,DOOR_Z+(j-4.5)*.305),Vector3(.032,.132,.297),GOLD if j%2 else BLACK,H.ENAMEL)
		for z in [-3.98,-.74,REAR]:
			m.box(Vector3(s*1.494,2.25,z),Vector3(.186,3.28,.085),GOLD,H.PAINT)
		m.box(Vector3(s*1.493,3.9,REAR-.052),Vector3(.19,.139,.048),"ff4820",H.LIGHT)
		m.cyl(Vector3(1.321*s,2.133,3.093),.104,3.98,CHROME,H.CHROME,H.VERTICAL)
		m.cyl(Vector3(1.263*s,.72,3.32),.262,1.76,CHROME,H.CHROME)
	m.box(Vector3(0,1.913,4.28),Vector3(2.746,2.372,2.12),RED,H.PAINT,.324,I,.103)
	m.box(Vector3(0,2.379,4.46),Vector3(2.774,.894,1.822),GLASS,H.GLASS,.211,I,.073)
	m.box(Vector3(0,3.01,4.39),Vector3(2.866,.259,2.377),WHITE,H.PAINT,.106,I,.039)
	for s in [-1,0,1]:
		m.box(Vector3(1.204*s,2.34,5.353),Vector3(.083,1.209,.068),RED,H.PAINT,.024)
		m.box(Vector3(1.61*s,2.381,5.124),Vector3(.194,.512,.123),CHROME,H.CHROME,.062)
		m.rod(Vector3(1.24*s,2.376,5.03),Vector3(1.61*s,2.4,5.12),.027,CHROME)
	m.box(Vector3(0,1.262,5.837),Vector3(1.92,1.26,1.642),RED,H.ENAMEL,.18)
	nose(m,7.456,RED)
	wheels(m,1.448,.497,[-6.34,-5.052,1.465,2.687])
	wheels(m,1.241,.59,[6.53])

static func sedan(m,c,open_top):
	if open_top: return roadster(m,c)
	m.box(U*.718,Vector3(2.23,.841,5.961),c,H.PAINT,.249,I,.17)
	m.box(U*1.357-Z*.168,Vector3(1.937,.868,2.94),GLASS,H.GLASS,.26,I,.229)
	m.box(U*1.766-Z*.162,Vector3(2.021,.17,2.837),WHITE,H.PAINT,.082,I,.055)
	for s in [-1,1]:
		m.box(Vector3(0,.551,2.941*s),Vector3(2.35,.221,.28),CHROME,H.CHROME,.094,I,.052)
		m.box(Vector3(1.104*s,.82,0),Vector3(.071,.077,5.672),WHITE,H.ENAMEL)
		m.box(Vector3(.96*s,1.424,-.187),Vector3(.061,.712,.09),CHROME,H.CHROME)
		m.box(Vector3(.958*s,1.101,-2.082),Vector3(.217,.336,1.68),c,H.PAINT,.085,Basis(X,.155),.07)
		m.cyl(Vector3(.958*s,1.234,-2.924),.12,.071,RED,H.ENAMEL)
		for j in 2:
			m.cyl(Vector3((.704+j*.239)*s,.909,2.98),.117,.089,CHROME,H.CHROME)
			m.cyl(Vector3((.704+j*.239)*s,.909,3.029),.092,.036,WHITE,H.GLASS)
	for j in 5: m.box(Vector3(0,.739+j*.072,2.997),Vector3(1.17,.029,.048),CHROME,H.CHROME)
	wheels(m,.984,.41,[-1.88,1.889])

static func roadster(m,c):
	# A low two-tone convertible behind which a standing player can fire.
	m.box(U*.549,Vector3(2.23,.575,5.96),c,H.PAINT,.199,I,.112)
	for s in [-1,1]:
		m.box(Vector3(0,.808,s*2.087),Vector3(2.21,.342,1.778),c,H.PAINT,.128,I,.073)
		m.box(Vector3(0,.482,2.95*s),Vector3(2.35,.206,.28),CHROME,H.CHROME,.091,I,.052)
		m.box(Vector3(1.02*s,.841,0),Vector3(.19,.254,5.714),c,H.PAINT,.077)
		m.box(Vector3(1.116*s,.777,0),Vector3(.048,.094,5.621),RED,H.ENAMEL)
		m.box(Vector3(.952*s,.998,-2.11),Vector3(.205,.246,1.61),c,H.PAINT,.077,Basis(X,.155),.038)
		m.cyl(Vector3(.952*s,1.113,-2.938),.099,.074,RED,H.ENAMEL)
		for j in 2:
			m.cyl(Vector3((.704+j*.239)*s,.782,2.98),.115,.089,CHROME,H.CHROME)
			m.cyl(Vector3((.704+j*.239)*s,.782,3.029),.092,.036,WHITE,H.GLASS)
		m.box(Vector3(.957*s,1.123,1.14),Vector3(.07,.462,.056),CHROME,H.CHROME,.025,Basis(X,-.37))
	m.box(Vector3(0,1.123,1.14),Vector3(1.92,.427,.042),GLASS,H.GLASS,.03,Basis(X,-.37))
	m.box(Vector3(0,1.331,1.058),Vector3(1.976,.057,.063),CHROME,H.CHROME,.026)
	for z in [-1.,.04]:
		m.box(Vector3(0,.959,z),Vector3(1.877,.52,.231),"97382c",H.CLOTH,.097)
		for i in range(-6,7): m.box(Vector3(.128*i,1.,z+.113),Vector3(.022,.285,.027),WHITE,H.CLOTH)
	m.ring(Vector3(.48,1.068,.829),.198,.175,.038,CHROME,H.CHROME,Basis(X,.48))
	for j in 4: m.box(Vector3(0,.629+j*.077,2.991),Vector3(1.17,.029,.048),CHROME,H.CHROME)
	wheels(m,.984,.373,[-1.88,1.889])
