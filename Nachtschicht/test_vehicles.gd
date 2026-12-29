extends RefCounted

# Street vehicles face local +Z. One shared mesh per paint scheme, with
# simpler separate collision for the engine, cab and trailer.
const H=preload("res://workshop.gd")
const C=preload("res://material_library.gd")
const Detail=preload("res://kitchen_detail.gd")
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
			shapes=[[0,.925,4.92,2.47,1.44,1.66],
				[0,BUS_BED*.5,BUS_MID,2.76,BUS_BED,9.86],
				[0,3.29,BUS_MID,2.82,.30,9.86],
				[-1.33,1.97,BUS_MID,.16,2.74,9.86],
				[1.33,1.97,-1.655,.16,2.74,8.01],
				[1.33,1.97,3.975,.16,2.74,.45],
				[0,1.97,4.12,2.76,2.74,.16],
				[-.99,1.97,-5.58,.78,2.74,.16],
				[.99,1.97,-5.58,.78,2.74,.16]]
			if not H.cache.has(key):
				bus(m)
				Detail.smooth(m)
			labels=[[Vector3(0,3.027,4.225),Z,"SCHOOL BUS",1.58,BLACK],[Vector3(0,3.014,-5.70),-Z,"SCHOOL BUS",1.57,BLACK],
				[Vector3(-1.429,1.606,-.73),-X,"CLARK COUNTY   •   SCHOOL DISTRICT",4.66,BLACK],
				[Vector3(1.429,1.606,-1.62),X,"CLARK COUNTY   •   SCHOOL DISTRICT",4.12,BLACK]]
			y.light(p+b*Vector3(0,2.86,-.85),"ffe6c4",.88,5.4)
		"truck":
			shapes=[[0,2.38,2.78,3.12,3.54,.16],[0,1.62,4.09,2.85,2.83,2.34],[0,1.,6.38,2.48,1.67,2.32]]
			if not H.cache.has(key):
				truck(m)
				Detail.smooth(m)
			for k in [-1,1]:
				for z in [-5.76,1.04]:
					shapes.append([k*1.49,2.08,z,.195,4.14,3.68])
					labels.append([Vector3(k*1.659,2.86,z),k*X,"WESTWARD",2.99,WHITE])
					labels.append([Vector3(k*1.657,2.34,z),k*X,"MOVING  &  STORAGE",2.41,"ffdf99"])
				shapes.append([k*1.282,.514,-5.7,.492,1.028,2.45])
				shapes.append([k*1.282,.514,1.62,.492,1.028,2.04])
				shapes.append([k*1.49,3.957,DOOR_Z,.181,.38,WIDTH])
			shapes.append([0,4.217,DOOR_Z,3.23,.155,10.55])
			shapes.append([0,BED*.5,DOOR_Z,3.12,BED,10.48])
			y.light(p+b*Vector3(0,3.38,DOOR_Z),"ffe6c4",.82,4.7)
		_:
			shapes=[[0,.64,0,2.24,1.03,5.93],[0,1.42,-.19,1.92,.59,2.79]]
			if model=="ivory": shapes=[[0,.537,0,2.24,.89,5.93],[0,1.13,1.14,1.957,.39,.117]]
			if not H.cache.has(key):
				sedan(m,{"aqua":"2c9d91","rose":"bd5749","ivory":"dcd0a2"}[model],model=="ivory")
				Detail.smooth(m)
	if model in ["bus","truck"]:
		var front=5.739 if model=="bus" else 7.456
		labels.append([Vector3(0,.485,front+.254),Z,"NV  61-08" if model=="bus" else "NV  93-47",.46,BLACK])
	else:
		for s in [-1,1]:
			labels.append([Vector3(1.151*s,.704 if model=="ivory" else .815,-1.03),X*s,"Comet" if model=="ivory" else "Regent",.43,WHITE])
			labels.append([Vector3(0,.47 if model=="ivory" else .54,3.108*s),Z*s,"NV  57-21" if model=="ivory" else "NV  56-03",.36,BLACK])
	var car=m.attach(y,key)
	car.material_override=C.exterior_material()
	car.transform=Transform3D(b,p)
	car.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for a in shapes:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(a[3],a[4],a[5])
		col.transform=car.transform*Transform3D(I,Vector3(a[0],a[1],a[2]))
		y.solid_body.add_child(col)
		if (model=="truck" and a[1]==BED*.5) or (model=="bus" and a[1]==BUS_BED*.5):
			col.set_meta("deck",true)
			continue
		if a[1]-a[4]*.5>2.6:
			col.set_meta("nav_skip",true)
			continue
		y.mark(col.position,col.shape.size,b,"bd8348" if model=="bus" else "839498")
	for a in labels: y.signboard(p+b*a[0],b*a[1],a[2],a[3],a[4],"script" if a[2] in ["Comet","Regent"] else "display")

static func wheels(m,half,r,axles,whitewall=false):
	for z in axles:
		m.cyl(Vector3(0,r,z),r*.32,half*2,BLACK,H.STEEL,H.SIDE)
		for s in [-1,1]:
			var p=Vector3((1.164-r*.325 if whitewall else half)*s,r,z)
			m.cyl(p,r,r*.65,BLACK,H.RUBBER,H.SIDE,28,r*.072)
			# Inner recessed brake drum backing on the inboard face.
			m.cyl(p-X*s*r*.28,r*.56,.06,"24282d",H.STEEL,H.SIDE,20)
			p+=X*s*r*.326
			if whitewall:
				# A dark wheel well behind the upper tire (bottom clears the ground cleanly!), with a rolled chrome lip.
				var well=Vector3(1.145*s,r,z)
				m.cyl(well+U*.065,r+.015,.014,"0e1114",H.RUBBER,H.SIDE,32)
				var last=well+Z*(r+.062)
				for k in range(1,19):
					var angle=PI*k/18.
					var point=well+(Z*cos(angle)+U*sin(angle))*(r+.062)
					m.rod(last,point,.016,CHROME,H.CHROME,6)
					last=point
				m.ring(p+X*s*.003,r*.92,r*.89,.009,"36383a",H.RUBBER,H.SIDE,32)
				for k in 12:
					var v=U*cos(k*TAU/12)+Z*sin(k*TAU/12)
					m.cyl(p+X*s*.03+v*r*.472,r*.031,.009,CHROME,H.CHROME,H.SIDE,8)
				# Classic 1950s whitewall sidewall ring + dished chrome dog-dish hubcap.
				m.ring(p+X*s*.004,r*.746,r*.58,.026,WHITE,H.ENAMEL,H.SIDE,30)
				m.ring(p+X*s*.014,r*.595,r*.515,.030,CHROME,H.CHROME,H.SIDE,28)
				m.cyl(p+X*s*.012,r*.525,.034,"363b40",H.STEEL,H.SIDE,24)
				m.turned(p,H.SIDE if s>0 else Basis(U,-PI*.5),[[.088,r*.085],[.078,r*.20,.82],[.054,r*.39,.80],[.020,r*.45,.72]],CHROME,H.CHROME,24)
				m.cyl(p+X*s*.086,r*.11,.018,RED,H.ENAMEL,H.SIDE,16,.004)
				m.cyl(p+X*s*.095,r*.045,.012,CHROME,H.CHROME,H.SIDE,12)
			else:
				m.cyl(p,r*.587,.034,CHROME,H.CHROME,H.SIDE,24,.010)
				m.cyl(p+X*s*.024,r*.48,.044,"42464b",H.STEEL,H.SIDE,20)
				m.ring(p+X*s*.036,r*.48,r*.38,.026,"2c3136",H.STEEL,H.SIDE,20)
				m.cyl(p+X*s*.061,r*.241,.078,CHROME,H.CHROME,H.SIDE,16,.019)
				for j in 8:
					var a=j*TAU/8
					m.cyl(p+X*s*.049+(U*cos(a)+Z*sin(a))*r*.37,.027,.044,CHROME,H.CHROME,H.SIDE,8)

# Belt line follows the rear fin, dives across the door and tapers into the front wing.
static func coachwork(m,s,convertible):
	var dy=0. if convertible else .111
	var accent="b12521" if convertible else "243f49"
	var prev_top
	var prev_base
	for row in [[-2.85,.94,.87],[-2.23,.898,.73],[-1.60,.864,.61],[-.71,.812,.532],[.51,.79,.611],[1.33,.832,.777],[2.76,.86,.852]]:
		var top=Vector3(1.124*s,row[1]+dy,row[0])
		var base=Vector3(top.x,row[2]+dy,top.z)
		if prev_top:
			m.ink(accent,H.ENAMEL)
			if s<0: m.quad(prev_top,top,base,prev_base)
			else: m.quad(prev_base,base,top,prev_top)
			m.rod(prev_top,top,.019,CHROME,H.CHROME,8)
			m.rod(prev_base,base,.018,CHROME,H.CHROME,8)
		prev_top=top
		prev_base=base
	m.box(Vector3(s*1.104,.338+dy*.43,0),Vector3(2.84,.056,.046),CHROME,H.CHROME,.021,H.SIDE,.009)
	for dz in ([-.71,.83] if convertible else [-1.34,-.24,.91]):
		m.rod(Vector3(s*1.13,.91+dy,dz),Vector3(s*1.13,.46+dy*.4,dz),.008,"463e35",H.RUBBER,6)
		m.rod(Vector3(s*1.13,.46+dy*.4,dz),Vector3(s*1.11,.36+dy*.4,dz+.064),.008,"463e35",H.RUBBER,6)
	for dz in ([-.48] if convertible else [-1.13,-.04]):
		var handle=Vector3(1.141*s,.872+dy,dz)
		m.box(handle,Vector3(.246,.066,.028),BLACK,H.RUBBER,.028,H.SIDE)
		m.box(handle+X*s*.022,Vector3(.211,.038,.039),CHROME,H.CHROME,.017,H.SIDE,.008)
	for j in 3:
		var port=Vector3(1.128*s,.587+dy,1.02+j*.126)
		m.ring(port,.05,.033,.026,CHROME,H.CHROME,H.SIDE,12)
		m.cyl(port,.033,.012,BLACK,H.RUBBER,H.SIDE,12)
	# Ribbed sill guards and the swept rear stainless trim.
	for j in 5:
		m.rod(Vector3(s*1.12,.41+dy*.4,-1.3+.067*j),Vector3(s*1.125,.51+dy*.55,-1.26+.067*j),.01,CHROME,H.CHROME,6)
	m.rod(Vector3(s*1.103,.51,-2.86),Vector3(s*1.116,.62,-2.34),.018,CHROME,H.CHROME)

static func nose(m,z,c,wheel_z=0.0,wheel_r=.56):
	m.box(Vector3(0,1.18,z-.82),Vector3(1.69,1.02,1.75),c,H.ENAMEL,.248,I,.086)
	m.box(Vector3(0,1.09,z+.062),Vector3(1.32,.964,.125),CHROME,H.CHROME,.14,I,.026)
	m.box(Vector3(0,1.09,z+.133),Vector3(1.21,.86,.036),BLACK,H.STEEL,.094)
	for j in 10: m.box(Vector3(0,.728+.081*j,z+.164),Vector3(1.131,.024,.039),CHROME,H.CHROME,.011)
	for j in range(-4,5): m.box(Vector3(j*.121,1.09,z+.157),Vector3(.012,.791,.014),"849194",H.STEEL)
	m.box(Vector3(0,1.09,z+.191),Vector3(.042,.86,.042),CHROME,H.CHROME,.016)
	m.box(Vector3(0,1.318,z+.22),Vector3(.166,.166,.043),CHROME,H.CHROME,.022,Basis(Z,PI/4),.01)
	m.box(Vector3(0,1.318,z+.244),Vector3(.124,.124,.016),RED,H.ENAMEL,.018,Basis(Z,PI/4))
	m.rod(Vector3(0,1.69,z-.12),Vector3(0,1.69,z-1.42),.023,CHROME,H.CHROME)
	for s in [-1,1]:
		m.rod(Vector3(s*.088,1.325,z+.209),Vector3(s*.344,1.367,z+.188),.017,CHROME,H.CHROME)
		m.box(Vector3(s*.981,.48,z+.24),Vector3(.743,.092,.032),CHROME,H.CHROME,.038,I,.011)
		m.box(Vector3(s*.624,.502,z+.243),Vector3(.116,.392,.12),CHROME,H.CHROME,.041,I,.024)
		m.ring(Vector3(s*1.056,1.128,z+.154),.174,.143,.032,"526573",H.STEEL,I,28)
		for j in 6:
			m.box(Vector3(s*.847,1.498,z-.45-.14*j),Vector3(.052,.126,.026),BLACK,H.STEEL,.016,H.SIDE*Basis(Z,.18))
	m.box(Vector3(0,.478,z+.074),Vector3(2.82,.278,.303),BLACK,H.RUBBER,.061,I,.029)
	m.box(Vector3(0,.484,z+.236),Vector3(.581,.201,.021),WHITE,H.ENAMEL,.03)
	var wz=wheel_z if wheel_z!=0.0 else z-1.02
	var fender_bot=wheel_r*2.0+0.085
	var front_back=maxf(wz+wheel_r+0.075,z-0.36)
	var front_len=maxf(.18,z+0.06-front_back)
	for s in [-1,1]:
		# Sculpted front fender deck sits cleanly above the front tire, with aligned wheel-well & arch lip!
		m.box(Vector3(s*1.031,fender_bot+.145,z-.84),Vector3(.72,.29,1.72),c,H.ENAMEL,.12,I,.055)
		m.box(Vector3(s*1.031,.94,front_back+front_len*.5),Vector3(.68,.46,front_len),c,H.ENAMEL,.10,I,.04)
		# Dark recessed wheel-well backing strictly inboard and centered on the actual front axle.
		m.cyl(Vector3(s*.94,wheel_r,wz),wheel_r+.04,.24,"101417",H.RUBBER,H.SIDE,24)
		# Rolled black fender arch hugging the front tire cleanly.
		var fc=Vector3(s*1.36,wheel_r,wz)
		var flast=fc+Z*(wheel_r+.068)
		for fk in range(1,17):
			var ang=PI*fk/16.
			var fpt=fc+(Z*cos(ang)+U*sin(ang))*(wheel_r+.068)
			m.rod(flast,fpt,.028,BLACK,H.RUBBER,8)
			flast=fpt
		m.cyl(Vector3(s*1.056,1.128,z+.083),.194,.126,CHROME,H.CHROME)
		m.cyl(Vector3(s*1.056,1.128,z+.149),.143,.029,"ffe5ac",H.LIGHT)
		m.box(Vector3(s*1.06,.801,z+.098),Vector3(.279,.096,.044),"ff6b0e",H.ENAMEL,.04)

static func bus(m):
	# Hollow walk-through shell: open rear emergency doorway and right-side entry.
	m.box(Vector3(0,BUS_BED-.08,BUS_MID),Vector3(2.78,.16,9.86),"24282d",H.RUBBER,.02)
	for j in [-1,1]: m.box(Vector3(j*.26,BUS_BED+.003,BUS_MID),Vector3(.03,.007,9.7),"696c6b",H.RUBBER)
	m.box(Vector3(0,3.266,BUS_MID),Vector3(2.858,.356,9.88),WHITE,H.ENAMEL,.175,I,.055)
	m.box(Vector3(0,3.10,BUS_MID),Vector3(2.58,.045,9.56),"dfd8c8",H.ENAMEL)
	# Left solid wall and right wall split around the passenger doorway (z=2.35..3.75) & rear/front wheel arches!
	m.box(Vector3(-1.33,1.58,BUS_MID),Vector3(.16,.72,9.86),GOLD,C.LACQUER,.04)
	m.box(Vector3(-1.33,.92,-4.78),Vector3(.16,.62,1.62),GOLD,C.LACQUER,.03)
	m.box(Vector3(-1.33,.92,.61),Vector3(.16,.62,6.46),GOLD,C.LACQUER,.03)
	m.box(Vector3(-1.33,2.93,BUS_MID),Vector3(.16,.38,9.86),GOLD,C.LACQUER,.04)
	m.box(Vector3(1.33,1.58,-1.655),Vector3(.16,.72,8.01),GOLD,C.LACQUER,.04)
	m.box(Vector3(1.33,.92,-4.78),Vector3(.16,.62,1.62),GOLD,C.LACQUER,.03)
	m.box(Vector3(1.33,.92,-.14),Vector3(.16,.62,4.98),GOLD,C.LACQUER,.03)
	m.box(Vector3(1.33,2.93,-1.655),Vector3(.16,.38,8.01),GOLD,C.LACQUER,.04)
	m.box(Vector3(1.33,2.28,3.975),Vector3(.16,2.12,.45),GOLD,C.LACQUER,.04)
	m.box(Vector3(1.33,2.93,3.05),Vector3(.16,.38,1.40),GOLD,C.LACQUER,.03)
	m.box(Vector3(1.24,.32,3.05),Vector3(.38,.12,1.36),"2f353b",H.STEEL,.02)
	m.box(Vector3(1.41,.38,3.05),Vector3(.05,.04,1.36),GOLD,H.ENAMEL)
	for z in [2.35,3.75]: m.box(Vector3(1.33,1.88,z),Vector3(.20,2.52,.07),BLACK,H.RUBBER,.015)
	# Front bulkhead narrowed below wheel arch height (y<1.20) so it never clips the front tires!
	m.box(Vector3(0,1.51,4.12),Vector3(2.76,.62,.16),GOLD,C.LACQUER,.04)
	m.box(Vector3(0,.91,4.12),Vector3(1.86,.58,.16),GOLD,C.LACQUER,.04)
	m.box(Vector3(0,2.93,4.12),Vector3(2.76,.38,.16),GOLD,C.LACQUER,.04)
	for s in [-1,1]:
		m.box(Vector3(s*.99,1.97,-5.58),Vector3(.78,2.74,.16),GOLD,C.LACQUER,.05)
		m.box(Vector3(s*.61,1.88,-5.58),Vector3(.06,2.5,.21),RED,H.ENAMEL,.015)
	m.box(Vector3(0,2.93,-5.58),Vector3(1.26,.38,.16),GOLD,C.LACQUER,.04)
	m.box(Vector3(0,2.67,-5.61),Vector3(1.22,.11,.20),RED,H.ENAMEL,.012)
	# Low interior bench rows along both walls, keeping center aisle unobstructed.
	for j in 6:
		var z=-4.55+j*1.05
		for s in [-1,1]:
			m.box(Vector3(s*.92,BUS_BED+.36,z),Vector3(.68,.12,.48),"493c34",H.CLOTH,.03)
			m.box(Vector3(s*.92,BUS_BED+.67,z-.20),Vector3(.68,.54,.10),"5c4638",H.CLOTH,.03)
			m.rod(Vector3(s*1.20,BUS_BED,z),Vector3(s*1.20,BUS_BED+.34,z),.022,BLACK)
			m.rod(Vector3(s*.64,BUS_BED,z),Vector3(s*.64,BUS_BED+.34,z),.022,BLACK)
	for s in [-1,1]:
		# Dark recessed rear wheel-arch housing + rolled black steel fender arch around z=-3.29!
		var arch_c=Vector3(s*1.39,.562,-3.29)
		m.cyl(Vector3(s*1.22,.562,-3.29),.63,.30,"101417",H.RUBBER,H.SIDE,28)
		var alast=arch_c+Z*.64
		for ak in range(1,19):
			var ang=PI*ak/18.
			var apt=arch_c+(Z*cos(ang)+U*sin(ang))*.64
			m.rod(alast,apt,.034,BLACK,H.RUBBER,8)
			alast=apt
		for h in [.772,1.347,1.863,2.855]:
			if h<.9:
				# Split lower rub-rail cleanly around both rear (-3.96..-2.62) & front (3.86..5.16) wheel arches!
				m.box(Vector3(s*1.418,h,-4.80),Vector3(.068,.102,1.62),BLACK,H.RUBBER,.024)
				if s>0:
					m.box(Vector3(s*1.418,h,-.14),Vector3(.068,.102,4.90),BLACK,H.RUBBER,.024)
				else:
					m.box(Vector3(s*1.418,h,.61),Vector3(.068,.102,6.44),BLACK,H.RUBBER,.024)
			elif s>0 and h<2.5:
				m.box(Vector3(s*1.418,h,-1.655),Vector3(.068,.102,7.90),BLACK,H.RUBBER,.026)
			else:
				m.box(Vector3(s*1.418,h,BUS_MID),Vector3(.068,.102,9.741),BLACK,H.RUBBER,.026)
		for j in 10:
			var p=Vector3(s*1.411,2.369,-5.034+j*.954)
			if s>0 and j>=8: continue
			m.box(p,Vector3(.044,.873,.872),BLACK,H.RUBBER,.016)
			m.box(p+X*s*.023,Vector3(.038,.781,.793),GLASS,H.GLASS,.015)
			m.box(p+X*s*.04+U*.088,Vector3(.029,.044,.82),CHROME,H.CHROME)
			if j!=2: m.box(p-U*1.314,Vector3(.02,.412,.903),"e3950c",H.ENAMEL)
		for j in 5: m.box(Vector3(s*1.399,2.989,-5.28+j*2.276),Vector3(.04,.087,.19),"ff7018",H.LIGHT)
		var mirror=Vector3(s*1.716,2.19,4.433)
		m.rod(Vector3(s*1.27,2.82,4.1),mirror+U*.197,.033,BLACK)
		m.rod(Vector3(s*1.27,1.84,4.12),mirror-U*.197,.033,BLACK)
		m.box(mirror,Vector3(.231,.572,.119),BLACK,H.RUBBER,.096)
		# Front windshield spans full width; rear flanks hold split panes around open exit.
		m.box(Vector3(s*.619,2.297,4.21),Vector3(1.226,1.07,.062),BLACK,H.RUBBER,.116)
		m.box(Vector3(s*.619,2.297,4.246),Vector3(1.132,.961,.057),GLASS,H.GLASS,.082)
		m.box(Vector3(s*.99,2.297,-5.67),Vector3(.68,.92,.062),BLACK,H.RUBBER,.09)
		m.box(Vector3(s*.99,2.297,-5.706),Vector3(.58,.81,.057),GLASS,H.GLASS,.06)
		for z in [4.21,-5.67]:
			var f=signf(z)
			for j in range(2):
				m.cyl(Vector3(s*(.966+.229*j),3.006,z),.107,.11,BLACK,H.RUBBER)
				m.cyl(Vector3(s*(.966+.229*j),3.006,z+.067*f),.084,.03,"e42f13" if j else "ff730e",H.ENAMEL)
		for h in [.962,1.34]: m.cyl(Vector3(s*1.132,h,-5.692),.128,.061,RED,H.ENAMEL)
		m.rod(Vector3(s*.19,1.847,4.289),Vector3(s*.975,2.2,4.289),.019,BLACK)
	for s in [-1,1]: m.box(Vector3(s*1.04,.49,-5.72),Vector3(.76,.259,.26),BLACK,H.RUBBER,.062)
	# Roof emergency escape hatches, transverse seam ribs and front whip antenna.
	for z in [-2.8,1.4]:
		m.box(Vector3(0,3.47,z),Vector3(.76,.09,.76),WHITE,H.ENAMEL,.06,I,.024)
		m.box(Vector3(0,3.44,z),Vector3(.82,.04,.82),BLACK,H.RUBBER,.04)
		m.box(Vector3(0,3.52,z),Vector3(.38,.035,.07),BLACK,H.RUBBER,.01)
	for j in 6:
		m.box(Vector3(0,3.447,-4.7+j*1.6),Vector3(2.68,.018,.042),"d8d0ba",H.ENAMEL,.006)
	m.cyl(Vector3(.85,3.45,3.6),.045,.07,BLACK,H.RUBBER,H.VERTICAL,10)
	m.rod(Vector3(.85,3.47,3.6),Vector3(.85,4.18,3.42),.01,CHROME)
	# Folded accordion door leaves flanking the open right passenger doorway (clear opening).
	for z in [2.39,3.71]:
		m.box(Vector3(1.31,1.62,z),Vector3(.11,2.24,.095),GOLD,H.ENAMEL,.012)
		m.box(Vector3(1.25,1.62,z+(0.04 if z<3 else -0.04)),Vector3(.08,2.14,.055),BLACK,H.RUBBER,.008)
	# Folded red octagonal STOP arm on left exterior flank (well forward of label at z=-0.73).
	m.box(Vector3(-1.43,1.78,3.35),Vector3(.055,.46,.08),BLACK,H.STEEL,.01)
	m.cyl(Vector3(-1.46,1.78,3.35),.24,.035,RED,H.ENAMEL,H.SIDE,8,.006)
	m.ring(Vector3(-1.48,1.78,3.35),.238,.208,.016,WHITE,H.ENAMEL,H.SIDE,8)
	# Rear rubber mudflaps and chrome exhaust tailpipe.
	for s in [-1,1]:
		m.box(Vector3(s*1.20,.30,-4.08),Vector3(.58,.44,.045),BLACK,H.RUBBER,.012)
	m.rod(Vector3(-.92,.36,-4.2),Vector3(-.92,.32,-5.68),.055,CHROME,H.CHROME,12)
	# Interior driver cockpit on LEFT side (x=-0.82), keeping aisle |x|<0.58 clear.
	m.box(Vector3(-.82,BUS_BED+.36,3.05),Vector3(.58,.14,.52),"2f3338",H.CLOTH,.04)
	m.box(Vector3(-.82,BUS_BED+.74,2.80),Vector3(.56,.66,.12),"373c42",H.CLOTH,.04)
	m.rod(Vector3(-.82,BUS_BED,3.05),Vector3(-.82,BUS_BED+.34,3.05),.05,BLACK)
	m.box(Vector3(-.82,1.52,3.92),Vector3(1.06,.34,.36),"22272c",H.SATIN,.04,I,.015)
	for j in 3:
		m.cyl(Vector3(-1.02+j*.18,1.56,3.73),.065,.022,"dce4e6",H.DIAL)
	m.rod(Vector3(-.82,1.42,3.88),Vector3(-.82,1.94,3.48),.028,BLACK)
	m.ring(Vector3(-.82,1.94,3.48),.21,.18,.032,BLACK,H.RUBBER,Basis(X,.72))
	m.rod(Vector3(-.58,BUS_BED,2.65),Vector3(-.58,3.08,2.65),.022,CHROME,H.CHROME,10)
	# Chrome top grab-rails along all 12 bench seatbacks.
	for j in 6:
		var bz=-4.55+j*1.05
		for s in [-1,1]:
			m.rod(Vector3(s*1.23,BUS_BED+.97,bz-.20),Vector3(s*.61,BUS_BED+.97,bz-.20),.018,CHROME,H.CHROME,8)
	# Overhead chrome aisle handrail bars with hanging dark hand-straps + ceiling dome fixtures.
	for s in [-1,1]:
		m.rod(Vector3(s*.58,2.92,-4.7),Vector3(s*.58,2.92,2.45),.02,CHROME,H.CHROME,8)
		for j in 5:
			var hz=-4.0+j*1.45
			m.rod(Vector3(s*.58,3.08,hz),Vector3(s*.58,2.92,hz),.016,CHROME,H.CHROME,6)
			m.box(Vector3(s*.58,2.78,hz+.35),Vector3(.028,.22,.022),BLACK,H.RUBBER,.006)
	for z in [-3.5,-.7,2.1]:
		m.cyl(Vector3(0,3.07,z),.18,.045,CHROME,H.CHROME,H.VERTICAL,16)
		m.cyl(Vector3(0,3.04,z),.14,.035,"fff0c6",H.LIGHT,H.VERTICAL,14)
	nose(m,5.739,GOLD,4.517,.555)
	wheels(m,1.265,.555,[-3.29,4.517])

# The cargo lip sits below the apex of an ordinary jump.
const BUS_POS=Vector3(-3.78,0,3.96)
const BUS_YAW=.246
const BUS_BED=.64
const BUS_MID=-.73
const BUS_REAR=-5.66
const BUS_FRONT=4.20
const BUS_HALF=1.38
const BUS_DOOR_Z=3.05
const BUS_DOOR_W=1.40
const BED=.64
const REAR=-7.6
const DOOR_Z=-2.36
const HALF=1.56
const WIDTH=3.12
const TRUCK_POS=Vector3(3.26,0,-4.25)
const YAW=.245
const CAR_POS=Vector3(1.37,0,15.45)

static func bus_height(q):
	return BUS_BED if absf(q.x)<=BUS_HALF and q.z>=BUS_REAR and q.z<=BUS_FRONT else 0.

static func bus_climbing_height(q):
	var distance=INF
	if absf(q.x)<0.72 and q.z<BUS_REAR+1.: distance=BUS_REAR-q.z
	elif q.x>0 and absf(q.z-BUS_DOOR_Z)<BUS_DOOR_W*.5: distance=q.x-BUS_HALF
	else: return bus_height(q)
	var progress=smoothstep(-.42,.23,-distance)
	return BUS_BED*progress+.21*sin(progress*PI)

static func cargo_height(q):
	return BED if absf(q.x)<=HALF and q.z>=REAR and q.z<=2.88 else 0.

# Enemies step up just before crossing a threshold. Only their animated
# foot position is adjusted. The player collides with the vertical lip.
static func climbing_height(q):
	var distance=INF
	if absf(q.x)<HALF and q.z<REAR+1.: distance=REAR-q.z
	elif absf(q.z-DOOR_Z)<WIDTH*.5: distance=absf(q.x)-HALF
	else: return cargo_height(q)
	var progress=smoothstep(-.42,.23,-distance)
	return BED*progress+.21*sin(progress*PI)

static func truck(m):
	m.box(Vector3(0,.36,-.6),Vector3(2.51,.243,13.74),BLACK,H.STEEL,.091)
	m.box(Vector3(0,.87,4.42),Vector3(2.51,.561,3.24),BLACK,H.STEEL,.11)
	m.box(Vector3(0,.458,REAR),Vector3(3.12,.298,.13),BLACK,H.RUBBER,.052)
	for j in 10:
		m.box(Vector3((j-4.5)*.298,.564,REAR-.073),Vector3(.289,.103,.033),GOLD if j%2 else BLACK,H.ENAMEL)
	# Keep wood deck cleanly inboard of the exterior tandem wheels while steel wheel wells seal the interior!
	m.box(Vector3(0,BED-.091,DOOR_Z),Vector3(2.58,.182,10.48),"76553d",H.WOOD)
	m.box(Vector3(0,BED-.091,DOOR_Z),Vector3(3.12,.182,3.16),"76553d",H.WOOD)
	m.box(Vector3(0,4.217,DOOR_Z),Vector3(3.23,.155,10.55),WHITE,C.LACQUER,.06)
	m.box(Vector3(0,2.38,2.78),Vector3(3.12,3.54,.16),"818887",H.STEEL)
	for j in 13:
		m.box(Vector3(0,4.1,-7.42+j*.843),Vector3(3.1,.094,.084),CHROME,H.STEEL)
	# Ribbed aluminum interior ceiling stringers & subtle steel wall ribs inside trailer panels.
	for sx in [-.92,0.,.92]:
		m.box(Vector3(sx,4.13,DOOR_Z),Vector3(.07,.04,10.2),"a6b0b2",H.STEEL)
	for j in range(-5,6):
		m.box(Vector3(.26*j,BED+.002,DOOR_Z),Vector3(.014,.007,10.44),"352923",H.WOOD)
	for z in [-5.7,.89]:
		m.box(Vector3(0,4.04,z),Vector3(.24,.045,1.50),"6e7678",H.STEEL,.01)
		m.box(Vector3(0,3.99,z),Vector3(.17,.052,1.38),"ffe8b4",H.LIGHT)
	for s in [-1,1]:
		# The livery ends at the jambs instead of spanning the open doors.
		for z in [-5.76,1.04]:
			# Trailer exterior lower wall stops cleanly above tandem tires (y=1.06..4.15) with recessed wheel arches!
			m.box(Vector3(s*1.479,2.60,z),Vector3(.162,3.09,3.68),"a5b0ac",C.LACQUER)
			for rv in range(-2,3):
				m.box(Vector3(s*1.392,2.60,z+rv*.84),Vector3(.024,2.98,.048),"869092",H.STEEL)
			for j in range(2,20):
				m.box(Vector3(s*1.562,.882+.165*j,z),Vector3(.048,.059,3.63),CHROME,H.CHROME,.021)
			m.box(Vector3(s*1.606,2.682,z),Vector3(.06,1.56,3.466),RED,H.ENAMEL)
			for h in [1.97,3.39]: m.box(Vector3(s*1.64,h,z),Vector3(.019,.046,3.35),WHITE,H.ENAMEL)
			for k in [-1,1]:
				m.box(Vector3(s*1.5,2.64,z+1.79*k),Vector3(.247,3.035,.112),CHROME,H.STEEL)
			for h in [1.48,2.33,3.17]:
				m.box(Vector3(s*1.38,h,z),Vector3(.061,.155,3.62),"8b6344",H.WOOD)
			for j in 5: m.box(Vector3(s*1.564,1.226,z-1.42+.71*j),Vector3(.052,.08,.68),WHITE if j%2 else RED,H.PAINT)
		# Solid lower aluminum trailer skirts filling all gaps between the deck and upper wall (clear of wheel arches)!
		for sk in [[-7.26,.68],[-4.195,.55],[-.115,1.37]]:
			m.box(Vector3(s*1.479,.77,sk[0]),Vector3(.162,.60,sk[1]),"a5b0ac",C.LACQUER)
			for j in 2:
				m.box(Vector3(s*1.562,.717+.165*j,sk[0]),Vector3(.048,.059,sk[1]-.04),CHROME,H.CHROME,.018)
		# Heavy dark steel underbody frame rail, tandem suspension bogies & under-doorway support beam!
		m.box(Vector3(s*1.36,.36,DOOR_Z),Vector3(.26,.24,3.18),BLACK,H.STEEL,.03)
		for dz in [-3.45,-2.36,-1.27]:
			m.box(Vector3(s*1.44,.38,dz),Vector3(.18,.26,.12),BLACK,H.STEEL,.015)
		for bz in [-5.696,1.715]:
			m.box(Vector3(s*1.32,.66,bz),Vector3(.30,.56,.26),"181d22",H.STEEL,.03)
			m.box(Vector3(s*1.48,.96,bz),Vector3(.16,.22,.28),"181d22",H.STEEL,.02)
		# Dark wheel-well backing & molded steel fender arches framing all 4 tandem trailer axles cleanly!
		for tz in [-6.34,-5.052,1.15,2.28]:
			m.cyl(Vector3(s*1.37,.497,tz),.55,.22,"101417",H.RUBBER,H.SIDE,26)
			var tc=Vector3(s*1.56,.497,tz)
			var tlast=tc+Z*.56
			for tk in range(1,17):
				var ang=PI*tk/16.
				var tpt=tc+(Z*cos(ang)+U*sin(ang))*.56
				m.rod(tlast,tpt,.030,BLACK,H.RUBBER,8)
				tlast=tpt
		m.box(Vector3(s*1.498,3.957,DOOR_Z),Vector3(.181,.38,3.12),"9ca6a6",H.STEEL)
		for z in [-5.7,1.715]:
			m.box(Vector3(s*1.282,.855,z),Vector3(.492,.490,2.28 if z>0 else 2.58),BLACK,H.STEEL,.056)
		for j in 10:
			m.box(Vector3(s*1.563,.552,DOOR_Z+(j-4.5)*.305),Vector3(.032,.132,.297),GOLD if j%2 else BLACK,H.ENAMEL)
		for z in [-3.98,-.74,REAR]:
			m.box(Vector3(s*1.494,2.18,z),Vector3(.186,3.44,.085),GOLD,H.PAINT)
		m.box(Vector3(s*1.493,3.9,REAR-.052),Vector3(.19,.139,.048),"ff4820",H.LIGHT)
		m.cyl(Vector3(1.321*s,2.45,3.16),.104,3.30,CHROME,H.CHROME,H.VERTICAL)
		m.cyl(Vector3(1.263*s,.72,4.02),.24,1.12,CHROME,H.CHROME)
	m.box(Vector3(0,1.913,4.28),Vector3(2.746,2.372,2.12),RED,C.LACQUER,.324,I,.103)
	m.box(Vector3(0,2.379,4.46),Vector3(2.774,.894,1.822),GLASS,H.GLASS,.211,I,.073)
	m.box(Vector3(0,3.01,4.39),Vector3(2.866,.259,2.377),WHITE,C.LACQUER,.106,I,.039)
	# Subtle cab dash & steering wheel silhouette behind windshield.
	m.box(Vector3(0,1.96,4.85),Vector3(2.1,.28,.45),"22272c",H.SATIN,.04)
	m.ring(Vector3(-.62,2.22,4.78),.20,.17,.03,BLACK,H.RUBBER,Basis(X,.62))
	# Chrome windshield sun-visor, 5 amber cab clearance lights, twin flared chrome air horns & wipers.
	m.box(Vector3(0,2.92,5.48),Vector3(2.68,.11,.36),CHROME,H.CHROME,.04,Basis(X,.28),.018)
	for j in range(-2,3):
		m.cyl(Vector3(j*.50,3.15,5.38),.05,.09,CHROME,H.CHROME,H.FRONT,12)
		m.cyl(Vector3(j*.50,3.15,5.43),.038,.025,"ff8c1a",H.LIGHT,H.FRONT,10)
	for s in [-1,1]:
		m.turned(Vector3(s*.72,3.20,4.88),H.FRONT,[[.42,.088,.85],[.26,.048],[.0,.032],[-.28,.028]],CHROME,H.CHROME,16)
		m.rod(Vector3(s*.36,1.98,5.39),Vector3(s*.98,2.24,5.39),.016,BLACK)
	# Cab door seams, chrome pull handles, rear grab-handles, corrugated steps, fuel tank straps & exhaust details.
	for s in [-1,1]:
		m.box(Vector3(s*1.38,1.56,3.48),Vector3(.02,.96,.022),BLACK,H.RUBBER)
		m.box(Vector3(s*1.38,1.56,4.96),Vector3(.02,.96,.022),BLACK,H.RUBBER)
		m.box(Vector3(s*1.40,1.62,3.78),Vector3(.05,.045,.18),CHROME,H.CHROME,.014)
		m.rod(Vector3(s*1.40,1.42,3.38),Vector3(s*1.40,2.45,3.38),.02,CHROME,H.CHROME,8)
		m.box(Vector3(s*1.34,.68,4.32),Vector3(.28,.06,.78),"b8c2c5",H.STEEL,.012)
		m.box(Vector3(s*1.34,.96,4.32),Vector3(.22,.05,.72),"b8c2c5",H.STEEL,.012)
		# Exhaust heat-shield jacket + mitered curved top tip (safely forward & clear of front tandem arch).
		m.cyl(Vector3(1.321*s,2.15,3.16),.132,1.52,"adb6b9",H.CHROME,H.VERTICAL,16,.012)
		m.rod(Vector3(1.321*s,4.10,3.16),Vector3(1.321*s,4.36,2.94),.092,CHROME,H.CHROME,14)
		# Stainless fuel tank mounting straps & filler cap under cab doors (clear of tandem tires).
		for dz in [-.32,.32]:
			m.ring(Vector3(1.263*s,.72,4.02+dz),.256,.234,.052,"9ea8aa",H.CHROME,H.FRONT,20)
		m.cyl(Vector3(1.263*s,.98,4.02),.058,.052,CHROME,H.CHROME,H.VERTICAL,12)
		# Trailer interior steel E-track cargo tie-down rails (segmented to stay clear of open side doors).
		for z in [-5.76,1.04]:
			for h in [1.10,2.02]:
				m.box(Vector3(s*1.37,h,z),Vector3(.032,.075,3.62),"8a9295",H.STEEL,.006)
		# Cargo straps, ratchets and slotted tie-down rails, clear of the three loading doors.
		for z in [-5.76,1.04]:
			for j in 13:
				for h in [1.1,2.02]:
					m.box(Vector3(1.351*s,h,z-1.62+j*.27),Vector3(.038,.054,.009),BLACK,H.RUBBER,0.,H.SIDE)
			for k in [-1,1]:
				var foot=Vector3(s*1.33,1.1,z+.78*k)
				var tip=Vector3(s*1.33,3.18,z+1.32*k)
				m.box((foot+tip)*.5,Vector3(.019,foot.distance_to(tip),.082),"b47928",H.CLOTH,.006,Basis(X,k*.254))
				var buckle=foot.lerp(tip,.33)
				m.box(buckle,Vector3(.16,.21,.057),CHROME,H.STEEL,.021,H.SIDE,.01)
				m.box(buckle-X*s*.035,Vector3(.091,.123,.022),BLACK,H.RUBBER,.013,H.SIDE)
				for j in 9:
					m.cyl(Vector3(1.63*s,1.28+j*.339,z+k*1.79),.024,.018,CHROME,H.CHROME,H.SIDE,8)
			for k in [-1,1]:
				var grip=Vector3(s*1.668,1.808,z+1.482*k)
				m.box(grip,Vector3(.052,.37,.14),"475458",H.STEEL,.016,I,.009)
				m.box(grip+X*s*.049,Vector3(.057,.107,.223),CHROME,H.CHROME,.017,I,.012)
				m.rod(grip+X*s*.078,grip+X*s*.102-Z*k*.305,.024,"475458",H.STEEL)
			m.box(Vector3(s*1.611,1.54,z),Vector3(3.49,.136,.04),RED,H.ENAMEL,.02,H.SIDE)
			for j in range(-3,4):
				m.box(Vector3(s*1.644,1.54,z+j*.42),Vector3(.192,.084,.013),WHITE,H.ENAMEL,.018,H.SIDE)
		# Rear rubber mudflaps behind dual axles.
		m.box(Vector3(s*1.38,.36,-7.12),Vector3(.62,.52,.045),BLACK,H.RUBBER,.012)
	# Decorative non-blocking cardboard moving boxes & wooden crates tucked tightly against front bulkhead (z in [1.90, 2.65]).
	for b_info in [
		[Vector3(-.82,BED+.38,2.30),Vector3(.76,.76,.70),"a97b4b",H.WOOD],
		[Vector3(-.82,BED+1.06,2.34),Vector3(.62,.60,.60),"b88e5d",C.PAPER],
		[Vector3(-.82,BED+1.58,2.36),Vector3(.50,.44,.50),"c49e6b",C.PAPER],
		[Vector3(.04,BED+.34,2.32),Vector3(.78,.68,.64),"be9562",C.PAPER],
		[Vector3(.04,BED+.94,2.34),Vector3(.68,.52,.58),"9c6e40",H.WOOD],
		[Vector3(.88,BED+.44,2.30),Vector3(.72,.88,.72),"9b7245",H.WOOD],
		[Vector3(.88,BED+1.16,2.34),Vector3(.64,.56,.60),"c09968",C.PAPER]
	]:
		m.box(b_info[0],b_info[1],b_info[2],b_info[3],.014,I,.008)
		# Packing tape / crate bracing band across each moving carton.
		m.box(b_info[0]+Vector3(0,0,-b_info[1].z*.5-.004),Vector3(b_info[1].x*.96,.042,.010),"d8c295",H.PAINT)
		m.box(b_info[0]+Vector3(0,b_info[1].y*.5+.004,0),Vector3(.052,.010,b_info[1].z*.96),"d8c295",H.PAINT)
		m.box(b_info[0]+U*(b_info[1].y*.5+.004),Vector3(b_info[1].x*.96,.008,.07),"d8c6a0",H.ENAMEL)
		var face=b_info[0]-Z*(b_info[1].z*.5+.006)
		m.box(face,Vector3(.07,b_info[1].y*.98,.009),"d8c6a0",H.ENAMEL)
		if b_info[3]==H.WOOD:
			for k in [-1,1]:
				m.box(face+X*k*(b_info[1].x*.5-.045),Vector3(.083,b_info[1].y,.036),"724322",H.WOOD)
				m.box(face+U*k*(b_info[1].y*.5-.039),Vector3(b_info[1].x,.075,.042),"825432",H.WOOD)
			m.rod(face-b_info[1]*Vector3(.43,.43,0),face+b_info[1]*Vector3(.43,.43,0),.044,"825432",H.WOOD,4)
		var tag=face+Vector3(.139,.061,-.045)
		m.box(tag,Vector3(.178,.122,.009),WHITE,H.ENAMEL)
		for j in 9:
			m.box(tag+Vector3(.016*j-.064,.016,-.007),Vector3(.005+.003*(j%3),.06,.006),BLACK,H.RUBBER)
	for s in [-1,0,1]:
		m.box(Vector3(1.204*s,2.34,5.353),Vector3(.083,1.209,.068),RED,C.LACQUER,.024)
		if s!=0:
			m.box(Vector3(1.61*s,2.381,5.124),Vector3(.194,.512,.123),CHROME,H.CHROME,.062)
			m.rod(Vector3(1.24*s,2.376,5.03),Vector3(1.61*s,2.4,5.12),.027,CHROME)
	m.box(Vector3(0,1.262,5.837),Vector3(1.92,1.26,1.642),RED,H.ENAMEL,.18)
	# Hood chrome emblem & front bumper tow hooks.
	m.box(Vector3(0,1.89,6.12),Vector3(.07,.10,.34),CHROME,H.CHROME,.02)
	for s in [-1,1]:
		m.ring(Vector3(s*.88,.48,7.62),.072,.042,.045,CHROME,H.CHROME,H.SIDE,12)
	nose(m,7.456,RED,6.53,.58)
	wheels(m,1.475,.497,[-6.34,-5.052,1.15,2.28])
	wheels(m,1.265,.58,[6.53])

static func sedan(m,c,open_top):
	if open_top: return roadster(m,c)
	# Sculpted 1957 hardtop sedan body with dark wheel-well recesses.
	m.box(U*.718,Vector3(2.22,.82,5.94),c,H.ENAMEL,.24,I,.16)
	m.box(Vector3(0,1.11,1.86),Vector3(1.20,.14,1.76),c,H.ENAMEL,.08,I,.045)
	for az in [-1.88,1.89]:
		for s in [-1,1]:
			m.cyl(Vector3(s*.79,.44,az),.47,.24,"101417",H.RUBBER,H.SIDE,20)
	# Curved greenhouse, rear brow visor, chrome pillars and dark interior silhouettes.
	m.box(U*1.35-Z*.17,Vector3(1.92,.83,2.92),GLASS,H.GLASS,.24,I,.20)
	m.box(Vector3(0,1.18,-.22),Vector3(1.56,.44,1.95),"1e2226",H.CLOTH,.06)
	m.box(U*1.76-Z*.17,Vector3(2.04,.175,2.94),WHITE,H.ENAMEL,.09,I,.058)
	m.box(Vector3(0,1.73,-1.68),Vector3(1.88,.08,.26),WHITE,H.ENAMEL,.03,Basis(X,.14))
	# Hood rocket ornament and front/rear license plates.
	m.turned(Vector3(0,1.22,2.10),H.FRONT,[[.40,.018],[.24,.045,.85],[.0,.022],[-.18,.012]],CHROME,H.CHROME,14)
	m.box(Vector3(0,1.21,2.18),Vector3(.22,.02,.10),CHROME,H.CHROME,.008)
	m.box(Vector3(0,.54,3.09),Vector3(.42,.19,.018),"d8c474",H.ENAMEL,.012)
	m.box(Vector3(0,.54,-3.09),Vector3(.42,.19,.018),"d8c474",H.ENAMEL,.012)
	# Recessed black radiator + chrome eggcrate grille.
	m.box(Vector3(0,.87,2.95),Vector3(1.26,.34,.04),BLACK,H.STEEL,.02)
	for j in 5: m.box(Vector3(0,.73+j*.072,2.99),Vector3(1.20,.026,.045),CHROME,H.CHROME,.008)
	for i in range(-3,4): m.box(Vector3(i*.18,.87,2.985),Vector3(.022,.31,.04),CHROME,H.CHROME,.006)
	for s in [-1,1]:
		# Wraparound chrome bumpers + Dagmar bullet bumperettes.
		m.box(Vector3(0,.54,2.94*s),Vector3(2.34,.21,.28),CHROME,H.CHROME,.09,I,.052)
		m.turned(Vector3(s*.64,.56,s*3.09),H.FRONT if s>0 else Basis(U,PI),[[.15,.035],[.08,.075,.86],[-.06,.085]],CHROME,H.CHROME,16)
		coachwork(m,s,false)
		# Chrome A/B/C pillars and windshield wipers.
		m.box(Vector3(.96*s,1.40,1.16),Vector3(.055,.68,.07),CHROME,H.CHROME,.018,Basis(X,-.42))
		m.box(Vector3(.96*s,1.41,-.18),Vector3(.058,.70,.082),CHROME,H.CHROME,.018)
		m.box(Vector3(.95*s,1.40,-1.48),Vector3(.075,.68,.12),WHITE,H.ENAMEL,.02,Basis(X,.48))
		m.rod(Vector3(s*.18,1.15,1.34),Vector3(s*.72,1.22,1.30),.012,CHROME)
		# Swept chrome-topped tailfins with twin ruby bullet taillights.
		var sfin_a=.155
		var sfin_b=Basis(X,sfin_a)
		m.box(Vector3(.96*s,1.06,-2.08),Vector3(.18,.29,1.72),c,H.ENAMEL,.035,sfin_b,.02)
		m.box(Vector3(.96*s,1.06,-2.08)+sfin_b*Vector3(0,.155,0),Vector3(.06,.038,1.70),CHROME,H.CHROME,.014,sfin_b)
		m.ring(Vector3(.96*s,1.20,-2.93),.122,.090,.08,CHROME,H.CHROME,H.FRONT,20)
		m.cyl(Vector3(.96*s,1.20,-2.945),.088,.06,"cc1f18",H.ENAMEL,H.FRONT,16,.018)
		m.cyl(Vector3(.96*s,1.20,-2.978),.040,.018,"ff4834",H.LIGHT,H.FRONT,12)
		# Hooded quad chrome headlights & amber parking lamps.
		m.box(Vector3(s*.82,1.04,2.93),Vector3(.54,.048,.18),CHROME,H.CHROME,.018)
		for j in 2:
			m.ring(Vector3((.70+j*.24)*s,.91,2.98),.12,.092,.09,CHROME,H.CHROME,H.FRONT,18)
			m.cyl(Vector3((.70+j*.24)*s,.91,3.02),.09,.03,"fff2d0",H.LIGHT,H.FRONT,16)
		m.box(Vector3(s*.82,.72,2.99),Vector3(.24,.065,.038),"ff8014",H.LIGHT,.014)
		# Dual rear chrome exhaust tips.
		m.ring(Vector3(s*.58,.36,-2.96),.046,.032,.24,CHROME,H.CHROME,H.FRONT,14)
	# Driver side mirror (+X side).
	m.rod(Vector3(1.06,1.06,1.06),Vector3(1.18,1.15,1.06),.016,CHROME)
	m.cyl(Vector3(1.20,1.17,1.06),.075,.04,CHROME,H.CHROME,H.FRONT,14)
	wheels(m,.984,.41,[-1.88,1.889],true)

static func roadster(m,c):
	# A sculpted 1957 two-tone convertible behind which a standing player can fire (max height <= 1.36m).
	# Lower chassis pan, dark carpeted cockpit floor and center transmission tunnel.
	m.box(U*.52,Vector3(2.20,.50,5.92),c,H.ENAMEL,.19,I,.10)
	m.box(Vector3(0,.66,-.20),Vector3(1.78,.14,2.40),"1f2226",H.CLOTH,.02)
	m.box(Vector3(0,.74,.10),Vector3(.26,.16,1.85),"272b30",H.CLOTH,.04)
	m.rod(Vector3(.0,.78,.48),Vector3(.02,1.01,.34),.014,CHROME)
	m.cyl(Vector3(.02,1.02,.33),.032,.032,WHITE,H.ENAMEL,H.VERTICAL,12)
	# Dark recessed wheel arches inboard of the whitewall tires around z=±1.88.
	for az in [-1.88,1.89]:
		for s in [-1,1]:
			m.cyl(Vector3(s*.79,.40,az),.44,.24,"101417",H.RUBBER,H.SIDE,20)
	# Hood & decklid volumes + subtle center power dome + chrome rocket hood ornament.
	for s in [-1,1]:
		m.box(Vector3(0,.79,s*2.09),Vector3(2.19,.32,1.76),c,H.ENAMEL,.12,I,.07)
	m.box(Vector3(0,.95,1.86),Vector3(.96,.09,1.62),c,H.ENAMEL,.04,I,.03)
	m.turned(Vector3(0,1.02,2.14),H.FRONT,[[.38,.016],[.22,.042,.85],[.0,.020],[-.16,.012]],CHROME,H.CHROME,14)
	m.box(Vector3(0,1.01,2.22),Vector3(.24,.018,.09),CHROME,H.CHROME,.008)
	# Rear decklid chrome V-emblem & trunk handle.
	for s in [-1,1]:
		m.rod(Vector3(0,.97,-2.48),Vector3(s*.24,.97,-2.34),.015,CHROME)
	m.box(Vector3(0,.88,-2.95),Vector3(.18,.038,.045),CHROME,H.CHROME,.012)
	# Front & rear license plates + eggcrate grille.
	m.box(Vector3(0,.47,3.09),Vector3(.42,.19,.018),"d8c474",H.ENAMEL,.012)
	m.box(Vector3(0,.47,-3.09),Vector3(.42,.19,.018),"d8c474",H.ENAMEL,.012)
	m.box(Vector3(0,.74,2.95),Vector3(1.26,.30,.04),BLACK,H.STEEL,.02)
	for j in 4: m.box(Vector3(0,.62+j*.077,2.99),Vector3(1.20,.026,.045),CHROME,H.CHROME,.008)
	for i in range(-3,4): m.box(Vector3(i*.18,.74,2.985),Vector3(.022,.28,.04),CHROME,H.CHROME,.006)
	for s in [-1,1]:
		# Wraparound chrome bumpers + Dagmar bullet bumperettes.
		m.box(Vector3(0,.47,2.95*s),Vector3(2.34,.20,.28),CHROME,H.CHROME,.09,I,.052)
		m.turned(Vector3(s*.64,.50,s*3.10),H.FRONT if s>0 else Basis(U,PI),[[.15,.034],[.08,.072,.86],[-.06,.082]],CHROME,H.CHROME,16)
		# Fender crowns, lower chrome rocker molding, two-tone red side insert & chrome spears.
		m.box(Vector3(1.02*s,.83,0),Vector3(.19,.24,5.70),c,H.ENAMEL,.077,I,.035)
		coachwork(m,s,true)
		# Chrome-topped swept tailfins with twin ruby bullet taillights.
		var rfin_a=.135
		var rfin_b=Basis(X,rfin_a)
		m.box(Vector3(.96*s,.95,-2.10),Vector3(.17,.23,1.64),c,H.ENAMEL,.032,rfin_b,.018)
		m.box(Vector3(.96*s,.95,-2.10)+rfin_b*Vector3(0,.124,0),Vector3(.055,.036,1.62),CHROME,H.CHROME,.012,rfin_b)
		m.ring(Vector3(.96*s,1.07,-2.93),.108,.078,.078,CHROME,H.CHROME,H.FRONT,20)
		m.cyl(Vector3(.96*s,1.07,-2.945),.076,.058,"cc1f18",H.ENAMEL,H.FRONT,16,.016)
		m.cyl(Vector3(.96*s,1.07,-2.976),.036,.016,"ff4834",H.LIGHT,H.FRONT,12)
		# Hooded quad headlights & amber parking lamps.
		m.box(Vector3(s*.82,.91,2.93),Vector3(.54,.044,.16),CHROME,H.CHROME,.016)
		for j in 2:
			m.ring(Vector3((.70+j*.24)*s,.78,2.98),.116,.090,.09,CHROME,H.CHROME,H.FRONT,18)
			m.cyl(Vector3((.70+j*.24)*s,.78,3.02),.088,.03,"fff2d0",H.LIGHT,H.FRONT,16)
		m.box(Vector3(s*.82,.61,2.99),Vector3(.24,.062,.038),"ff8014",H.LIGHT,.014)
		# Windshield A-pillars & dual rear exhaust tips.
		m.box(Vector3(.957*s,1.123,1.14),Vector3(.07,.462,.056),CHROME,H.CHROME,.025,Basis(X,-.37))
		m.ring(Vector3(s*.58,.32,-2.96),.044,.030,.24,CHROME,H.CHROME,H.FRONT,14)
	# Wraparound chrome-framed windshield, parked wipers & interior rearview mirror (height <= 1.36).
	m.box(Vector3(0,1.123,1.14),Vector3(1.92,.427,.042),GLASS,H.GLASS,.03,Basis(X,-.37))
	m.box(Vector3(0,1.331,1.058),Vector3(1.976,.052,.060),CHROME,H.CHROME,.022)
	for s in [-1,1]:
		m.rod(Vector3(s*.16,.96,1.21),Vector3(s*.68,1.01,1.18),.012,CHROME)
	m.rod(Vector3(0,1.30,1.05),Vector3(0,1.22,1.03),.010,CHROME)
	m.box(Vector3(0,1.21,1.02),Vector3(.21,.055,.025),CHROME,H.CHROME,.01)
	# Curved padded dashboard cowl + brushed chrome fascia + 3 chrome-bezel dials + glovebox handle.
	m.box(Vector3(0,.95,1.06),Vector3(1.88,.22,.34),"262425",H.ENAMEL,.06,I,.025)
	m.box(Vector3(0,.92,.89),Vector3(1.82,.13,.04),CHROME,H.CHROME,.016)
	for dx in [.28,.48,.68]:
		m.ring(Vector3(dx,.93,.868),.048,.038,.018,CHROME,H.CHROME,H.FRONT,14)
		m.cyl(Vector3(dx,.93,.872),.037,.012,"dde6ea",H.DIAL,H.FRONT,12)
	m.box(Vector3(-.46,.92,.862),Vector3(.16,.024,.025),CHROME,H.CHROME,.008)
	for i in range(-4,5): m.box(Vector3(i*.032,.97,.905),Vector3(.014,.055,.02),BLACK,H.STEEL)
	# Contoured bolstered tuck-and-roll bench seats (seat cushions + angled backs + chrome side trim).
	for z in [-1.0,.04]:
		m.box(Vector3(0,.74,z+.27),Vector3(1.84,.18,.52),"97382c",H.CLOTH,.07,I,.032)
		m.box(Vector3(0,.94,z),Vector3(1.86,.44,.20),"97382c",H.CLOTH,.085,Basis(X,.14),.036)
		m.box(Vector3(0,1.15,z-.03),Vector3(1.78,.045,.045),CHROME,H.CHROME,.016)
		for i in range(-6,7):
			m.box(Vector3(.126*i,.95,z+.095),Vector3(.026,.28,.026),WHITE,H.CLOTH,.008,Basis(X,.14))
			m.box(Vector3(.126*i,.825,z+.27),Vector3(.024,.022,.42),WHITE,H.CLOTH,.006)
		for s in [-1,1]:
			m.box(Vector3(s*.93,.82,z+.14),Vector3(.032,.18,.52),CHROME,H.CHROME,.012)
	# Folded cream convertible soft-top boot tucked neatly behind rear seat.
	m.box(Vector3(0,.99,-1.30),Vector3(1.76,.19,.44),WHITE,H.CLOTH,.085,I,.045)
	# Angled steering column, 3-spoke chrome steering wheel + horn ring & driver side mirror (+X).
	m.rod(Vector3(.48,.88,.94),Vector3(.48,1.068,.829),.026,BLACK)
	var wb=Basis(X,.48)
	m.ring(Vector3(.48,1.068,.829),.198,.175,.036,CHROME,H.CHROME,wb,24)
	m.cyl(Vector3(.48,1.068,.829),.052,.034,RED,H.ENAMEL,wb,14)
	for j in 3:
		var a=j*TAU/3.
		m.rod(Vector3(.48,1.068,.829),Vector3(.48,1.068,.829)+wb*Vector3(cos(a)*.175,sin(a)*.175,0),.012,CHROME)
	m.rod(Vector3(1.06,.96,1.16),Vector3(1.13,1.02,1.18),.014,CHROME)
	m.cyl(Vector3(1.14,1.04,1.18),.068,.034,CHROME,H.CHROME,H.FRONT,14)
	wheels(m,.984,.373,[-1.88,1.889],true)
