extends RefCounted

# Build one cached furnishing mesh in each house's local coordinate system.
const H=preload("res://workshop.gd")
const C=preload("res://material_library.gd")
const Plants=preload("res://house_plants.gd")
const CRT=preload("res://house_crt.gd")
const TV=Vector3(21.59,0,-1.15)
const SCREEN_CENTRE=TV+Vector3(-.245,.849,.598)
const FLOOR=.039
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
static var art_mats={}

static func _art_mat(id:String) -> StandardMaterial3D:
	if art_mats.has(id): return art_mats[id]
	var w=256
	var h=256
	if id.begins_with("sofa_"):
		w=384; h=128
	elif id.begins_with("poster_"):
		w=192; h=256
	elif id.begins_with("vinyl_"):
		w=160; h=160
	elif id.begins_with("trip_"):
		w=144; h=192
	var img=Image.create_empty(w,h,false,Image.FORMAT_RGB8)
	var is_mint=id.ends_with("mint")
	for py in h:
		var v=float(py)/float(h-1)
		for px in w:
			var u=float(px)/float(w-1)
			# Subtle woven canvas linen micro-grain.
			var grain=((sin(px*1.7+py*.3)*cos(py*1.9-px*.2))*.5+.5)*.045
			var col=Color("f0e4cc")
			if id.begins_with("sofa_"):
				# Stylized 1950s Southwestern Mid-Century Canyon Sunset panorama.
				var sky_t=Color("1c5460") if is_mint else Color("33233a")
				var sky_m=Color("58a49c") if is_mint else Color("c85432")
				var sky_b=Color("f2c678") if is_mint else Color("f3be6a")
				col=sky_t.lerp(sky_m,clampf(v*1.8,0.,1.)).lerp(sky_b,smoothstep(.35,.82,v))
				# Off-center glowing retro desert sun + delicate starburst rays.
				var sx=.62 if is_mint else .38
				var sy=.36
				var dx=(u-sx)*3.0
				var dy=v-sy
				var sr=sqrt(dx*dx+dy*dy)
				var ang=atan2(dy,dx)
				if sr<.21: col=Color("fff0c2") if sr<.13 else Color("f3a342")
				elif sr<.65:
					var ray=pow(maxf(0.,cos(ang*12.)),10.)*(1.-smoothstep(.20,.62,sr))
					col=col.lerp(Color("ffdf96"),ray*.32)
				# Distant canyon ridge & flat-topped mesas.
				var far_y=.55+.06*sin(u*11.+.4)+.03*cos(u*25.)
				if v>far_y: col=Color("3b636b") if is_mint else Color("6e343c")
				var mid_y=.66+clampf(.07*sin(u*8.5-1.1),-.045,.045)+.02*sin(u*19.)
				if v>mid_y: col=Color("225352") if is_mint else Color("983e2b")
				var fg_y=.79+.05*sin(u*6.2+2.1)+.02*cos(u*16.)
				if v>fg_y: col=Color("152830") if is_mint else Color("2a1a1f")
				# Stylized saguaro silhouette on the opposite side of the sun.
				var cx=.22 if is_mint else .78
				if absf(u-cx)<.009 and v>.56 and v<.84: col=Color("111c22")
				if absf(u-(cx-.022))<.006 and v>.64 and v<.72: col=Color("111c22")
				if absf(u-(cx+.022))<.006 and v>.61 and v<.70: col=Color("111c22")
				if absf(v-.715)<.012 and u>cx-.025 and u<cx+.025: col=Color("111c22")
				# Mid-century sweeping atomic orbit arc across sky.
				var orb=absf(sqrt(pow((u-sx)*2.3,2.)+pow((v-sy)*1.1,2.))-.34)
				if orb<.010: col=col.lerp(Color("f5dfa2"),.72)
			elif id.begins_with("poster_"):
				# Vintage 1950s WPA Nevada Test-Range travel poster with crisp paper mat.
				if u<.06 or u>.94 or v<.05 or v>.95:
					col=Color("f3ead4")
				elif v>.81:
					col=Color("1b2a34") if is_mint else Color("2a2024")
					# Graphic vintage title bars in footer.
					if v>.855 and v<.885 and u>.16 and u<.84 and int(u*28)%3!=0: col=Color("f2d084")
					elif v>.905 and v<.922 and u>.28 and u<.72: col=Color("85cfc4") if is_mint else Color("e07b42")
				else:
					var sky=Color("1e4d5c").lerp(Color("e69d4c"),smoothstep(.08,.62,v)) if is_mint else Color("2a2844").lerp(Color("d95932"),smoothstep(.08,.60,v))
					col=sky
					var dsun=Vector2((u-.5)*1.0,(v-.32)*1.33).length()
					if dsun<.20: col=Color("ffe5a0") if dsun<.14 else Color("f08a38")
					var mesa1=.52+clampf(.07*sin(u*9.5+.8),-.05,.05)
					if v>mesa1: col=Color("8b4231") if is_mint else Color("5e2836")
					var mesa2=.64+.045*sin(u*14.-1.2)
					if v>mesa2: col=Color("224b4d") if is_mint else Color("8e3b28")
					# Winding highway vanishing toward horizon.
					var road_c=.5+.12*sin((v-.52)*9.)
					var road_w=lerpf(.012,.14,clampf((v-.56)/.25,0.,1.))
					if v>.58 and absf(u-road_c)<road_w:
						col=Color("242b30")
						if absf(u-road_c)<.006 and int(v*42)%2==0: col=Color("f0c050")
			elif id.begins_with("vinyl_"):
				var idx_v=int(id.get_slice("_",1))
				if idx_v==0:
					# Blue Note style modernist jazz album jacket.
					col=Color("13293d")
					if u+v*0.45>0.72 and u+v*0.45<1.08: col=Color("2b8a82")
					if absf(u-.32)<.18 and absf(v-.56)<.26: col=Color("e9dcc0")
					if Vector2(u-.62,v-.42).length()<.20: col=Color("d95d32")
					if v<.16 and u>.12 and u<.88:
						col=Color("e9dcc0") if (v>.07 and v<.11 and int(u*22)%4!=0) else col
				elif idx_v==1:
					# Atomic Lounge 1950s sunburst LP cover.
					var dx=u-.46; var dy=v-.52
					var ang=atan2(dy,dx); var r=sqrt(dx*dx+dy*dy)
					col=Color("c64628") if int(floor((ang+PI)*16./TAU))%2==0 else Color("eab04c")
					if r<.22: col=Color("1b242c")
					if r<.13: col=Color("f4e7c8")
					if v>.82 and u>.10 and u<.90: col=Color("1b242c")
				else:
					# Mojave Midnight desert-noir LP cover.
					col=Color("1a2638").lerp(Color("45687a"),v)
					if Vector2(u-.72,v-.28).length()<.16 and Vector2(u-.78,v-.24).length()>.13: col=Color("f5e6ba")
					if v>.56+.05*sin(u*11.): col=Color("8c3e2c")
					if v>.72+.04*cos(u*9.): col=Color("151d24")
					if v<.14 and u>.10 and u<.62 and v>.07: col=Color("e6b152")
				# Subtle vintage cardboard sleeve border & ring wear.
				var rw=absf(Vector2(u-.5,v-.5).length()-.43)
				if rw<.016: col=col.lerp(Color("efe5cf"),.16)
				if u<.03 or u>.97 or v<.03 or v>.97: col=col.darkened(.18)
			elif id.begins_with("trip_"):
				# Seamless 3-panel panoramic mid-century desert/geometric triptych.
				var panel=int(id.get_slice("_",1))
				var pu=(float(panel)+u)/3.0
				var c_top=Color("1b525e") if is_mint else Color("3c2438")
				var c_bot=Color("efc882") if is_mint else Color("e59656")
				col=c_top.lerp(c_bot,smoothstep(.05,.72,v))
				var sun_d=Vector2((pu-.5)*2.1,v-.34).length()
				if sun_d<.22: col=Color("ffdf96") if sun_d<.15 else Color("d95830")
				var hill1=.54+.08*sin(pu*7.2+.6)
				var hill2=.68+.06*cos(pu*9.4-1.2)
				var hill3=.80+.05*sin(pu*11.5+.2)
				if v>hill1: col=Color("3e7a78") if is_mint else Color("9e4230")
				if v>hill2: col=Color("225052") if is_mint else Color("692b30")
				if v>hill3: col=Color("172832") if is_mint else Color("281b22")
				if u<.04 or u>.96 or v<.03 or v>.97: col=Color("f3e9d2")
			col=Color(clampf(col.r+grain-.02,0.,1.),clampf(col.g+grain-.02,0.,1.),clampf(col.b+grain-.02,0.,1.))
			img.set_pixel(px,py,col)
	var tex=ImageTexture.create_from_image(img)
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=tex
	mat.roughness=0.72
	mat.metallic=0.0
	art_mats[id]=mat
	return mat

static func add_art(parent,pos,rot,size,id):
	var mi=MeshInstance3D.new()
	var q=QuadMesh.new()
	q.size=size
	q.material=_art_mat(id)
	mi.mesh=q
	mi.position=pos
	mi.basis=rot
	mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

const Detail=preload("res://kitchen_detail.gd")
var detail=0

func kitchen_mesh(side,level):
	var key="kitchen C "+str(side)+[""," B"," C"][level]
	if not H.cache.has(key):
		detail=level
		mint=side<0
		accent="18706b" if mint else "943e2a"
		contrast="e5993a" if mint else "295267"
		var furniture=m
		m=H.new()
		kitchen()
		if level>0: Detail.smooth(m)
		m.finish_mesh(key)
		m=furniture
	return H.cache[key]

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
		upstairs()
		fixtures()
		decor()
		trim()
		Detail.smooth(m)
	var node=m.attach(y,key)
	node.material_override=C.material()
	node.basis=y.frame(s)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end=54.0
	node.visibility_range_end_margin=4.0
	# Keep kitchen geometry swappable under the same transform and LOD.
	var args=OS.get_cmdline_user_args()
	var level=0 if args.has("--kitchen-a") else (1 if args.has("--kitchen-b") else 2)
	if level==2: Detail.apply_aa(y.get_viewport(),level,RenderingServer.get_current_rendering_method()=="gl_compatibility",y)
	var room=MeshInstance3D.new()
	room.mesh=kitchen_mesh(s,level)
	room.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.set_meta("kitchen_side",s)
	node.add_child(room)
	room.material_override=C.material()
	room.visibility_range_end=node.visibility_range_end
	room.visibility_range_end_margin=node.visibility_range_end_margin
	# Mount high-resolution procedural mid-century canvases, posters & LP album jackets inside the frames!
	var tag="mint" if mint else "sun"
	add_art(node,Vector3(23.,2.15,4.748),Basis(U,PI),Vector2(3.70,1.06),"sofa_"+tag)
	add_art(node,Vector3(24.34,5.20,5.202),I,Vector2(1.06,1.40),"poster_"+tag)
	for j in 3:
		add_art(node,Vector3(26.19+j*1.428,5.223,8.276),I,Vector2(1.14,1.49),"trip_%d_%s"%[j,tag])
	if mint:
		for i in 3:
			add_art(node,Vector3(21.6+(i-1)*1.072,5.821,5.214),I,Vector2(.94,.94),"vinyl_%d"%i)
	# Match the usable space to the furniture without filling in the aisles.
	for a in [[23.,.711,4.09,4.32,1.39,1.24],[21.59,.66,-1.15,2.48,1.32,1.05],[25.02,1.29,-1.56,2.67,2.58,.59],[19.95,.87,4.18,.58,1.74,.57],[37.05,1.15,-1.175,1.39,2.3,1.27]]:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=Vector3(a[3],a[4],a[5])
		col.transform=Transform3D(node.basis,y.at(s,a[0],a[2],a[1]))
		y.solid_body.add_child(col)
	y.light(y.at(s,19.95,4.18,1.71),"ffb256",.75,2.6)
	y.signboard(y.at(s,36.803,-.451,2.14),node.basis.z,"Glacier",.492,IVORY,"script")
	y.signboard(y.at(s,37.217,-.468,1.297),node.basis.z,"TEST  06",.238,INK,"mono")
	CRT.install(node,SCREEN_CENTRE,mint)

func leg(top,splay):
	# A horizontal cut at both ends keeps the ferrules flat on the floor.
	var bottom=Vector3(top.x+splay,FLOOR,top.z)
	var joint=bottom.lerp(top,.31)
	var a=m.circle(bottom,V,.033,10)
	var b=m.circle(joint,V,.04,10)
	var c=m.circle(top,V,.054,10)
	m.ink(WOOD,H.WOOD)
	m.bridge(c,b)
	m.ink(GOLD,H.BRASS)
	m.bridge(b,a)
	a.reverse()
	m.face(a,-U)

# Store a continuous pair of cushion coordinates in the spare colour alpha
# and a reserved UV.y range. Use the broad face, even through the bevel.
func upholster(p,size,color,kind,r,b,bevel,n=4):
	var first=m.verts.size()
	m.box(p,size,color,kind,r,b,bevel,n)
	var thin=size.min_axis_index()
	var inv=b.transposed()
	for i in range(first,m.verts.size()):
		var q=(inv*(m.verts[i]-p))/size
		var u=q.z if thin==0 else q.x
		var v=q.z if thin==1 else q.y
		m.colors[i].a=clampf(u+.5,0.,1.)
		m.tags[i].y=2.+clampf(v+.5,0.,1.)

func seating():
	var p=Vector3(23.,0,4.09)
	var cloth="48877c" if mint else "b86043"
	m.box(p+U*.315,Vector3(4.21,.226,1.195),WOOD,H.WOOD,.06,I,.029)
	m.box(p+U*.342-Z*.601,Vector3(4.09,.014,.007),"be895a",H.WOOD)
	upholster(p+U*.924+Z*.539,Vector3(4.19,.992,.136),accent,H.CLOTH,.066,I,.038)
	for k in [-1,1]:
		for t in [-1,1]:
			leg(p+X*k*1.854+Z*t*.46+U*.202,k*.068)
		var arm=p+X*k*1.966-Z*.065
		upholster(arm+U*.723,Vector3(.314,.59,1.07),accent,H.CLOTH,.098,I,.063,6)
		m.box(arm+U*1.054,Vector3(.325,.072,1.07),WOOD,H.WOOD,.033,I,.016)
	var recline=Basis(X,.117)
	for i in [-1,0,1]:
		var a=p+X*1.19*i
		upholster(a+U*.562-Z*.131,Vector3(1.17,.268,.929),cloth,H.CLOTH,.10,I,.05,6)
		for y in [.495,.625]:
			m.rod(a+U*y-Z*.599-X*.499,a+U*y-Z*.599+X*.499,.006,accent,H.CLOTH,6)
		var back=a+U*(.696+.39*recline.y.y-.0805*recline.z.y)+Z*.263
		upholster(back,Vector3(1.17,.78,.285),cloth,H.CLOTH,.125,recline,.062,6)
		for x in [-.315,0.,.315]:
			for y in [-.139,.139]:
				m.cyl(back+recline*Vector3(x,y,-.149),.021,.013,accent,H.CLOTH,recline,10,.003)
	for k in [-1,1]:
		var b=Basis(Z,-k*.14)*Basis(X,.21)
		var a=p+X*1.389*k-Z*.078
		var first=m.verts.size()
		upholster(a,Vector3(.53,.52,.205),contrast if k<0 else IVORY,H.CLOTH,.121,b,.071,6)
		# Sit the curved corner, rather than its enclosing box, on the cushion.
		var bottom=0.
		for j in range(first,m.verts.size()): bottom=minf(bottom,m.verts[j].y)
		var lift=U*(.696-bottom)
		for j in range(first,m.verts.size()): m.verts[j]+=lift
		for j in 3:
			var width=.235-.074*j
			m.box(a+lift-b.z*(.1035+.002*j),Vector3(width,width,.002),[accent,IVORY,contrast][j],H.CLOTH,.012,b*Basis(Z,PI/4.),0.,2)
	side_table()
	# Successive woven borders meet at their surfaces.
	var rug=Vector3(22.76,FLOOR+.0015,1.71)
	for i in 4:
		m.box(rug+U*.003*i,Vector3(5.58-i*.204,.003,3.01-i*.204),[accent,IVORY,contrast,accent][i],H.CLOTH)
	for i in range(-2,3):
		for j in 3:
			var size=.642-.18*j
			m.box(rug+X*.911*i+U*(.012+j*.003),Vector3(size,.003,size),[IVORY,accent,contrast][j],H.CLOTH,0.,Basis(U,PI/4.))

func side_table():
	var base=Vector3(19.95,0,4.18)
	m.turned(base,V,[[.103,.082],[.092,.194],[.071,.256],[FLOOR,.256]],DARK,H.WOOD)
	m.turned(base,V,[[.588,.098],[.546,.033],[.13,.033],[.103,.059]],GOLD,H.BRASS)
	m.cyl(base+U*.61,.334,.044,WOOD,H.WOOD,V,32,.008)
	m.ring(base+U*.61,.34,.334,.021,GOLD,H.BRASS,V)
	m.rod(base+U*.632,base+U*1.755,.024,GOLD,H.BRASS)
	m.turned(base,V,[[2.08,.24],[1.582,.396],[1.582,.386],[2.08,.23]],"f6cd91",H.CLOTH,32,true)
	for a in [1.573,2.089]:
		var r=.399 if a<2 else .243
		m.ring(base+U*a,r,r-.017,.018,GOLD,H.BRASS,V)
	m.cyl(base+U*1.795,.071,.08,IVORY,H.LIGHT,V,16,.016)
	for i in 3:
		var dir=Basis(U,i*TAU/3.).x
		m.rod(base+U*1.79+dir*.071,base+U*2.087+dir*.232,.005,GOLD,H.BRASS,6)
	# Bakelite telephone with inset finger holes on the ivory dial.
	var ph=base+Vector3(.135,.632,-.134)
	var b=Basis(U,-.28)
	m.box(ph+U*.038,Vector3(.172,.076,.164),INK,C.BAKELITE,.022,b,.013,6)
	var dial=ph+b*Vector3(0,.08,-.021)
	m.cyl(dial,.047,.008,IVORY,H.ENAMEL,V,24)
	m.cyl(dial+U*.005,.021,.002,GOLD,H.BRASS,V,16)
	for i in 10:
		m.cyl(dial+U*.005+Basis(U,i*.54).x*.034,.006,.002,INK,H.RUBBER,V,8)
	var grip=ph+b*Vector3(0,.123,.048)
	var handset=[]
	for i in range(-4,5):
		handset.append(grip+b.x*(.069*i/4.)+U*(.019*(1.-i*i/16.)))
	Detail.tube(m,handset,.014,14,INK,C.BAKELITE,b.z,false)
	for k in [-1,1]:
		var end=grip+b.x*(k*.069)
		m.cyl(end-U*.037,.017,.02,GOLD,H.BRASS,V,10)
		m.cyl(end-U*.006,.031,.042,INK,C.BAKELITE,V,18,.006)
	var mug=base+Vector3(-.16,.632,-.12)
	m.turned(mug,V,[[.095,.043],[.085,.044],[0.,.036],[0.,.031],[.095,.037]],contrast,C.CERAMIC,24,true)
	m.cyl(mug+U*.079,.036,.006,DARK,H.ENAMEL,V,18)
	m.ring(mug+X*.058+U*.05,.026,.016,.012,contrast,C.CERAMIC,H.FRONT,20)

func television():
	# Walnut cabinet on turned feet. The bezel is open through to the glass.
	var p=TV
	m.box(p+U*.832,Vector3(2.48,1.198,1.06),WOOD,C.VENEER,.102,I,.038,7)
	m.box(p+U*.846+Z*.543,Vector3(2.327,1.067,.026),DARK,C.VENEER,.07,I,.008,6)
	var face=SCREEN_CENTRE
	var last
	for strip in [[.859,.487,.208,-.042,WOOD,H.WOOD],[.852,.48,.201,-.009,GOLD,H.BRASS],[.821,.449,.185,.002,GOLD,H.BRASS],[.803,.436,.171,.002,INK,H.RUBBER],[.776,.411,.157,0.,INK,H.RUBBER]]:
		var rim=m.corners(face+Z*strip[3],strip[0],strip[1],strip[2],I,8)
		if last!=null:
			m.ink(strip[4],strip[5])
			m.bridge(rim,last)
		last=rim
	for k in [-1,1]:
		for t in [-1,1]:
			leg(p+Vector3(k*.992,.233,t*.349),k*.063)
		var pin=p+U*1.488+X*k*.032
		var tip=p+U*2.087+X*k*.647
		m.rod(pin,tip,.012,STEEL,H.CHROME,8)
		m.cyl(tip,.021,.029,STEEL,H.CHROME,V,10)
	var controls=p+X*.866+Z*.556
	m.box(controls+U*.845+Z*.012,Vector3(.485,.922,.024),"47332a",H.WOOD,.019,I,.006)
	m.box(controls+U*.693+Z*.03,Vector3(.419,.494,.012),"201b18",H.CLOTH)
	for i in 12:
		m.box(controls+U*(.469+.04*i)+Z*.042,Vector3(.405,.014,.012),"ad8159",H.WOOD,0.,I,.003)
	for k in [-1,1]:
		var knob=controls+X*k*.114+U*1.135
		m.cyl(knob+Z*.039,.087,.03,GOLD,H.BRASS,I,28,.005)
		m.cyl(knob+Z*.07,.069,.032,INK,C.BAKELITE,I,24,.006)
		m.rod(knob+Z*.089,knob+Z*.089+U*.054+X*k*.018,.006,IVORY,H.ENAMEL,6)
		for j in range(-4,5):
			var dir=Basis(Z,j*.47).y
			m.rod(knob+dir*.093+Z*.027,knob+dir*.105+Z*.027,.003,IVORY,H.PAINT,5)
	m.cyl(controls+U*.995+Z*.03,.016,.012,"b35925",H.LIGHT,I,10)
	m.turned(p,V,[[1.49,.051],[1.468,.095],[1.431,.11]],INK,H.ENAMEL,14)
	Plants.pot(m,p+Vector3(.913,1.431,.171),"a95d39")
	photo(p+Vector3(.49,1.431,-.201),-.28)

func photo(base,angle):
	var b=Basis(U,angle)*Basis(X,-.14)
	var centre=base+U*(.108*cos(.14)+.012*sin(.14))
	m.box(centre,Vector3(.172,.216,.024),WOOD,H.WOOD,.006,b,.003,1)
	m.box(centre+b.z*.015,Vector3(.139,.18,.006),IVORY,H.PAINT,0.,b)
	m.box(centre+b.z*.02,Vector3(.114,.129,.004),"647f81",H.PAINT,0.,b)
	m.cyl(centre+b.z*.024+b.y*.027-b.x*.018,.023,.004,GOLD,H.PAINT,b,10)
	m.box(centre+b.z*.024-b.y*.042,Vector3(.114,.045,.004),"96705a",H.PAINT,0.,b)
	m.rod(centre-b.z*.012,base-Vector3(b.z.x,0,b.z.z)*.06+U*.004,.008,DARK,H.WOOD,6)

# The cover boards flank the paper block. Only the spine wraps the back edge.
# Local +Z points toward the reader, even when the volume is laid flat.
func book(centre,b,w,h,d,color,style):
	var board=.004
	for k in [-1,1]:
		m.box(centre+b.x*(k*(w-board)*.5)-b.z*.005,Vector3(board,h,d-.01),color,H.CLOTH,0.,b)
	m.box(centre-b.z*.002,Vector3(w-2*board,h-.012,d-.016),IVORY,C.PAPER,0.,b)
	var spine=centre+b.z*(d*.5-.005)
	m.box(spine,Vector3(w,h,.01),color,H.CLOTH,0.,b,.003)
	var face=spine+b.z*.006
	if style in [0,2]:
		for t in [-.32,.32]:
			m.box(face+b.y*(h*t),Vector3(w-.008,.005,.002),GOLD,H.BRASS,0.,b)
	if style in [0,1,3]:
		var badge=face+b.y*(h*.135)
		m.box(badge,Vector3(w-.009,.056,.002),IVORY if style==1 else DARK,C.PAPER,0.,b)
		for j in [-1,1]:
			m.box(badge+b.z*.002+b.y*(.009*j),Vector3(w*.49,.004,.002),INK if style==1 else GOLD,H.PAINT,0.,b)

func stack(base,orientation,scale_factor):
	var height=0.
	for i in 3:
		var w=[.049,.044,.037][i]*scale_factor
		var b=orientation*Basis(U,[.04,-.058,.026][i])*Basis(Z,PI*.5)
		book(base+U*(height+w*.5),b,w,(.392-i*.031)*scale_factor,(.299-i*.023)*scale_factor,[accent,"8c4835","394b60"][i],i)
		height+=w

func bookcase():
	var p=Vector3(25.02,0,-1.56)
	# Recess the back and stop the shelves at the stiles, clear of the skirting.
	m.box(p+U*1.3195-Z*.16,Vector3(2.664,2.561,.036),DARK,H.WOOD)
	for i in [-1,0,1]:
		m.box(p+U*1.3195+X*(1.298*i)+Z*.078,Vector3(.068,2.561,.44),WOOD,H.WOOD,0.,I,.006)
	for k in [-1,1]:
		m.box(p+X*(k*.649)+U*.065+Z*.056,Vector3(1.23,.052,.396),DARK,H.WOOD)
	var palette=["255750","803e31","ae7834","34495c","684350","435738","d0b894","a85a37","334047","764f36"]
	var rng=RandomNumberGenerator.new()
	rng.seed=4091 if mint else 7723
	for j in 6:
		var top=.15+j*.49
		for k in [-1,1]:
			var bay=p+X*(k*.649)+U*top
			m.box(bay-U*.0295+Z*.074,Vector3(1.23,.059,.432),WOOD,H.WOOD,0.,I,.005)
			m.box(bay-U*.043+Z*.293,Vector3(1.216,.009,.006),"be895a",H.WOOD)
			if j==5: continue
			var mode=(j*2+(0 if k<0 else 1))%5
			if mode==1:
				stack(bay-X*.233+Z*.081,I,1.)
				if j%2==0:
					vase(bay+X*.248+Z*.066,contrast)
				else:
					var mc=bay+X*.235+U*.111+Z*.073
					m.box(mc,Vector3(.34,.222,.16),DARK,H.WOOD,.036,I,.014,2)
					m.cyl(mc+Z*.09,.085,.02,GOLD,H.BRASS,I,20)
					m.cyl(mc+Z*.105,.071,.01,IVORY,H.DIAL,I,20)
					m.rod(mc+Z*.114,mc+Vector3(.03,.055,.114),.004,INK,H.STEEL,6)
					m.rod(mc+Z*.114,mc+Vector3(-.043,.014,.114),.005,INK,H.STEEL,6)
				continue
			var cursor=-.572
			var stop=[.545,0.,.302,.204,.51][mode]
			var index=0
			while cursor+.043<stop:
				var w=rng.randf_range(.041,.079)
				if cursor+w>stop: break
				var h=rng.randf_range(.237,.375)
				var d=rng.randf_range(.231,.304)
				var tint=palette[rng.randi()%palette.size()]
				var pos=bay+Vector3(cursor+w*.5,h*.5,rng.randf_range(.045,.094))
				book(pos,I,w,h,d,tint,(index+j)%5)
				cursor+=w+.003
				index+=1
			if mode==2:
				# Reserve the full projection of the rotated cover and rest its
				# lowest corner exactly on the shelf.
				var b=Basis(Z,.28)
				var half_size=(b.x.abs()*.059+b.y.abs()*.311)*.5
				book(bay+Vector3(cursor+half_size.x,half_size.y,.075),b,.059,.311,.256,contrast,2)
			else:
				m.box(bay+Vector3(cursor+.009,.105,.069),Vector3(.018,.21,.232),GOLD,H.BRASS,0.,I,.003)
			if mode==3:
				if j%2==0:
					m.turned(bay+Vector3(.408,0,.068),V,[[.11,.115],[.083,.12],[.02,.07],[0.,.06]],contrast,H.ENAMEL,16)
				else:
					photo(bay+Vector3(.395,0,.076),-.25)

func vase(p,tint,scale_factor=1.):
	var first=m.verts.size()
	m.turned(p,V,[[.349,.081],[.281,.064],[.201,.147],[.085,.152],[0.,.099]],tint,C.CERAMIC,28)
	m.ring(p+U*.356,.089,.056,.014,GOLD,H.BRASS,V)
	if scale_factor!=1.:
		for i in range(first,m.verts.size()):
			m.verts[i]=p+(m.verts[i]-p)*scale_factor

func divider():
	# Mid-century slatted walnut room divider replacing the old solid slab at x=27, z=-0.57.
	var p=Vector3(27.,0,-.57)
	# Slim walnut vertical uprights and lower credenza cabinet with cream sliding doors.
	m.box(p+U*.46+Z*.109,Vector3(.30,.72,2.572),WOOD,H.WOOD,0.,I,.008)
	for k in [-1,1]:
		for dx in [-.10,.10]:
			m.rod(p+Vector3(dx,FLOOR,.88*k),p+Vector3(dx,.10,.88*k),.022,GOLD,H.BRASS,8)
		m.box(p+Vector3(.165,.46,k*.574),Vector3(.03,.58,1.10),IVORY,H.ENAMEL,.008)
		m.box(p+Vector3(-.165,.46,k*.574),Vector3(.03,.58,1.10),IVORY,H.ENAMEL,.008)
		for side in [-1,1]:
			var foot=p+Vector3(.18*side,.40,k*.20)
			Detail.pull(m,foot,foot+U*.12,.008,.031,10,GOLD,X*side,H.BRASS)
	# Open display shelves (y=1.24, 1.74, 2.24) and upper slatted walnut screen to ceiling.
	for h in [1.24,1.74,2.24]:
		m.box(p+U*h+Z*.09,Vector3(.28,.048,2.61),WOOD,H.WOOD,0.,I,.006)
	for dz in [-1.17,-.45,.45,1.36]:
		for span in [[.82,1.216],[1.264,1.716],[1.764,2.216]]:
			m.box(p+U*((span[0]+span[1])*.5)+Z*dz,Vector3(.22,span[1]-span[0],.068),WOOD,H.WOOD)
	for k in 9:
		m.box(p+U*2.742+Z*(-1.16+k*.31),Vector3(.11,.956,.052),WOOD,H.WOOD)
	vase(p+Vector3(0,1.264,.90),contrast,.84)
	stack(p+Vector3(0,1.264,-.82),Basis(U,-PI*.5),.79)
	var gp=p+Vector3(0,1.975,.0)
	m.cyl(gp-U*.20,.075,.022,GOLD,H.BRASS,V,14)
	m.rod(gp-U*.19,gp-U*.12,.014,GOLD,H.BRASS,8)
	m.ring(gp,.148,.134,.016,GOLD,H.BRASS,Basis(Z,.38)*Basis(X,.2),22)
	m.turned(gp,V,[[.125,.02],[.105,.072],[.065,.110],[.0,.124],[-.065,.110],[-.105,.072],[-.125,.02]],"498d8b",H.ENAMEL,26)

func fixtures():
	# Mid-century brushed-brass Sputnik / frosted-dome ceiling chandeliers replacing flat rectangles.
	var pts=[Vector3(21.,3.22,2.),Vector3(28.,3.22,2.),Vector3(35.,3.22,4.),Vector3(23.,6.65,10.),Vector3(31.,6.65,10.)]
	for fp in pts:
		# Molded ceiling rosette medallion + brass canopy & Sputnik arms.
		m.ring(fp+U*.020,.30,.24,.024,IVORY,H.ENAMEL,V,24)
		m.cyl(fp+U*.018,.24,.020,IVORY,H.PAINT,V,24)
		m.ring(fp+U*.012,.175,.148,.018,GOLD,H.BRASS,V,20)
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
	# Mid-century framed desert panorama over the sofa (art canvas mounted on node + brass gallery lamp!).
	var art=Vector3(23.,2.15,4.80)
	m.box(art,Vector3(3.98,1.34,.08),WOOD,H.WOOD,.018,I,.012)
	m.box(art-Z*.028,Vector3(3.80,1.16,.034),GOLD,H.BRASS,.008)
	# Brushed-brass museum gallery light mounted cleanly over the painting.
	m.rod(art+Vector3(-.65,.72,-.04),art+Vector3(-.65,.72,-.32),.016,GOLD,H.BRASS,8)
	m.rod(art+Vector3(.65,.72,-.04),art+Vector3(.65,.72,-.32),.016,GOLD,H.BRASS,8)
	m.cyl(art+Vector3(0,.72,-.34),.042,1.65,GOLD,H.BRASS,H.SIDE,14,.012)
	# Subtle 1950s brass light switches & baseboard outlets along interior walls.
	for sw in [Vector3(20.6,1.32,4.82),Vector3(27.5,1.32,4.82),Vector3(31.8,1.42,-1.79),Vector3(35.0,1.42,-1.79)]:
		var nrm=Z if sw.z<0. else -Z
		m.box(sw,Vector3(.085,.13,.016),IVORY,H.ENAMEL,.006)
		m.box(sw+nrm*.010,Vector3(.024,.042,.018),GOLD,H.BRASS,.004)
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

const Objects=preload("res://house_objects.gd")
const COUNTER=1.148
const DECK=4.535

# Bake the Blender triangles into the existing furniture batch in house coordinates.
func object_mesh(origin,xyz,faces,tint,finish):
	m.ink(tint,finish)
	for i in range(0,faces.size(),3):
		var points=PackedVector3Array()
		for j in 3:
			var n=faces[i+j]*3
			points.append(origin+Vector3(xyz[n],xyz[n+1],xyz[n+2]))
		# Blender exporter has already converted winding to Godot's clockwise faces.
		var normal=(points[2]-points[0]).cross(points[1]-points[0]).normalized()
		for point in points:
			m.indices.append(m.verts.size())
			m.vertex(point,normal)

func kitchen():
	var enamel="7caca2" if mint else "b9563b"
	var p=Vector3(37.05,0,-1.175)
	# Fridge with vintage chrome script badge, door-split gasket & bottom vent grille.
	m.box(p+U*1.175-Z*.071,Vector3(1.357,2.272,1.112),enamel,H.ENAMEL,.18,I,.106)
	for j in 2:
		var a=p+U*(.881+j*1.049)+Z*.59
		m.box(a,Vector3(1.35,1.37-j*.713,.21),enamel,H.ENAMEL,.106,I,.071)
		if detail==2:
			Detail.pull(m,a+Vector3(.269,.11,.105),a+Vector3(.555,.11,.105),.028,.067,16,STEEL)
		else:
			m.rod(a+Vector3(.269,.11,.125),a+Vector3(.555,.11,.125),.042,STEEL,H.CHROME,16 if detail else 10)
	m.box(p+U*1.58+Z*.579,Vector3(1.26,.024,.206),INK,H.RUBBER)
	m.box(p+Vector3(-.22,2.04,.707),Vector3(.42,.024,.024),STEEL,H.CHROME,.010)
	var memo=p+Vector3(.167,1.226,.6995)
	m.box(memo,Vector3(.329,.421,.009),IVORY,C.PAPER,.008)
	for j in 5: m.box(memo+Vector3(-.024,.012-j*.033,.008),Vector3(.211-.013*(j%3),.007,.005),INK,C.PAPER)
	m.cyl(memo+U*.165+Z*.0165,.039,.024,contrast,H.ENAMEL,I,16,.006)
	for j in 4:
		m.box(p+Vector3(-.351,1.22-.146*j,.7065),Vector3(.219,.118,.023),[IVORY,contrast,GOLD,accent][j],H.PAINT,.017,I,0.,2)
	m.box(p+Vector3(0,.121,.573),Vector3(1.22,.144,.176),DARK,H.STEEL)
	for i in 4:
		m.box(p+Vector3(0,.096+.024*i,.676),Vector3(1.06,.012,.03),INK,H.STEEL)
	# Chrome door hinges & polished lower kick-plate trim on the Glacier fridge.
	for hy in [.32,1.38,1.76,2.14]:
		m.cyl(p+Vector3(-.668,hy,.672),.024,.095,STEEL,H.CHROME,V,12,.006)
	m.box(p+Vector3(0,.068,.673),Vector3(1.22,.036,.024),STEEL,H.CHROME,.008)
	# Retro round pastel kitchen wall clock mounted above the fridge.
	var kclk=Vector3(37.05,2.66,-1.8205)
	m.cyl(kclk,.22,.06,enamel,H.ENAMEL,H.FRONT,22,.014)
	m.cyl(kclk+Z*.039,.18,.018,IVORY,H.ENAMEL,H.FRONT,20)
	for j in 12:
		var tick=Basis(Z,j*TAU/12.).y
		m.rod(kclk+Z*.052+tick*.137,kclk+Z*.052+tick*.162,.004,DARK,H.PAINT,5)
	m.rod(kclk+Z*.055,kclk+Z*.055+U*.12,.009,INK,H.STEEL,6)
	m.rod(kclk+Z*.055,kclk+Z*.055-X*.08,.011,INK,H.STEEL,6)
	# Glossy tiled backsplash and hanging cabinets (5 bays leaving x=27.4..30.5 clear for garage door!).
	m.box(Vector3(33.4765,1.565,-1.8445),Vector3(5.61,.83,.012),"b7a88f",H.PAINT)
	for i in 22:
		for j in 4:
			var c=enamel if (i+j*2)%7==1 else IVORY
			m.box(Vector3(30.799+i*.255,1.26+j*.207,-1.825),Vector3(.25,.203,.027),c,C.TILE)
	for j in 5:
		var a=Vector3(31.23+j*1.088,2.461,-1.539)
		if j in [1,2]:
			# Open bays use the same depth as the closed cupboards.
			m.box(a-Z*.274,Vector3(1.082,.962,.048),DARK,H.WOOD)
			for k in [-1,1]:
				m.box(a+X*k*.513+Z*.044,Vector3(.056,.962,.588),WOOD,H.WOOD,0.,I,.006)
				m.box(a+U*k*.452+Z*.044,Vector3(.97,.058,.588),enamel,C.LACQUER,0.,I,.006)
		else:
			m.box(a-Z*.012,Vector3(1.082,.962,.572),WOOD,H.WOOD,.021)
			m.box(a+Z*.31,Vector3(1.057,.936,.072),enamel,C.LACQUER,.043,I,.024)
		if j not in [1,2]:
			var h=a+Vector3(.432*(-1 if j%2 else 1),-.28,.378)
			if detail==2:
				Detail.pull(m,h-Z*.032,h+U*.213-Z*.032,.017,.05,10,STEEL)
			else:
				m.rod(h,h+U*.213,.026,STEEL,H.CHROME,12 if detail else 10)
				for dy in [0.,.213]: m.rod(h+U*dy,h+U*dy-Z*.044,.021,STEEL,H.CHROME,12 if detail else 8)
		if j in [1,2]:
			# Display hutch with fluted backing and two open shelves.
			var shelf=a+Z*.044
			m.box(shelf,Vector3(.97,.04,.588),IVORY,C.LACQUER,0.,I,.005)
			for index in 3:
				var pos=shelf+X*(index-1)*.293+Z*.10
				for level in 3+index:
					var plate=pos-U*.409+U*.028*level
					if detail: Detail.plate(m,plate,IVORY if level%2 else contrast,level==2+index,C.CERAMIC)
					else: m.cyl(plate,.122,.028,IVORY if level%2 else contrast,C.CERAMIC,V,16,.005)
				var cup=pos+U*.020
				m.turned(cup,V,[[.193,.087],[.158,.085],[.025,.064],[0.,.057],[0.,.051],[.193,.079]],IVORY if index!=1 else accent,C.CERAMIC,20 if detail else 14,true)
				m.cyl(cup+U*.014,.052,.016,IVORY,C.CERAMIC,V,12)
				m.ring(cup+U*.103+X*.096,.054,.039,.018,STEEL,C.CERAMIC,I,16 if detail else 12)
		else:
			m.box(a+Z*.353,Vector3(.769,.768,.014),accent,C.LACQUER,.054,I,.012)
			m.box(a+Z*.368,Vector3(.721,.716,.016),enamel,C.LACQUER,.053,I,.013)
	# Lower cabinet toe-kick, beveled enamel doors/drawers & built-in 1950s oven (j==4 at x=35.582).
	m.box(Vector3(33.41,.088,-.659),Vector3(5.44,.082,.052),INK,H.RUBBER)
	for j in 5:
		var cx=31.23+j*1.088
		m.box(Vector3(cx,.582,-.684),Vector3(1.07,.904,.002),DARK,H.RUBBER)
		if j==4:
			# Built-in 1950s oven front with 5 stove knobs, viewing window, towel-bar handle & broiler drawer.
			m.box(Vector3(cx,.92,-.658),Vector3(1.02,.16,.05),STEEL,H.CHROME,.014,I,.008)
			for ki in range(-2,3):
				m.cyl(Vector3(cx+ki*.17,.92,-.626),.036,.024,STEEL,H.CHROME,H.FRONT,12,.002 if detail==2 else 0.)
				m.cyl(Vector3(cx+ki*.17,.92,-.612),.024,.020,INK,C.BAKELITE,H.FRONT,14 if detail else 10,.002 if detail==2 else 0.)
			m.box(Vector3(cx,.53,-.658),Vector3(1.02,.56,.05),enamel,H.ENAMEL,.024,I,.014)
			m.box(Vector3(cx,.53,-.621),Vector3(.66,.32,.024),"1c242b",H.GLASS,.022)
			for side in [-1,1]:
				m.box(Vector3(cx,.53+.17*side,-.621),Vector3(.70,.02,.024),STEEL,H.CHROME)
				m.box(Vector3(cx+.34*side,.53,-.621),Vector3(.02,.32,.024),STEEL,H.CHROME)
				m.rod(Vector3(cx+side*.31,.74,-.633),Vector3(cx+side*.31,.74,-.594),.014,STEEL,H.CHROME,8)
			m.rod(Vector3(cx-.34,.74,-.594),Vector3(cx+.34,.74,-.594),.018,STEEL,H.CHROME,10)
			m.box(Vector3(cx,.184,-.658),Vector3(1.02,.108,.05),enamel,H.ENAMEL,.016,I,.008)
		else:
			m.box(Vector3(cx,.45,-.658),Vector3(1.02,.64,.05),enamel,C.LACQUER,.024,I,.014)
			m.box(Vector3(cx,.91,-.658),Vector3(1.02,.19,.05),enamel,C.LACQUER,.020,I,.012)
			var hx=cx+(.34 if j%2==0 else -.34)
			if detail==2:
				Detail.pull(m,Vector3(cx-.14,.91,-.633),Vector3(cx+.14,.91,-.633),.014,.045,10,STEEL)
				Detail.pull(m,Vector3(hx,.56,-.633),Vector3(hx,.72,-.633),.014,.04,10,STEEL)
			else:
				m.rod(Vector3(cx-.14,.91,-.617),Vector3(cx+.14,.91,-.617),.016,STEEL,H.CHROME,12 if detail else 8)
				m.rod(Vector3(hx,.56,-.615),Vector3(hx,.72,-.615),.016,STEEL,H.CHROME,12 if detail else 8)
	# Recessed stainless-steel sink basin, curved gooseneck faucet & hot/cold cross handles.
	var sk=Vector3(33.1,COUNTER+.002,-1.26)
	for side in [-1,1]:
		m.box(sk+U*.005+X*.475*side,Vector3(.07,.014,.74),STEEL,H.CHROME,.005,I,.002 if detail==2 else 0.,1 if detail==2 else 4)
		m.box(sk+U*.005+Z*.335*side,Vector3(.88,.014,.07),STEEL,H.CHROME,.005,I,.002 if detail==2 else 0.,1 if detail==2 else 4)
		m.box(sk-U*.048+X*.433*side,Vector3(.019,.117,.61),"899b9a",H.STEEL,.005)
		m.box(sk-U*.048+Z*.293*side,Vector3(.87,.117,.018),"899b9a",H.STEEL,.005)
	m.box(sk-U*.099,Vector3(.87,.012,.59),"56676d",H.STEEL)
	m.cyl(sk-U*.093,.051,.007,INK,H.RUBBER,V,14)
	m.ring(sk-U*.087,.063,.041,.012,STEEL,H.CHROME,V,14)
	var fp=Vector3(33.1,1.162,-1.595)
	var prev=fp
	var arc=[fp]
	var segments=14 if detail else 8
	for k in range(1,segments+1):
		var t=float(k)/segments
		var next=Vector3(33.1,1.162+.30*sin(t*PI*.88)+t*.08,-1.595+t*.32)
		if detail: arc.append(next)
		else: m.rod(prev,next,.022,STEEL,H.CHROME,10)
		prev=next
	if detail: Detail.tube(m,arc,.022,16,STEEL,H.CHROME,X)
	for s in [-1,1]:
		m.cyl(fp+X*s*.16+U*.035,.032,.07,STEEL,H.CHROME,V,12)
		m.rod(fp+X*s*.16+U*.075-Z*.045,fp+X*s*.16+U*.075+Z*.045,.010,STEEL,H.CHROME,6)
		m.rod(fp+X*s*.16+U*.075-X*.045,fp+X*s*.16+U*.075+X*.045,.010,STEEL,H.CHROME,6)
	# Stovetop aligned over built-in oven (x=35.582) + kettle.
	m.box(Vector3(35.515,1.166,-1.266),Vector3(1.30,.036,.978),INK,H.ENAMEL,.02,I,.003 if detail==2 else 0.)
	for i in [-1,1]:
		for j in [-1,1]:
			m.ring(Vector3(35.515+i*.305,1.194,-1.266+j*.228),.184,.132,.020,STEEL,H.STEEL,V,16)
	var base=Vector3(35.210,1.204,-1.038)
	if detail:
		m.turned(base,V,[[.247,.097],[.235,.124],[.172,.177],[.089,.192],[.025,.174],[0.,.142]],contrast,H.ENAMEL,24)
	else:
		object_mesh(base,Objects.POT_XYZ,Objects.POT_TRIS,contrast,H.ENAMEL)
	object_mesh(base,Objects.SPOUT_XYZ,Objects.SPOUT_TRIS,STEEL,H.CHROME)
	if detail==2: Detail.kettle_handle(m,base,INK,C.BAKELITE)
	else: object_mesh(base,Objects.HANDLE_XYZ,Objects.HANDLE_TRIS,INK,C.BAKELITE)
	m.turned(base,V,[[.274,.036],[.254,.111],[.247,.111]],STEEL,H.CHROME,24 if detail else 16)
	m.cyl(base+U*.292,.033,.036,INK,C.BAKELITE,V,10,.006)
	# Countertop 1950s props: chrome 2-slice toaster, enamel canisters & wooden cutting board + knife.
	var tp=Vector3(31.43,COUNTER,-1.18)
	m.box(tp+U*.095,Vector3(.30,.19,.18),STEEL,H.CHROME,.045,I,.024)
	for s in [-1,1]:
		m.box(tp+Vector3(s*.158,.065,0),Vector3(.04,.07,.12),INK,C.BAKELITE,.014)
		m.box(tp+Vector3(0,.188,s*.036),Vector3(.20,.014,.024),INK,H.STEEL)
	m.box(tp+Vector3(.165,.11,.0),Vector3(.04,.018,.045),INK,C.BAKELITE,.006)
	for ci in 3:
		var cp=Vector3(31.86+ci*.20,1.148,-1.48)
		var ch=.22-ci*.032
		m.turned(cp,V,[[ch,.058,.80],[ch-.02,.072],[.0,.072]],[IVORY,contrast,enamel][ci],C.CERAMIC,16)
		m.cyl(cp+U*(ch+.014),.020,.028,GOLD,H.BRASS,V,10)
	var cb=Vector3(34.48,1.164,-1.12)
	m.box(cb,Vector3(.52,.032,.36),WOOD,H.WOOD,.016,Basis(U,.12),.004 if detail==2 else 0.)
	var knife=Basis(U,-.35)
	m.box(cb+knife.x*.068+U*.020,Vector3(.16,.008,.038),STEEL,H.CHROME,.004,knife)
	m.box(cb-knife.x*.072+U*.027,Vector3(.12,.022,.028),DARK,H.WOOD,.006,knife)
	kitchen_accessories(enamel)

func kitchen_accessories(enamel):
	# Extractor, grilles and a brass rail carrying the cookware.
	var hood=Vector3(35.52,1.911,-1.275)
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
	var foot=Vector3(33.856,COUNTER,-1.131)
	m.turned(foot,V,[[.206,.108],[.16,.124],[.124,.164],[.037,.18],[.0,.172]],contrast,H.ENAMEL,20)
	m.cyl(foot+U*.225,.118,.038,STEEL,H.CHROME,V,20,.009)
	m.turned(foot,V,[[.537,.142],[.51,.134],[.278,.095],[.244,.087]],"80aca6",H.GLASS,10)
	for i in 8:
		var dir=Basis(U,i*TAU/8.).z
		m.rod(foot+U*.245+dir*.092,foot+U*.532+dir*.14,.007,STEEL,H.CHROME,5)
	m.cyl(foot+U*.558,.157,.042,INK,C.BAKELITE,V,20,.015)
	m.cyl(foot+U*.597,.055,.036,STEEL,H.CHROME,V,16,.009)
	m.ring(foot+X*.153+U*.413,.09,.067,.039,INK,C.BAKELITE,I,14)
	for k in range(-2,3): m.cyl(foot+Z*.164+U*.079+X*k*.034,.013,.043,IVORY if k!=2 else ORANGE,H.ENAMEL,I,8)
	# Fruit bowl on the left end and a folded striped tea towel under the sink.
	var bowl=Vector3(30.90,COUNTER,-1.037)
	m.turned(bowl,V,[[.136,.24],[.107,.229],[.032,.128],[.0,.107],[.0,.085],[.042,.105],[.136,.224]],contrast,C.CERAMIC,16,true)
	m.cyl(bowl+U*.018,.098,.036,contrast,C.CERAMIC,V,12)
	m.ring(bowl+U*.146,.247,.225,.02,IVORY,C.CERAMIC,V,22)
	for j in 6:
		var fruit=bowl+Basis(U,j*TAU/5.).z*(.143 if j<5 else 0.)+U*(.150 if j<5 else .218)
		m.turned(fruit,V,[[.079,.023],[.048,.071],[.0,.083],[-.064,.052],[-.081,.021]],[ORANGE,MOSS,"c4361d","eda633"][j%4],C.FRUIT,12)
		m.rod(fruit+U*.076,fruit+U*.108+X*.014,.007,DARK,H.WOOD,5)
	var bar=Vector3(33.406,.787,-.571)
	m.cyl(bar,.018,.794,STEEL,H.CHROME,H.SIDE,12)
	for k in [-1,1]: m.cyl(bar+X*k*.376-Z*.031,.016,.062,STEEL,H.CHROME,I,10)
	for j in 14:
		var at_x=bar+X*(j-6.5)*.031
		m.box(at_x-U*.191+Z*(.017+.009*sin(j*1.43)),Vector3(.031,.393,.019),IVORY if j not in [1,3,10,12] else contrast,H.CLOTH,.009)

func upstairs():
	# Sideboard on the landing. The west house has a record collection,
	# the east a row of vintage receivers with tuning dials.
	var p=Vector3(21.6,DECK,5.68)
	for k in [-1,1]:
		# Sliding walnut doors on the solid landing cabinet.
		var door=p+Vector3(k*.876,-.593,.441)
		m.box(door,Vector3(1.73,.79,.044),WOOD,C.VENEER,.026,I,.009)
		m.box(door+Z*.028,Vector3(1.64,.70,.012),accent,C.LACQUER,.021,I,.003,3)
		var foot=door-X*k*.703+Z*.034-U*.091
		Detail.pull(m,foot,foot+U*.182,.011,.042,12,GOLD,Z,H.BRASS)
		var a=p+X*1.165*k
		m.box(a+U*.39,Vector3(.541,.78,.545),WOOD,C.VENEER,.028,I,.012)
		m.box(a+U*.39+Z*.2825,Vector3(.49,.721,.02),"332d28",H.CLOTH,.019)
		for j in 2:
			var r=.151 if j==0 else .085
			var t=a+U*(.267+.322*j)+Z*.2925
			m.ring(t+Z*.010,r+.012,r,.02,GOLD,H.BRASS,I,24)
			m.turned(t,I,[[.022,r*.21],[.006,r*.47],[.018,r],[0.,r]],INK,H.RUBBER,24)
		m.box(a+Vector3(0,.068,.2975),Vector3(.14,.025,.010),GOLD,H.BRASS,.004)
	var lamp=p+X*1.643
	object_mesh(lamp,Objects.LAMP_XYZ,Objects.LAMP_TRIS,contrast,H.ENAMEL)
	m.cyl(lamp+U*.401,.029,.106,GOLD,H.BRASS,V,10)
	m.cyl(lamp+U*.511,.067,.114,IVORY,H.LIGHT,V,12,.017)
	for j in 3:
		var dir=Basis(U,j*TAU/3.).x
		m.rod(lamp+U*.441+dir*.028,lamp+U*.446+dir*.186,.005,GOLD,H.BRASS,5)
	m.turned(lamp,V,[[.742,.142],[.454,.194],[.454,.182],[.742,.130]],IVORY,H.CLOTH,24,true)
	for h in [.446,.750]:
		var radius=.197 if h<.5 else .144
		m.ring(lamp+U*h,radius,radius-.019,.016,GOLD,H.BRASS,V,24)
	Plants.pot(m,p-X*1.641,accent)
	if mint:
		for k in [-1,1]:
			for i in 3:
				var x=(i-1)*1.072
				m.box(Vector3(21.6+x,5.821+k*.478,5.205),Vector3(.95,.016,.018),GOLD,H.BRASS)
	if mint:
		# Detailed 1950s Hi-Fi Turntable w/ aluminum strobe platter, S-curved chrome tonearm, counterweight & controls!
		m.box(p+U*.095,Vector3(1.44,.15,.84),WOOD,C.VENEER,.036,I,.014)
		m.box(p+U*.175,Vector3(1.36,.010,.76),DARK,H.SATIN,.018)
		for fx in [-.60,.60]:
			for fz in [-.32,.32]: m.cyl(p+Vector3(fx,.010,fz),.045,.020,GOLD,H.BRASS,V,12)
		m.cyl(p+Vector3(-.14,.196,.02),.375,.032,STEEL,H.CHROME,V,40,.006)
		m.cyl(p+Vector3(-.14,.217,.02),.352,.010,INK,H.ENAMEL,V,40)
		for gr in [.18,.24,.30]: m.ring(p+Vector3(-.14,.2235,.02),gr+.005,gr,.003,"2e363c",H.CHROME,V,28)
		m.cyl(p+Vector3(-.14,.226,.02),.112,.008,ORANGE,H.ENAMEL,V,20)
		m.cyl(p+Vector3(-.14,.245,.02),.012,.030,STEEL,H.CHROME,V,10)
		# Tonearm gimbal, counterweight, curved S-arm & cartridge headshell.
		var piv=p+Vector3(.44,.225,-.20)
		m.cyl(piv,.068,.09,STEEL,H.CHROME,V,16,.010)
		m.cyl(piv+Vector3(.08,.04,-.07),.038,.062,GOLD,H.BRASS,Basis(U,-.75),14,.008)
		var arm=[]
		var start=piv+U*.04
		var control_a=p+Vector3(.34,.265,-.02)
		var control_b=p+Vector3(.21,.258,.14)
		var end=p+Vector3(.11,.242,.20)
		for i in 9:
			arm.append(start.bezier_interpolate(control_a,control_b,end,i/8.))
		Detail.tube(m,arm,.013,12,STEEL,H.CHROME,U,false)
		m.box(p+Vector3(.09,.245,.21),Vector3(.055,.028,.095),INK,H.ENAMEL,.006,Basis(U,.65))
		# Pitch slider, strobe lamp & brass control knobs.
		m.box(p+Vector3(.56,.186,.16),Vector3(.042,.018,.26),INK,H.STEEL,.004)
		m.box(p+Vector3(.56,.202,.13),Vector3(.056,.024,.042),STEEL,H.CHROME,.005)
		m.cyl(p+Vector3(.36,.194,.29),.034,.028,GOLD,H.BRASS,V,14,.005)
		m.cyl(p+Vector3(.46,.191,.29),.024,.022,"6ef0a8",H.LIGHT,V,10)
		for i in 3:
			var a=Vector3(21.6+(i-1)*1.072,5.821,5.163)
			m.box(a,Vector3(1.,1.,.066),WOOD,C.VENEER,.016,I,.008)
	else:
		# Two stacked radio components, feet on the deck and the lower unit.
		for j in 2:
			var base=p+U*(j*.441)
			for k in [-1,1]:
				m.box(base+X*k*.66+U*.012,Vector3(.112,.024,.565),GOLD,H.BRASS)
			var a=base+U*.2325
			m.box(a,Vector3(1.65,.417,.753),WOOD,C.VENEER,.042,I,.021)
			m.box(a+Z*.3865,Vector3(1.561,.335,.02),INK,H.STEEL,.023)
			m.box(a+Z*.407,Vector3(.938,.179,.021),"305952" if j else "774629",H.LIGHT)
			for k in [-1,1]:
				var knob=a+X*.637*k
				m.cyl(knob+Z*.424,.097,.055,STEEL,H.CHROME,I,24,.007)
				m.cyl(knob+Z*.46,.075,.017,DARK,C.BAKELITE,I,20,.003)
				m.rod(knob+Z*.472,knob+Vector3(.036*k,.046,.472),.004,IVORY,H.PAINT,6)
			for k in range(-9,10):
				m.box(a+X*.047*k+Z*.419,Vector3(.008,.102 if k%3==0 else .053,.003),INK,H.STEEL)
			m.box(a+X*(.119-.328*j)+Z*.423,Vector3(.009,.17,.005),ORANGE,H.PAINT)
		m.cyl(p+U*.912,.088,.06,INK,H.RUBBER,V,12)
		for k in [-1,1]: m.rod(p+U*.936+X*k*.035,p+U*1.79+X*k*.76,.012,STEEL,H.CHROME,8)
	# Pleats on the window piers never cross the openings, with brass finials & low radiators.
	for x in [22.,28.,34.]:
		m.rod(Vector3(x-2.234,6.437,11.67),Vector3(x+2.234,6.437,11.67),.038,GOLD,H.BRASS)
		for k in [-1,1]:
			m.cyl(Vector3(x+k*2.274,6.437,11.67),.068,.08,GOLD,H.BRASS,H.SIDE,16,.025)
			m.box(Vector3(x+k*2.12,6.437,11.74),Vector3(.05,.09,.12),GOLD,H.BRASS,.01)
			# Continuous pleated textile with a pinched waist, no stacked boxes.
			for j in 12:
				var strips=[]
				for step in [j,j+1]:
					var dz=.046 if step%2 else -.046
					var t=step/12.-.5
					var pts=[]
					for row in [[6.395,.52],[4.768,.276],[4.717,.276],[3.728,.59]]:
						pts.append(Vector3(x+k*(2.111+t*row[1]),row[0],11.611+dz))
					strips.append(pts)
				for row in 3:
					var a=strips[0]
					var b=strips[1]
					var fold_color=accent if j%2 else Color(accent).lightened(.105)
					m.ink(GOLD if row==1 else fold_color,H.BRASS if row==1 else H.CLOTH)
					m.quad(a[row],b[row],b[row+1],a[row+1])
					m.quad(a[row+1],b[row+1],b[row],a[row])
	for rx in [19.2,25.0,31.0,36.8]:
		for side in [-1,1]:
			m.box(Vector3(rx+side*.37,3.523,11.65),Vector3(.06,.145,.09),WOOD,H.WOOD)
		m.box(Vector3(rx,3.86,11.65),Vector3(1.06,.53,.14),IVORY,H.ENAMEL,.02)
		for ri in 9:
			m.box(Vector3(rx-.48+ri*.12,3.86,11.56),Vector3(.055,.49,.04),STEEL,H.STEEL,.012)
	# Framed vintage Nevada travel poster on stairwell wall (procedural printed art mounted on node).
	var poster=Vector3(24.34,5.20,5.157)
	m.box(poster,Vector3(1.18,1.52,.054),WOOD,C.VENEER,.014,I,.008)
	m.box(poster+Z*.035,Vector3(1.10,1.44,.016),GOLD,H.BRASS,.005)
	# Panoramic 3-panel mid-century triptych facing the windows (canvases mounted on node) and a striped hall runner.
	for j in range(3):
		var a=Vector3(26.19+j*1.428,5.223,8.190)
		m.box(a,Vector3(1.26,1.62,.12),WOOD,C.VENEER,.022,I,.010)
		m.box(a+Z*.072,Vector3(1.18,1.54,.024),GOLD,H.BRASS,.006)
	for i in range(3):
		m.box(Vector3(24.77,3.452+.003*i,9.94),Vector3(10.49-i*.218,.003,1.811-i*.182),[accent,IVORY,contrast][i],H.CLOTH)
	for i in 13:
		var centre=Vector3(20.45+.72*i,3.461,9.94)
		for j in 3:
			var width=.484-.146*j
			m.box(centre+U*.003*j,Vector3(width,.003,width),[accent,IVORY,contrast][j],H.CLOTH,0.,Basis(U,PI/4.))
		for k in [-1,1]:
			m.box(centre+Z*.531*k,Vector3(.55,.003,.022),IVORY,H.CLOTH)

func trim():
	# Base and crown mouldings, walnut panelling on the interior walls.
	for a in [[24.5,4.821,12.76,0],[31.5,8.19,12.86,3.45],[28.,-1.812,19.65,0],[28.,11.8,19.67,3.45]]:
		var p=Vector3(a[0],a[3],a[1])
		for h in [.146,3.108]:
			m.box(p+U*h,Vector3(a[2],.163,.126),WOOD,C.VENEER,.018)
			m.box(p+U*(h+.081),Vector3(a[2],.032,.142),IVORY,H.PAINT)
	for i in 18:
		m.box(Vector3(25.462+.68*i,3.966,8.171),Vector3(.652,.789,.051),WOOD,H.WOOD)
	m.box(Vector3(31.41,4.377,8.177),Vector3(12.81,.06,.142),DARK,H.WOOD)
