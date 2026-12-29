extends RefCounted

# Street furniture, carpentry and planting in metres. The local front of each
# assembly faces +Z. All details share the workshop material and cached meshes.
const H=preload("res://workshop.gd")
const C=preload("res://material_library.gd")
const Detail=preload("res://kitchen_detail.gd")
const Plants=preload("res://house_plants.gd")
const FloraMesh=preload("res://flora_mesh.gd")
const StreetObj=preload("res://street_objects.gd")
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

static func mount(y,m,key,p,b=I,nearby=false,variant_c=false):
	var node=m.attach(y,key,nearby)
	if variant_c:
		node.material_override=C.exterior_material()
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
		m.rod(Vector3(-2.56,-.52,.93),Vector3(2.56,-.52,.93),.024,IVORY,C.LACQUER)
		m.box(U*.016,Vector3(5.24,.088,.128),IVORY,C.LACQUER,.025,I,.017)
		for k in [-1,1]:
			var a=X*2.55*k
			m.box(a-U*.49,Vector3(.058,1.05,.092),IVORY,C.LACQUER,.018)
			m.rod(a-U*.94,a+Vector3(0,-.52,.94),.021,IVORY,C.LACQUER)
			m.cyl(a+Vector3(0,-.52,.94),.042,.084,BRASS,H.BRASS,H.SIDE,12,.014)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

static func gable(y,p,b,color):
	var key="round attic "+color
	var m=H.new()
	if not H.cache.has(key):
		m.cyl(Z*.018,.463,.076,IRON,H.RUBBER,I,32)
		m.ring(Z*.064,.469,.36,.12,IVORY,C.LACQUER,I,36)
		m.ring(Z*.125,.421,.398,.022,color,C.LACQUER,I,36)
		for j in range(-4,5):
			var h=j*.076
			m.box(U*h+Z*.089,Vector3(2*sqrt(.36*.36-h*h),.039,.078),IVORY,C.LACQUER,.01,Basis(X,.47))
		for s in [-1,1]:
			for j in 3:
				var length=1.84-j*.37
				m.box(Vector3(s*(.55+length*.5),.05-j*.119,.042),Vector3(length,.066,.056),IVORY,C.LACQUER,.025)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

# The origin is at the line of veranda posts. +Z faces the street or yard.
static func porch(y,p,b,color):
	var key="House porch "+color
	var m=H.new()
	if not H.cache.has(key):
		# The ceiling starts at the wall (-2.19) and rests on the post caps.
		m.box(Vector3(0,3.105,-.72),Vector3(5.,.13,2.94),IVORY,C.LACQUER)
		m.box(Vector3(0,3.183,-.72),Vector3(5.056,.026,2.94),IRON,H.STEEL)
		m.box(Vector3(0,3.076,.798),Vector3(5.16,.24,.096),IVORY,C.LACQUER,0.,I,.008)
		m.box(Vector3(0,3.074,.859),Vector3(5.12,.128,.026),color,C.LACQUER,0.,I,.004)
		m.box(Vector3(0,2.977,.86),Vector3(5.12,.026,.028),ALLOY,H.STEEL)
		for j in 11:
			m.box(Vector3((j-5)*.363,3.02,-.56),Vector3(.059,.04,2.62),"cabca0",C.LACQUER,0.,I,.005)
		for k in [-1,1]:
			m.box(Vector3(k*2.54,3.065,-.72),Vector3(.08,.21,2.94),IVORY,C.LACQUER)
			m.box(Vector3(k*2.588,3.074,-.72),Vector3(.016,.128,2.94),color,C.LACQUER)
			var foot=X*2.10*k
			# Brick pier ends at .54. The shaft spans .64 to 2.90.
			m.box(foot+U*.58,Vector3(.408,.08,.408),IVORY,C.LACQUER,.012,I,.008,1)
			m.box(foot+U*.63,Vector3(.256,.02,.256),IRON,H.STEEL)
			m.box(foot+U*2.93,Vector3(.244,.06,.244),color,C.LACQUER)
			m.box(foot+U*3.,Vector3(.348,.08,.348),IVORY,C.LACQUER,0.,I,.007)
			m.box(foot+U*1.77+Z*.094,Vector3(.062,2.26,.018),color,C.LACQUER)
			# Ironwork is bounded by the two uprights and fixed to the post.
			var rail=foot-X*k*.305
			m.rod(rail+U*.68,rail+U*2.86,.016,IRON,H.STEEL,8)
			for h in [.68,2.86]:
				m.rod(foot-X*k*.085+U*h,rail+U*h,.017,IRON,H.STEEL,8)
			for j in 5:
				var mid=foot-X*k*.195+U*(.898+j*.436)
				m.ring(mid,.109,.094,.027,color,C.LACQUER,I,16)
				for v in [-1,1]:
					m.rod(mid+U*(v*.108),mid+U*(v*.218),.012,IRON,H.STEEL,6)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

# The door leaves are parked flat on the inside faces. No new gameplay gate.
# The opening extends from -1.48 to +1.48, the wall from -.32 to 0.
static func entrance(y,p,b,color,f):
	var key="House entry %s %s" % [color,f]
	var m=H.new()
	if not H.cache.has(key):
		var dark="204744" if color=="13746e" else "723529"
		for k in [-1,1]:
			m.box(Vector3(k*1.462,1.405,-.16),Vector3(.036,2.718,.32),"ad906e",C.VENEER)
			m.box(Vector3(k*1.54,1.416,.041),Vector3(.12,2.768,.082),IVORY,C.LACQUER,0.,I,.008)
			m.box(Vector3(k*1.505,1.416,.093),Vector3(.035,2.768,.022),dark,C.LACQUER)
			m.box(Vector3(k*1.54,.165,.095),Vector3(.12,.266,.026),ALLOY,H.STEEL)
			# Open panels stay inside the 95 mm reveal by the kitchen fridge.
			var leaf=X*(k*2.095)
			m.box(leaf+Vector3(0,1.40,-.349),Vector3(1.25,2.69,.048),color,C.LACQUER,0.,I,.006)
			m.box(leaf+Vector3(0,1.42,-.379),Vector3(.91,2.25,.012),dark,C.LACQUER)
			m.box(leaf+Vector3(0,.84,-.391),Vector3(.82,.99,.012),"936044",C.VENEER)
			m.box(leaf+Vector3(0,.177,-.378),Vector3(1.09,.132,.01),"96805c",H.BRASS,0.,I,.003)
			for j in 3:
				var glass=leaf+U*(1.60+j*.345)
				m.box(glass-Z*.391,Vector3(.82,.252,.012),"8ca7a1",H.GLASS)
				for edge in [-1,1]:
					m.box(glass+Vector3(0,edge*.139,-.394),Vector3(.872,.026,.018),"decba3",C.LACQUER,0.,I,.004)
					m.box(glass+Vector3(edge*.423,0,-.394),Vector3(.026,.252,.018),"decba3",C.LACQUER,0.,I,.004)
			for edge in [-1,1]:
				m.box(leaf+Vector3(edge*.424,.84,-.394),Vector3(.028,.99,.018),"b98b60",C.VENEER,0.,I,.003)
				m.box(leaf+Vector3(0,.84+edge*.509,-.394),Vector3(.876,.028,.018),"b98b60",C.VENEER,0.,I,.003)
			m.box(leaf+Vector3(k*.525,1.10,-.381),Vector3(.068,.27,.016),BRASS,H.BRASS)
			m.cyl(leaf+Vector3(k*.525,1.12,-.399),.042,.02,BRASS,H.BRASS,I,12,.006)
			for h in [.33,1.37,2.48]:
				m.cyl(Vector3(k*1.46,h,-.33),.018,.15,BRASS,H.BRASS,H.VERTICAL,8)
		m.box(Vector3(0,2.782,-.16),Vector3(2.96,.036,.32),IVORY,C.LACQUER)
		m.box(Vector3(0,2.86,-.35),Vector3(3.21,.192,.06),IVORY,C.LACQUER,0.,I,.007)
		m.box(Vector3(0,2.976,-.364),Vector3(3.30,.04,.088),"87573b",C.VENEER,0.,I,.005)
		m.box(Vector3(0,2.89,.041),Vector3(3.20,.18,.082),IVORY,C.LACQUER,0.,I,.007)
		m.box(Vector3(0,2.887,.091),Vector3(2.96,.101,.018),dark,C.LACQUER)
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
		m.box(lamp+Z*.028,Vector3(.244,.47,.056),dark,C.LACQUER,0.,I,.006)
		m.cyl(lamp+Z*.163,.104,.36,"ffcf87",H.LIGHT,H.VERTICAL,16)
		for k in [-1,1]:
			m.cyl(lamp+U*(k*.207)+Z*.163,.142,.054,IRON,H.STEEL,H.VERTICAL,16,.008)
			m.rod(lamp+X*(k*.114)+Z*.163-U*.18,lamp+X*(k*.114)+Z*.163+U*.18,.01,BRASS,H.BRASS,6)
		if f<0:
			var plaque=X*(-2.25)+U*1.86
			m.box(plaque+Z*.022,Vector3(.965,.63,.044),BRASS,H.BRASS,.052,I,.009,3)
			m.box(plaque+Z*.055,Vector3(.909,.574,.022),IRON,C.LACQUER,.036,I,.005,3)
			for k in [-1,1]:
				m.cyl(plaque+X*(k*.402)+Z*.07,.016,.008,BRASS,H.BRASS,I,8)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

static func mailbox(y,p,b,color,number):
	var key="letterbox "+color
	var m=H.new()
	if not H.cache.has(key):
		m.box(U*.96,Vector3(.19,.084,1.06),IVORY,C.LACQUER,.016,I,.012)
		m.rod(U*.54,U*.94+Z*.41,.052,IVORY,C.LACQUER,6)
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
		m.box(U*.115,Vector3(.185,.23,.185),color,C.LACQUER,.01)
		# Keep crisp 1950s sheet-metal facets on the mailbox arch & bezel (no pillow smoothing).
	mount(y,m,key,p,b,false,true)
	y.signboard(p+U*1.179+b.z*.473,b.z,number,.217,IVORY,"mono")
	for k in [-1,1]:
		y.signboard(p+U*1.186+b.x*.235*k-b.z*.162,b.x*k,"US MAIL",.222,IRON)

# All planting uses private seeds. Rebuilding the map from the mesh cache must
# leave both the scenery generator and the run's loot generator untouched.
static func leaf(m,p,axis,width,tip,color):
	m.ink(color,C.LEAF)
	var mid=p+axis
	sheet(m,p-width*.16,p+width*.16,mid+width,mid-width)
	sheet(m,mid-width,mid+width,mid+tip+width*.055,mid+tip-width*.055)

static func blossom(m,base,rng,tone,size):
	var stem=Vector3(rng.randf_range(-.068,.068),rng.randf_range(.26,.44),rng.randf_range(-.068,.068))*size
	var center=base+stem
	var tilt=Basis(U,rng.randf_range(-1.,1.))*Basis(X,rng.randf_range(-1.25,-.38))
	Plants.bloom(m,base,center,tilt,tone,.074*size,rng.randi()%2==0)

static func garden(y,p,b,s):
	var m=H.new()
	var key="entry garden "+str(s)
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=1234+s
		# The masonry cap ends at y=.6145. Use warm limestone lips so midday sun never clips on OpenGL.
		m.box(Z*.018+U*.011,Vector3(1.70,.022,.684),"483424",C.SOIL)
		for k in [-1,1]:
			m.box(X*k*.875+Z*.018+U*.032,Vector3(.05,.064,.684),"bfb29b",C.CONCRETE,0.,I,.005)
			m.box(Z*(k*.367+.018)+U*.032,Vector3(1.8,.064,.05),"bfb29b",C.CONCRETE,0.,I,.005)
		Plants.bed(m,rng,s,1.59,.66,false,U*.022+Z*.018)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

static func window_box(y,p,b,s):
	var m=H.new()
	var key="sill "+str(s)
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=429+s
		m.box(-U*.136,Vector3(3.21,.224,.414),"60432e",C.VENEER,0.,I,.008)
		m.box(-U*.13+Z*.218,Vector3(3.21,.212,.022),"21665e" if s<0 else OXIDE,C.LACQUER,0.,I,.005)
		m.box(-U*.26,Vector3(3.28,.024,.47),"ded2ba",C.LACQUER,0.,I,.005)
		m.box(-U*.012,Vector3(3.12,.024,.34),"453123",C.SOIL)
		for k in [-1,1]:
			m.box(X*k*1.6,Vector3(.08,.048,.34),"ded2ba",C.LACQUER,0.,I,.005)
			m.box(Z*k*.203,Vector3(3.28,.048,.066),"ded2ba",C.LACQUER,0.,I,.005)
		for j in [-1,0,1]:
			var foot=X*1.35*j
			m.rod(foot-U*.43-Z*.256,foot-U*.272+Z*.21,.018,IRON,H.STEEL,6)
			m.box(foot-U*.13+Z*.239,Vector3(.048,.212,.02),BRASS,H.BRASS,.005)
		Plants.bed(m,rng,s,3.04,.34,true)
		Detail.smooth(m)
	mount(y,m,key,p,b,true,true)

static func hedge(y,p,b,width,depth):
	var m=H.new()
	var key="privet %s/%s" % [width,depth]
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=193+int(width*100)
		var hedge_cols=["304d28","3d5d2d","486a33","537438","36552b","5e7d3d"]
		var fresh_tips=["668342","718c48"]
		# Compact flat-hugging 5-leaf boxwood rosettes (40 tris each, Godot +Z = outward normal).
		# Packed cleanly over walls, vertical corners & top rim; all verts stay strictly above y=0.145 curb!
		for k in 4:
			var side=Basis(U,k*PI*.5)
			var span=width if k%2==0 else depth
			var edge=depth if k%2==0 else width
			var cols_n=maxi(6,int(span*4.8))
			var rows_n=4
			for ix in cols_n:
				for iy in rows_n:
					var u_s=(float(ix)+rng.randf_range(.12,.88))/float(cols_n)-.5
					var h=lerpf(.28,1.24,(float(iy)+rng.randf_range(.12,.88))/float(rows_n))
					var root=side.z*(edge*.5-.005)+side.x*(u_s*span*.97)+U*h
					var rot=side*Basis(Z,rng.randf()*TAU)*Basis(X,rng.randf_range(-.26,.26))*Basis(U,rng.randf_range(-.26,.26))
					var sc=rng.randf_range(.95,1.42)
					var col=fresh_tips[(ix+iy)%2] if (iy==rows_n-1 and (ix+iy)%3==0) else hedge_cols[rng.randi()%6]
					FloraMesh.hedge_sprig(m,root,rot,Vector3(sc,sc,sc),col)
			# Soft rounded boxwood rosettes straddling the 90-degree top rim edge (+45 deg outward-up)!
			var rim_n=maxi(6,int(span*5.2))
			for ix in rim_n:
				var u_s=(float(ix)+rng.randf_range(.15,.85))/float(rim_n)-.5
				var root=side.z*(edge*.5-.01)+side.x*(u_s*span*.97)+U*rng.randf_range(1.28,1.34)
				var rot=side*Basis(X,-PI*.26)*Basis(Z,rng.randf()*TAU)*Basis(X,rng.randf_range(-.18,.18))
				var sc=rng.randf_range(1.05,1.46)
				var col=fresh_tips[ix%2] if ix%2==0 else hedge_cols[rng.randi()%6]
				FloraMesh.hedge_sprig(m,root,rot,Vector3(sc,sc,sc),col)
		# Soften all 4 vertical 90-degree box corners with outward-diagonal rosettes!
		for cx in [-1,1]:
			for cz in [-1,1]:
				var cdir=Vector3(cx,0,cz).normalized()
				var cbasis=Basis(U,atan2(cdir.x,cdir.z))
				for ci in 6:
					var h=lerpf(.28,1.28,float(ci)/5.0)+rng.randf_range(-.03,.03)
					var cpos=Vector3(cx*(width*.5-.015),h,cz*(depth*.5-.015))
					var rot=cbasis*Basis(Z,rng.randf()*TAU)*Basis(X,rng.randf_range(-.2,.2))
					var sc=rng.randf_range(1.05,1.45)
					FloraMesh.hedge_sprig(m,cpos,rot,Vector3(sc,sc,sc),hedge_cols[(ci+cx+cz+4)%6])
		# Lush top crown sprigs covering the y=1.44 inset hedge crown & softening its perimeter rim!
		var cw=maxf(.2,width-.20)
		var cd=maxf(.2,depth-.20)
		for k in 4:
			var side=Basis(U,k*PI*.5)
			var cspan=cw if k%2==0 else cd
			var cedge=cd if k%2==0 else cw
			var crim_n=maxi(5,int(cspan*4.5))
			for ix in crim_n:
				var u_s=(float(ix)+rng.randf_range(.15,.85))/float(crim_n)-.5
				var root=side.z*(cedge*.5-.005)+side.x*(u_s*cspan*.96)+U*rng.randf_range(1.40,1.45)
				var rot=side*Basis(X,-PI*.28)*Basis(Z,rng.randf()*TAU)*Basis(X,rng.randf_range(-.18,.18))
				var sc=rng.randf_range(1.05,1.45)
				var col=fresh_tips[ix%2] if ix%2==0 else hedge_cols[rng.randi()%6]
				FloraMesh.hedge_sprig(m,root,rot,Vector3(sc,sc,sc),col)
		var top_n=maxi(22,int(cw*cd*20.0))
		for i in top_n:
			var root=Vector3(rng.randf_range(-cw,cw)*.47,rng.randf_range(1.43,1.46),rng.randf_range(-cd,cd)*.47)
			var rot=Basis(X,-PI*.5)*Basis(Z,rng.randf()*TAU)*Basis(X,rng.randf_range(-.22,.22))
			var sc=rng.randf_range(1.05,1.48)
			var col=fresh_tips[i%2] if i%3==0 else hedge_cols[rng.randi()%6]
			FloraMesh.hedge_sprig(m,root,rot,Vector3(sc,sc,sc),col)
		Detail.smooth(m)
	mount(y,m,key,p,b,true,true)

static func border(y,p,b,s):
	var m=H.new()
	var variant=abs(int(p.x*3.+p.z*2.))%4
	var key="dry border "+str(variant)+" "+str(s)
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=895+variant+s*41
		# Sculpted organic desert cobblestones, fleshy Mojave yuccas, arched grasses & blooms.
		for j in 14:
			var root=X*rng.randf_range(-1.38,1.38)+Z*rng.randf_range(-.18,.24)
			var r=rng.randf_range(.055,.142)
			var rot=Basis(U,rng.randf()*TAU)*Basis(X,rng.randf_range(-.15,.15))
			var sc=Vector3(r*rng.randf_range(.9,1.2),r*rng.randf_range(.65,1.05),r*rng.randf_range(.85,1.15))
			FloraMesh.border_rock(m,root,rot,sc,j%2==1,["9a785c","b79874","7e6650"][j%3])
		for j in 13:
			var root=X*rng.randf_range(-1.38,1.38)+Z*rng.randf_range(-.15,.18)
			if j<3:
				# Lush sculpted 3D desert yucca rosette (11 curved thick sword blades)
				var size=rng.randf_range(.42,.56)
				for i in 11:
					var az=i*2.3999+j*1.4
					var pitch=rng.randf_range(-.78,-.18) if i<7 else rng.randf_range(-1.18,-.72)
					var rot=Basis(U,az)*Basis(X,pitch)
					var sc=size*rng.randf_range(.84,1.14)
					var tint=["4e7b64","6e915c","658958","476b51"][i%4]
					FloraMesh.yucca_blade(m,root+U*.02,rot,Vector3(sc*.9,sc,sc),tint)
			else:
				# Arched ornamental desert grass tufts using Blender LEAF_ARCH
				var size=rng.randf_range(.20,.34)
				for i in 5:
					var az=i*TAU/5.+j*1.7+rng.randf_range(-.3,.3)
					var dir=Vector3(cos(az),0,sin(az))*size*rng.randf_range(.85,1.25)
					var tint=["618246","708f4e","647e43","8f9c56"][i%4]
					Plants.leaf_arch(m,root,dir,size*.12,size*rng.randf_range(.75,1.15),tint)
			if j%3==0: blossom(m,root,rng,"d66832" if s<0 else "d4a442",.85)
		Detail.smooth(m)
	mount(y,m,key,p,b,true,true)

static func utility(y,p,b,bin_only):
	var m=H.new()
	var key="dustbin" if bin_only else "garden tap"
	if not H.cache.has(key):
		if bin_only:
			# Pressed galvanised bin with rolled rims, flutes and a raised lid handle (Variant C brushed zinc).
			var base=Z*.366+U*.036
			var zinc="97a2a4"
			var zinc_hi="b0babc"
			m.turned(base,H.VERTICAL,[[.76,.324],[.716,.32],[.062,.282],[.0,.276]],zinc,H.STEEL,24)
			for j in 20:
				var d=Basis(U,j*TAU/20.).z
				m.rod(base+d*.285+U*.124,base+d*.32+U*.658,.014,zinc_hi,H.STEEL,6)
			for h in [.036,.106,.67,.734]:
				var r=.301+h*.055
				m.ring(base+U*h,r,r-.025,.024,zinc_hi,H.STEEL,H.VERTICAL,24)
			m.turned(base,H.VERTICAL,[[.879,.14],[.858,.26],[.803,.36],[.755,.36]],zinc_hi,H.STEEL,24)
			m.box(base+U*.957,Vector3(.228,.03,.044),IRON,H.STEEL,.012)
			for k in [-1,1]:
				m.rod(base+X*.099*k+U*.87,base+X*.099*k+U*.953,.019,IRON,H.STEEL)
				m.ring(base+X*.337*k+U*.522,.084,.063,.029,IRON,H.STEEL,H.SIDE,12)
		else:
			var reel=U*1.12+Z*.181
			m.box(U*1.25,Vector3(.258,.451,.065),IRON,C.LACQUER,.033)
			m.cyl(reel,.268,.323,"5a706e",C.LACQUER,I,22)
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
		Detail.smooth(m)
	mount(y,m,key,p,b,true,true)

static func streetlamp(y,p,b,cast_sh=true):
	# Blender 4.5 sculpted 1957 Cobra-Head streetlamp (galvanized arm, aluminum hood, prismatic lens).
	var key="cobra streetlamp"
	var m=H.new()
	if not H.cache.has(key):
		Plants.add_mesh(m,Vector3.ZERO,I,Vector3.ONE,StreetObj.COBRA_ARM_XYZ,StreetObj.COBRA_ARM_TRIS,"8d999b",H.STEEL)
		Plants.add_mesh(m,Vector3.ZERO,I,Vector3.ONE,StreetObj.COBRA_HOOD_XYZ,StreetObj.COBRA_HOOD_TRIS,"adb8ba",H.STEEL)
		Plants.add_mesh(m,Vector3.ZERO,I,Vector3.ONE,StreetObj.COBRA_LENS_XYZ,StreetObj.COBRA_LENS_TRIS,"ffe3a4",H.LIGHT)
		Detail.smooth(m)
	var node=m.attach(y,key,false)
	node.material_override=C.exterior_material()
	node.transform=Transform3D(b,p)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func marquee(y,p,b):
	var m=H.new()
	var key="turnaround marquee"
	if not H.cache.has(key):
		var rng=RandomNumberGenerator.new()
		rng.seed=1957
		# Full Variant C marquee structure: enamel housing, brushed chrome frame, satin teal face & sculpted bulbs.
		m.box(U*2.99,Vector3(4.79,2.104,.199),IRON,C.LACQUER,.18,I,.028)
		m.box(U*2.99,Vector3(4.731,2.048,.218),ALLOY,H.CHROME,.14,I,.026)
		m.box(U*2.99,Vector3(4.584,1.941,.226),"b34a2d",H.ENAMEL,.085)
		m.box(U*2.99,Vector3(4.42,1.82,.242),IVORY,C.LACQUER,.065,I,.014)
		m.box(U*2.99,Vector3(4.24,1.66,.264),"1a635c",C.LACQUER,.045,I,.010)
		m.box(Vector3(0,2.74,.14),Vector3(4.12,.061,.038),"ffb636",H.LIGHT,.012)
		for bi in 12:
			var bx=-1.98+bi*(3.96/11.)
			for by in [2.14,3.84]:
				var bp=Vector3(bx,by,.134)
				Plants.add_mesh(m,bp,I,Vector3.ONE,StreetObj.MARQUEE_SOCKET_XYZ,StreetObj.MARQUEE_SOCKET_TRIS,ALLOY,H.CHROME)
				Plants.add_mesh(m,bp,I,Vector3.ONE,StreetObj.MARQUEE_BULB_XYZ,StreetObj.MARQUEE_BULB_TRIS,"ffde8a",H.LIGHT)
		for k in [-1,1]:
			var foot=X*1.24*k
			m.box(foot+U*1.76,Vector3(.17,3.52,.17),IVORY,C.LACQUER,.016,I,.012)
			m.turned(foot,H.VERTICAL,[[.68,.125],[.59,.138],[.25,.138],[.18,.205],[.08,.22],[.06,.27],[.0,.27]],"1e716a",H.ENAMEL,14)
			for h in [.25,.53,.63,1.85,1.96]:
				m.cyl(foot+U*h,.15,.046,ALLOY,H.CHROME,H.VERTICAL,16,.009)
			m.rod(foot+U*1.32,foot+X*.76*k+U*1.99,.048,ALLOY,H.CHROME)
			for j in 3:
				var length=.65-.16*j
				m.box(Vector3(k*(2.19+length*.5),2.85-j*.134,.058),Vector3(length,.065,.097),BRASS,H.BRASS,.029,I,.011)
			m.turned(foot,H.VERTICAL,[[.114,.562],[.093,.575],[.0,.523]],"b5a892",C.CONCRETE,16)
			m.cyl(foot+U*.117,.528,.014,"4a3524",C.SOIL,H.VERTICAL,16)
			for j in 14:
				var a=Basis(U,2.4*j)
				var root=foot+a.z*.19+U*.118
				Plants.leaf_arch(m,root,a.z*rng.randf_range(.20,.30),.056,rng.randf_range(.16,.28),FOLIAGE[j%6])
				if j%2==0: blossom(m,root+a.z*.16,rng,"d65a30" if j%4 else "e2b238",1.08)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

static func transformer(y,p,b):
	var key="pole fittings"
	var m=H.new()
	if not H.cache.has(key):
		for h in [.28,1.66,4.2,6.42,6.83,7.68,8.52,9.91]:
			m.cyl(U*h,.153,.071,IRON,H.STEEL,H.VERTICAL,16,.01)
		var pot=Vector3(0,7.35,.482)
		m.turned(pot,H.VERTICAL,[[.571,.269],[.53,.357],[.465,.372],[.42,.321],[-.486,.321],[-.492,.347],[-.541,.347]],"778a8b",H.STEEL,22)
		for h in [-.42,.32]:
			m.ring(pot+U*h,.347,.31,.043,ALLOY,H.STEEL,H.VERTICAL,22)
			m.box(U*(7.35+h)+Z*.153,Vector3(.34,.084,.269),IRON,H.STEEL)
		m.box(pot+Z*.325,Vector3(.214,.184,.023),"dfac37",H.ENAMEL,.01)
		m.box(pot+Z*.344,Vector3(.079,.079,.016),IRON,H.STEEL,.005,Basis(Z,.785))
		m.rod(X*.143+U*.11,X*.143+U*6.92,.025,ALLOY,H.STEEL,8)
		m.box(X*.144+U*1.48,Vector3(.196,.321,.248),"7f8c8c",H.STEEL,.019,I,.021)
		m.cyl(X*.144+U*1.52+Z*.125,.058,.018,"2c434f",H.GLASS,I,14)
		for k in [-1,1]:
			for h in [8.52,9.91]:
				m.rod(U*(h-.67),Z*1.06*k+U*h,.029,IRON,H.STEEL,6)
				# Blender-sculpted 3-shed glazed porcelain insulator bell (100% noise-free C.CERAMIC!).
				Plants.add_mesh(m,Z*1.47*k+U*(h+.08),I,Vector3.ONE,StreetObj.CERAMIC_BELL_XYZ,StreetObj.CERAMIC_BELL_TRIS,"4c6c6b",C.CERAMIC)
			var tap=pot+X*k*.18+U*.53
			Plants.add_mesh(m,tap-U*.08,I,Vector3(.62,.95,.62),StreetObj.CERAMIC_BELL_XYZ,StreetObj.CERAMIC_BELL_TRIS,"5e4b40",C.CERAMIC)
			m.rod(tap+U*.15,tap+U*.33+Z*.26,.018,IRON,H.RUBBER,6)
			m.rod(tap+U*.33+Z*.26,Z*1.47*k+U*8.78,.018,IRON,H.RUBBER,6)
		Detail.smooth(m)
	mount(y,m,key,p,b,false,true)

static func fire_crew(y):
	var key="station bays"
	var m=H.new()
	if not H.cache.has(key):
		m.box(U*3.79,Vector3(4.29,1.03,.168),IVORY,C.LACQUER,.125,I,.034)
		m.box(U*3.79+Z*.094,Vector3(4.175,.912,.054),"743325",H.ENAMEL,.106,I,.016)
		for k in [-1,1]:
			var center=X*5.35*k
			# Tracks, framed panes, hinges, lift handles and the bottom weather seal.
			m.box(center+U*.361,Vector3(5.43,.723,.112),OXIDE,C.LACQUER,.024)
			m.box(center+U*.097+Z*.136,Vector3(5.36,.157,.081),IRON,H.RUBBER,.014)
			m.box(center+U*3.45+Z*.12,Vector3(5.46,.12,.11),IVORY,C.LACQUER,0.,I,.007)
			m.box(center+U*3.525+Z*.14,Vector3(5.54,.028,.14),"647875",H.STEEL,0.,I,.004)
			for side in [-1,1]:
				m.box(center+X*side*2.653+U*1.819+Z*.109,Vector3(.083,3.54,.094),ALLOY,H.STEEL,.023)
			for j in 4:
				var at_x=center+X*(j*1.27-1.91)
				for side in [-1,1]:
					m.box(at_x+U*3.02+X*side*.559+Z*.158,Vector3(.048,.594,.069),IVORY,C.LACQUER,.008)
					m.box(at_x+U*(3.02+side*.272)+Z*.158,Vector3(1.142,.052,.069),IVORY,C.LACQUER,.008)
				if k<0:
					for h in [.92,1.49,2.06]:
						m.box(at_x+U*h+Z*.108,Vector3(1.14,.451,.055),OXIDE,C.LACQUER,.046,I,.017)
						m.box(at_x+U*h+Z*.143,Vector3(.966,.295,.042),"ac4833",C.LACQUER,.029,I,.016)
			if k<0:
				for hx in [-.58,.58]:
					Detail.pull(m,center+Vector3(hx,.58,.11),center+Vector3(hx+.26,.58,.11),.012,.045,8,BRASS,Z,H.BRASS)
			m.box(center+U*4.012+Z*.15,Vector3(1.811,.551,.088),IRON,C.LACQUER,.087,I,.026)
			# Brass hose racks inside, against the back wall on either side of the crate.
			var rack=center+U*1.72-Z*9.51
			m.box(rack,Vector3(1.59,1.59,.369),OXIDE,H.ENAMEL,.158,I,.033)
			m.cyl(rack+Z*.208,.697,.103,IRON,H.STEEL,I,28)
			for j in 7: m.ring(rack+Z*.317,.613-j*.072,.551-j*.072,.174,"c8aa77",H.CLOTH,I,32)
			m.cyl(rack+Z*.349,.145,.176,BRASS,H.BRASS,I,14,.021)
			for j in 4:
				var arm=Basis(Z,PI*.25+j*PI*.5).x
				m.rod(rack+Z*.437+arm*.093,rack+Z*.437+arm*.641,.027,ALLOY,H.CHROME,8)
		Detail.smooth(m)
	mount(y,m,key,Vector3(0,0,-15.835),I,false,true)
	for k in [-1,1]:
		y.signboard(Vector3(k*5.35,4.012,-15.626),Z,"ENGINE  1" if k<0 else "ENGINE  2",1.28)

static func curb(m,p,b,length,chipped):
	m.box(p,Vector3(length-.016,.118,.251),"b7ac98",C.CONCRETE,.019,b,.012,2)
	if not chipped:
		m.box(p+U*.06,Vector3(length-.034,.012,.219),"a64b38",H.PAINT,0.,b)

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
				m.box(p,Vector3(.648,.027,1.258),"3a4347",H.STEEL,.009)
				for j in range(-6,7):
					m.box(p+Z*j*.091+U*.024,Vector3(.542,.033,.038),"6a7274",H.STEEL,.012)
				m.box(p+U*.025,Vector3(.046,.036,1.157),"899294",H.STEEL,.009)
		for p in [Vector3(-3.14,.011,7.88),Vector3(2.15,.011,20.87),Vector3(-.25,.011,-10.07)]:
			m.cyl(p,.551,.027,"3a4347",H.STEEL,H.VERTICAL,40)
			for radius in [.528,.454,.249]:
				m.ring(p+U*.017,radius,radius-.023,.019,"6a7274",H.STEEL,H.VERTICAL,40)
			for j in 24:
				var b=Basis(U,j*TAU/24.)
				m.box(p+b.z*.344+U*.014,Vector3(.038,.021,.147),"5b6466",H.STEEL,.009,b)
			for j in range(-2,3):
				m.box(p+X*j*.064+U*.014,Vector3(.026,.023,.276),"677173",H.STEEL,.009)
	mount(y,m,key,Vector3.ZERO,I,false,true)
