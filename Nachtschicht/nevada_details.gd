extends RefCounted

# Street furniture, carpentry and planting in metres. The local front of each
# assembly faces +Z. All details share the workshop material and cached meshes.
const H=preload("res://workshop.gd")
const Plants=preload("res://house_plants.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const IVORY="f1e6cb"
const ALLOY="afbdbe"
const BRASS="db9e4c"
const OXIDE="963528"
const IRON="303d41"
const FOLIAGE=["395931","567831","668d3c","839849","426e38","889c43"]

static func mount(y,m,key,p,b=I,nearby=false):
	var node=m.attach(y,key,nearby)
	node.transform=Transform3D(b,p)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

static func install(y):
	for s in [-1,1]:
		var color="13746e" if s<0 else "b84627"
		var street=y.frame(s)*Basis(U,-PI*.5)
		mailbox(y,y.at(s,13.,-2.62),street,color,"61" if s<0 else "62")
		for f in [-1,1]:
			var x=18. if f<0 else 38.
			var face=y.frame(s)*Basis(U,f*PI*.5)
			var window=y.at(s,x,1.55)
			# Clear the new head flashing and seat the awning rail against the wall.
			var anchor = U*6.25+face.z*.224
			awning(y,window+anchor,face,color)
			window_box(y,window+U*3.93+face.z*.42,face,s)
			gable(y,y.at(s,x,5.,7.43)+face.z*.17,face,color)
			porch(y,y.at(s,x,1.16)+face.z*2.35,face,color)
			entrance(y,y.at(s,x,1.02)+face.z*.16,face,color,f)
		for v in [3.81,10.48]:
			garden(y,y.at(s,17.451,v,.6145),street,s)
		for x in [22.,28.,34.]:
			window_box(y,y.at(s,x,12.41,.56),y.frame(s),s)
		# Low plantings stay beside walls and leave the paving and hatch exits open.
		for x in [39.78,42.71,45.64]:
			border(y,y.at(s,x,7.65),y.frame(s)*Basis(U,PI),s)
		for x in [19.9,23.,26.1,29.2,32.3,35.4]:
			border(y,y.at(s,x,12.46),y.frame(s),s)
		border(y,y.at(s,17.29,8.05),street,s)
		for v in [-10.76,-3.29]:
			utility(y,y.at(s,21.82,v),street,v< -5.)
		utility(y,y.at(s,34.19,-4.55),y.frame(s)*H.SIDE,false)
		for z in [-12.,12.]:
			transformer(y,Vector3(s*9.79,0,z),Basis(U,-s*PI*.5))
	fire_crew(y)
	pavement(y)

# Double-sided folded sheet, used for the canvas and cut leaves.
static func sheet(m,a,b,c,d):
	m.quad(a,b,c,d)
	m.quad(d,c,b,a)

static func awning(y,p,b,color):
	var key="canvas "+color
	var m=H.new()
	if not H.cache.has(key):
		# A curved canvas over bent tube ribs. The valance hangs in scallops.
		var count=17
		var width=5.1/count
		for j in count:
			var a=X*(j*width-2.55)
			var drop=Vector3.ZERO
			m.ink(IVORY if j%2 else color,H.CLOTH)
			for k in range(1,7):
				var t=k*PI/12.
				var q=Vector3(0,-.52*(1.-cos(t)),.96*sin(t))
				sheet(m,a+drop,a+drop+X*width,a+q+X*width,a+q)
				drop=q
			for k in 6:
				var left=a+drop+X*width*(k/6.)
				var right=left+X*width/6.
				sheet(m,left,right,right-U*(.082+.092*sin((k+1)*PI/6)),left-U*(.082+.092*sin(k*PI/6)))
			if j%4==0:
				m.rod(a-Z*.015-U*.94,a+drop-Z*.02,.021,ALLOY,H.STEEL,8)
		m.rod(Vector3(-2.56,-.52,.93),Vector3(2.56,-.52,.93),.024,IVORY,H.ENAMEL)
		m.box(U*.016,Vector3(5.24,.088,.128),IVORY,H.ENAMEL,.025,I,.017)
		for k in [-1,1]:
			var a=X*2.55*k
			m.box(a-U*.49,Vector3(.058,1.05,.092),IVORY,H.ENAMEL,.018)
			m.rod(a-U*.94,a+Vector3(0,-.52,.94),.021,IVORY,H.ENAMEL)
			m.cyl(a+Vector3(0,-.52,.94),.042,.084,BRASS,H.BRASS,H.SIDE,12,.014)
	mount(y,m,key,p,b)

static func gable(y,p,b,color):
	var key="round attic "+color
	var m=H.new()
	if not H.cache.has(key):
		m.cyl(Z*.018,.463,.076,IRON,H.RUBBER,I,32)
		m.ring(Z*.064,.469,.36,.12,IVORY,H.ENAMEL,I,36)
		m.ring(Z*.125,.421,.398,.022,color,H.ENAMEL,I,36)
		for j in range(-4,5):
			var h=j*.076
			m.box(U*h+Z*.089,Vector3(2*sqrt(.36*.36-h*h),.039,.078),IVORY,H.ENAMEL,.01,Basis(X,.47))
		for s in [-1,1]:
			for j in 3:
				var length=1.84-j*.37
				m.box(Vector3(s*(.55+length*.5),.05-j*.119,.042),Vector3(length,.066,.056),IVORY,H.ENAMEL,.025)
	mount(y,m,key,p,b)

# The origin is at the line of veranda posts. +Z faces the street or yard.
static func porch(y,p,b,color):
	var key="House porch "+color
	var m=H.new()
	if not H.cache.has(key):
		# The ceiling starts at the wall (-2.19) and rests on the post caps.
		m.box(Vector3(0,3.105,-.72),Vector3(5.,.13,2.94),IVORY,H.PAINT)
		m.box(Vector3(0,3.183,-.72),Vector3(5.056,.026,2.94),IRON,H.STEEL)
		m.box(Vector3(0,3.076,.798),Vector3(5.16,.24,.096),IVORY,H.PAINT,0.,I,.008)
		m.box(Vector3(0,3.074,.859),Vector3(5.12,.128,.026),color,H.PAINT,0.,I,.004)
		m.box(Vector3(0,2.977,.86),Vector3(5.12,.026,.028),ALLOY,H.STEEL)
		for j in 11:
			m.box(Vector3((j-5)*.363,3.02,-.56),Vector3(.059,.04,2.62),"cabca0",H.PAINT,0.,I,.005)
		for k in [-1,1]:
			m.box(Vector3(k*2.54,3.065,-.72),Vector3(.08,.21,2.94),IVORY,H.PAINT)
			m.box(Vector3(k*2.588,3.074,-.72),Vector3(.016,.128,2.94),color,H.PAINT)
			var foot=X*2.10*k
			# Brick pier ends at .54. The shaft spans .64 to 2.90.
			m.box(foot+U*.58,Vector3(.408,.08,.408),IVORY,H.PAINT,.012,I,.008,1)
			m.box(foot+U*.63,Vector3(.256,.02,.256),IRON,H.STEEL)
			m.box(foot+U*2.93,Vector3(.244,.06,.244),color,H.PAINT)
			m.box(foot+U*3.,Vector3(.348,.08,.348),IVORY,H.PAINT,0.,I,.007)
			m.box(foot+U*1.77+Z*.094,Vector3(.062,2.26,.018),color,H.PAINT)
			# Ironwork is bounded by the two uprights and fixed to the post.
			var rail=foot-X*k*.305
			m.rod(rail+U*.68,rail+U*2.86,.016,IRON,H.STEEL,8)
			for h in [.68,2.86]:
				m.rod(foot-X*k*.085+U*h,rail+U*h,.017,IRON,H.STEEL,8)
			for j in 5:
				var mid=foot-X*k*.195+U*(.898+j*.436)
				m.ring(mid,.109,.094,.027,color,H.PAINT,I,16)
				for v in [-1,1]:
					m.rod(mid+U*(v*.108),mid+U*(v*.218),.012,IRON,H.STEEL,6)
	mount(y,m,key,p,b)

# The door leaves are parked flat on the inside faces. No new gameplay gate.
# The opening extends from -1.48 to +1.48, the wall from -.32 to 0.
static func entrance(y,p,b,color,f):
	var key="House entry %s %s" % [color,f]
	var m=H.new()
	if not H.cache.has(key):
		var dark="204744" if color=="13746e" else "723529"
		for k in [-1,1]:
			m.box(Vector3(k*1.462,1.405,-.16),Vector3(.036,2.718,.32),"ad906e",H.WOOD)
			m.box(Vector3(k*1.54,1.416,.041),Vector3(.12,2.768,.082),IVORY,H.PAINT,0.,I,.008)
			m.box(Vector3(k*1.505,1.416,.093),Vector3(.035,2.768,.022),dark,H.PAINT)
			m.box(Vector3(k*1.54,.165,.095),Vector3(.12,.266,.026),ALLOY,H.STEEL)
			# Open panels stay inside the 95 mm reveal by the kitchen fridge.
			var leaf=X*(k*2.095)
			m.box(leaf+Vector3(0,1.40,-.349),Vector3(1.25,2.69,.048),color,H.PAINT,0.,I,.006)
			m.box(leaf+Vector3(0,1.42,-.379),Vector3(.91,2.25,.012),dark,H.PAINT)
			m.box(leaf+Vector3(0,.84,-.391),Vector3(.82,.99,.012),"936044",H.WOOD)
			m.box(leaf+Vector3(0,.177,-.378),Vector3(1.09,.132,.01),"96805c",H.BRASS,0.,I,.003)
			for j in 3:
				var glass=leaf+U*(1.60+j*.345)
				m.box(glass-Z*.391,Vector3(.82,.252,.012),"8ca7a1",H.GLASS)
				for edge in [-1,1]:
					m.box(glass+Vector3(0,edge*.139,-.394),Vector3(.872,.026,.018),"decba3",H.PAINT,0.,I,.004)
					m.box(glass+Vector3(edge*.423,0,-.394),Vector3(.026,.252,.018),"decba3",H.PAINT,0.,I,.004)
			for edge in [-1,1]:
				m.box(leaf+Vector3(edge*.424,.84,-.394),Vector3(.028,.99,.018),"b98b60",H.WOOD,0.,I,.003)
				m.box(leaf+Vector3(0,.84+edge*.509,-.394),Vector3(.876,.028,.018),"b98b60",H.WOOD,0.,I,.003)
			m.box(leaf+Vector3(k*.525,1.10,-.381),Vector3(.068,.27,.016),BRASS,H.BRASS)
			m.cyl(leaf+Vector3(k*.525,1.12,-.399),.042,.02,BRASS,H.BRASS,I,12,.006)
			for h in [.33,1.37,2.48]:
				m.cyl(Vector3(k*1.46,h,-.33),.018,.15,BRASS,H.BRASS,H.VERTICAL,8)
		m.box(Vector3(0,2.782,-.16),Vector3(2.96,.036,.32),IVORY,H.PAINT)
		m.box(Vector3(0,2.86,-.35),Vector3(3.21,.192,.06),IVORY,H.PAINT,0.,I,.007)
		m.box(Vector3(0,2.976,-.364),Vector3(3.30,.04,.088),"87573b",H.WOOD,0.,I,.005)
		m.box(Vector3(0,2.89,.041),Vector3(3.20,.18,.082),IVORY,H.PAINT,0.,I,.007)
		m.box(Vector3(0,2.887,.091),Vector3(2.96,.101,.018),dark,H.PAINT)
		for i in 7:
			m.box(Vector3((i-3)*.417,2.887,.106),Vector3(.389,.067,.012),"839a8c",H.GLASS)
		m.box(Vector3(0,.039,-.093),Vector3(2.96,.014,.454),ALLOY,H.STEEL)
		for j in 3:
			m.box(Vector3(0,.048,.035+j*.034),Vector3(2.87,.004,.012),IRON,H.RUBBER)
		m.box(Vector3(0,.04,.722),Vector3(1.78,.016,.87),"79533c",H.CLOTH)
		m.box(Vector3(0,.051,.722),Vector3(1.66,.006,.764),"b28858",H.CLOTH)
		for k in [-1,1]:
			m.box(Vector3(0,.056,.722+k*.286),Vector3(1.57,.004,.044),dark,H.CLOTH)
		for i in 5:
			m.box(Vector3((i-2)*.24,.056,.722),Vector3(.132,.004,.132),dark,H.CLOTH,0.,Basis(U,PI*.25))
		# Brass doorbell, shaded milk glass wall lantern and enamel street number.
		var bell=X*1.725+U*1.31
		m.box(bell+Z*.018,Vector3(.098,.198,.036),BRASS,H.BRASS,.012,I,.004,1)
		m.cyl(bell+Z*.046,.028,.02,IVORY,H.ENAMEL,I,12)
		var lamp=X*1.964+U*2.22
		m.box(lamp+Z*.028,Vector3(.244,.47,.056),dark,H.PAINT,0.,I,.006)
		m.cyl(lamp+Z*.163,.104,.36,"ffcf87",H.LIGHT,H.VERTICAL,16)
		for k in [-1,1]:
			m.cyl(lamp+U*(k*.207)+Z*.163,.142,.054,IRON,H.STEEL,H.VERTICAL,16,.008)
			m.rod(lamp+X*(k*.114)+Z*.163-U*.18,lamp+X*(k*.114)+Z*.163+U*.18,.01,BRASS,H.BRASS,6)
		if f<0:
			var plaque=X*(-2.25)+U*1.86
			m.box(plaque+Z*.022,Vector3(.965,.63,.044),BRASS,H.BRASS,.052,I,.009,3)
			m.box(plaque+Z*.055,Vector3(.909,.574,.022),IRON,H.PAINT,.036,I,.005,3)
			for k in [-1,1]:
				m.cyl(plaque+X*(k*.402)+Z*.07,.016,.008,BRASS,H.BRASS,I,8)
	mount(y,m,key,p,b)

static func mailbox(y,p,b,color,number):
	var key="letterbox "+color
	var m=H.new()
	if not H.cache.has(key):
		m.box(U*.96,Vector3(.19,.084,1.06),IVORY,H.ENAMEL,.016,I,.012)
		m.rod(U*.54,U*.94+Z*.41,.052,IVORY,H.ENAMEL,4)
		m.box(U*1.193,Vector3(.442,.426,.846),color,H.ENAMEL,.146,I,.026)
		m.box(U*1.12,Vector3(.44,.232,.839),color,H.ENAMEL,.024)
		for k in [-1,1]:
			m.box(U*1.196+Z*.418*k,Vector3(.462,.441,.054),ALLOY,H.CHROME,.151,I,.01)
		m.box(U*1.194+Z*.45,Vector3(.419,.406,.031),color,H.ENAMEL,.138,I,.006)
		m.box(U*1.36+Z*.47,Vector3(.139,.031,.081),BRASS,H.BRASS,.013)
		m.cyl(U*.993+Z*.445,.024,.386,IRON,H.STEEL,H.SIDE,12)
		m.box(Vector3(.233,1.41,.086),Vector3(.041,.47,.049),"de3323",H.ENAMEL,.01)
		m.box(Vector3(.233,1.584,-.029),Vector3(.029,.143,.26),"de3323",H.ENAMEL,.01,H.FRONT,.006)
		m.cyl(Vector3(.253,1.2,.087),.047,.048,BRASS,H.BRASS,H.SIDE,12,.008)
		for k in [-1,1]:
			m.box(Vector3(.225*k,1.186,-.162),Vector3(.013,.146,.271),IVORY,H.ENAMEL,.005)
		m.box(U*.115,Vector3(.185,.23,.185),color,H.ENAMEL,.01)
	mount(y,m,key,p,b)
	y.signboard(p+U*1.179+b.z*.473,b.z,number,.217,IVORY,"mono")
	for k in [-1,1]:
		y.signboard(p+U*1.186+b.x*.235*k-b.z*.162,b.x*k,"US MAIL",.222,IRON)

# All planting uses private seeds. Rebuilding the map from the mesh cache must
# leave both the scenery generator and the run's loot generator untouched.
static func leaf(m,p,axis,width,tip,color):
	m.ink(color,H.CLOTH)
	var mid=p+axis
	sheet(m,p-width*.16,p+width*.16,mid+width,mid-width)
	sheet(m,mid-width,mid+width,mid+tip+width*.055,mid+tip-width*.055)

static func blossom(m,base,rng,tone,size):
	var stem=Vector3(rng.randf_range(-.072,.072),rng.randf_range(.27,.47),rng.randf_range(-.075,.075))*size
	var center=base+stem
	m.rod(base,center,.008*size,"68823a",H.CLOTH,5)
	var tilt=Basis(U,rng.randf_range(-1.,1.))*Basis(X,rng.randf_range(-1.3,-.38))
	for k in 6:
		var b=tilt*Basis(Z,k*TAU/6.)
		m.ink(tone,H.ENAMEL)
		sheet(m,center-b.x*.013*size,center+b.x*.013*size,center+(b.y*.074+b.x*.031+b.z*.02)*size,center+(b.y*.074-b.x*.031+b.z*.02)*size)
	m.cyl(center+tilt.z*.012,.029*size,.029*size,"ffbc37",H.ENAMEL,tilt,7)

static func garden(y,p,b,s):
	var m=H.new()
	var key="entry garden "+str(s)
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=1234+s
		# The masonry cap ends at y=.6145. A recessed bed fits between four lips.
		m.box(Z*.018+U*.011,Vector3(1.70,.022,.684),"4d3727",H.RUBBER)
		for k in [-1,1]:
			m.box(X*k*.875+Z*.018+U*.032,Vector3(.05,.064,.684),IVORY,H.PAINT,0.,I,.005)
			m.box(Z*(k*.367+.018)+U*.032,Vector3(1.8,.064,.05),IVORY,H.PAINT,0.,I,.005)
		Plants.bed(m,rng,s,1.59,.66,false,U*.022+Z*.018)
	mount(y,m,key,p,b)

static func window_box(y,p,b,s):
	var m=H.new()
	var key="sill "+str(s)
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=429+s
		m.box(-U*.136,Vector3(3.21,.224,.414),"60432e",H.WOOD,0.,I,.008)
		m.box(-U*.13+Z*.218,Vector3(3.21,.212,.022),"21665e" if s<0 else OXIDE,H.PAINT,0.,I,.005)
		m.box(-U*.26,Vector3(3.28,.024,.47),IVORY,H.PAINT,0.,I,.005)
		m.box(-U*.012,Vector3(3.12,.024,.34),"473124",H.RUBBER)
		for k in [-1,1]:
			m.box(X*k*1.6,Vector3(.08,.048,.34),IVORY,H.PAINT,0.,I,.005)
			m.box(Z*k*.203,Vector3(3.28,.048,.066),IVORY,H.PAINT,0.,I,.005)
		for j in [-1,0,1]:
			var foot=X*1.35*j
			m.rod(foot-U*.43-Z*.256,foot-U*.272+Z*.21,.018,IRON,H.STEEL,6)
			m.box(foot-U*.13+Z*.239,Vector3(.048,.212,.02),BRASS,H.BRASS,.005)
		Plants.bed(m,rng,s,3.04,.34,true)
	mount(y,m,key,p,b,true)

static func hedge(y,p,b,width,depth):
	var m=H.new()
	var key="privet %s/%s" % [width,depth]
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=193+int(width*100)
		for k in 4:
			var side=Basis(U,k*PI*.5)
			var span=width if k%2==0 else depth
			var edge=depth if k%2==0 else width
			for i in int(span*17):
				var root=side.z*(edge*.5-.06)+side.x*rng.randf_range(-span,span)*.48
				var h=rng.randf_range(.21,1.40)
				for j in 4:
					var v=side*Basis(U,rng.randf_range(-1.3,1.3))
					leaf(m,root+U*h,(v.z+U)*.105,v.x*.069,v.z*.084+U*rng.randf_range(-.1,.07),FOLIAGE[rng.randi()%6])
				if i%2==0:
					leaf(m,root+side.z*.084,side.z*.07+U*.146,side.x*.038,side.z*.165+U*.09,"95a258")
		for i in int(width*depth*41):
			var root=Vector3(rng.randf_range(-width,width)*.475,1.36,rng.randf_range(-depth,depth)*.475)
			var v=Basis(U,rng.randf()*TAU)
			leaf(m,root,v.z*.092+U*.126,v.x*.072,v.z*.145+U*rng.randf_range(-.06,.12),FOLIAGE[rng.randi()%6])
	mount(y,m,key,p,b,true)

static func crown(m,p,seed_value):
	# Lush, dense volumetric suburban shade-tree canopy: forked twigs + deep shaded inner foliage + fine sunlit outer leaves.
	var rng=RandomNumberGenerator.new()
	rng.seed=seed_value
	var deep_cols=["2f4d25","38582c","426532","345328"]
	var outer_cols=["4d7238","5d8241","6e914a","7fa052","55793d","658946"]
	# Inner shaded leaf mass (matte, dark forest greens) giving rich depth with zero smooth balloon shapes.
	for i in 52:
		var a=i*2.3999+rng.randf_range(-.15,.15)
		var elev=rng.randf_range(-.55,.78)
		var r=rng.randf_range(.18,.95)
		var pos=p+Vector3(cos(a)*cos(elev)*r*1.12,sin(elev)*r*.74,sin(a)*cos(elev)*r*1.12)
		var v=Basis(U,rng.randf()*TAU)*Basis(X,rng.randf_range(-.65,.65))
		var sc=rng.randf_range(.95,1.38)
		leaf(m,pos,(v.z*.17+U*.12)*sc,v.x*.138*sc,(v.z*.19+U*rng.randf_range(-.12,.14))*sc,deep_cols[rng.randi()%4])
	# Forked dark-bark twigs radiating to outer bough tips dressed with dense fine multi-toned leaf clusters.
	for j in 14:
		var frame=Basis(U,2.3999*j+rng.randf_range(-.22,.22))
		var mid=p-U*.44+frame.z*rng.randf_range(.38,.72)+U*rng.randf_range(.14,.50)
		var end=p+frame.z*rng.randf_range(.82,1.52)+U*rng.randf_range(-.32,1.04)
		m.rod(p-U*.68,mid,.044,"5c4026",H.WOOD,5)
		m.rod(mid,end,.025,"64462a",H.WOOD,4)
		for k in 11:
			var v=Basis(U,rng.randf()*TAU)*Basis(X,rng.randf_range(-.55,.55))
			var t=rng.randf_range(.42,1.08)
			var a=mid.lerp(end,t)+v.z*rng.randf_range(.06,.42)+U*rng.randf_range(-.24,.28)
			var sc=rng.randf_range(.82,1.30)
			var tint=outer_cols[rng.randi()%6] if (a.y>p.y-.15 and t>.62) else deep_cols[rng.randi()%4]
			leaf(m,a,(v.z*.15+U*.11)*sc,v.x*.12*sc,(v.z*.17+U*rng.randf_range(-.12,.15))*sc,tint)

static func border(y,p,b,s):
	var m=H.new()
	var variant=abs(int(p.x*3.+p.z*2.))%4
	var key="dry border "+str(variant)+" "+str(s)
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=895+variant+s*41
		# Low, irregular rock mulch, grass blades and yuccas.
		for j in 27:
			var root=X*rng.randf_range(-1.41,1.41)+Z*rng.randf_range(-.19,.25)
			var r=rng.randf_range(.047,.145)
			m.turned(root,Basis(U,j)*H.VERTICAL,[[r*.62,r*.49],[r*.3,r],[.0,r*.91]],["9e7b5f","bd9d77","826953"][j%3],H.PAINT,6)
		for j in 20:
			var root=X*rng.randf_range(-1.42,1.42)+Z*rng.randf_range(-.16,.19)
			var size=rng.randf_range(.34,.83) if j>2 else 1.14
			for i in (19 if j<3 else 10):
				var v=Basis(U,i*2.4+j)
				var h=rng.randf_range(.092,.321)
				var sweep=.31-h*.61
				var tint=["658649","749450","688245","9ca85b"][i%4] if j>2 else ["52806a","7d9d65","789962","4f7153"][i%4]
				leaf(m,root,(v.z*sweep+U*h)*size,v.x*size*(.018 if j>2 else .049),(v.z*sweep+U*(h-.139))*size,tint)
			if j%3==0: blossom(m,root,rng,"ef7934" if s<0 else "ecbe4b",.883)
	mount(y,m,key,p,b,true)

static func utility(y,p,b,bin_only):
	var m=H.new()
	var key="dustbin" if bin_only else "garden tap"
	if not H.cache.has(key):
		if bin_only:
			# Pressed galvanised bin with rolled rims, flutes and a raised lid handle.
			var base=Z*.366+U*.036
			m.turned(base,H.VERTICAL,[[.76,.324],[.716,.32],[.062,.282],[.0,.276]],"899598",H.STEEL,24)
			for j in 20:
				var d=Basis(U,j*TAU/20.).z
				m.rod(base+d*.285+U*.124,base+d*.32+U*.658,.014,ALLOY,H.STEEL,6)
			for h in [.036,.106,.67,.734]:
				var r=.301+h*.055
				m.ring(base+U*h,r,r-.025,.024,ALLOY,H.STEEL,H.VERTICAL,24)
			m.turned(base,H.VERTICAL,[[.879,.14],[.858,.26],[.803,.36],[.755,.36]],ALLOY,H.STEEL,24)
			m.box(base+U*.957,Vector3(.228,.03,.044),IRON,H.STEEL,.012)
			for k in [-1,1]:
				m.rod(base+X*.099*k+U*.87,base+X*.099*k+U*.953,.019,IRON,H.STEEL)
				m.ring(base+X*.337*k+U*.522,.084,.063,.029,IRON,H.STEEL,H.SIDE,12)
		else:
			var reel=U*1.12+Z*.181
			m.box(U*1.25,Vector3(.258,.451,.065),IRON,H.STEEL,.033)
			m.cyl(reel,.268,.323,"657b78",H.STEEL,I,22)
			for k in 6:
				m.ring(reel+Z*(.026*k-.101),.409,.362,.049,"226557",H.RUBBER,I,30)
			m.ring(reel+Z*.152,.453,.421,.042,ALLOY,H.STEEL,I,26)
			for j in 5:
				m.rod(reel+Z*.16,reel+Z*.16+Basis(Z,j*TAU/5.)*X*.437,.019,ALLOY,H.STEEL,8)
			m.cyl(reel+Z*.169,.087,.11,BRASS,H.BRASS,I,14,.021)
			var end=reel-X*.39
			for q in [Vector3(-.478,.57,.17),Vector3(-.561,.38,.16),Vector3(-.719,.343,.13),Vector3(-.832,.46,.115),Vector3(-.82,.81,.116)]:
				m.rod(end,q,.022,"206150",H.RUBBER)
				end=q
			m.cyl(end,.046,.169,BRASS,H.BRASS,H.VERTICAL,10)
			m.cyl(end+U*.089,.057,.206,BRASS,H.BRASS,I,10)
			m.ring(end+U*.176,.09,.068,.025,OXIDE,H.ENAMEL,H.VERTICAL,14)
	mount(y,m,key,p,b,true)

static func marquee(y,p,b):
	var m=H.new()
	var key="turnaround marquee"
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=1957
		m.box(U*2.99,Vector3(4.79,2.104,.199),IRON,H.ENAMEL,.18,I,.028)
		m.box(U*2.99,Vector3(4.731,2.048,.218),ALLOY,H.CHROME,.14,I,.026)
		m.box(U*2.99,Vector3(4.584,1.941,.226),"b34a2d",H.ENAMEL,.085)
		for k in [-1,1]:
			var foot=X*1.24*k
			m.turned(foot,H.VERTICAL,[[.68,.125],[.59,.138],[.25,.138],[.18,.205],[.08,.22],[.06,.27],[.0,.27]],"1e716a",H.ENAMEL,12)
			for h in [.25,.53,.63,1.85,1.96]:
				m.cyl(foot+U*h,.15,.046,ALLOY,H.CHROME,H.VERTICAL,16,.009)
			m.rod(foot+U*1.32,foot+X*.76*k+U*1.99,.048,ALLOY,H.CHROME)
			for j in 3:
				var length=.65-.16*j
				m.box(Vector3(k*(2.19+length*.5),2.85-j*.134,.058),Vector3(length,.065,.097),BRASS,H.BRASS,.029,I,.011)
			m.turned(foot,H.VERTICAL,[[.114,.562],[.093,.575],[.0,.523]],"7b6751",H.WOOD,16)
			m.cyl(foot+U*.117,.528,.014,"543322",H.RUBBER,H.VERTICAL,16)
			for j in 26:
				var a=Basis(U,2.4*j)
				var h=rng.randf_range(.15,.43)
				var root=foot+a.z*.19+U*.113
				leaf(m,root,a.z*.163+U*h,a.x*.065,a.z*.245+U*(h-.2),FOLIAGE[j%6])
				if j%2==0: blossom(m,root+a.z*.19,rng,"e75929" if j%4 else "ffce44",1.14)
	mount(y,m,key,p,b)

static func transformer(y,p,b):
	var key="pole fittings"
	var m=H.new()
	if not H.cache.has(key):
		for h in [.28,1.66,4.2,6.42,6.83,7.68,8.52,9.91]:
			m.cyl(U*h,.153,.071,IRON,H.STEEL,H.VERTICAL,16,.01)
		var pot=Vector3(0,7.35,.482)
		m.turned(pot,H.VERTICAL,[[.571,.269],[.53,.357],[.465,.372],[.42,.321],[-.486,.321],[-.492,.347],[-.541,.347]],"718787",H.STEEL,20)
		for h in [-.42,.32]:
			m.ring(pot+U*h,.347,.31,.043,ALLOY,H.STEEL,H.VERTICAL,20)
			m.box(U*(7.35+h)+Z*.153,Vector3(.34,.084,.269),IRON,H.STEEL)
		m.box(pot+Z*.325,Vector3(.214,.184,.023),"dfac37",H.ENAMEL,.01)
		m.box(pot+Z*.344,Vector3(.079,.079,.016),IRON,H.STEEL,.005,Basis(Z,.785))
		m.rod(X*.143+U*.11,X*.143+U*6.92,.025,ALLOY,H.STEEL,8)
		m.box(X*.144+U*1.48,Vector3(.196,.321,.248),"788584",H.STEEL,.019,I,.021)
		for k in [-1,1]:
			for h in [8.52,9.91]:
				m.rod(U*(h-.67),Z*1.06*k+U*h,.029,IRON,H.STEEL,6)
				for j in 3:
					m.cyl(Z*1.47*k+U*(h+.134+j*.075),.133,.041,"4a6867",H.ENAMEL,H.VERTICAL,12,.012)
			var tap=pot+X*k*.18+U*.53
			m.cyl(tap,.063,.239,IRON,H.STEEL,H.VERTICAL,10)
			m.rod(tap+U*.11,tap+U*.31+Z*.26,.018,IRON,H.RUBBER,6)
			m.rod(tap+U*.31+Z*.26,Z*1.47*k+U*8.74,.018,IRON,H.RUBBER,6)
	mount(y,m,key,p,b)

static func fire_crew(y):
	var key="station bays"
	var m=H.new()
	if not H.cache.has(key):
		m.box(U*3.79,Vector3(4.29,1.03,.168),IVORY,H.ENAMEL,.125,I,.034)
		m.box(U*3.79+Z*.094,Vector3(4.175,.912,.054),"743325",H.ENAMEL,.106,I,.016)
		for k in [-1,1]:
			var center=X*5.35*k
			# Tracks, framed panes, hinges and the bottom weather seal.
			m.box(center+U*.361,Vector3(5.43,.723,.112),OXIDE,H.ENAMEL,.024)
			m.box(center+U*.097+Z*.136,Vector3(5.36,.157,.081),IRON,H.RUBBER,.014)
			for side in [-1,1]:
				m.box(center+X*side*2.653+U*1.819+Z*.109,Vector3(.083,3.54,.094),ALLOY,H.STEEL,.023)
			for j in 4:
				var at_x=center+X*(j*1.27-1.91)
				for side in [-1,1]:
					m.box(at_x+U*3.02+X*side*.559+Z*.158,Vector3(.048,.594,.069),IVORY,H.ENAMEL,.008)
					m.box(at_x+U*(3.02+side*.272)+Z*.158,Vector3(1.142,.052,.069),IVORY,H.ENAMEL,.008)
				if k<0:
					for h in [.92,1.49,2.06]:
						m.box(at_x+U*h+Z*.108,Vector3(1.14,.451,.055),OXIDE,H.ENAMEL,.046,I,.017)
						m.box(at_x+U*h+Z*.143,Vector3(.966,.295,.042),"ac4833",H.ENAMEL,.029,I,.016)
			m.box(center+U*4.012+Z*.15,Vector3(1.811,.551,.088),IRON,H.ENAMEL,.087,I,.026)
			# Brass hose racks inside, against the back wall on either side of the crate.
			var rack=center+U*1.72-Z*9.51
			m.box(rack,Vector3(1.59,1.59,.369),OXIDE,H.ENAMEL,.158,I,.033)
			m.cyl(rack+Z*.208,.697,.103,IRON,H.STEEL,I,28)
			for j in 7: m.ring(rack+Z*.317,.613-j*.072,.551-j*.072,.174,"c8aa77",H.CLOTH,I,32)
			m.cyl(rack+Z*.349,.145,.176,BRASS,H.BRASS,I,14,.021)
			for j in 4:
				var arm=Basis(Z,PI*.25+j*PI*.5).x
				m.rod(rack+Z*.437+arm*.093,rack+Z*.437+arm*.641,.027,ALLOY,H.CHROME,8)
	mount(y,m,key,Vector3(0,0,-15.835))
	for k in [-1,1]:
		y.signboard(Vector3(k*5.35,4.012,-15.626),Z,"ENGINE  1" if k<0 else "ENGINE  2",1.28)

static func curb(m,p,b,length,chipped):
	m.box(p,Vector3(length-.016,.118,.251),"baad98",H.PAINT,.019,b,.012,2)
	if not chipped:
		m.box(p+U*.06,Vector3(length-.034,.012,.219),"ac4e39",H.ENAMEL,0.,b)

static func pavement(y):
	var key="concrete and cast iron"
	var m=H.new()
	if not H.cache.has(key):
		# Follow the same signed distances as suburb.gdshader. Leave driveway cuts.
		var step=(PI-asin(5.78/10.98))/24.
		for k in [-1,1]:
			for j in 24:
				var b=Basis(U,k*(PI-step*(j+.5)))
				var p=b.z*10.98
				if absf(p.x)<8.6 and p.z<0.: continue
				if p.x<0. and p.z>7.5: continue
				var local=y.frame(k).inverse()*p
				if local.x>10.2 and local.z<2.8: continue
				curb(m,p,b,21.96*tan(step*.5),j%5==1)
			for j in 12:
				curb(m,Vector3(k*5.78,0,10.+j*1.34),H.SIDE,1.34,j%5==2)
			for z in [12.4,21.73]:
				var p=Vector3(k*5.234,.012,z)
				m.box(p,Vector3(.648,.027,1.258),IRON,H.STEEL,.009)
				for j in range(-6,7):
					m.box(p+Z*j*.091+U*.024,Vector3(.542,.033,.038),"788080",H.STEEL,.012)
				m.box(p+U*.025,Vector3(.046,.036,1.157),ALLOY,H.STEEL,.009)
		for p in [Vector3(-3.14,.011,7.88),Vector3(2.15,.011,20.87),Vector3(-.25,.011,-10.07)]:
			m.cyl(p,.551,.027,IRON,H.STEEL,H.VERTICAL,40)
			for radius in [.528,.454,.249]:
				m.ring(p+U*.017,radius,radius-.023,.019,"757c78",H.STEEL,H.VERTICAL,40)
			for j in 24:
				var b=Basis(U,j*TAU/24.)
				m.box(p+b.z*.344+U*.014,Vector3(.038,.021,.147),"636e69",H.STEEL,.009,b)
			for j in range(-2,3):
				m.box(p+X*j*.064+U*.014,Vector3(.026,.023,.276),"727d75",H.STEEL,.009)
	mount(y,m,key,Vector3.ZERO)
