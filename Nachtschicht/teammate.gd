extends Node3D
# Cosmetic only. Weapon grips define hand placement, independent of hitboxes.
const H=preload("res://workshop.gd")
const Guns=preload("res://firearms.gd")
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const V=H.VERTICAL
const I=Basis.IDENTITY
const DARK="343b3c"
const BLACK="171c20"
const COLORS=["e8ae42","48c5ba","749fee","eb8667"]
const HELMETS=["Einsatz","Aufklärer","Visier"]
const SUITS=["Feldanzug","Winter","Urban"]
const FABRICS=["696650","c4cbd0","40516a"]
const GEAR=["Oliv","Sand","Graphit","Rostrot","Petrol"]
const STRAPS=["817656","c19a6c","606675","ae5343","388383"]
const PANELS=["534f3d","886846","303540","71352e","245254"]
var outfit=Vector3i.ZERO
var fabric
var web
var panel

static func valid_outfit(value):
	return value is Vector3i and value.x>=0 and value.x<HELMETS.size() and value.y>=0 and value.y<SUITS.size() and value.z>=0 and value.z<GEAR.size()
var legs=[]
var shins=[]
var upper=[]
var lower=[]
var grips=[]
var chest=Node3D.new()
var head=Node3D.new()
var aim=Node3D.new()
var barrel=Node3D.new()
var guns=[]
var badge=Label3D.new()
var phase=0.
var kick=0.
var pump_period=0.
var pump_age=1.
var kit=[]
var spark
var left_spark
var recoil=[0.,0.]
var blade
var knife_grips=[]
var slash=0.
var tint
var dual=false
const Pistol=preload("res://pistol_motion.gd")
const ReloadRig=preload("res://reload_rig.gd")
var reload_rig
var revolver=false
var dual_grips=[]
var pistol_motion=false
var hand_phase=0.
var magazine_variant=0
var sidearm=false
var run=0.
var slide=0.
var down=0.
var reload_pose=0.
var speed=0.
var firearm_z=0.
var left_shot=false

func attach(m,parent,key):
	var obj=m.attach(parent,"coop "+key)
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# Cross sections run from top to bottom. Offset the centre of each ring to
# shape the neck, chest, quads and calf rather than scaling a cylinder.
func cloth(m,rows,color,kind=H.FATIGUES):
	var rings=[]
	for row in rows:
		var ring=PackedVector3Array()
		for i in 20:
			var a=i*TAU/20.
			var wrinkle=1.+.037*sin(4.*a+row[0]*22.)+.022*cos(7.*a-row[0]*19.)
			ring.append(Vector3(row[1]*cos(a)*wrinkle,row[0],row[3]-row[2]*sin(a)*wrinkle))
		rings.append(ring)
	m.ink(color,kind)
	m.smooth_loft(rings,true,true)

func pouch(m,p,w,h,b=I):
	m.box(p,Vector3(w,h,.072),panel,H.CLOTH,.016,b,.01)
	m.box(p+b.y*(h*.22)+b.z*.038,Vector3(w*.97,h*.52,.016),web,H.CLOTH,.008,b,.005)
	m.box(p+b.z*.05,Vector3(.023,h*.72,.009),DARK,H.CLOTH,.004,b)
	m.box(p-b.y*.012+b.z*.055,Vector3(.034,.025,.013),BLACK,H.RUBBER,.004,b)
	m.box(p-b.y*.012+b.z*.062,Vector3(.019,.011,.003),web,H.CLOTH,.002,b)

func vest():
	var m=H.new()
	var key="carrier "+tint+fabric+web
	if not H.cache.has("coop "+key):
		cloth(m,[[.645,.085,.081,-.022],[.573,.178,.105,0],[.524,.233,.135,0],[.436,.213,.143,-.019],[.32,.185,.126,0],[.183,.154,.115,.008],[.079,.176,.124,0],[-.027,.192,.118,.007],[-.089,.135,.093,.017]],fabric)
		m.turned(U*.58,V,[[.074,.089],[.052,.101],[.009,.122],[-.039,.137]],DARK,H.CLOTH,20)
		if outfit.y==1:
			# Padded storm collar and folded hood.
			cloth(m,[[.646,.107,.116,0],[.608,.153,.143,.012],[.573,.18,.148,.014],[.53,.174,.14,.02]],fabric,H.CLOTH)
			m.smooth_ellipsoid(Vector3(0,.563,.107),Vector3(.192,.086,.102),fabric,H.FATIGUES)
		elif outfit.y==2:
			for s in [-1,1]:
				m.box(Vector3(s*.183,.503,.004),Vector3(.132,.12,.258),panel,H.CLOTH,.042,I,.016)
				m.box(Vector3(s*.187,.552,.005),Vector3(.101,.032,.217),web,H.RUBBER,.014)
		m.turned(U*.079,V.scaled(Vector3(1.,1.,.72)),[[.038,.183],[-.032,.184]],BLACK,H.RUBBER,24)
		m.box(U*.08-Z*.138,Vector3(.07,.049,.015),"787966",H.STEEL,.009)
		# Ballistic panels and backpack.
		for s in [-1,1]:
			var p=Vector3(0,.363,s*.119)
			m.box(p,Vector3(.352,.357,.119),panel,H.CLOTH,.066,I,.027)
			for j in 5:
				m.box(p+U*(.101-j*.05)+Z*s*.061,Vector3(.32,.026,.008),web,H.CLOTH,.003)
			m.box(X*s*.132+U*.438,Vector3(.059,.255,.356),panel,H.CLOTH,.02,I,.013)
			m.box(Vector3(s*.129,.475,-.181),Vector3(.069,.048,.027),BLACK,H.RUBBER,.009)
			m.box(Vector3(s*.129,.475,-.197),Vector3(.045,.02,.006),web,H.CLOTH,.002)
			pouch(m,X*s*.189+U*.112+Z*.035,.126,.154,Basis(U,s*1.57))
			m.rod(Vector3(s*.107,.223,.181),Vector3(s*.114,.503,.171),.014,BLACK,H.RUBBER)
		for j in [-1,0,1]:
			var p=Vector3(j*.103,.245,-.213)
			m.box(p+U*.061,Vector3(.076,.135,.044),BLACK,H.STEEL,.006)
			pouch(m,p,.094,.155,Basis(U,PI))
		m.box(Vector3(0,.432,-.186),Vector3(.176,.071,.016),BLACK,H.CLOTH,.009)
		for s in [-1,1]:
			m.box(Vector3(s*.027,.436,-.197),Vector3(.064,.014,.006),tint,H.ENAMEL,.003,Basis(Z,-s*.44))
		m.box(Vector3(0,.354,.212),Vector3(.301,.358,.142),fabric,H.FATIGUES,.061,I,.032)
		pouch(m,Vector3(0,.302,.288),.254,.147)
		for j in 3: m.box(Vector3(0,.409+j*.032,.286),Vector3(.247,.018,.013),DARK,H.CLOTH,.004)
		m.box(Vector3(0,.446,.298),Vector3(.118,.045,.013),BLACK,H.CLOTH,.004)
		m.box(Vector3(0,.446,.307),Vector3(.092,.014,.005),tint,H.ENAMEL,.002)
		m.box(Vector3(-.171,.35,.177),Vector3(.069,.222,.098),BLACK,H.RUBBER,.011)
		m.rod(Vector3(-.169,.43,.172),Vector3(-.213,.789,.228),.006,BLACK,H.RUBBER,8)
	attach(m,chest,key)

func helmet():
	var m=H.new()
	var key="respirator"+str(outfit.x)+web
	if not H.cache.has("coop "+key):
		cloth(m,[[.106,.084,.093,.008],[.043,.113,.117,0],[-.048,.101,.117,-.004],[-.121,.075,.096,-.019],[-.153,.063,.078,-.027],[-.199,.071,.069,.021]],"2d3130",H.CLOTH)
		m.turned(U*.045,V.scaled(Vector3(1.,1.,1.16)),[[.115,.021],[.106,.068],[.081,.101],[.049,.119],[.006,.132],[-.018,.132]],panel,H.FATIGUES,28)
		m.turned(U*.031,V.scaled(Vector3(1.,1.,1.16)),[[.009,.134],[-.009,.137],[-.015,.13]],DARK,H.RUBBER,28)
		if outfit.x==2:
			m.box(Vector3(0,.012,-.149),Vector3(.257,.143,.055),BLACK,H.RUBBER,.042,Basis(X,-.10),.011)
			m.box(Vector3(0,.012,-.173),Vector3(.239,.114,.032),"a46328",H.GLASS,.035,Basis(X,-.10),.008)
			m.box(Vector3(0,.052,-.194),Vector3(.17,.003,.003),"f5d28d",H.CHROME,.001)
			m.box(Vector3(0,.086,-.14),Vector3(.217,.028,.072),web,H.SATIN,.012)
			for s in [-1,1]:
				m.box(Vector3(.121*s,.034,-.084),Vector3(.021,.036,.134),BLACK,H.RUBBER,.007)
				m.cyl(Vector3(.139*s,.034,-.038),.023,.014,web,H.STEEL,H.SIDE,16,.003)
				m.cyl(Vector3(.148*s,.034,-.038),.009,.005,DARK,H.STEEL,H.SIDE,8)
		else:
			m.box(Vector3(0,.079,-.139),Vector3(.054,.071,.024),BLACK,H.STEEL,.011,Basis(X,-.23),.006)
			m.box(Vector3(0,.08,-.153),Vector3(.032,.038,.019),"656259",H.STEEL,.004)
			if outfit.x==1:
				m.box(Vector3(0,.116,-.162),Vector3(.042,.091,.044),BLACK,H.STEEL,.008)
				m.box(Vector3(0,.142,-.162),Vector3(.16,.027,.05),web,H.SATIN,.006)
				for s in [-1,1]:
					var tube=Vector3(s*.052,.144,-.161)
					m.cyl(tube,.039,.127,BLACK,H.RUBBER,I,20,.008)
					m.cyl(tube-Z*.06,.042,.034,web,H.STEEL,I,20,.005)
					m.cyl(tube-Z*.078,.032,.008,"254a48",H.GLASS,I,20)
					m.ring(tube-Z*.083,.031,.026,.005,"71b6a2",H.CHROME,I,20)
		m.smooth_ellipsoid(Vector3(0,-.074,-.105),Vector3(.085,.084,.059),DARK,H.RUBBER)
		for s in [-1,1]:
			var b=Basis(U,-s*.37)
			var lens=Vector3(.05*s,-.013,-.106)
			m.box(lens,Vector3(.112,.078,.054),BLACK,H.RUBBER,.027,b,.009)
			m.box(lens-b.z*.026,Vector3(.095,.059,.022),"576256",H.SATIN,.022,b,.005)
			m.box(lens-b.z*.039,Vector3(.085,.049,.012),"436576",H.GLASS,.019,b,.004)
			m.box(lens-b.z*.046+U*.013,Vector3(.056,.003,.003),"99b3ae",H.CHROME,.001,b)
			var ear=Vector3(s*.118,-.031,.02)
			m.box(ear,Vector3(.059,.135,.103),BLACK,H.RUBBER,.022,I,.01)
			m.cyl(ear+X*s*.034,.049,.026,web,H.SATIN,H.SIDE,18,.007)
			m.rod(ear+X*s*.032,ear+U*.101+Z*.023,.009,DARK,H.STEEL)
			m.box(Vector3(s*.12,.063,.002),Vector3(.023,.043,.148),DARK,H.STEEL,.008)
			for i in 5: m.box(Vector3(s*.131,.063,(i-2)*.024),Vector3(.009,.049,.011),BLACK,H.RUBBER,.003)
			var filter=Vector3(s*.079,-.093,-.098)
			var axis=Basis(U,-s*.86)*Basis(X,-.27)
			m.cyl(filter,.046,.078,BLACK,H.RUBBER,axis,18,.006)
			m.cyl(filter-axis.z*.036,.043,.017,web,H.STEEL,axis,18,.004)
			for j in 3: m.ring(filter-axis.z*.046,.036-j*.01,.03-j*.01,.005,DARK,H.STEEL,axis,16)
		m.cyl(Vector3(0,-.091,-.162),.033,.021,BLACK,H.STEEL,I,16)
		for i in range(-2,3): m.box(Vector3(0,-.091+i*.009,-.174),Vector3(.043,.003,.005),web,H.STEEL,.001)
	attach(m,head,key)

func build(slot,nick,look=Vector3i.ZERO):
	outfit=look if valid_outfit(look) else Vector3i.ZERO
	fabric=FABRICS[outfit.y]
	web=STRAPS[outfit.z]
	panel=PANELS[outfit.z]
	tint=COLORS[slot]
	add_child(chest)
	chest.add_child(head)
	head.position=Vector3(0,.737,-.054)
	chest.add_child(aim)
	aim.add_child(barrel)
	vest()
	helmet()
	for s in [-1,1]:
		var leg=Guns.pivot(self)
		legs.append(leg)
		var shin=Guns.pivot(leg)
		shin.position=-U*.422
		shins.append(shin)
		var m=H.new()
		if not H.cache.has("coop thigh"+str(s)+fabric+web):
			cloth(m,[[.049,.085,.087,0],[-.052,.098,.113,.012],[-.147,.091,.11,.001],[-.28,.074,.089,-.009],[-.35,.082,.08,-.002],[-.379,.07,.07,0],[-.438,.069,.07,0]],fabric)
			pouch(m,Vector3(s*.085,-.179,.012),.131,.144,Basis(U,PI*.5*s))
			m.cyl(-U*.277,.09,.033,DARK,H.CLOTH,V,18)
		attach(m,leg,"thigh"+str(s)+fabric+web)
		m=H.new()
		if not H.cache.has("coop boot"+fabric):
			cloth(m,[[.064,.065,.071,0],[-.02,.079,.081,.003],[-.135,.069,.083,.013],[-.21,.061,.071,.012],[-.238,.073,.072,.005],[-.26,.058,.056,0]],fabric)
			m.box(-Z*.065,Vector3(.131,.159,.079),BLACK,H.RUBBER,.043,I,.018)
			m.box(-Z*.1,Vector3(.109,.126,.032),DARK,H.SATIN,.036,I,.011)
			for j in [-1,0,1]: m.box(-Z*.117+U*.027*j,Vector3(.072,.009,.009),fabric,H.RUBBER,.003)
			m.turned(-U*.296,V,[[.093,.071],[.067,.076],[.055,.066],[-.039,.059],[-.102,.071]],DARK,H.GLOVE,18)
			m.box(Vector3(0,-.378,-.058),Vector3(.145,.116,.277),DARK,H.GLOVE,.043,I,.03)
			m.box(Vector3(0,-.431,-.058),Vector3(.149,.039,.282),BLACK,H.RUBBER,.014,I,.009)
			for j in 5:
				m.rod(Vector3(-.042,-.249-.019*j,-.053),Vector3(.042,-.266-.019*j,-.058),.005,"817656",H.CLOTH,6)
		attach(m,shin,"boot"+fabric)
		var arm=Guns.pivot(self)
		upper.append(arm)
		m=H.new()
		var key="arm"+tint+str(s)+fabric
		if not H.cache.has("coop "+key):
			cloth(m,[[.077,.032,.034,0],[.053,.076,.073,0],[0.,.094,.093,0],[-.058,.09,.085,0],[-.133,.075,.078,.003],[-.213,.067,.071,.006],[-.25,.076,.073,.002],[-.287,.065,.061,0],[-.319,.053,.054,0]],fabric)
			m.cyl(-U*.131,.083,.035,tint,H.CLOTH,V,20)
			m.box(Vector3(.083*s,-.05,0),Vector3(.032,.092,.116),DARK,H.CLOTH,.014,I,.007)
			m.box(Vector3(.101*s,-.05,0),Vector3(.008,.025,.071),tint,H.ENAMEL,.003)
			m.smooth_ellipsoid(-U*.298,Vector3(.065,.067,.064),DARK,H.RUBBER)
		attach(m,arm,key)
		var fore=Guns.pivot(self)
		lower.append(fore)
		m=H.new()
		if not H.cache.has("coop forearm"+str(s)+fabric): Guns.tactical_cuff(m,Vector3.ZERO,V,.284,s<0,true,fabric)
		attach(m,fore,"forearm"+str(s)+fabric)
	aim.position=U*.492
	var fx=H.new()
	fx.turned(Vector3.ZERO,I,[[.065,.024],[0.,.04],[-.143,.002]],"ffb24c",H.LIGHT,7)
	spark=fx.attach(barrel,"coop flash")
	spark.visible=false
	left_spark=spark.duplicate()
	barrel.add_child(left_spark)
	blade=Guns.pivot(barrel)
	var handle=Guns.pivot(blade)
	handle.position=Vector3(.126,.012,.028)
	handle.rotation.x=-.83
	var edge=Guns.pivot(handle)
	edge.scale=Vector3.ONE*.66
	edge.rotation.y=PI*.5
	edge.position.y=-.054
	preload("res://blade.gd").add_edge(edge)
	var steel=H.new()
	steel.box(Vector3(0,-.074,0),Vector3(.034,.15,.035),BLACK,H.GLOVE,.008)
	steel.box(Vector3(0,.011,0),Vector3(.037,.013,.092),"828886",H.CHROME,.005)
	steel.attach(handle,"coop knife")
	var fist=Guns.pivot(blade)
	fist.position=Vector3(-.176,.037,.106)
	fist.rotation.z=-.41
	var pistol=preload("res://rules.gd").gun(0)
	knife_grips=[fist.transform*Guns.support_hand(fist,pistol,Vector3.ZERO,0,false),
		handle.transform*Guns.firing_hand(handle,pistol,false)]
	blade.visible=false
	add_child(badge)
	badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	badge.text=nick
	badge.font_size=42
	badge.pixel_size=.002
	badge.modulate=Color(tint)
	badge.outline_size=10
	badge.visibility_range_end=45.

func equip(w):
	var key=[w.id,w.level,w.infusion,w.atts,w.camo]
	if kit==key: return
	kit=key
	kick=0.
	recoil=[0.,0.]
	spark.visible=false
	left_spark.visible=false
	pump_age=1.
	pump_period=minf(.42,preload("res://rules.gd").shot_delay(w,0)) if w.style in ["pump","ksg"] else 0.
	for model in guns: model.queue_free()
	guns.clear()
	grips.clear()
	dual_grips.clear()
	hand_phase=0.
	reload_rig=null
	revolver=w.style=="revolver"
	sidearm=w.group==0
	pistol_motion=Pistol.supported(w)
	magazine_variant=w.atts.magazine
	dual=w.akimbo
	firearm_z=Guns.bounds_z(w).x
	for i in (2 if dual else 1):
		var model=Guns.model(barrel,w,true,"605f49",false)
		var grip=Guns.firing_hand(model,w,false)
		if i:
			model.position.x=-.383
			model.scale.x=-1.
		grips.push_front(model.transform*grip)
		if dual: dual_grips.append(grip)
		guns.append(model)
	if not dual:
		var mount=Vector3.ZERO if sidearm else Guns.mounts[w.id]
		var hand_parent=guns[0].get_node("Action") if w.style in ["pump","ksg","double_barrel"] else guns[0]
		grips.push_front(Guns.support_hand(hand_parent,w,mount,w.atts.underbarrel,false))
		if not pistol_motion: reload_rig=ReloadRig.new(guns[0],w,grips[0])
	spark.position.z=firearm_z
	left_spark.position=Vector3(-.383,0,firearm_z)

func fire(left=false):
	kick=.096
	pump_age=0.
	left_shot=dual and left
	recoil[int(left_shot)]=kick

func segment(obj,a,b,rest,axis):
	obj.position=a
	obj.basis=Basis(Quaternion(axis,(b-a).normalized()))*Basis.from_scale(Vector3(1.,a.distance_to(b)/rest,1.))

func pose_arms():
	for i in 2:
		var sign_x=-1. if i==0 else 1.
		var shoulder=chest.transform*Vector3(sign_x*.207,.488,-.025)
		var wrist=chest.transform*aim.transform*barrel.transform*(knife_grips[i] if blade.visible else grips[i])
		var line=wrist-shoulder
		var axis=line.normalized()
		# Two-bone solution with a low, outward elbow pole. A small amount
		# of stretch accommodates extended stocks and long foregrips.
		var pole=Vector3(.51*sign_x,-1.,.28).slide(axis).normalized()
		var reach=line.length()
		var along=(reach*reach+.305*.305-.283*.283)/(2.*maxf(.01,reach))
		var elbow=shoulder+axis*along+pole*sqrt(maxf(.003,.305*.305-along*along))
		segment(upper[i],shoulder,elbow,.305,-U)
		segment(lower[i],wrist,elbow,.284,U)

func tick(p,dt):
	visible=not p.out
	if not visible: return
	var blend=1.-exp(-14.*dt)
	speed=lerpf(speed,minf(12.,position.distance_to(p.pos)*15.),blend)
	position=position.lerp(p.pos,1.-exp(-22.*dt))
	rotation.y=lerp_angle(rotation.y,p.yaw,1.-exp(-24.*dt))
	phase+=dt*clampf(speed*1.83,2.,17.)
	down=lerpf(down,1. if p.down>0 else 0.,blend)
	slide=lerpf(slide,1. if p.flags&1 and p.down<=0 else 0.,blend)
	var action=p.get("action")
	if action: action.cursor+=dt
	var target=((p.flags>>8)&255)/255. if p.flags&4 else 0.
	if action and action.tracks.size()==1: target=action.progress(0)
	hand_phase=lerpf(hand_phase,target,1.-exp(-42.*dt)) if target>=hand_phase else target
	var progress=hand_phase
	reload_pose=Pistol.lift(progress)
	run=lerpf(run,1. if speed>7. or p.flags&2 else 0.,blend)
	var stride=clampf(speed*.128,0.,.86)*(1.-slide)*(1.-down)
	var hip=.873-.57*slide-.592*down+.019*sin(phase*2.)*stride
	for i in 2:
		var step=sin(phase+i*PI)*stride
		var stance=(2*i-1)*(1.-stride)*(1.-slide)*(1.-down)
		legs[i].position=Vector3(.1*(2*i-1),hip,.042*stance)
		legs[i].rotation.z=.066*stance
		legs[i].rotation.y=-.12*stance
		legs[i].rotation.x=.12-.086*stance+step+slide*(1.17+.28*i)-.59*down
		shins[i].rotation.x=-.22-maxf(0.,cos(phase+i*PI))*.96*stride-.45*slide*(1-i)-1.04*down
	chest.position.y=hip
	chest.rotation.x=-.093-.93*down+.34*slide-.13*run
	chest.rotation.y=sin(phase)*.075*stride
	head.rotation.x=clampf(p.pitch*.7-chest.rotation.x,-.74,.81)
	aim.rotation.x=clampf(p.pitch*.8,-1.,1.)+.075-.72*reload_pose+kick
	barrel.rotation.z=.87*reload_pose
	barrel.position=Vector3(.19 if dual else (.035 if sidearm else .114),.053+.066*int(bool(p.flags&32)),(-.54 if sidearm else -.362)+kick+.07*reload_pose)
	for i in guns.size():
		guns[i].get_node("Magazine").set_feed((p.flags>>(20+i))&1,bool(p.flags&(1<<22)))
	if pistol_motion:
		var gun=guns[0]
		barrel.rotation.z=-.49*reload_pose
		aim.rotation.x+=.78*reload_pose
		barrel.position.z+=.13*reload_pose
		grips[0]=Pistol.pose(gun,gun.get_node("Magazine"),gun.get_node("Slide"),progress,bool(p.flags&128),magazine_variant,kick*10.,true)
	elif dual:
		barrel.rotation.z=0.
		aim.rotation.x+=.60*reload_pose
		for i in 2:
			var model=guns[i]
			model.transform=Transform3D.IDENTITY
			if action and action.tracks.size()==2:
				ReloadRig.dual_hand(model,action.progress(i),action.progress(1-i),revolver,bool(action.tracks[i].w),recoil[i]*10.,true)
			else:
				ReloadRig.dual(model,progress,i==1,revolver,bool(p.flags&128),recoil[i]*10.,true)
			if i:
				model.transform=Transform3D(Basis.from_scale(Vector3(-1,1,1)),Vector3(-.383,0,0))*model.transform
			grips[1-i]=model.transform*dual_grips[i]
	elif reload_rig:
		barrel.rotation.z=reload_rig.profile[2]*.74*reload_pose
		aim.rotation.x+=.58*reload_pose
		if pump_period>0.:
			pump_age+=dt
			if progress<=0.:
				reload_rig.reset()
				reload_rig.action.position.z=ReloadRig.pump_travel(reload_rig.style,pump_age/pump_period)
		grips[0]=reload_rig.pose(progress,bool(p.flags&128),clampi((p.flags>>16)&15,0,10))
		grips[1]=reload_rig.firing.transform*Vector3(.033,-.099,.07)
	var inspect=float((p.flags>>24)&127)/127.
	var examine=smoothstep(.0,.17,inspect)*(1.-smoothstep(.82,1.,inspect))
	var carry=float(bool(p.flags&(1<<23)))*(1.-reload_pose)
	barrel.rotation.z+=examine*(-.36+.70*smoothstep(.31,.52,inspect))-.24*carry
	barrel.rotation.y=.56*examine+.15*carry
	barrel.position.z+=.076*examine
	aim.rotation.x+=.10*examine-.24*carry
	blade.visible=bool(p.flags&8)
	var age=action.cursor-action.stamp if action else 0.
	var stab=action and action.kind=="knife" and abs(action.detail)==2
	var side=signi(action.detail) if action and action.kind=="knife" else 1
	if action and action.kind=="knife":
		var t=age/(.66 if stab else .52)
		slash=smoothstep(.04,.38,t)*(1.-smoothstep(.48,.96,t))
	else: slash=lerpf(slash,1. if p.flags&64 else 0.,blend)
	if blade.visible:
		barrel.position=Vector3(0. if stab else -.124*side*slash,.015,-.39-(.29 if stab else .16)*slash)
		barrel.rotation.z=(-.18 if stab else .38*side)*slash
	if action and action.kind in ["equip","draw"]:
		var raise=1.-smoothstep(0.,.16 if action.kind=="draw" else .23,age)
		barrel.position+=Vector3(0,-.17,.09)*raise
		barrel.rotation.z-=.36*raise
	for model in guns: model.visible=not blade.visible
	spark.visible=recoil[0]>.05 and not blade.visible and p.down<=0
	left_spark.visible=dual and recoil[1]>.05 and not blade.visible and p.down<=0
	for i in 2: recoil[i]=maxf(0.,recoil[i]-dt)
	kick=maxf(0.,kick-dt)
	if grips.size()==2: pose_arms()
	badge.position.y=hip+1.16-.37*down
	var cam=get_viewport().get_camera_3d()
	if cam: badge.pixel_size=clampf(global_position.distance_to(cam.global_position)*.00072,.0013,.005)
	badge.modulate=Color("ff8368" if p.down>0 else tint)
