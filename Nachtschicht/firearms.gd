extends RefCounted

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
const GRIP="222426"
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
	var q=wrist+b.z*.045+normal*.063
	m.cyl(q,.036,.012,B,H.DIAL,watch,30,.002)
	m.cyl(q+normal*.006,.032,.006,D,H.DIAL,watch,30)
	m.ring(q+normal*.007,.035,.029,.008,"ad8b59",H.DIAL,watch,32)
	for k in 12:
		var rot=watch*Basis(Z,k*TAU/12.)
		m.box(q+normal*.01+rot.y*.024,Vector3(.002,.006 if k%3==0 else .003,.001),"eee0b2",H.DIAL,0.,rot)
	var pp=q+normal*.011
	m.rod(pp,pp+watch.y*.012+watch.x*.009,.0018,"f0d7b1",H.DIAL)
	m.rod(pp,pp+watch.y*.008-watch.x*.018,.0018,"dfebb1",H.DIAL)

static func hand(parent,left,offset):
	var key="support" if left else "palm"
	var m=H.new()
	if not H.cache.has(key):
		var side=-1. if left else 1.
		var wrist=Vector3(.061*side,-.125,.074)
		var lower=Vector3((.32 if left else .221)*side,-.304,.329 if left else .168)
		var b=Basis(Quaternion(Z,(lower-wrist).normalized()))
		var length=lower.distance_to(wrist)
		m.turned(wrist,b,[[length,.094],[length*.71,.081],[.087,.059],[.068,.064],[.045,.056],[.034,.059],[.016,.054],[0.,.047]],"303739",H.CLOTH,24)
		m.cyl(wrist+b.z*.041,.061,.043,"22272b",H.CLOTH,b,20,.002)
		if left: timepiece(m,wrist,b)
		m.rod(wrist+b.z*.02,Vector3(.027*side,-.1,.018),.046,GRIP,H.CLOTH,18)
		m.box(Vector3(.015*side,-.092,.024),Vector3(.094,.088,.113),"28292b",H.CLOTH,.037,I,.022,6)
		for i in 4:
			var p=Vector3(.041*side,-.096,.057-i*.029)
			m.cyl(p-X*side*.043,.016,.103,D,H.RUBBER,S,14,.006)
			m.box(p+X*side*.014,Vector3(.031,.035,.026),"3f4342",H.RUBBER,.011,Basis(Z,.25*side),.005)
	var node=m.attach(parent,key)
	node.position=offset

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
	if not H.cache.has(frame_key) or not H.cache.has(slide_key) or not H.cache.has(pump_key) or not H.cache.has(mag_key):
		match g.group:
			0: Compact.pistol(frame,slide,clip,g,spec,atts,ry,sight)
			1: Compact.smg(frame,slide,clip,g,spec,atts,ry,sight)
			_: Heavy.heavy(frame,slide,action,clip,g,spec,atts,ry,sight)
		if opt_id>0:
			glass_info=Parts.optic(frame,g,opt_id,ry,sight,spec.trim)
	elif opt_id>0:
		var z=-.070 if g.group==0 else (-.150 if opt_id==4 else -.120)
		match opt_id:
			1: glass_info={"pos":Vector3(0,sight,z+.003),"size":Vector2(.042,.042),"scope":false}
			2: glass_info={"pos":Vector3(0,sight,z+.002),"size":Vector2(.044,.040),"scope":false}
			3: glass_info={"pos":Vector3(0,sight,z+.024),"size":Vector2(.046,.046),"scope":false}
			4: glass_info={"pos":Vector3(0,sight,z+.124),"size":Vector2(.056,.056),"scope":true}
	frame.attach(root,frame_key)
	slide.attach(bolt,slide_key)
	action.attach(pump,pump_key)
	clip.attach(mag,mag_key)
	if not glass_info.is_empty():
		glass(root,glass_info.pos,glass_info.size,glass_info.scope)
	if display:
		var rear=H.new()
		if not H.cache.has(stock_key): Parts.stock_assembly(rear,g,spec,int(atts.get("stock",0)))
		rear.attach(root,stock_key)
		return root
	var ub_id=int(atts.get("underbarrel",0))
	if g.group==0 and ub_id in [1,3]:
		laser_beam(root,Vector3(.009 if ub_id==3 else 0,-.046,-g.length-.02),4.0)
	elif g.group>0 and ub_id==3:
		laser_beam(root,Vector3(.036,.016,-.44),5.5)
	hand(root,false,Vector3(-.006,-.026 if g.group==0 else -.028,-.028))
	if g.group==0:
		H.lettering(bolt,Vector3(-.0185,.006,-.140),g.name.to_upper()+" / N-%02d"%(g.id+1),"c5bca4",.000105,"mono",Basis(U,-PI/2))
		hand(root,true,Vector3(.005,-.040,-.040))
	else:
		var is_pump=spec.style in ["pump","ksg"]
		var reach=g.length*.655 if spec.style=="pump" else (.43 if spec.style=="ksg" else clampf(g.length-.16,.24,.46))
		if not is_pump and ub_id==2:
			hand(root,true,Vector3(0,-.074,-minf(reach,.42)))
		else:
			hand(pump if is_pump else root,true,Vector3(0,-.026 if is_pump else -.010,-reach))
		var serial=H.lettering(root,Vector3(-.0245,-.016,-.156),g.name.to_upper()+" • %03d"%(g.id+1),"c3b699",.000105,"mono",Basis(U,-PI/2))
		serial.visibility_range_end=1.
	if g.level>0:
		var inlay=H.new()
		for s in [-1,1]:
			inlay.box(Vector3(s*(.0185 if g.group==0 else .024),-.024,-g.length*.36),Vector3(.0016,.0025,g.length*.21),"54eabe",H.LIGHT)
		inlay.attach(root)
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
	flare.mesh.material=material
	flare.position=-Z*.038
	flare.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash.add_child(flare)
	flash.visible=false
	return [root,flash,bolt,pump,mag,sight]
