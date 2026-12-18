extends RefCounted

const H=preload("res://workshop.gd")
const R=preload("res://rules.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const V=H.VERTICAL
const S=H.SIDE
const D="11151a"
const G="353e46"
const L="717a82"
const A="e4ac59"
const C="b7c1bc"
const B="1c2429"
const GRIP="222426"
const HUES=["37434d","435352","624535","4b4d40","464b50","5e5746","623747"]
const TRIM=["a9b5b4","c58b4c","75a59a","9ca0a0","ad7048","7c8971"]
const GLASS=preload("res://lens.gdshader")

static func pivot(parent):
	var child=Node3D.new()
	parent.add_child(child)
	return child

static func glass(parent,p,size,scope):
	var node=MeshInstance3D.new()
	var lens=QuadMesh.new()
	lens.size=size
	var m=ShaderMaterial.new()
	m.shader=GLASS
	m.set_shader_parameter("scope",scope)
	lens.material=m
	node.mesh=lens
	node.name="Glass"
	node.position=p
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

static func eject(parent,group):
	if group==6: return
	var case=pivot(parent)
	var key="eject"+str(group)
	var m=H.new()
	if not H.cache.has(key):
		var shell=group==2
		var r=.013 if shell else .0074
		var h=.043 if shell else (.016 if group<2 else .028)
		m.turned(Vector3.ZERO,V,[[h,r],[h-.002,r],[-h*.7,r],[-h*.88,r*.93],[-h,r]],"a22a20" if shell else A,H.BRASS,12)
		m.cyl(-U*h,r*1.12,.007,A,H.BRASS,V,14)
		m.cyl(U*(h+.0004),r*.84,.001,D,H.RUBBER,V,12)
	m.attach(case,key)
	var origin=Vector3(.034,.033,-.144)
	var velocity=Vector3(randf_range(1.7,2.2),randf_range(2.1,2.75),.16)
	case.position=origin
	var tween=case.create_tween()
	tween.tween_method(func(t):
		case.position=origin+velocity*t+Vector3.DOWN*5.2*t*t
		case.rotation=Vector3(1.3+15*t,8*t,19*t)
	,0.,.39,.39)
	tween.tween_callback(case.queue_free)

static func rail(m,z,count,height,width=.052):
	m.box(Vector3(0,height-.007,z),Vector3(width*.79,.01,.018*count),B,H.STEEL,.002)
	for k in count:
		var at=z+(.5*(count-1)-k)*.018
		m.box(Vector3(0,height,at),Vector3(width,.011,.0115),G,H.STEEL,.002,I,.0015,2)
		if k%4==0: m.box(Vector3(0,height+.0058,at),Vector3(.012,.0008,.0012),L,H.PAINT)

static func dial(m,p,b,r,depth,trim):
	m.cyl(p,r,depth,D,H.STEEL,b,28,.002)
	for j in 22:
		var f=b*Basis(Z,j*TAU/22.)
		m.box(p+f.y*r,Vector3(.002,r*.11,depth*.76),G,H.STEEL,0.,f)
	var face=p+b.z*depth*.5
	m.cyl(face,r*.87,.002,L,H.STEEL,b,24,.0004)
	m.cyl(face+b.z*.001,r*.75,.002,B,H.RUBBER,b,24)
	m.box(face+b.z*.002,Vector3(r,.0019,.001),trim,H.PAINT,0.,b*Basis(Z,.44))

static func optic(m,g,h):
	var scope=g.group==4
	var z=-.128 if not scope else -.154
	var foot=Vector3(0,.064,z)
	var trim=TRIM[g.id%6]
	m.box(foot,Vector3(.078,.021,.113),D,H.STEEL,.005,I,.003)
	for s in [-1,1]:
		m.box(foot+X*.038*s,Vector3(.093,.016,.009),G,H.STEEL,.003,S,.001)
		for k in [-1,1]: m.screw(foot+Vector3(.043*s,0,k*.033),.0064,Basis(U,s*PI*.5))
	if scope:
		var o=Vector3(0,h,z)
		m.ring(o,.054,.047,.298,B,H.STEEL,I,48)
		for s in [-1,1]:
			var p=o+Z*.056*s
			m.ring(p,.062,.052,.025,G,H.STEEL,I,40)
			m.box(p-U*.062,Vector3(.065,.024,.027),B,H.STEEL,.005)
			for k in [-1,1]:
				m.box(p+X*.061*k,Vector3(.017,.017,.024),G,H.STEEL,.003,I,.002)
				m.screw(p+X*.061*k+U*.009,.005,V)
		for s in [-1,1]:
			var q=o+Z*.129*s
			m.ring(q,.069,.047,.057,D,H.STEEL,I,48)
			m.ring(q-Z*.02*s,.07,.065,.004,trim,H.BRASS,I,48)
			m.ring(q+Z*.029*s,.062,.048,.009,G,H.RUBBER,I,48)
			for j in 42:
				var b=Basis(Z,TAU*j/42)
				m.box(q+b.y*.069,Vector3(.005,.004,.027),G,H.RUBBER,0.,b)
		dial(m,o+U*.067,V,.028,.034,trim)
		dial(m,o-X*.069,Basis(U,-PI/2),.024,.034,trim)
		return
	var o=Vector3(0,h,z)
	if g.group in [3,5,6] or g.id in [6,9]:
		var center=Vector3(0,h,z)
		var length=.123 if g.group==5 else .088
		m.box(foot+U*.01,Vector3(.058,.024,.087),B,H.STEEL,.005,I,.002)
		m.ring(center,.048,.041,length,D,H.STEEL,I,40)
		for s in [-1,1]:
			var q=center+Z*s*(length*.5-.006)
			m.ring(q,.052,.04,.021,G,H.STEEL,I,40)
			m.ring(q-Z*s*.008,.053,.05,.003,trim,H.BRASS,I,40)
			for j in 28:
				var b=Basis(Z,TAU*j/28.)
				m.box(q+b.y*.052,Vector3(.005,.002,.01),G,H.RUBBER,0.,b)
		dial(m,center-X*.056,Basis(U,-PI/2),.019,.025,trim)
		dial(m,center+U*.052,V,.015,.013,trim)
		return
	# Slim arch over the curved sight glass, built as concentric strips.
	for s in [-1,1]:
		var f=Basis(U,s*PI/2)
		m.box(o+Vector3(s*.044,-.013,0),Vector3(.048,.06,.008),G,H.STEEL,.004,f,.0015)
		m.box(o+Vector3(s*.044,-.019,.025),Vector3(.006,.026,.004),D,H.RUBBER,.002)
		m.box(o+Vector3(s*.044,-.013,.028),Vector3(.003,.008,.001),"a3d8bf",H.LIGHT,.001)
		m.box(foot+Vector3(s*.027,.012,.044),Vector3(.015,.01,.028),B,H.STEEL,.003)
		m.screw(foot+Vector3(s*.027,.017,.044),.005,V)
	for n in 26:
		var a0=PI*n/26.
		var a1=PI*(n+1)/26.
		var d0=Vector3(cos(a0),sin(a0),0)
		var d1=Vector3(cos(a1),sin(a1),0)
		var q=o+U*.016
		var fg=q+Z*.024
		var bg=q-Z*.024
		m.ink(G,H.STEEL)
		m.quad(fg+d0*.048,fg+d1*.048,bg+d1*.048,bg+d0*.048)
		m.ink(D,H.RUBBER)
		m.quad(fg+d1*.04,fg+d0*.04,bg+d0*.04,bg+d1*.04)
		m.quad(fg+d0*.04,fg+d1*.04,fg+d1*.048,fg+d0*.048)
		m.ink(L,H.STEEL,.65)
		m.quad(fg+d0*.0467,fg+d1*.0467,fg+d1*.048,fg+d0*.048)
	m.box(o+Vector3(0,-.035,.013),Vector3(.084,.017,.078),B,H.STEEL,.005,I,.002)
	m.box(o+Vector3(0,-.036,.053),Vector3(.035,.008,.002),D,H.RUBBER,.002)
	for j in 5: m.box(o+Vector3((j-2)*.0057,-.036,.054),Vector3(.003,.0038,.001),trim if j==4 else "88c0ad",H.PAINT)
	dial(m,o+Vector3(-.052,-.013,0),Basis(U,-PI/2),.017,.018,trim)

static func sights(m,l,h,c):
	# Radiused, serrated rear leaf and two recessed luminous inserts.
	m.box(Vector3(0,h-.021,-.035),Vector3(.059,.013,.043),B,H.STEEL,.004,I,.002)
	for s in [-1,1]:
		var q=Vector3(.019*s,h-.01,-.032)
		m.box(q,Vector3(.016,.023,.024),D,H.STEEL,.004,I,.0017)
		for j in 3: m.box(q+Vector3(0,-.009+j*.0024,.012),Vector3(.013,.001,.001),G,H.STEEL)
		m.cyl(q+Vector3(0,.003,.012),.0052,.0014,L,H.STEEL)
		m.cyl(q+Vector3(0,.003,.013),.0035,.0014,c,H.LIGHT)
	m.box(Vector3(0,h-.013,-l+.028),Vector3(.012,.026,.033),B,H.STEEL,.002,I,.001)
	m.cyl(Vector3(0,h-.004,-l+.018),.0032,.025,"ff8b38",H.LIGHT)

static func pistol(m,bolt,mag,g,h):
	var l=g.length
	var slide=HUES[0] if g.id%2==0 else "65645f"
	# Separate slide and frame, with a milled extraction window and back plate.
	m.box(Vector3(0,-.039,-l*.5),Vector3(.061,.039,l*.97),B,H.RUBBER,.013,I,.004)
	m.box(Vector3(0,-.055,-l+.07),Vector3(.054,.017,.133),G,H.STEEL,.004,I,.003)
	m.cyl(Vector3(0,.006,-l+.028),.02,.12,B,H.STEEL,I,32,.002)
	m.ring(Vector3(0,.006,-l-.03),.021,.014,.017,L,H.STEEL)
	for s in [-1,1]:
		m.cyl(Vector3(.032*s,-.038,-.092),.006,.002,L,H.STEEL,S,16)
		m.box(Vector3(.033*s,-.032,-.062),Vector3(.047,.01,.005),G,H.STEEL,.004,S,.001)
		for j in 4: m.box(Vector3(.035*s,-.031,-.052-.004*j),Vector3(.0017,.008,.002),L,H.STEEL,.0,S)
	mag.box(Vector3(0,-.187,-.012),Vector3(.062,.025,.089),B,H.RUBBER,.008,Basis(X,-.19),.004)
	bolt.box(Vector3(0,.006,-l*.5),Vector3(.061,.061,l),slide,H.STEEL,.009,I,.0035,6)
	bolt.box(Vector3(0,.032,-l*.49),Vector3(.044,.014,l*.957),G,H.STEEL,.005,I,.002)
	for s in [-1,1]:
		for range_start in [.024,l-.067]:
			for j in (7 if range_start<.03 else 5):
				var z=-range_start-j*.009
				var f=Basis(X,.32)*S
				bolt.box(Vector3(.0306*s,.007,z),Vector3(.005,.041,.0011),D,H.RUBBER,.001,f)
				bolt.box(Vector3(.031*s,.007,z-.0028),Vector3(.0012,.04,.0007),L,H.STEEL,0.,f)
		bolt.box(Vector3(.031*s,-.018,-l*.5),Vector3(.002,.003,l*.95),B,H.RUBBER)
		bolt.box(Vector3(.031*s,.001,-.15),Vector3(.095,.023,.0012),B,H.STEEL,.004,S)
		bolt.screw(Vector3(.023*s,-.012,.0008),.0045,Basis.IDENTITY)
	bolt.box(Vector3(0,.006,.001),Vector3(.034,.044,.007),D,H.RUBBER,.009,I,.001)
	for j in 7:
		bolt.box(Vector3(0,-.009+j*.0044,.0046),Vector3(.027,.002,.0015),G,H.STEEL,.0009)
	bolt.cyl(Vector3(0,-.017,.005),.003,.002,"bb4b27",H.ENAMEL)
	bolt.box(Vector3(.004,.0385,-l*.505),Vector3(.043,.008,.083),D,H.RUBBER,.002,I,.0008)
	bolt.cyl(Vector3(.004,.03,-l*.503),.016,.071,"9c8668" if g.id%2==0 else L,H.BRASS,I,24,.001)
	for j in 3: bolt.cyl(Vector3(.004,.03,-l*.413-.007*j),.0165,.002,B,H.STEEL)
	for j in 12:
		bolt.box(Vector3(0,.039,-.085-.004*j),Vector3(.017,.0009,.0017),B,H.STEEL)
	sights(bolt,l,h,"8dffbb")

static func trigger(m,g):
	var grip=Basis(X,-.24)
	var p=Vector3(0,-.114,-.036)
	m.box(p,Vector3(.057,.158,.075),GRIP,H.RUBBER,.015,grip,.006)
	m.box(p+grip.y*(-.072),Vector3(.062,.017,.083),B,H.RUBBER,.007,grip,.003)
	for s in [-1,1]:
		var f=grip*Basis(U,PI*.5*s)
		m.box(p+X*s*.028,Vector3(.057,.113,.005),D,H.RUBBER,.013,f,.001)
		for j in 8: m.box(p+X*s*.031+grip.y*(-.042+.011*j),Vector3(.047,.004,.002),G,H.RUBBER,.001,f)
	for a in [Vector3(0,-.089,-.079),Vector3(0,-.091,-.127),Vector3(0,-.084,-.139)]:
		var b=Vector3(0,-.04,-.136)
		if a.z>-.08: b+=Vector3(0,0,.057)
		if a.z>-.13 and a.z<-.08: b=Vector3(0,-.089,-.079)
		m.rod(a,b,.006,B)
	m.rod(Vector3(0,-.091,-.127),Vector3(0,-.084,-.139),.006,B)
	m.rod(Vector3(0,-.043,-.104),Vector3(0,-.072,-.095),.005,L)
	m.rod(Vector3(0,-.072,-.095),Vector3(0,-.078,-.102),.004,L)
	if g.group==0: return
	for s in [-1,1]:
		var q=Vector3(.041*s,-.036,-.067)
		var b=Basis(U,s*PI*.5)
		m.cyl(q,.012,.009,G,H.STEEL,b,20,.001)
		m.screw(q+X*s*.005,.0055,b)
		m.rod(q+X*.004*s,q+Vector3(.004*s,-.009,.024),.0047,L,H.STEEL)
		m.cyl(q+Vector3(0,.012,.012),.0025,.004,"c33229",H.PAINT,b)
		m.cyl(q+Vector3(0,.017,.003),.002,.004,"ddd5b9",H.PAINT,b)

static func magazine(m,g,z):
	if g.group==5:
		m.box(Vector3(.01,-.128,z),Vector3(.171,.158,.147),"4e5143",H.CLOTH,.016,I,.009)
		m.box(Vector3(.01,-.064,z),Vector3(.176,.047,.155),G,H.STEEL,.012,I,.005)
		for j in 3: m.box(Vector3(.01,-.093-.052*j,z),Vector3(.176,.011,.151),B,H.RUBBER,.004)
		return
	var small=g.group==1
	var short_mag=g.group==4
	var depth=.059 if small else .091
	var width=.037 if small else .051
	var rake=-.08 if small else .12
	var p=Vector3(0,-.045,z)
	var count=4 if short_mag else (10 if small else 9)
	for i in count:
		var b=Basis(X,rake+.033*i)
		var segment=p-b.y*.01
		m.box(segment,Vector3(width,.022,depth),B if i%3 else "292f33",H.STEEL,.003,b,0.,2)
		for s in [-1,1]:
			for k in [-1,1]:
				m.box(segment+X*s*width*.5+b.z*k*depth*.25,Vector3(.004,.021,.007),G,H.STEEL,.001,b)
		p-=b.y*.02
	m.box(p,Vector3(width+.009,.016,depth+.011),D,H.RUBBER,.004,Basis(X,rake+.033*count),.002)

static func breech(m,g,trim):
	var o=Vector3(0,.008,.01)
	match g.group:
		1: # Stamped steel end cap, sling swivel and folding stock hinge.
			m.cyl(o,.033,.019,B,H.STEEL,I,36,.002)
			m.ring(o+Z*.01,.028,.021,.006,L,H.STEEL,I,32)
			m.cyl(o+Z*.012,.021,.006,D,H.RUBBER,I,28)
			for i in 4:
				var f=Basis(Z,i*TAU/4+.785)
				m.screw(o+Z*.013+f.y*.024,.0035)
			for j in 3: m.box(o+Z*.016+U*(j-1)*.006,Vector3(.021,.0021,.0013),G,H.STEEL,.0006)
			m.box(o-U*.042,Vector3(.061,.036,.027),GRIP,H.RUBBER,.011,I,.002)
			m.cyl(Vector3(-.032,-.032,.009),.011,.049,G,H.STEEL,V,18,.0015)
			for k in [-1,1]:
				m.cyl(Vector3(-.032,-.032+.017*k,.009),.012,.003,trim,H.BRASS,V,18)
			m.ring(Vector3(-.04,-.033,.013),.018,.014,.006,L,H.STEEL,Basis(U,.51),26)
		2: # Rounded walnut wrist, engraved tang and a sliding safety catch.
			var rot=Basis(X,.46)
			var neck=o+Vector3(0,-.013,.018)
			m.box(neck,Vector3(.074,.079,.049),"36231d",H.WOOD,.026,I,.005,7)
			m.box(neck-Z*.018,Vector3(.077,.082,.004),trim,H.BRASS,.024,I,.001,7)
			m.box(neck+rot.z*.064,Vector3(.067,.07,.159),"92502c",H.WOOD,.031,rot,.009,9)
			m.box(neck+rot.z*.053+rot.y*.034,Vector3(.028,.008,.129),G,H.SATIN,.003,rot,.002)
			m.screw(neck+rot.z*.095+rot.y*.039,.0057,rot*V,trim,H.SATIN)
			m.box(neck+rot.z*.038+rot.y*.038,Vector3(.021,.006,.034),D,H.SATIN,.002,rot,.001)
			m.cyl(neck+rot.z*.06+rot.y*.039,.0035,.003,"b12416",H.SATIN,rot*V)
			for j in 6:
				m.box(neck+rot.z*(.027+j*.0042)+rot.y*.0415,Vector3(.018,.0027,.002),L,H.SATIN,.0008,rot)
		3:
			m.cyl(o-U*.021,.031,.081,G,H.STEEL,I,32,.003)
			m.ring(o-U*.021+Z*.018,.034,.027,.014,D,H.STEEL)
			m.cyl(o-U*.021+Z*.064,.032,.066,GRIP,H.RUBBER,I,28,.002)
			# Ribbed, ambidextrous charging handle.
			var rear=o+U*.021
			m.box(rear,Vector3(.102,.019,.032),D,H.STEEL,.006,I,.003)
			m.box(rear+Z*.014,Vector3(.062,.015,.013),G,H.STEEL,.004,I,.002)
			for s in [-1,1]:
				var p=rear+X*.043*s+Z*.008
				m.box(p,Vector3(.027,.024,.044),G,H.STEEL,.005,I,.002)
				m.screw(p+U*.013,.005,V)
				for k in 5: m.box(p+Z*(.017-.007*k)+X*s*.014,Vector3(.002,.016,.004),D,H.RUBBER)
		4:
			m.cyl(o,.033,.033,G,H.STEEL,I,32,.003)
			m.ring(o+Z*.014,.031,.025,.014,trim,H.BRASS)
			m.cyl(o+Z*.023,.019,.017,D,H.STEEL,I,24,.003)
			m.cyl(o+Z*.032,.009,.006,L,H.CHROME,I,16)
			m.rod(o-X*.02,o+Vector3(-.081,-.049,.011),.008,L,H.STEEL,20)
			m.turned(o+Vector3(-.081,-.049,.011),Basis(U,-1.34),[[.019,.008],[.011,.018],[-.008,.018],[-.016,.01]],B,H.RUBBER,28)
		5:
			m.box(o-U*.014,Vector3(.093,.077,.042),G,H.STEEL,.012,I,.004)
			m.box(o-U*.015+Z*.022,Vector3(.064,.057,.011),D,H.STEEL,.009,I,.002)
			m.box(o-U*.014+Z*.029,Vector3(.053,.038,.007),"575f4b",H.STEEL,.006,I,.002)
			for s in [-1,1]:
				m.screw(o+Vector3(.037*s,-.013,.021),.006)
				m.cyl(o+Vector3(.046*s,.004,-.11),.009,.257,B,H.STEEL,I,18)
			m.cyl(o+Vector3(0,.025,.014),.012,.096,G,H.STEEL,S,20,.001)
			for j in 3: m.box(o+Vector3(0,-.009-j*.007,.033),Vector3(.039,.003,.0015),B)
		6:
			m.box(o,Vector3(.072,.059,.044),B,H.STEEL,.014,I,.004)
			m.cyl(o+Z*.023,.026,.008,D,H.RUBBER)
			for j in 3:
				m.ring(o+Z*.028,.02-.006*j,.018-.006*j,.002,"59cde7",H.LIGHT)
			for s in [-1,1]:
				m.cyl(o+Vector3(s*.039,.015,-.076),.009,.158,trim,H.BRASS)
				for j in 3: m.cyl(o+Vector3(s*.039,.015,-.017-.012*j),.01,.003,L,H.STEEL)

static func receiver(m,bolt,g,end,trim):
	var tube=g.group in [1,4]
	var shotgun=g.group==2
	var accent=HUES[g.group]
	var span=Vector3(0,-.023,-end*.5)
	var width=.094 if g.group==5 else .078
	m.box(span,Vector3(width,.064,end),accent if not shotgun else B,H.STEEL,.013,I,.004)
	if tube:
		m.cyl(Vector3(0,.014,-end*.5),.034,end+.026,G,H.STEEL,I,36,.003)
		for z in [-.016,-end+.012,-end*.31]:
			m.cyl(Vector3(0,.014,z),.036,.009,B,H.STEEL,I,32,.001)
	else:
		m.box(Vector3(0,.013,-end*.5),Vector3(width*.98,.066,end+.008),G,H.STEEL,.021 if shotgun else .012,I,.003,7)
		m.box(Vector3(0,.004,-end*.5),Vector3(width+.002,.005,end-.017),D,H.RUBBER,.001)
		if shotgun:
			for s in [-1,1]:
				m.box(Vector3(s*.024,.037,-end*.5),Vector3(.0015,.002,end-.025),A,H.BRASS)
	breech(m,g,trim)
	for s in [-1,1]:
		var f=Basis(U,s*PI/2)
		var side=X*s*width*.5
		for d in [.026,.092,end-.037]:
			m.screw(side+Vector3(0,-.026,-d),.006,f)
		m.box(side+Vector3(0,-.047,-end*.57),Vector3(end*.64,.003,.002),D,H.RUBBER,0.,f)
		if shotgun and s<0: continue
		var p=side+Vector3(0,.014,-.143)
		m.box(p-X*s*.004,Vector3(.151,.025,.01),D,H.RUBBER,.008,f,.001)
		m.box(p+U*.013,Vector3(.136,.002,.003),L,H.STEEL,0.,f)
		bolt.box(p+Vector3(0,0,-.024),Vector3(.075,.017,.006),L,H.STEEL,.004,f,.001)
		if s<0 or shotgun:
			var at=p+Vector3(.021*s,0,-.019)
			bolt.cyl(at,.0078,.053,G,H.STEEL,f,16)
			bolt.cyl(at+X*s*.025,.011,.023,D,H.STEEL,f,22,.002)
			for k in 4: bolt.cyl(at+X*s*(.018+k*.004),.0114,.0014,G,H.STEEL,f,18)
			bolt.cyl(at+X*s*.037,.006,.003,trim,H.BRASS,f,16)
	if g.group==5:
		for i in 8:
			var q=Vector3(-.072-.011*sin(i*.36),.004-i*.015,-.193)
			m.cyl(q,.007,.084,A,H.BRASS,I,14)
			m.cyl(q+Z*.012,.008,.015,B,H.STEEL,I,14)
			m.cyl(q+Z*.039,.0076,.005,"cf9241",H.BRASS,I,14)
			m.cyl(q+Z*.042,.003,.001,"725838",H.STEEL,I,12)

static func shotgun_parts(m,pump,l,end,trim):
	var wood="88432a"
	m.cyl(Vector3(0,-.04,-l*.61),.02,l*.68,B,H.STEEL,I,24,.002)
	m.cyl(Vector3(0,-.04,-l*.945),.022,.028,L,H.STEEL,I,24,.002)
	m.box(Vector3(0,.04,-l*.66),Vector3(.016,.01,l*.61),G,H.STEEL,.002)
	for j in 10: m.box(Vector3(0,.033,-end-.02-j*.04),Vector3(.013,.012,.014),D)
	var mid=Vector3(0,-.04,-l*.664)
	pump.turned(mid,I,[[.114,.029],[.098,.041,.3],[.071,.043],[-.086,.041],[-.113,.036],[-.119,.031]],wood,H.WOOD,32)
	for i in 12:
		pump.ring(mid+Z*(.068-i*.013),.0435,.04,.004,"381e16",H.WOOD,I,24)
	for s in [-1,1]:
		pump.ring(mid+Z*s*.1,.04,.034,.006,trim,H.BRASS,I,28)
	# Individual lacquered hulls, primers and blackened spring straps.
	m.box(Vector3(-.044,-.001,-.177),Vector3(.015,.078,.213),D,H.RUBBER,.005,I,.001)
	for i in 5:
		var q=Vector3(-.066,.003,-.098-.04*i)
		m.cyl(q,.016,.088,"ac3023",H.ENAMEL,V,24,.0013)
		m.cyl(q+U*.037,.0168,.022,A,H.BRASS,V,28,.001)
		m.cyl(q+U*.048,.0181,.004,"dfb059",H.BRASS,V,32,.001)
		m.cyl(q+U*.0502,.0064,.0015,D,H.STEEL,V,20)
		m.cyl(q+U*.051,.0052,.0014,C,H.CHROME,V,20)
		m.ring(q+U*.0502,.014,.013,.0007,"956428",H.BRASS,V,28)
		m.cyl(q-U*.004,.0173,.022,GRIP,H.RUBBER,V,24,.001)
		m.screw(q-X*.017-U*.004,.0035,Basis(U,-PI/2),L)
		for j in range(3):
			m.box(q+Vector3(-.016,.015+j*.0017,0),Vector3(.001,.00075,.007),C,H.PAINT)
		for k in [-1,1]: m.cyl(q-U*(.004+k*.008),.0176,.002,G,H.STEEL,V,24)
		m.cyl(q-U*.028,.0165,.002,"dfbf92",H.PAINT,V,20)

static func long_gun(m,bolt,pump,mag,g,h):
	var l=g.length
	var smg=g.group==1
	var shotgun=g.group==2
	var end=.248 if smg else .316
	var trim=TRIM[g.id%6]
	receiver(m,bolt,g,end,trim)
	var barrel=Vector3(0,.007,-l)
	m.cyl(barrel+Z*(l-end)*.5,.023 if shotgun else .016,l-end+.03,G,H.STEEL,I,24)
	var muzzle=.026 if shotgun else (.029 if smg else .023)
	m.turned(barrel,I,[[.036,muzzle*.83],[.024,muzzle],[.018,muzzle],[.012,muzzle*.89],[-.005,muzzle],[-.066,muzzle]],B,H.STEEL,28)
	m.ring(barrel-Z*.067,muzzle+.0007,muzzle*.68,.008,L,H.STEEL,I,28)
	for i in 4:
		var p=barrel-Z*(.009+i*.012)
		m.ring(p,muzzle+.0006,muzzle-.003,.002,G,H.STEEL,I,24)
		if not shotgun:
			for s in [-1,1]:
				m.box(p+X*s*muzzle,Vector3(.002,.016,.007),D,H.RUBBER,.0008)
	if shotgun:
		shotgun_parts(m,pump,l,end,trim)
		sights(m,l,h,"c8eba0")
		return
	var gap=.057 if smg else (.165 if g.group==4 else .099)
	var guard=l-end-gap
	var q=Vector3(0,.003,-end-guard*.5)
	var wood=g.id in [8,17,20,23,25]
	var body_color="845034" if wood else HUES[g.group]
	if g.group==6:
		m.cyl(q,.041,guard,B,H.STEEL,I,36)
		for j in 9:
			var z=guard*((j+.5)/9.-.5)
			m.cyl(q+Z*z,.047,.013,trim,H.BRASS,I,28,.002)
			m.cyl(q+Z*(z+.009),.043,.004,"61e2ff",H.LIGHT,I,24)
	else:
		m.box(q,Vector3(.08,.084,guard),body_color,H.WOOD if wood else H.STEEL,.03 if smg else .018,I,.005,5)
		for s in [-1,1]:
			var f=Basis(U,PI*.5*s)
			var steps=maxi(3,floori(guard/.038))
			for j in steps:
				var p=q+X*.04*s+Z*guard*((j+.5)/steps-.5)
				var b=Basis(X,-.23)*f
				m.box(p+U*.002,Vector3(.016,.028,.0014),L,H.STEEL,.006,b,0.,3)
				m.box(p+U*.003+X*.001*s,Vector3(.014,.026,.0018),D,H.RUBBER,.006,b,0.,3)
			m.box(q+Vector3(s*.036,-.02,0),Vector3(.006,.009,guard*.85),D,H.RUBBER,.002)
		for s in [-1,1]:
			m.box(q+Z*s*(guard*.5-.011),Vector3(.083,.088,.011),B,H.STEEL,.019,I,.001)
	var count=int((l-gap-.043)/.018)
	rail(m,-.031-.009*count,count,.051)
	magazine(mag,g,-end+.053)
	if g.group!=4:
		var nose=barrel+Z*(gap*.76)
		m.cyl(nose,.027,.022,B,H.STEEL,I,22,.002)
		m.box(nose+U*.034,Vector3(.018,.056,.018),B,H.STEEL,.005,I,.002)
		m.ring(nose+U*.062,.019,.015,.015,G,H.STEEL,I,28)
		m.box(nose+U*.056,Vector3(.003,.013,.008),D)
	optic(m,g,h)

static func stock(m,g):
	if g.group==0: return
	var shade="81442b" if g.group==2 else G
	m.cyl(Vector3(0,-.013,.126),.023,.22,B,H.STEEL,I,20)
	for i in 4: m.cyl(Vector3(0,-.013,.041+i*.012),.027,.007,G,H.STEEL,I,18)
	if g.group==1:
		m.rod(Vector3(0,-.025,.107),Vector3(0,-.11,.23),.012,G,H.STEEL)
	else:
		var b=Basis(X,.18)
		m.box(Vector3(0,-.034,.177),Vector3(.069,.066,.213),shade,H.WOOD if g.group==2 else H.RUBBER,.017,b,.009)
		m.box(Vector3(0,-.071,.223),Vector3(.058,.073,.122),shade,H.WOOD if g.group==2 else H.RUBBER,.012,Basis(X,.39),.006)
	var butt=Vector3(0,-.059,.234 if g.group==1 else .28)
	m.box(butt,Vector3(.064,.139,.028),D,H.RUBBER,.013,I,.004)
	for j in 9: m.box(butt+Vector3(0,-.051+.013*j,.014),Vector3(.059,.004,.004),G,H.RUBBER,.001)

static func timepiece(m,wrist,b):
	# A brushed field watch sits perpendicular to the length of the cuff.
	var normal=Vector3(-.26,.94,.46).slide(b.z).normalized()
	var watch=Basis(b.z.cross(normal),b.z,normal)
	var q=wrist+b.z*.045+normal*.063
	m.cyl(q,.036,.012,B,H.DIAL,watch,36,.002)
	m.cyl(q+normal*.006,.032,.006,D,H.DIAL,watch,36)
	m.ring(q+normal*.007,.035,.029,.008,"ad8b59",H.DIAL,watch,40)
	for k in 12:
		var rot=watch*Basis(Z,k*TAU/12.)
		m.box(q+normal*.01+rot.y*.024,Vector3(.002,.006 if k%3==0 else .003,.001),"eee0b2",H.DIAL,0.,rot)
	var pivot_point=q+normal*.011
	m.rod(pivot_point,pivot_point+watch.y*.012+watch.x*.009,.0018,"f0d7b1",H.DIAL)
	m.rod(pivot_point,pivot_point+watch.y*.008-watch.x*.018,.0018,"dfebb1",H.DIAL)
	m.cyl(pivot_point,.002,.003,"b54420",H.DIAL,watch,12)

static func hand(parent,left,offset):
	var key="support" if left else "palm"
	var m=H.new()
	if not H.cache.has(key):
		var side=-1. if left else 1.
		var wrist=Vector3(.061*side,-.125,.074)
		var lower=Vector3((.32 if left else .221)*side,-.304,.329 if left else .168)
		var b=Basis(Quaternion(Z,(lower-wrist).normalized()))
		var length=lower.distance_to(wrist)
		m.turned(wrist,b,[[length,.094],[length*.71,.081],[.087,.059],[.068,.064],[.045,.056],[.034,.059],[.016,.054],[0.,.047]],"303739",H.CLOTH,28)
		m.cyl(wrist+b.z*.041,.061,.043,"22272b",H.CLOTH,b,24,.002)
		for height in [.021,.06]:
			m.cyl(wrist+b.z*height,.0615,.003,"75614b",H.CLOTH,b,24)
		if left: timepiece(m,wrist,b)
		for k in 2:
			var seam=wrist+b.z*.09+b.y*(.058+k*.001)
			m.rod(seam,seam+b.z*length*.46+b.y*.02,.0024,"494a43",H.CLOTH)
		m.rod(wrist+b.z*.02,Vector3(.027*side,-.1,.018),.046,GRIP,H.CLOTH,20)
		m.box(Vector3(.015*side,-.092,.024),Vector3(.094,.088,.113),"28292b",H.CLOTH,.037,I,.022,7)
		# The gripping fingers curl inward around the grip. Folded seams and
		# pads on the back of each glove follow the angle of the thumb.
		for i in 4:
			var p=Vector3(.041*side,-.096,.057-i*.029)
			m.cyl(p-X*side*.043,.016,.103,D,H.RUBBER,S,16,.006)
			var f=Basis(Z,-.35*side)
			m.box(p+Vector3(-.085*side,.019,0),Vector3(.032,.06,.03),"282829",H.CLOTH,.015,f,.009)
			m.box(p+X*side*.014,Vector3(.031,.035,.026),"3f4342",H.RUBBER,.011,Basis(Z,.25*side),.005)
		var saddle=Vector3(side*.039,-.062,.019)
		m.box(saddle,Vector3(.054,.071,.104),"373939",H.CLOTH,.022,Basis(X,.46),.017,6)
		var f=Basis(X,.18)
		m.box(Vector3(side*.048,-.039,-.033),Vector3(.04,.04,.091),"262627",H.CLOTH,.017,f,.014,6)
		m.box(Vector3(side*.048,-.036,-.056),Vector3(.042,.039,.049),"1b1e20",H.RUBBER,.015,f,.013,6)
		for i in 6:
			var p=Vector3(.068*side,-.04+i*.002,.019-i*.007)
			m.rod(p,p-Z*.0038,.0008,"998563",H.CLOTH,6)
	var node=m.attach(parent,key)
	node.position=offset

static func model(parent,g,display=false):
	var root=pivot(parent)
	var bolt=pivot(root)
	var pump=pivot(root)
	var mag=pivot(root)
	var sight=[.063,.115,.068,.115,.129,.115,.115][g.group]
	var key="arm/"+str(g.id)
	var frame=H.new()
	var slide=H.new()
	var action=H.new()
	var clip=H.new()
	if not H.cache.has(key):
		trigger(frame,g)
		if g.group==0: pistol(frame,slide,clip,g,sight)
		else: long_gun(frame,slide,action,clip,g,sight)
	frame.attach(root,key)
	slide.attach(bolt,key+"/slide")
	action.attach(pump,key+"/pump")
	clip.attach(mag,key+"/mag")
	if display:
		var rear=H.new()
		if not H.cache.has(key+"/stock"): stock(rear,g)
		rear.attach(root,key+"/stock")
		return root
	if g.group not in [0,2]:
		var scope=g.group==4
		var round_lens=scope or g.group!=1 or g.id in [6,9]
		glass(root,Vector3(0,sight+(.0 if round_lens else .008),-.005 if scope else -.123),Vector2(.095,.095) if scope else Vector2(.08,.08),scope)
	hand(root,false,Vector3(-.008,-.029 if g.group==0 else -.031,-.032))
	if g.group==0:
		H.lettering(bolt,Vector3(-.0325,.001,-.146),g.name.to_upper()+"  /  N-%02d"%(g.id+1),"c5bca4",.000118,"mono",Basis(U,-PI/2))
		hand(root,true,Vector3(.007,-.047,-.043))
	else:
		var shot=g.group==2
		var reach=g.length*.664 if shot else minf(g.length-.123,.465)
		hand(pump if shot else root,true,Vector3(0,-.034 if shot else .0,-reach))
		var serial=H.lettering(root,Vector3(-.041,-.028,-.161),g.name.to_upper()+"  •  %03d"%(g.id+1),"c3b699",.000116,"mono",Basis(U,-PI/2))
		serial.visibility_range_end=1.
	if g.level>0:
		var inlay=H.new()
		for s in [-1,1]:
			inlay.box(Vector3(s*(.032 if g.group==0 else .041),-.04,-g.length*.36),Vector3(.0018,.003,g.length*.21),"54eabe",H.LIGHT)
		inlay.attach(root)
	var flash=pivot(root)
	flash.position=Vector3(0,.007,-g.length-(.033 if g.group==0 else .075))
	var flare=MeshInstance3D.new()
	flare.name="Plume"
	flare.mesh=QuadMesh.new()
	flare.mesh.size=Vector2.ONE*[.31,.375,.59,.444,.53,.483,.51][g.group]
	var material=ShaderMaterial.new()
	material.shader=preload("res://muzzle.gdshader")
	material.set_shader_parameter("sparks",H.pattern)
	material.set_shader_parameter("arc",g.group==6)
	flare.mesh.material=material
	flare.position=-Z*.038
	flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash.add_child(flare)
	flash.visible=false
	return [root,flash,bolt,pump,mag,sight]
