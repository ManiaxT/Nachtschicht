extends RefCounted

const R=preload("res://rules.gd")
const H=preload("res://workshop.gd")
const Arsenal=preload("res://arsenal.gd")
const Parts=preload("res://weapon_parts.gd")
const Compact=preload("res://guns_compact.gd")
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
const GRIP="504c3c"
const GLASS=preload("res://lens.gdshader")

static func pivot(parent):
	var child=Node3D.new()
	parent.add_child(child)
	return child

static func muzzle_extra(atts):
	match int(atts.get("muzzle",0)):
		1: return .042
		2: return .138
		3: return .068
		4: return .096
	return 0.

static func bounds_z(g):
	var atts=g.get("atts",Arsenal.empty_loadout())
	var spec=Arsenal.spec(g.id)
	var front=-(g.length+.05+muzzle_extra(atts))
	var rear=.06 if g.group==0 else (.20 if (spec.bullpup or spec.style=="aa12") else (.23 if int(atts.get("stock",0))==2 else .29))
	return Vector2(front,rear)

static func rail_y(g):
	if g.group==0:
		match Arsenal.spec(g.id).style:
			"deagle": return .038
			"revolver": return .040
			_: return .030
	match Arsenal.spec(g.id).style:
		"holger": return .072
		"p90": return .068
		"scar": return .056
		"needler": return .054
		"flak": return .052
		"m249","pkm": return .050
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
			"p90": return .090
			"scar": return .080
			"needler": return .078
			"flak": return .076
			"m249","pkm": return .074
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

static func eject(parent,group,id=-1):
	if group==6 or id==3: return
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

static func timepiece(m,wrist,b):
	var normal=Vector3(-.26,.94,.46).slide(b.z).normalized()
	var watch=Basis(b.z.cross(normal),b.z,normal)
	var q=wrist+b.z*.042+normal*.045
	m.cyl(q,.026,.010,B,H.DIAL,watch,30,.002)
	m.cyl(q+normal*.005,.024,.005,D,H.DIAL,watch,30)
	m.ring(q+normal*.006,.0255,.0218,.006,"666852",H.DIAL,watch,32)
	for k in 12:
		var rot=watch*Basis(Z,k*TAU/12.)
		m.box(q+normal*.009+rot.y*.018,Vector3(.0014,.004 if k%3==0 else .002,.001),"eee0b2",H.DIAL,0.,rot)
	var pp=q+normal*.011
	m.rod(pp,pp+watch.y*.009+watch.x*.006,.0013,"f0d7b1",H.DIAL)
	m.rod(pp,pp+watch.y*.006-watch.x*.014,.0013,"dfebb1",H.DIAL)

# Arm geometry is built relative to the contact point, not the muzzle.
# X runs across the grip, +Y up, -Z along the barrel.
static var mounts={}
const PAD="252825"
const SEAM="101619"
const SHELL="786a50"
const THREAD="b8aa84"

static func sleeve(m,wrist,left,compact=false):
	var end=Vector3(-.428 if left else .224,-.237,.388 if left else .243)
	if compact: end=Vector3(-.249,-.222,.243)
	var b=Basis(Quaternion(Z,(end-wrist).normalized()))
	tactical_cuff(m,wrist,b,end.distance_to(wrist),left and not compact)

static func tactical_cuff(m,wrist,b,length,watch,with_cuff=true):
	# Sleeves taper at the wrist. Offset each seam and pleat around the arm
	# so that folds don't form a stack of concentric rings.
	var previous=[]
	var rows=26
	for j in range(rows,-1,-1):
		var t=float(j)/rows
		var distance=lerpf(.069,length,t)
		var rad=lerpf(.045,.072,sqrt(t))
		var ring=[]
		for k in 24:
			var a=k*TAU/24
			var wave=sin(5.1*t*TAU+1.79*sin(a+.7)+t*cos(3*a))
			var fold=.005*wave+.004*sin(3*a-8*t)+.0023*cos(6*a+4*t)
			var r=rad+fold*smoothstep(0.,.09,t)
			ring.append(wrist+b*Vector3(cos(a)*r,sin(a)*r*.91,distance))
		if j<rows:
			m.ink("605f49",H.FATIGUES)
			m.bridge(previous,ring)
			for k in [3,4,16]:
				m.rod(previous[k],ring[k],.00145,"484532",H.CLOTH,6)
		previous=ring
	if with_cuff:
		cuff_band(m,wrist,b,watch)

static func cuff_band(m,wrist,b,watch):
	m.turned(wrist,b,[[.104,.043],[.083,.049],[.073,.046],[.067,.042],[.021,.04],[.003,.034],[-.016,.031]],SHELL,H.GLOVE,18)
	m.cyl(wrist+b.z*.041,.043,.039,PAD,H.GLOVE,b,24,.003)
	for a in [.028,.058]: m.ring(wrist+b.z*a,.044,.042,.002,SEAM,H.RUBBER,b,24)
	for along in [.022,.061,.071]:
		m.ring(wrist+b.z*along,.044,.040,.0027,PAD,H.CLOTH,b,24)
	for arc in 32:
		var frame=b*Basis(Z,arc*TAU/32.)
		m.box(wrist+b.z*.055+frame.y*.043,Vector3(.0046,.001,.0011),"8c8165",H.CLOTH,.0004,frame)
	if watch: timepiece(m,wrist,b)

static func digit(m,points,r):
	# Continuous glove over the finger joints, with tapered padded fingertips.
	var prev=[]
	var axis=(points[1]-points[0]).normalized()
	var b=Basis(Quaternion(Z,axis))
	var last=points.size()-1
	for i in points.size():
		var a=points[i]
		var t=r*(1.-.058*i)
		if i>0:
			var tangent=(points[mini(i+1,last)]-points[i-1]).normalized()
			b=Basis(Quaternion(axis,tangent))*b
			axis=tangent
		var offsets=[[-.62,.65],[0.,1.]] if i==0 else ([[-.4,.99],[.0,.95],[.48,.71],[.67,.33]] if i==last else [[-.32,.97],[0.,1.05],[.26,.98]])
		for row in offsets:
			var ring=m.circle(a+axis*row[0]*t,b,t*row[1],12)
			m.ink(PAD if i==last else GRIP,H.GLOVE)
			if not prev.is_empty(): m.bridge(ring,prev)
			else:
				var back=ring.duplicate()
				back.reverse()
				m.face(back,-axis)
			prev=ring
		if i>0 and i<last:
			m.ring(a,t*1.058,t*.953,.0014,SEAM,H.RUBBER,b,12)
	m.face(prev,axis)

# A stitched leather surround carries four separate rubber guards.
static func knuckle_panel(m,p,b,width):
	var step=width*.25
	m.box(p,Vector3(width,.039,.009),GRIP,H.GLOVE,.011,b,.003)
	for i in 4:
		var t=float(i)-1.5
		var q=p+b.x*step*t+b.z*.005+b.y*(.002*t*t)
		m.box(q,Vector3(step*.91,.022,.011),PAD,H.RUBBER,.007,b,.004)
		for j in [-1,1]:
			m.box(q+b.y*j*.0035+b.z*.0056,Vector3(step*.55,.0017,.0013),"44463d",H.RUBBER,.0006,b)
	for j in range(12):
		m.box(p+b.x*((j-5.5)*width*.068)-b.y*.015+b.z*.0046,Vector3(width*.041,.00087,.0009),THREAD,H.CLOTH,.00032,b)

static func firing_hand(parent,g):
	var classic=g.style in ["pump","double_barrel","kar98"]
	var pdw=g.style=="p90"
	var key="grip/"+("pdw" if pdw else ("sidearm" if g.group==0 else "standard"))
	var m=H.new()
	if not H.cache.has(key):
		var wrist=Vector3(.033,-.099,.07)
		sleeve(m,wrist,false)
		# Join the heel of the hand to the wrist without an exposed end cap.
		var palm=[]
		m.ink(SHELL,H.GLOVE)
		for a in [[.044,-.111,.091,.022,.026],[.033,-.099,.071,.034,.036],[.019,-.084,.049,.043,.041],[.016,-.075,.029,.041,.046],[.025,-.078,.003,.032,.044],[.033,-.081,-.017,.017,.036]]:
			var ring=m.corners(Vector3(a[0],a[1],a[2]),a[3],a[4],.023,I,5)
			if not palm.is_empty(): m.bridge(palm,ring)
			else: m.face(ring,Z)
			palm=ring
		palm.reverse()
		m.face(palm,-Z)
		# Reinforced thumb web and padded back of the firing glove.
		m.box(Vector3(.002,-.071,.041),Vector3(.048,.061,.041),GRIP,H.GLOVE,.019,Basis(X,.31),.015)
		knuckle_panel(m,Vector3(.053,-.081,.013),Basis(U,1.30)*Basis(Z,PI*.5),.078)
		for i in 3:
			var p=Vector3(-.017+.01*i,-.063,.043)
			m.rod(p,p+Vector3(.007,-.021,.021),.0014,PAD,H.CLOTH,6)
		if g.group==0:
			# The backstrap sits below the slide and follows the heel of the palm.
			var rot=Basis(X,-.96)*Basis(U,.18)
			var q=Vector3(.022,-.055,.058)
			m.box(q,Vector3(.061,.053,.016),GRIP,H.GLOVE,.014,rot,.005)
			for i in [-1,0,1]:
				m.box(q+rot.y*i*.011+rot.z*.009,Vector3(.046,.008,.005),PAD,H.RUBBER,.004,rot,.002)
			for i in range(-4,5):
				m.box(q+rot.x*i*.005+rot.y*.018+rot.z*.008,Vector3(.003,.001,.001),THREAD,H.CLOTH,.0003,rot)
		if pdw:
			m.box(Vector3(.001,-.082,.001),Vector3(.042,.072,.054),GRIP,H.GLOVE,.016,I,.010,6)
		# Three fingers below the guard, index inside it, thumb alongside the grip.
		for i in 3:
			var y=-.078-i*.020
			var z=-.027+i*.004
			digit(m,[Vector3(.039,y,z+.016),Vector3(.021,y,z),Vector3(-.012,y,z-.002),Vector3(-.021,y,z+.015)],.011)
			m.box(Vector3(.049,y,z+.017),Vector3(.009,.016,.018),PAD,H.RUBBER,.004,I,.003)
		digit(m,[Vector3(.036,-.055,-.008),Vector3(.025,-.048,-.049),Vector3(.014,-.048,-.069),Vector3(-.004,-.05,-.070)],.010)
		digit(m,[Vector3(-.009,-.064,.033),Vector3(-.024,-.056,.014),Vector3(-.026,-.049,-.008),Vector3(-.025,-.044,-.022)],.014)
	var node=m.attach(parent,key)
	node.name="TriggerHand"
	if pdw: node.position=Vector3(0,-.009,-.114)
	elif classic: node.position=Vector3(0,.006,.014)
	elif g.group==0: node.position=Z*.006

static func support_hand(parent,g,mount,under):
	var sidearm=g.group==0
	var vertical=not sidearm and under==2
	var angled=not sidearm and under==1
	var key="support/"+("sidearm" if sidearm else g.style+"/"+str(under))
	var m=H.new()
	if not H.cache.has(key):
		if sidearm or vertical:
			var radius=.030 if sidearm else .016
			var wrist=Vector3(-radius-.013,-.064,.047)
			sleeve(m,wrist,true,sidearm)
			m.box(wrist+Vector3(.002,.007,-.014),Vector3(.065,.067,.072),SHELL,H.GLOVE,.028,Basis(X,.22),.018)
			m.turned(Vector3(-radius-.008,-.048,.019),I,[[.039,.016],[.028,.027],[.010,.033],[-.009,.030],[-.027,.023]],SHELL,H.GLOVE,18)
			m.rod(Vector3(-radius-.012,-.038,.014),Vector3(-radius-.008,-.020,-.014),.021,SHELL,H.GLOVE,18)
			knuckle_panel(m,Vector3(-radius-.039,-.05,.006),Basis(U,-1.47)*Basis(Z,-PI*.5),.077)
			m.box(Vector3(-radius-.010,-.054,.004),Vector3(.039,.081,.064),SHELL,H.GLOVE,.016,I,.012,6)
			for i in 4:
				var y=-.023-i*.020
				var z=-radius-.009+i*.002
				digit(m,[Vector3(-radius-.013,y,.006),Vector3(-radius-.005,y,z+.006),Vector3(.005,y,z),Vector3(radius*.82,y,z+.009)],.0105)
				m.box(Vector3(-radius-.022,y,z+.009),Vector3(.012,.017,.024),PAD,H.RUBBER,.005,I,.003)
			digit(m,[Vector3(-radius-.011,-.032,.027),Vector3(-radius-.009,-.008,-.005),Vector3(-radius-.006,-.003,-.032),Vector3(-radius-.001,-.005,-.054 if sidearm else -.028)],.012)
		else:
			var w=mount.x
			var wrist=Vector3(-w-.039,-.041,.062)
			sleeve(m,wrist,true)
			m.rod(wrist+Z*.012,Vector3(-w-.006,-.022,.013),.031,GRIP,H.GLOVE,18)
			knuckle_panel(m,Vector3(-w-.034,-.012,.003),Basis(U,-PI*.5)*Basis(X,-.38),.082)
			m.box(Vector3(-w-.009,-.018,.004),Vector3(.048,.051,.092),SHELL,H.GLOVE,.022,I,.015,6)
			m.box(Vector3(-w-.033,-.006,.049),Vector3(.03,.012,.029),GRIP,H.GLOVE,.005,Basis(X,.29),.004)
			for i in 4:
				var z=-.033+.022*i
				var y=-.010+(.26*z if angled else 0.)
				digit(m,[Vector3(-w-.015,y-.013,z),Vector3(-.008,y,z),Vector3(w+.003,y+.005,z),Vector3(w+.007,y+.033,z)],.011)
				m.box(Vector3(-w-.035,-.021,z),Vector3(.009,.026,.015),SEAM,H.RUBBER,.004,Basis(Z,-.23),.003)
			digit(m,[Vector3(-w-.018,-.003,.034),Vector3(-w-.011,.016,.009),Vector3(-w-.009,.024,-.027),Vector3(-w-.007,.021,-.050)],.014)
	var hand=m.attach(parent,key)
	hand.name="SupportHand"
	hand.position=Vector3(0,-.058,.002) if sidearm else Vector3(0,mount.y-(.024 if angled else 0.),mount.z)

static func hip_position(g):
	match g.group:
		0: return Vector3(.151,-.128,-.389)
		1: return Vector3(.205,-.155,-.388 if g.style=="p90" else -.342)
		2: return Vector3(.213,-.163,-.375 if g.style in ["ksg","aa12"] else -.323)
		3: return Vector3(.211,-.157,-.365 if g.style=="ram7" else -.319)
		4: return Vector3(.211,-.165,-.329)
		5: return Vector3(.217,-.164,-.339)
		_: return Vector3(.214,-.16,-.33)

static func model(parent,g,display=false):
	var root=pivot(parent)
	var bolt=pivot(root)
	var pump=pivot(root)
	var mag=pivot(root)
	var atts=g.get("atts",Arsenal.empty_loadout())
	var spec=Arsenal.spec(g.id)
	var ry=rail_y(g)
	var sight=sight_height(g)
	var opt_id=int(atts.get("optic",0))
	var key_base="cad/%d"%g.id
	var frame_key="%s/f/%d%d%d%d"%[key_base,opt_id,int(atts.get("muzzle",0)),int(atts.get("underbarrel",0)),int(atts.get("stock",0))]
	var slide_key="%s/sl/%d%d"%[key_base,opt_id,int(atts.get("stock",0))]
	var pump_key="%s/pm/%d"%[key_base,int(atts.get("underbarrel",0))]
	var mag_key="%s/mg/%d"%[key_base,int(atts.get("magazine",0))]
	var stock_key="%s/st/%d"%[key_base,int(atts.get("stock",0))]
	var frame=H.new()
	var slide=H.new()
	var action=H.new()
	var clip=H.new()
	var glass_info={}
	if (g.group>0 and not mounts.has(g.id)) or not H.cache.has(frame_key) or not H.cache.has(slide_key) or not H.cache.has(pump_key) or not H.cache.has(mag_key):
		match g.group:
			0: Compact.pistol(frame,slide,clip,g,spec,atts,ry,sight)
			1: mounts[g.id]=Compact.smg(frame,slide,clip,g,spec,atts,ry,sight)
			_: mounts[g.id]=Heavy.heavy(frame,slide,action,clip,g,spec,atts,ry,sight)
		if opt_id>0:
			glass_info=Parts.optic(frame,g,opt_id,ry,sight,spec.trim)
	elif opt_id>0:
		var z=-.070 if g.group==0 else (-.150 if opt_id==4 else -.120)
		match opt_id:
			1: glass_info={"pos":Vector3(0,sight,z+.003),"size":Vector2(.042,.042),"scope":false}
			2: glass_info={"pos":Vector3(0,sight,z+.002),"size":Vector2(.044,.040),"scope":false}
			3: glass_info={"pos":Vector3(0,sight,z+.024),"size":Vector2(.046,.046),"scope":false}
			4: glass_info={"pos":Vector3(0,sight,z+.124),"size":Vector2(.056,.056),"scope":true}
	var metal=[frame.attach(root,frame_key),slide.attach(bolt,slide_key),
		action.attach(pump,pump_key)]
	clip.attach(mag,mag_key)
	if not glass_info.is_empty():
		glass(root,glass_info.pos,glass_info.size,glass_info.scope)
	if g.group>0:
		var rear=H.new()
		if not H.cache.has(stock_key): Parts.stock_assembly(rear,g,spec,int(atts.get("stock",0)))
		var stock=rear.attach(root,stock_key)
		metal.append(stock)
		# Shorten the shoulder end in first person so it clears the camera when aiming.
		if not display and not spec.bullpup and spec.style!="aa12": stock.scale.z=.82
	if g.level>0:
		# Never recolor shared meshes, attachments on other weapons or gloves.
		var color=Color(R.TINT[g.infusion]).srgb_to_linear()
		for piece in metal:
			if not piece: continue
			piece.set_instance_shader_parameter("grade",float(g.level)/R.FORGE_MAX)
			piece.set_instance_shader_parameter("element",float(g.infusion))
			piece.set_instance_shader_parameter("resonance",Vector3(color.r,color.g,color.b))
	if display: return root
	var ub_id=int(atts.get("underbarrel",0))
	firing_hand(root,g)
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
		if not g.akimbo: support_hand(root,g,Vector3.ZERO,ub_id)
	else:
		var mount=mounts[g.id]
		var forward=pump if spec.style in ["pump","ksg"] else root
		support_hand(forward,g,mount,ub_id)
		if ub_id==3: laser_beam(root,Vector3(mount.x+.012,.016,mount.z-.04),5.5)
		var serial=H.lettering(root,Vector3(-.0245,-.016,-.156),g.name.to_upper()+" • %03d"%(g.id+1),"c3b699",.000105,"mono",Basis(U,-PI/2))
		serial.visibility_range_end=1.
	var barrel_y=.015 if spec.style=="revolver" else (.016 if spec.style in ["pump","ksg"] else (.018 if spec.style=="double_barrel" else (.012 if spec.style in ["origin12","aa12","flak"] else (-.014 if spec.style=="vector" else (.010 if (g.group==0 or spec.style in ["ram7","aug_smg"]) else .008)))))
	var flash=pivot(root)
	flash.position=Vector3(0,barrel_y,-g.length-(.030+muzzle_extra(atts)))
	var flare=MeshInstance3D.new()
	flare.name="Plume"
	flare.mesh=QuadMesh.new()
	var plume_scale=0.42 if g.mods.suppressed else 1.0
	flare.mesh.size=Vector2.ONE*[.31,.375,.59,.444,.53,.483,.51][g.group]*plume_scale
	var material=ShaderMaterial.new()
	material.shader=preload("res://muzzle.gdshader")
	material.set_shader_parameter("sparks",H.pattern)
	material.set_shader_parameter("arc",g.group==6)
	if g.level>0: material.set_shader_parameter("tint",Color(R.TINT[g.infusion]))
	flare.mesh.material=material
	flare.position=-Z*.038
	flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash.add_child(flare)
	flash.visible=false
	return [root,flash,bolt,pump,mag,sight]
