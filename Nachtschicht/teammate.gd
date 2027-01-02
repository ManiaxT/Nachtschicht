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
const Style=preload("res://operator_style.gd")
const HELMETS=["Einsatz","Aufklärer","Visier","Stahlhelm","Sturm","Bergung"]
const SUITS=["Feldanzug","Winter","Urban","Späher","Pionier"]
const FABRICS=["696650","c4cbd0","40516a","304d40","886846"]
static var gear_keys=[]
var outfit=Vector3i.ZERO
var fabric
var web
var panel
var helmet_color
var vest_kind
var shell_kind
var suit_kind

static func valid_outfit(value):
	return value is Vector3i and value.x>=0 and value.x<HELMETS.size() and value.y>=0 and value.y<SUITS.size() and Style.valid(value.z)
const Glove=preload("res://m4_hand.gd")
var anatomy=preload("res://partner_rig.gd").new()
var high_detail=true
var gait_velocity=Vector3.ZERO
var last_hp=-1.
var flinch=0.
var zoom_weight=0.
var pose_ready=false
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
var knife_hands=[]
var hands=[]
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
	# Preview changes should not permanently retain every combination.
	var cache_key="coop "+key
	if not H.cache.has(cache_key):
		if gear_keys.size()>=64: H.cache.erase(gear_keys.pop_front())
		gear_keys.append(cache_key)
	var obj=m.attach(parent,cache_key)
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

# Cross sections run from top to bottom. Offset the centre of each ring to
# shape the neck, chest, quads and calf rather than scaling a cylinder.
func cloth(m,rows,color,kind=H.FATIGUES):
	var rings=[]
	for row in rows:
		var ring=PackedVector3Array()
		var count=16 if high_detail else 10
		for i in count:
			var a=i*TAU/count
			var wrinkle=1.+.037*sin(4.*a+row[0]*22.)+.022*cos(7.*a-row[0]*19.)
			ring.append(Vector3(row[1]*cos(a)*wrinkle,row[0],row[3]-row[2]*sin(a)*wrinkle))
		rings.append(ring)
	m.ink(color,kind)
	m.smooth_loft(rings,true,true)

func vest():
	var m=H.new()
	var collar=Style.pair(outfit,1) if outfit.y in [1,3] else -1
	var key=str(["harness",tint,outfit.y,Style.pair(outfit,3),collar,high_detail])
	if not H.cache.has("coop "+key):
		var bevel=1. if high_detail else 0.
		# A curved vest follows the rib cage. Leave space for the stock above
		# the right strap, and for the upper arms beside the magazine pouches.
		cloth(m,[[.542,.143,.124,0],[.487,.185,.158,0],[.373,.18,.165,0],
			[.244,.168,.143,0],[.177,.159,.124,0]],panel,vest_kind)
		for s in [-1,1]:
			m.box(Vector3(s*.121,.488,.001),Vector3(.056,.116,.295),web,H.CLOTH,.016*bevel,I,.008*bevel,1)
			m.box(Vector3(s*.12,.481,-.155),Vector3(.049,.041,.018),BLACK,H.RUBBER,.006*bevel,I,0.*bevel,1)
		for j in 3:
			m.box(Vector3(0,.334+j*.045,-.162),Vector3(.238,.023,.013),web,H.CLOTH)
		for j in [-1,0,1]:
			var pos=Vector3(j*.092,.25,-.162+.018*abs(j))
			m.box(pos,Vector3(.084,.146,.069),panel,vest_kind,.012*bevel,I,.006*bevel,1)
			m.box(pos+Vector3(0,.038,-.038),Vector3(.084,.058,.013),web,H.CLOTH)
			m.box(pos+Vector3(0,.014,-.048),Vector3(.021,.048,.009),BLACK,H.RUBBER)
		m.box(Vector3(0,.466,-.161),Vector3(.125,.051,.016),DARK,H.CLOTH,.006*bevel,I,0.*bevel,1)
		for s in [-1,1]:
			m.box(Vector3(.021*s,.466,-.17),Vector3(.05,.01,.004),tint,H.ENAMEL,0.,Basis(Z,-s*.44))
		m.box(Vector3(0,.353,.194),Vector3(.274,.341,.13),panel,vest_kind,.045*bevel,I,.022*bevel,2)
		m.box(Vector3(0,.295,.266),Vector3(.224,.148,.055),panel,vest_kind,.026*bevel,I,.012*bevel,1)
		if high_detail:
			for j in 4:
				m.box(Vector3(0,.335+j*.045,.266),Vector3(.21,.02,.014),web,H.CLOTH)
			m.rod(Vector3(-.119,.42,.18),Vector3(-.159,.698,.19),.004,BLACK,H.STEEL,6)
		if outfit.y==1:
			cloth(m,[[.614,.108,.103,0],[.571,.164,.144,.012],[.52,.162,.135,.022]],fabric,suit_kind)
		elif outfit.y==2:
			for s in [-1,1]: m.box(Vector3(s*.151,.519,.03),Vector3(.062,.066,.206),DARK,H.RUBBER,.02*bevel,I,.008*bevel,1)
		elif outfit.y==3:
			# Short stand collar, clear of the mask filters.
			cloth(m,[[.593,.102,.091,.012],[.564,.122,.11,.015],[.521,.141,.129,.014]],fabric,suit_kind)
			for side in [-1,1]:
				m.box(Vector3(side*.106,.402,-.174),Vector3(.028,.127,.013),web,H.CLOTH)
		elif outfit.y==4:
			# Utility roll strapped below the pack, with two keeper loops.
			m.cyl(Vector3(0,.154,.203),.064,.308,panel,vest_kind,H.SIDE,12 if high_detail else 7)
			for side in [-1,1]:
				m.cyl(Vector3(side*.099,.154,.203),.068,.022,web,H.CLOTH,H.SIDE,12 if high_detail else 7)
	attach(m,chest,key)

# Built in the existing head batch. The three shells share the helmet dye,
# while the rim, glass and hardware keep their material finishes.
func helmet_shell(m,n,bevel):
	var oval=V.scaled(Vector3(1.,1.,1.16))
	match outfit.x:
		3:
			# Deep drawn pot, flared brim and rolled edge.
			m.turned(Vector3.ZERO,oval,[[.147,.025],[.136,.064],[.112,.097],
				[.074,.12],[.043,.125],[.028,.14],[.022,.143]],helmet_color,shell_kind,n)
			m.turned(Vector3.ZERO,oval,[[.023,.144],[.016,.143],[.014,.134]],DARK,H.RUBBER,n)
			m.turned(Vector3.ZERO,oval,[[.067,.123],[.046,.126]],"4c493b",H.CLOTH,n)
			for s in [-1,1]:
				m.cyl(Vector3(s*.121,.056,0),.007,.014,BLACK,H.STEEL,H.SIDE,8)
				m.box(Vector3(s*.044,.057,-.135),Vector3(.019,.024,.007),DARK,H.CLOTH,0.,Basis(U,-s*.32))
		4:
			# A broad brow and recessed wraparound eye slot replace the goggles.
			m.turned(Vector3.ZERO,oval,[[.145,.066],[.118,.103],[.079,.12],
				[.046,.124],[.025,.119]],helmet_color,shell_kind,n)
			m.box(Vector3(0,.068,-.115),Vector3(.209,.065,.063),helmet_color,shell_kind,.016*bevel,I,.009*bevel,1)
			m.box(Vector3(0,.003,-.115),Vector3(.235,.083,.061),BLACK,H.RUBBER,.021*bevel,I,.012*bevel,1)
			m.box(Vector3(0,.003,-.146),Vector3(.21,.045,.016),"824036",H.GLASS,.012*bevel,I,.005*bevel,1)
			m.box(Vector3(0,.017,-.155),Vector3(.169,.003,.003),"d99570",H.SATIN)
			for s in [-1,1]:
				m.box(Vector3(s*.092,-.069,-.091),Vector3(.046,.124,.091),helmet_color,shell_kind,
					.013*bevel,Basis(U,-s*.36)*Basis(Z,-s*.19),.008*bevel,1)
				m.cyl(Vector3(s*.121,.039,-.055),.023,.024,BLACK,H.RUBBER,H.SIDE,n)
				m.cyl(Vector3(s*.134,.039,-.055),.012,.005,DARK,H.STEEL,H.SIDE,n)
			m.box(Vector3(0,-.081,-.107),Vector3(.166,.105,.085),helmet_color,shell_kind,.017*bevel,Basis(X,-.12),.011*bevel,1)
			for j in range(-2,3):
				m.box(Vector3(.019*j,-.082,-.151),Vector3(.009,.058,.006),BLACK,H.RUBBER,0.,Basis(X,-.12))
		5:
			# Rescue shell with a raised spine, reflective tape and a headlamp.
			m.turned(Vector3.ZERO,oval,[[.142,.044],[.128,.081],[.102,.106],
				[.062,.121],[.037,.123],[.021,.133]],helmet_color,shell_kind,n)
			m.turned(Vector3.ZERO,oval,[[.059,.123],[.043,.124]],"e9ca76",H.SATIN,n)
			m.turned(Vector3.ZERO,oval,[[.023,.134],[.016,.134]],BLACK,H.RUBBER,n)
			m.box(Vector3(0,.135,.007),Vector3(.044,.033,.171),helmet_color,shell_kind,.013*bevel,I,.008*bevel,1)
			m.box(Vector3(0,.089,-.119),Vector3(.103,.061,.041),DARK,H.RUBBER,.011*bevel,I,.006*bevel,1)
			var lamp=Vector3(0,.092,-.151)
			m.cyl(lamp,.039,.043,BLACK,H.SATIN,I,n,.004*bevel)
			m.cyl(lamp-Z*.022,.031,.004,"b1ae94",H.CHROME,I,n)
			m.cyl(lamp-Z*.025,.023,.004,"ffe6a9",H.GLASS,I,n)
			if high_detail: m.cyl(lamp-Z*.028,.011,.003,"fff1c4",H.LIGHT,I,10)
		_:
			m.turned(U*.042,oval,[[.096,.027],[.083,.062],[.059,.094],
				[.022,.114],[-.013,.12],[-.021,.116]],helmet_color,shell_kind,n)
			m.turned(U*.025,oval,[[.009,.122],[-.007,.122]],DARK,H.RUBBER,n)

func helmet():
	var m=H.new()
	var key=str(["mask",outfit.x,Style.pair(outfit,0),high_detail])
	if not H.cache.has("coop "+key):
		var n=16 if high_detail else 7
		var bevel=1. if high_detail else 0.
		cloth(m,[[.094,.088,.085,0],[.031,.109,.115,0],[-.046,.10,.111,0],
			[-.114,.072,.089,-.014],[-.17,.064,.071,.016]],"2d3130",H.CLOTH)
		helmet_shell(m,n,bevel)
		if outfit.x==2:
			m.box(Vector3(0,.006,-.119),Vector3(.233,.117,.052),BLACK,H.RUBBER,.034*bevel,I,.011*bevel,2)
			m.box(Vector3(0,.006,-.141),Vector3(.213,.091,.032),"a46328",H.GLASS,.025*bevel,I,.008*bevel,2)
		elif outfit.x==1:
			m.box(Vector3(0,.087,-.121),Vector3(.142,.044,.047),helmet_color,H.SATIN,.009*bevel,I,0.*bevel,1)
			for s in [-1,1]:
				var tube=Vector3(s*.046,.122,-.126)
				m.cyl(tube,.035,.125,BLACK,H.RUBBER,I,n,.005*bevel)
				m.cyl(tube-Z*.06,.029,.013,"254a48",H.GLASS,I,n)
		for s in [-1,1]:
			if outfit.x not in [2,4]:
				var b=Basis(U,-s*.37)
				var lens=Vector3(.045*s,-.013,-.102)
				m.box(lens,Vector3(.102,.074,.047),BLACK,H.RUBBER,.023*bevel,b,.008*bevel,2)
				m.box(lens-b.z*.023,Vector3(.084,.05,.016),"456775",H.GLASS,.016*bevel,b,.004*bevel,2)
				m.box(lens-b.z*.032+U*.013,Vector3(.042,.003,.003),"99b3ae",H.CHROME,0.,b)
			var ear=Vector3(s*.109,-.026,.018)
			m.box(ear,Vector3(.047,.108,.088),BLACK,H.RUBBER,.022*bevel,I,.01*bevel,1)
			m.cyl(ear+X*s*.024,.04,.019,helmet_color,H.SATIN,H.SIDE,n)
			if outfit.x==4: continue
			var filter=Vector3(s*.066,-.083,-.092)
			var axis=Basis(U,-s*.81)*Basis(X,-.24)
			m.cyl(filter,.04,.068,BLACK,H.RUBBER,axis,n,.005*bevel)
			m.cyl(filter-axis.z*.033,.035,.013,helmet_color,H.STEEL,axis,n)
			if high_detail: m.ring(filter-axis.z*.043,.029,.022,.006,DARK,H.STEEL,axis,12)
		if outfit.x!=4:
			m.box(Vector3(0,-.077,-.103),Vector3(.124,.101,.084),DARK,H.RUBBER,.026*bevel,I,.014*bevel,2)
			for i in range(-2,3): m.box(Vector3(0,-.084+i*.009,-.146),Vector3(.04,.003,.004),helmet_color,H.STEEL)
	attach(m,head,key)

func build(slot,nick,look=Vector3i.ZERO,high=true):
	high_detail=high
	outfit=look if valid_outfit(look) else Vector3i.ZERO
	fabric=Style.dye(outfit,1)
	helmet_color=Style.dye(outfit,0)
	web=Style.dye(outfit,3)
	panel=Color(web).darkened(.21).to_html(false)
	shell_kind=Style.RIGID+Style.pattern(outfit,0)
	vest_kind=Style.RIGID+Style.pattern(outfit,3)
	suit_kind=Style.RIGID+Style.pattern(outfit,1)
	tint=COLORS[slot]
	add_child(chest)
	chest.add_child(head)
	head.position=Vector3(0,.737,-.054)
	chest.add_child(aim)
	aim.add_child(barrel)
	vest()
	helmet()
	anatomy.setup(self,high_detail)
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
	knife_grips=[fist.transform*glove(fist,pistol,true),handle.transform*glove(handle,pistol,false)]
	knife_hands=hands.duplicate()
	blade.visible=false
	add_child(badge)
	badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	badge.text=nick
	badge.font_size=42
	badge.pixel_size=.002
	badge.modulate=Color(tint)
	badge.outline_size=10
	badge.visibility_range_end=45.

func glove(parent,w,left):
	var point=Vector3.ZERO
	if left:
		point=Pistol.SUPPORT if w.group==0 else Guns.support_contact(w,Guns.mounts[w.id],w.atts.underbarrel)
	var hand=Glove.new()
	hand.setup(parent,w,left,point,fabric,high_detail,true)
	if left: hands.push_front(hand.joints)
	else: hands.append(hand.joints)
	return hand.transform*hand.anchor.origin

func equip(w):
	var key=[w.id,w.level,w.infusion,int(w.get("oc_level",0)),int(w.get("infusion2",-1)),w.atts,w.camo]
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
	hands.clear()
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
		var grip=glove(model,w,false)
		if i:
			model.position.x=-.383
			model.scale.x=-1.
		grips.push_front(model.transform*grip)
		if dual: dual_grips.append(grip)
		guns.append(model)
	if dual:
		hands.reverse()
	else:
		var hand_parent=guns[0].get_node("Action") if w.style in ["pump","ksg","double_barrel"] else guns[0]
		grips.push_front(glove(hand_parent,w,true))
		if not pistol_motion: reload_rig=ReloadRig.new(guns[0],w,grips[0])
	spark.position.z=firearm_z
	left_spark.position=Vector3(-.383,0,firearm_z)

func fire(left=false):
	kick=.096
	pump_age=0.
	left_shot=dual and left
	recoil[int(left_shot)]=kick

func pose_arms():
	anatomy.arms(chest,head,aim,barrel,knife_grips if blade.visible else grips,
		knife_hands if blade.visible else hands)

var walk_surface
func set_walk_surface(surface):
	walk_surface=surface if surface.has_method("operator_steps") else null

func tick(p,dt):
	visible=not p.out
	if not visible: return
	var blend=1.-exp(-14.*dt)
	var old=position
	var snap=not pose_ready or old.distance_to(p.pos)>3.
	pose_ready=true
	position=p.pos if snap else position.lerp(p.pos,1.-exp(-22.*dt))
	rotation.y=p.yaw if snap else lerp_angle(rotation.y,p.yaw,1.-exp(-24.*dt))
	var velocity=(position-old)/maxf(.001,dt) if not snap else Vector3.ZERO
	velocity.y=0.
	gait_velocity=gait_velocity.lerp(velocity.limit_length(10.),blend)
	speed=gait_velocity.length()
	phase=fposmod(phase+dt,TAU*10.)
	var hp=p.get("hp",100.)
	if last_hp>0 and hp<last_hp: flinch=minf(.16,.05+(last_hp-hp)*.002)
	last_hp=hp
	flinch*=exp(-dt*9.)
	zoom_weight=lerpf(zoom_weight,float(bool(p.flags&32)),blend)
	down=lerpf(down,1. if p.down>0 else 0.,blend)
	slide=lerpf(slide,1. if p.flags&1 and p.down<=0 else 0.,blend)
	var action=p.get("action")
	if action: action.cursor+=dt
	var target=((p.flags>>8)&255)/255. if p.flags&4 else 0.
	if action and action.tracks.size()==1: target=action.progress(0)
	hand_phase=lerpf(hand_phase,target,1.-exp(-42.*dt)) if target>=hand_phase else target
	var progress=hand_phase
	reload_pose=Pistol.lift(progress)
	var running=bool(p.flags&2) or bool(p.flags&(1<<23))
	run=lerpf(run,1. if speed>6. or running else 0.,blend)
	var steps=walk_surface.operator_steps(position) if walk_surface else {}
	if not steps.is_empty():
		steps.axis=basis.inverse()*steps.axis
		steps.root_y=position.y
	anatomy.gait(basis.inverse()*gait_velocity,dt,speed,run,slide,down,phase,steps)
	var drive=run*(1.-slide)*(1.-down)*(1.-zoom_weight)*(1.-reload_pose)
	var counter=drive*(.82*anatomy.sway-.38*anatomy.roll)
	var hip=anatomy.hip_origin.y
	chest.position=anatomy.hip_origin
	# Turn the support shoulder forward to seat the butt against the right strap.
	var twist=-.105 if sidearm else -.57
	chest.rotation=Vector3(-.082-.74*down+.36*slide-.217*drive-.043*counter+flinch-.083*anatomy.climb,
		twist+.26*drive-.072*anatomy.sway-.12*counter,-.024*anatomy.roll+.39*flinch+.055*counter)
	head.basis=chest.basis.inverse()*Basis(X,clampf(p.pitch*.7,-.74,.81)-.4*flinch-.077*drive+.018*counter)
	aim.basis=chest.basis.inverse()*Basis(X,clampf(p.pitch*.8,-1.,1.)+.017-.72*reload_pose+kick-.12*drive-.25*down)
	barrel.rotation.z=.87*reload_pose
	barrel.position=Vector3(.021 if sidearm and not dual else .19,.016+.074*zoom_weight,(-.535 if sidearm else -.40)+kick+.043*reload_pose)
	barrel.rotation.y=0.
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
		grips[1]=reload_rig.firing.transform*reload_rig.firing.anchor.origin
		if reload_rig.lever_grip<=0.: reload_rig.firing.trigger(clampf(kick*10.,0.,1.))
	var inspect=float((p.flags>>24)&127)/127.
	var examine=smoothstep(.0,.17,inspect)*(1.-smoothstep(.82,1.,inspect))
	var carry=drive*(1.-examine)
	var swing=anatomy.sway*carry
	barrel.position.x+=.046*counter-.025*carry
	barrel.position.y+=(-.082+.023*anatomy.roll)*carry
	barrel.rotation.z+=examine*(-.36+.70*smoothstep(.31,.52,inspect))-.34*carry+.057*swing
	barrel.rotation.y=.56*examine+(.31 if sidearm else .61)*carry-.11*counter
	barrel.position.z+=.076*examine+.053*carry+.032*swing
	aim.rotation.x+=.10*examine-.32*carry+.053*counter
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
