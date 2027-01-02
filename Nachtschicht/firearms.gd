extends RefCounted

const R=preload("res://rules.gd")
const H=preload("res://workshop.gd")
const Arsenal=preload("res://arsenal.gd")
const Parts=preload("res://weapon_parts.gd")
const Compact=preload("res://guns_compact.gd")
const M4Shell=preload("res://m4_shell.gd")
const WeaponShell=preload("res://weapon_shell.gd")
const Heavy=preload("res://guns_heavy.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const V=H.VERTICAL
const S=H.SIDE
const D="11151a"
const A="e4ac59"
const B="1c2429"
const GRIP="343934"
const GLASS=preload("res://lens.gdshader")

static func pivot(parent):
	var child=Node3D.new()
	parent.add_child(child)
	return child

static func muzzle_extra(atts,style=""):
	var m=int(atts.get("muzzle",0))
	if m==0: return 0.
	if style=="double_barrel":
		return [.0,.036,.044,.052,.058][clampi(m,0,4)]
	if style=="revolver":
		return [.0,.042,.072,.062,.068][clampi(m,0,4)]
	if style=="flak":
		return [.0,.064,.064,.072,.078][clampi(m,0,4)]
	match m:
		1: return .042
		2: return .138
		3: return .068
		4: return .096
	return 0.

static func bounds_z(g):
	var atts=g.get("atts",Arsenal.empty_loadout())
	var spec=Arsenal.spec(g.id)
	var front=-(g.length+.05+muzzle_extra(atts,spec.style))
	var st=int(atts.get("stock",0))
	var rear=.06 if g.group==0 else (.20 if (spec.bullpup or spec.style=="aa12") else (.15 if (st==2 and spec.style in ["pump","double_barrel"]) else (.23 if st==2 else .29)))
	return Vector2(front,rear)

static func rail_y(g):
	if g.group==0:
		match Arsenal.spec(g.id).style:
			"deagle": return .038
			"revolver": return .040
			_: return .030
	match Arsenal.spec(g.id).style:
		"holger": return .072
		"p90": return .074
		"scar": return .056
		"needler": return .054
		"flak": return .052
		"m249","pkm": return .056
		"vector","aug_smg","ram7","aa12","ax50","hdr","railgun": return .048
		"m4": return .046
		"origin12","ksg","ak47","kilo","m13","ebr14": return .044
		"pump","mp7","bizon": return .040
		"mp5": return .038
		"double_barrel": return .034
		"kar98": return .032
		_: return .044

static func sight_height(g):
	var atts=g.get("atts",Arsenal.empty_loadout())
	var ry=rail_y(g)
	var opt=int(atts.get("optic",0))
	if opt==0:
		if g.group==0:
			match Arsenal.spec(g.id).style:
				"deagle": return .058
				"revolver": return .056
				_: return .046
		match Arsenal.spec(g.id).style:
			"holger": return .094
			"p90": return .096
			"scar": return .080
			"needler": return .078
			"flak": return .076
			"m249","pkm": return .080
			"vector","aug_smg","ram7","aa12","ax50","hdr","railgun": return .070
			"m4": return .068
			"origin12","ksg","ak47","kilo","m13","ebr14": return .066
			"mp7","bizon": return .062
			"mp5": return .060
			"kar98": return .056
			"pump": return .054
			"double_barrel": return .050
			_: return .066
	match opt:
		1: return ry+.042
		2: return ry+.044
		3: return ry+.044
		4: return ry+.054
	return ry+.044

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

static func laser_beam(parent,origin,length):
	var beam=MeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=Vector3(.0022,.0022,length)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color=Color(0.22,1.0,0.44,0.42)
	mesh.material=mat
	beam.mesh=mesh
	beam.position=origin-Z*(length*.5)
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(beam)

static func timepiece(m,wrist,b):
	var normal=Vector3(-.26,.94,.46).slide(b.z).normalized()
	var watch=Basis(b.z.cross(normal),b.z,normal)
	var q=wrist+b.z*.042+normal*.0415
	# Woven nylon NATO strap hugging the wrist cuff underneath the case.
	m.ring(wrist+b.z*.042,.0454,.0422,.021,PAD,H.CLOTH,b,30)
	for s in [-1,1]:
		m.ring(wrist+b.z*(.042+s*.011),.0458,.0432,.0022,SEAM,H.RUBBER,b,30)
		for lx in [-1,1]:
			m.box(q+watch.x*lx*.018+watch.y*s*.012-normal*.003,Vector3(.008,.006,.007),B,H.SATIN,.002,watch,.001)
	m.cyl(q,.0245,.0095,B,H.SATIN,watch,32,.0025)
	m.cyl(q+normal*.0045,.0225,.0045,D,H.DIAL,watch,32)
	m.ring(q+normal*.0055,.0242,.0206,.0055,"5c6152",H.SATIN,watch,32)
	# Knurled tactical side crown.
	m.cyl(q+watch.x*.0255,.0036,.0048,"7b8388",H.STEEL,Basis(watch.y,watch.z,watch.x),14,.001)
	for k in 12:
		var rot=watch*Basis(Z,k*TAU/12.)
		m.box(q+normal*.0082+rot.y*.017,Vector3(.0013,.0038 if k%3==0 else .0019,.001),"eee0b2",H.DIAL,0.,rot)
	var pp=q+normal*.0098
	m.cyl(pp,.0020,.0018,"d2c5a0",H.BRASS,watch,12)
	m.rod(pp,pp+watch.y*.0085+watch.x*.0055,.0012,"f0d7b1",H.DIAL,8)
	m.rod(pp,pp+watch.y*.0055-watch.x*.0135,.0012,"dfebb1",H.DIAL,8)

# Arm geometry is built relative to the contact point, not the muzzle.
# X runs across the grip, +Y up, -Z along the barrel.
static var mounts={}
const PAD="292f30"
const SEAM="101619"
const Pistol=preload("res://pistol_motion.gd")
const FPHand=preload("res://m4_hand.gd")
const SHELL="424741"
const THREAD="b8aa84"

# A rigid forearm baked into a glove swings through the camera when a gun
# rolls. Keep the elbow below the viewport and rotate at the wrist instead.
static func joint_sleeve(hand,wrist,left,fabric):
	var key="wrist sleeve/"+str(left)+fabric
	var m=H.new()
	if not H.cache.has(key): tactical_cuff(m,Vector3.ZERO,I,.72,left,true,fabric)
	var sleeve_node=m.attach(hand,key)
	sleeve_node.name="Forearm"
	sleeve_node.position=wrist

static func tactical_cuff(m,wrist,b,length,watch,with_cuff=true,fabric="605f49",design=-1):
	# Smooth-lofted combat sleeve with natural forearm anatomy and gentle cloth folds.
	var rows=42
	var cols=28
	var rings=[]
	for j in range(rows,-1,-1):
		var t=float(j)/rows
		var distance=lerpf(.067,length,t)
		var muscle=.0055*sin(PI*clampf((t-.14)/.76,0.,1.))
		var hem=.0026*sin(PI*clampf(t/.07,0.,1.))
		var rad=lerpf(.042,.069,pow(t,.56))+muscle+hem
		var ring=PackedVector3Array()
		for k in cols:
			var a=k*TAU/cols
			var wave=sin(4.4*t*TAU+1.55*sin(a+.65)+t*cos(2.*a))
			var fold=(.0034*wave+.0026*sin(2.*a-6.4*t)+.0014*cos(5.*a+3.2*t))*smoothstep(0.,.11,t)
			var gather=.0045*sin(37.*t+2.*cos(a))*exp(-pow((t-.18)*6.,2.))
			var crease=.003*sin(33.*t+2.*sin(a*2.))*smoothstep(.42,.91,t)
			var r=rad+fold+gather+crease+.0028*sin(3.*a+1.4*t)*sin(t*PI)
			ring.append(wrist+b*Vector3(cos(a)*r,sin(a)*r*.92,distance))
		rings.append(ring)
	m.ink(fabric,H.FATIGUES if design<0 else preload("res://operator_style.gd").RIGID+design)
	m.smooth_loft(rings)
	# Subtle tailored double-stitched sleeve seams flush with the fabric.
	for j in range(rings.size()-1):
		for k in [4,10,19]:
			var normal=b.x*cos(k*TAU/cols)+b.y*sin(k*TAU/cols)
			var start=rings[j][k]+normal*.00045
			var stop=rings[j+1][k]+normal*.00045
			m.rod(start,stop,.0015,"464536",H.CLOTH,6)
			m.rod(start+normal*.0014,start.lerp(stop,.57)+normal*.0014,.00049,"ac986a",H.CLOTH,5)
	# Rib-knit hem and the separate webbing band below the sleeve.
	for j in 5:
		m.ring(wrist+b.z*(.071+.003*j),.0464+j*.00092,.042,.0024,"494535",H.CLOTH,b,24)
	if with_cuff:
		cuff_band(m,wrist,b,watch)

static func cuff_band(m,wrist,b,watch):
	# Smooth-lofted neoprene & suede tactical glove gauntlet tapering seamlessly into the hand.
	var c_rings=[]
	for row in [[.102,.0425],[.088,.0465],[.073,.0450],[.058,.0422],[.036,.0408],[.016,.0382],[.000,.0352],[-.014,.0325]]:
		c_rings.append(m.circle(wrist+b.z*row[0],b,row[1],28))
	m.ink(SHELL,H.GLOVE)
	m.smooth_loft(c_rings,true,true)
	m.cyl(wrist+b.z*.041,.0428,.036,PAD,H.GLOVE,b,28,.004)
	for a in [.026,.057]: m.ring(wrist+b.z*a,.0438,.0418,.0022,SEAM,H.RUBBER,b,28)
	for along in [.022,.062,.072]:
		m.ring(wrist+b.z*along,.0442,.0405,.0026,PAD,H.CLOTH,b,28)
	# Molded rubber Velcro wrist closure tab hugging the outside of the cuff.
	m.smooth_ellipsoid(wrist+b.z*.042+b.y*.042,Vector3(.016,.0042,.011),PAD,H.RUBBER,b,16,6)
	for i in 32:
		var rot=b*Basis(Z,i*TAU/32.)
		for z in [.031,.052]:
			m.box(wrist+b.z*z+rot.y*.0429,Vector3(.0044,.0008,.00065),THREAD,H.CLOTH,0.,rot)
	if watch: timepiece(m,wrist,b)
	else:
		var rot=b*Basis(Z,.43)
		var tab=wrist+rot.y*.042+b.z*.042
		m.box(tab,Vector3(.035,.007,.024),SHELL,H.GLOVE,.003,rot,.001)
		m.box(tab+rot.y*.004,Vector3(.028,.003,.018),PAD,H.RUBBER,.001,rot)
		for j in [-1,0,1]:
			m.box(tab+rot.y*.006+rot.x*j*.006,Vector3(.002,.001,.012),"938361",H.CLOTH,0.,rot)

# Follow the palm surface for the leather inlay and its two lines of stitching.
static func glove_shell(m,sections,side):
	var rings=[]
	for i in sections.size()-1:
		var a=Vector3(sections[i][0],sections[i][1],sections[i][2])
		var b=Vector3(sections[i+1][0],sections[i+1][1],sections[i+1][2])
		for j in 4:
			var t=j*.25
			var center=a.lerp(b,t)
			var rx=lerpf(sections[i][3],sections[i+1][3],t)
			var ry=lerpf(sections[i][4],sections[i+1][4],t)
			var ring=PackedVector3Array()
			for k in 40:
				var ang=k*TAU/40.
				var x=cos(ang)
				var y=sin(ang)
				var fold=.00093*sin(375.*center.z+3.*x+1.6*y)*smoothstep(.028,.07,center.z)
				var panel=smoothstep(.22,.47,x*side+.32*y)
				ring.append(center+Vector3(x*(rx+fold+.0011*panel),y*(ry+fold+.0011*panel),0.))
			rings.append(ring)
	var first=m.verts.size()
	m.ink(SHELL,H.GLOVE)
	m.smooth_loft(rings,true,true)
	for j in rings.size():
		for k in 40:
			var a=k*TAU/40.
			var f=cos(a)*side+.32*sin(a)
			m.colors[first+j*40+k]=Color(SHELL).lerp(Color("242928"),smoothstep(.22,.47,f))
		if j==0 or j>rings.size()-3: continue
		for k in ([10,34] if side>0 else [10,26]):
			var p=rings[j][k]
			var q=rings[j+1][k]
			m.rod(p,q,.00083,"191e1c",H.GLOVE,6)
			var u=rings[j][k+side]
			var v=rings[j+1][k+side]
			m.rod(u,u.lerp(v,.56),.00042,"8c8875",H.CLOTH,5)

static func digit(m,points,r,profile=[],rig=null):
	var first_vertex=m.verts.size()
	# Smooth-lofted anatomical gloved finger with subdivided Catmull-Rom curvature and rounded dome tip.
	var n_pts=points.size()
	if n_pts<2: return
	var spine=[]
	var rads=[]
	var sub=3 if profile.is_empty() else 6
	for i in n_pts-1:
		var p0=points[maxi(0,i-1)]
		var p1=points[i]
		var p2=points[i+1]
		var p3=points[mini(n_pts-1,i+2)]
		var steps=sub if i<n_pts-2 else sub+1
		for s in steps:
			var u=float(s)/float(sub)
			var u2=u*u
			var u3=u2*u
			var pt=0.5*((2.*p1)+(-p0+p2)*u+(2.*p0-5.*p1+4.*p2-p3)*u2+(-p0+3.*p1-3.*p2+p3)*u3)
			var fi=float(i)+u
			var taper=r*(1.-.062*fi) if profile.is_empty() else lerpf(profile[i],profile[i+1],u)
			var joint=1.0
			if i>0 and u<.35: joint=1.+.055*(1.-u/.35)
			elif i<n_pts-2 and u>.65: joint=1.+.055*((u-.65)/.35)
			spine.append(pt)
			rads.append(taper*joint)
	var axis=(spine[1]-spine[0]).normalized()
	var b=Basis(Quaternion(Z,axis))
	var rings=[]
	var cols=16
	# Base tuck slightly inside the palm so there is zero gap at the knuckle.
	var base_r=rads[0]*.84
	rings.append(m.circle(spine[0]-axis*rads[0]*.45,b,base_r,cols))
	for i in spine.size():
		if i>0:
			var tan_dir=(spine[mini(i+1,spine.size()-1)]-spine[i-1]).normalized()
			if tan_dir.length_squared()>1e-8:
				b=Basis(Quaternion(axis,tan_dir))*b
				axis=tan_dir
		var flex=1.-.048*pow(absf(cos(PI*i/sub)),6.)
		var backing=0.
		if not profile.is_empty():
			var u=float(i)/sub
			backing=smoothstep(.35,1.3,u)*(1.-smoothstep(.76,1.,absf(u-round(u))*2.))
			flex+=.035*backing
		var rx=rads[i]*1.02*flex
		var ry=rads[i]*.92*flex
		var ring=PackedVector3Array()
		for k in cols:
			var a=TAU*k/cols
			var radial=b*Vector3(cos(a)*rx,sin(a)*ry,0.)
			if not profile.is_empty():
				var up=smoothstep(.24,.74,radial.normalized().dot(Vector3(-.45,.85,.25)))
				radial*=1.+up*(.054*backing-.032)
			ring.append(spine[i]+radial)
		rings.append(ring)
	# Smooth sculpted rounded dome fingertip.
	var tip=spine[spine.size()-1]
	var tr=rads[rads.size()-1]
	for d in [[.22,.92],[.44,.78],[.64,.55],[.78,.28]]:
		var ring=PackedVector3Array()
		for k in cols:
			var a=TAU*k/cols
			ring.append(tip+axis*tr*d[0]+b*Vector3(cos(a)*tr*d[1]*1.02,sin(a)*tr*d[1]*.88,0.))
		rings.append(ring)
	# Reverse so rings[0] is at +axis (tip) and rings[last] is at -axis (base), matching outward winding.
	rings.reverse()
	var start=m.verts.size()
	m.ink(GRIP,H.GLOVE)
	m.smooth_loft(rings,true,true)
	if not profile.is_empty():
		# Soft sewn reinforcement follows the outside of the thumb through each bend.
		for i in spine.size():
			var row=rings.size()-2-i
			for k in cols:
				var n=(rings[row][k]-spine[i]).normalized()
				var facing=n.dot(Vector3(-.45,.85,.25))
				var panel=smoothstep(.36,.66,facing)*smoothstep(.4,1.3,float(i)/sub)
				var rib=i%sub==3
				m.colors[start+row*cols+k]=Color(GRIP).lerp(Color("363a34" if rib else "494e46"),panel)
	# Reinforced curved finger gussets, with stitching on either edge.
	for j in range(2,rings.size()-2):
		for k in [2,10]:
			var a=rings[j][k]
			var end=rings[j+1][k]
			m.rod(a,end,.00053,PAD,H.GLOVE,5)
			if j%2==0: m.rod(a,a.lerp(end,.53),.00044,"767669",H.CLOTH,5)

	if rig: rig.bind_digit(m,first_vertex,points)

# Contoured carbon-fiber knuckle shell with 4 individually domed ergonomic guards.
static func knuckle_panel(m,p,b,width):
	var step=width*.24
	# Curved stitched suede base saddle hugging the back of the hand.
	m.smooth_ellipsoid(p,Vector3(width*.52,.020,.0075),GRIP,H.GLOVE,b,22,8)
	for i in 4:
		var t=float(i)-1.5
		var arch=.0026-.0018*t*t
		var q=p+b.x*step*t+b.z*(.0048+arch)+b.y*(-.0014*t*t)
		var shell=b*Basis(Z,-.09*t)
		m.box(q,Vector3(step*.91,.022,.012),PAD,H.RUBBER,.005,shell,.003)
		for k in [-1,0,1]:
			m.box(q+shell.z*.006+shell.y*k*.004,Vector3(step*.58,.0019,.0019),"535347",H.RUBBER,.0008,shell)
	for j in range(10):
		m.box(p+b.x*((j-4.5)*width*.076)-b.y*.0135+b.z*.0042,Vector3(width*.036,.0008,.0008),THREAD,H.CLOTH,.0003,b)

static func firing_hand(parent,g,full_arm=true,fabric="605f49"):
	var classic=g.style in ["pump","double_barrel","kar98"]
	var pdw=g.style=="p90"
	var key=("grip/" if full_arm else "glove/")+("pdw" if pdw else ("sidearm" if g.group==0 else "standard"))
	var rig=Pistol.new() if g.group==0 else null
	var m=H.new()
	if not H.cache.has(key):
		glove_shell(m,[
			[.046,-.108,.088,.026,.026],
			[.036,-.100,.074,.034,.033],
			[.023,-.087,.058,.040,.037],
			[.016,-.080,.044,.042,.040],
			[.016,-.079,.027,.041,.043],
			[.021,-.081,.008,.035,.044],
			[.031,-.084,-.012,.020,.041],
			[.031,-.084,-.022,.010,.030]
		],1)
		knuckle_panel(m,Vector3(.053,-.081,.010),Basis(U,1.30)*Basis(Z,PI*.5),.074)
		# Three fingers below the guard, index on trigger, sculpted thumb along grip.
		for i in 3:
			var y=-.078-i*.020
			var z=-.036+i*.005
			digit(m,[Vector3(.039,y,z+.016),Vector3(.021,y,z),Vector3(-.012,y,z-.002),Vector3(-.021,y,z+.015)],.011)
			m.smooth_ellipsoid(Vector3(.043,y,z+.012),Vector3(.0065,.0075,.0095),PAD,H.RUBBER,I,12,6)
		var trigger=Pistol.TRIGGER-Pistol.GRIP if g.group==0 else Vector3(0,-.050,-.066)
		digit(m,[Vector3(.036,-.055,-.008),Vector3(.025,-.050,-.047),
			trigger+Vector3(.012,0,-.011),trigger+Vector3(-.014,-.001,-.009)],.010,[],rig)
		digit(m,[Vector3(.016,-.087,.057),Vector3(.001,-.070,.044),Vector3(-.015,-.057,.029),Vector3(-.024,-.054,.008),Vector3(-.030,-.060,-.011)],.0135,[.024,.022,.017,.013,.011],rig)
	var node=rig.attach(m,parent,key) if rig else m.attach(parent,key)
	node.name="TriggerHand"
	if full_arm: joint_sleeve(node,Vector3(.033,-.099,.07),false,fabric)
	if pdw: node.position=Vector3(0,-.009,-.114)
	elif classic: node.position=Vector3(0,.006,.014)
	elif g.group==0: node.position=Pistol.GRIP
	return node.position+Vector3(.033,-.099,.07)

# (half width, underside, longitudinal centre) at the glove, in weapon space.
# The accessory socket is not always the surface the fingers actually touch.
static func support_contact(g,mount,under):
	if g.group==0: return Vector3.ZERO
	var p=mount
	if under==2: return Vector3(.016,p.y,p.z)
	if under==1: return Vector3(.014,p.y-.023,p.z)
	if under==4:
		# Behind the bipod clamp, clear of the folded legs.
		p.z+=.076
	match g.style:
		"bizon":
			p.x=.033 if g.atts.magazine==3 else .027
			p.y=-.036-p.x
			p.z=-.277
		"pump": p.x=.030
		"p90": p.z=-.229; p.y=-.067
		"m4": p.x=.029
		"origin12": p.x=.030
		"double_barrel": p.x=.018
		"m249":
			if under!=4: p.y=-.036; p.x=.031
		"flak": p.x=.025; p.y=-.014
		"railgun": p.y=-.014
	return p

static func support_hand(parent,g,mount,under,full_arm=true,fabric="605f49"):
	var sidearm=g.group==0
	var vertical=not sidearm and under==2
	var angled=not sidearm and under==1
	var contact=support_contact(g,mount,under)
	var pose="sidearm" if sidearm else ("vertical" if vertical else ("angled" if angled else "cradle"))
	var key="support/%s/%d"%[pose,roundi(contact.x*1000.)]
	var rig=Pistol.new()
	var m=H.new()
	if not H.cache.has(key):
		if sidearm:
			var radius=.030
			glove_shell(m,[
				[-radius-.018,-.068,.064,.026,.027],
				[-radius-.013,-.061,.048,.032,.034],
				[-radius-.011,-.055,.028,.034,.039],
				[-radius-.011,-.052,.008,.033,.042],
				[-radius-.012,-.052,-.011,.026,.040],
				[-radius-.014,-.052,-.028,.013,.031]
			],-1)
			knuckle_panel(m,Vector3(-radius-.038,-.050,.006),Basis(U,-1.47)*Basis(Z,-PI*.5),.075)
			for i in 4:
				var y=-.024-i*.020
				var z=-.047+i*.004
				digit(m,[Vector3(-.043,y,-.008),Vector3(-.031,y,z+.005),
					Vector3(.002,y,z),Vector3(.025-i*.003,y,z+.013)],.0106-i*.0005,[],rig)
				m.smooth_ellipsoid(Vector3(-radius-.020,y,z+.008),Vector3(.0065,.0075,.010),PAD,H.RUBBER,I,12,6)
			digit(m,[Vector3(-radius-.015,-.053,.040),Vector3(-radius-.012,-.033,.022),Vector3(-radius-.011,-.018,.001),Vector3(-radius-.007,-.010,-.028),Vector3(-radius+.002,-.008,-.065)],.012,[.021,.019,.015,.012,.010],rig)
		elif vertical:
			# Curl the fingertips around the 32 mm shaft. Keep the palm behind it.
			glove_shell(m,[
				[-.033,-.066,.062,.025,.026],[-.031,-.059,.043,.031,.034],
				[-.035,-.054,.024,.027,.039],[-.038,-.052,.005,.022,.041],
				[-.038,-.052,-.014,.020,.038],[-.035,-.053,-.026,.011,.029]
			],-1)
			knuckle_panel(m,Vector3(-.057,-.050,.006),Basis(U,-1.47)*Basis(Z,-PI*.5),.075)
			for i in 4:
				var y=-.024-i*.020
				var curl=.012-.002*i
				digit(m,[Vector3(-.037,y,-.007),Vector3(-.020,y,-.018),
					Vector3(.001,y,-.026),Vector3(.020,y,-.015),Vector3(.023,y,curl)],.0105-i*.0005,[],rig)
			digit(m,[Vector3(-.037,-.048,.035),Vector3(-.018,-.029,.031),
				Vector3(.004,-.017,.026),Vector3(.021,-.015,.017)],.013,[.019,.015,.012,.010],rig)
		else:
			var w=contact.x
			glove_shell(m,[
				[-w-.041,-.044,.079,.027,.026],
				[-w-.033,-.036,.058,.033,.031],
				[-w-.024,-.025,.035,.029,.029],
				[-w-.021,-.019,.010,.025,.028],
				[-w-.019,-.016,-.014,.022,.026],
				[-w-.018,-.015,-.034,.020,.021],
				[-w-.014,-.015,-.048,.013,.014]
			],-1)
			knuckle_panel(m,Vector3(-w-.040,-.012,.003),Basis(U,-PI*.5)*Basis(X,-.38),.080)
			for i in 4:
				var z=-.032+.021*i
				# Trace the ramp and the rear stop of the angled foregrip.
				var y=[-.009,-.004,.004,.006][i] if angled else 0.
				var reach=[.022,.019,.013,.012][i] if angled else [.034,.039,.033,.022][i]
				var r=.0115-.00055*i
				digit(m,[Vector3(-w-.019,-.019,z),Vector3(-w*.54,y-r-.002,z),
					Vector3(w*.62,y-r,z),Vector3(w+.008,y+.002,z),
					Vector3(w+.009,y+reach*.60,z),Vector3(w+.007,y+reach,z-.002)],r,[],rig)
				m.smooth_ellipsoid(Vector3(-w-.033,-.019,z),Vector3(.006,.011,.0075),PAD,H.RUBBER,Basis(Z,-.23),12,6)
			digit(m,[Vector3(-w-.025,-.024,.044),Vector3(-w-.022,-.005,.028),Vector3(-w-.015,.011,.006),Vector3(-w-.011,.019,-.020),Vector3(-w-.009,.019,-.048)],.0135,[.021,.020,.016,.013,.011],rig)
	var hand=rig.attach(m,parent,key)
	hand.name="SupportHand"
	hand.position=Pistol.SUPPORT if sidearm else Vector3(0,contact.y,contact.z)
	hand.set_meta("grip_radius",contact.x)
	var joint=Vector3(-.043 if sidearm else -.032,-.064,.047) if sidearm or vertical else Vector3(-contact.x-.039,-.041,.062)
	if full_arm: joint_sleeve(hand,joint,not sidearm,fabric)
	return hand.position+joint

static func hip_position(g):
	# A small eye-relief adjustment by receiver length keeps the muzzle
	# readable without scaling the hands or moving the ADS sight line.
	var reference=[.21,.39,.69,.61,.82,.77,.63][g.group]
	var depth=clampf((g.length-reference)*.29,-.027,.031)
	return base_hip(g)+Z*depth

static func base_hip(g):
	match g.group:
		0: return Vector3(.151,-.128,-.389)
		1: return Vector3(.205,-.155,-.388 if g.style=="p90" else -.342)
		2: return Vector3(.213,-.163,-.375 if g.style in ["ksg","aa12"] else -.323)
		3: return Vector3(.211,-.157,-.365 if g.style=="ram7" else -.319)
		4: return Vector3(.211,-.165,-.329)
		5: return Vector3(.217,-.164,-.339)
		_: return Vector3(.214,-.16,-.33)

static func model(parent,g,display=false,fabric="605f49",high=true,design=-1):
	var root=pivot(parent)
	var bolt=pivot(root)
	var pump=pivot(root)
	var mag=preload("res://magazine_pair.gd").new()
	root.add_child(mag)
	pump.name="Action"
	mag.name="Magazine"
	bolt.name="Slide"
	var atts=g.get("atts",Arsenal.empty_loadout())
	var spec=Arsenal.spec(g.id)
	var ry=rail_y(g)
	var sight=sight_height(g)
	var opt_id=int(atts.get("optic",0))
	var key_base=("cad/%d" if high else "cad-low/%d")%g.id
	var frame_key="%s/f/%d%d%d%d"%[key_base,opt_id,int(atts.get("muzzle",0)),int(atts.get("underbarrel",0)),int(atts.get("stock",0))]
	if spec.style in ["pump","double_barrel","kar98"]: frame_key+="/m%d"%int(atts.get("magazine",0))
	var slide_key="%s/sl/%d%d"%[key_base,opt_id,int(atts.get("stock",0))]
	var hinged_sight=spec.style in ["m249","pkm"]
	var pump_key="%s/pm/%d"%[key_base,int(atts.get("underbarrel",0))]
	if hinged_sight: pump_key+="/%d"%opt_id
	if spec.style=="double_barrel": pump_key+="/%d/%d"%[opt_id,int(atts.get("muzzle",0))]
	var mag_key="%s/mg/%d"%[key_base,int(atts.get("magazine",0))]
	var stock_key="%s/st/%d"%[key_base,int(atts.get("stock",0))]
	var frame=H.new()
	var slide=H.new()
	var action=H.new()
	var clip=H.new()
	for piece in [frame,slide,action,clip]: piece.compact_weapon=not high
	var glass_info={}
	if (g.group>0 and not mounts.has(g.id)) or not H.cache.has(frame_key) or not H.cache.has(slide_key) or not H.cache.has(pump_key) or not H.cache.has(mag_key):
		match g.group:
			0: Compact.pistol(frame,slide,clip,g,spec,atts,ry,sight)
			1: mounts[g.id]=Compact.smg(frame,slide,clip,g,spec,atts,ry,sight)
			_: mounts[g.id]=Heavy.heavy(frame,slide,action,clip,g,spec,atts,ry,sight)
		if opt_id>0:
			glass_info=Parts.optic(action if hinged_sight else frame,g,opt_id,ry,sight,spec.trim)
	elif opt_id>0:
		var z=-.070 if g.group==0 else (-.150 if opt_id==4 else -.120)
		match opt_id:
			1: glass_info={"pos":Vector3(0,sight,z+.003),"size":Vector2(.042,.042),"scope":false}
			2: glass_info={"pos":Vector3(0,sight,z+.002),"size":Vector2(.044,.040),"scope":false}
			3: glass_info={"pos":Vector3(0,sight,z+.024),"size":Vector2(.046,.046),"scope":false}
			4: glass_info={"pos":Vector3(0,sight,z+.124),"size":Vector2(.0568,.0568),"scope":true}
	if spec.style=="m4" or WeaponShell.has(spec.style):
		for piece in [frame,slide,action,clip]: WeaponShell.finish(piece)
	var metal=[frame.attach(root,frame_key),slide.attach(bolt,slide_key),
		action.attach(pump,pump_key)]
	var mag_mesh=clip.attach(mag,mag_key)
	if mag_mesh and clip.has_meta("floor_grip"):
		mag_mesh.mesh.set_meta("floor_grip",clip.get_meta("floor_grip"))
	mag.setup(mag_mesh,g)
	if not mag.bodies.is_empty(): metal.append_array(mag.bodies)
	elif mag_mesh: metal.append(mag_mesh)
	if not glass_info.is_empty():
		glass(pump if hinged_sight else root,glass_info.pos,glass_info.size,glass_info.scope)
	if g.group>0:
		var rear=H.new()
		rear.compact_weapon=not high
		if not H.cache.has(stock_key): Parts.stock_assembly(rear,g,spec,int(atts.get("stock",0)))
		if spec.style=="m4" or WeaponShell.has(spec.style): WeaponShell.finish(rear)
		var stock=rear.attach(root,stock_key)
		metal.append(stock)
		# Shorten the shoulder end in first person so it clears the camera when aiming.
		if not display and not spec.bullpup and spec.style!="aa12": stock.scale.z=.82
	var pap_skin=clampi(int(g.atts.get("pap_skin",2 if g.atts.get("fracture",false) else 1)),0,3)
	var pap_dark=bool(g.atts.get("pap_dark",false))
	var show_pap=g.level>0 and pap_skin>0
	var el2=int(g.get("infusion2",-1))
	if el2==g.infusion: el2=-1
	var oc_frac=clampf(float(g.get("oc_level",0))/float(R.FORGE_MAX-R.NORMAL_FORGE_MAX),0.0,1.0)
	if g.camo>0 and not show_pap:
		for piece in metal:
			if piece: piece.set_instance_shader_parameter("camo",float(g.camo))
	if g.level>0:
		# Never recolor shared meshes, attachments on other weapons or gloves.
		var color=Color(R.TINT[g.infusion]).srgb_to_linear()
		for piece in metal:
			if not piece: continue
			piece.set_instance_shader_parameter("resonance",Vector3(color.r,color.g,color.b))
			piece.set_instance_shader_parameter("element2",float(el2))
			piece.set_instance_shader_parameter("overclock",oc_frac)
			piece.set_instance_shader_parameter("pap_dark",1.0 if pap_dark else 0.0)
			if show_pap:
				piece.set_instance_shader_parameter("grade",float(g.level)/R.FORGE_MAX)
				piece.set_instance_shader_parameter("fracture",2.0 if pap_skin==3 else (1.0 if pap_skin==2 else 0.0))
				piece.set_instance_shader_parameter("element",float(g.infusion))
	if display: return root
	var ub_id=int(atts.get("underbarrel",0))
	# Only the first-person model owns the skinned sleeves. World models and
	# the weapon editor return above and retain their independent hand sockets.
	var right=FPHand.new()
	right.setup(root,g,false,Vector3.ZERO,fabric,high,false,design)
	if not g.akimbo:
		var forward=pump if spec.style in ["pump","ksg","double_barrel"] else root
		var point=Pistol.SUPPORT if g.group==0 else support_contact(g,mounts[g.id],ub_id)
		var left=FPHand.new()
		left.setup(forward,g,true,point,fabric,high,false,design)
	if g.group==0:
		var f_bot=-.038 if spec.style=="deagle" else -.034
		var p_ub_z=(-.106+(-g.length+.010))*.5
		if ub_id in [1,3]:
			var l_y=f_bot-(.016 if ub_id==3 else .014)
			var l_z=p_ub_z-(.028 if ub_id==3 else .026)
			laser_beam(root,Vector3(.009 if ub_id==3 else 0.,l_y,l_z),4.0)
		if spec.style!="revolver":
			var sx=-.0206 if spec.style=="deagle" else (-.0156 if spec.style=="m1911" else -.0176)
			H.lettering(bolt,Vector3(sx,.006,-g.length*.52),g.name.to_upper()+" / N-%02d"%(g.id+1),"c5bca4",.000090,"mono",Basis(U,-PI/2))
	else:
		var mount=mounts[g.id]
		if ub_id==3: laser_beam(pump if spec.style=="double_barrel" else root,Vector3(mount.x+.012,.016,mount.z-.04),5.5)
		var serial=H.lettering(root,Vector3(-.0245,-.016,-.156),g.name.to_upper()+" • %03d"%(g.id+1),"c3b699",.000105,"mono",Basis(U,-PI/2))
		serial.visibility_range_end=1.
	var barrel_y=.015 if spec.style=="revolver" else (.016 if spec.style in ["pump","ksg"] else (.018 if spec.style=="double_barrel" else (.012 if spec.style in ["origin12","aa12","flak"] else (-.014 if spec.style=="vector" else (.010 if (g.group==0 or spec.style in ["ram7","aug_smg"]) else .008)))))
	var flash=pivot(root)
	flash.position=Vector3(0,barrel_y,-g.length-(.030+muzzle_extra(atts,spec.style)))
	var flare=MeshInstance3D.new()
	flare.name="Plume"
	flare.mesh=QuadMesh.new()
	var plume_scale=0.42 if g.mods.suppressed else 1.0
	flare.mesh.size=Vector2.ONE*[.31,.375,.59,.444,.53,.483,.51][g.group]*plume_scale
	var material=ShaderMaterial.new()
	material.shader=preload("res://muzzle.gdshader")
	material.set_shader_parameter("sparks",H.pattern)
	material.set_shader_parameter("arc",g.group==6)
	if g.level>0:
		material.set_shader_parameter("tint",Color(R.TINT[g.infusion]))
		material.set_shader_parameter("tint2",Color(R.TINT[el2]) if el2>=0 else Color(0.,0.,0.,0.))
	flare.mesh.material=material
	flare.position=-Z*.038
	flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash.add_child(flare)
	flash.visible=false
	return [root,flash,bolt,pump,mag,sight]
