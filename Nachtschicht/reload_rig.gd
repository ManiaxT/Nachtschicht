extends RefCounted
# Per-instance animation. Model pivots move, shared gun meshes never change.
const Plan=preload("res://reload_plan.gd")
const H=preload("res://workshop.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var style
var profile
var clip
var action
var bolt
var hand
var rest
var wrist
var prop
var anchor=Vector3.ZERO
var remote
var active=false
var width=.016
var floor_grip=Transform3D.IDENTITY
var joints
var upright=false
var radius=0.
var forearms=[]
var firing
var firing_rest

func _init(root,g,grip=null):
	style=g.style
	profile=Plan.PROFILES[style]
	remote=grip!=null
	clip=root.get_node("Magazine")
	action=root.get_node("Action")
	bolt=root.get_node("Slide")
	if clip.get_child_count()>0:
		var mesh=clip.get_child(0).mesh
		var bounds=mesh.get_aabb()
		anchor=bounds.get_center()
		floor_grip=mesh.get_meta("floor_grip",Transform3D(Basis.IDENTITY,Vector3(anchor.x,bounds.position.y,anchor.z)))
		width=clampf(bounds.size.x*.5,.014,.066)
	firing=root.get_node("TriggerHand")
	firing_rest=firing.transform
	hand=root.get_node_or_null("SupportHand")
	if not hand: hand=action.get_node_or_null("SupportHand")
	if hand:
		rest=hand.transform
		joints=hand.get_node("Joints")
		radius=hand.get_meta("grip_radius")
		upright=g.group==0 or g.atts.underbarrel==2
		if remote: wrist=rest.affine_inverse()*grip
		else:
			forearms=[hand.get_node("Forearm"),root.get_node("TriggerHand/Forearm")]
	if style in ["pump","ksg","double_barrel","kar98","revolver"]:
		prop=cartridges(root)

func cartridges(root):
	var m=H.new()
	var key="reload rounds/"+style
	if not H.cache.has(key):
		var loader=style=="revolver"
		var strip=style=="kar98"
		var count=6 if loader else (5 if strip else (2 if style=="double_barrel" else 1))
		for i in count:
			var p=Vector3.ZERO
			if loader: p=Vector3(.019,0,0).rotated(Z,TAU*i/count)
			elif strip: p=Y*.011*i
			elif count==2: p=-Y*.032*i
			var radius=.005 if loader or strip else .010
			var length=.036 if loader else .061
			m.cyl(p,radius,length,"b28541" if strip or loader else "ad3324",H.BRASS if strip or loader else H.RUBBER,Basis.IDENTITY,14)
			m.cyl(p+Z*(length*.5),radius*1.14,.010,"eab45b",H.BRASS,Basis.IDENTITY,16)
			m.cyl(p+Z*(length*.5+.005),radius*.41,.001,"bebaba",H.CHROME,Basis.IDENTITY,10)
			if strip: m.smooth_ellipsoid(p-Z*.033,Vector3(.004,.004,.009),"ba7049",H.BRASS)
		if strip: m.box(Vector3(0,.022,.037),Vector3(.014,.064,.005),"676e71",H.STEEL,.001)
		if loader: m.cyl(Z*.031,.028,.021,"343638",H.RUBBER,Basis.IDENTITY,18)
	var node=m.attach(root,key)
	node.visible=false
	return node

static func window(t,a,b,c,d):
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

static func hinge(point,axis,angle):
	var b=Basis(axis,angle)
	return Transform3D(b,point-b*point)

func grip_at(target,blend,rotation=Vector3.ZERO):
	# A support glove normally cups the forend. Approach from the outside
	# before wrapping it around the replacement magazine.
	var arc=Vector3(-.085,-.037,.018)*sin(PI*blend)
	var contact=target+Vector3(-.007,.016,0)
	if hand.get_parent()==action:
		contact=action.transform.affine_inverse()*contact
	hand.position=rest.origin.lerp(contact,blend)+arc
	hand.rotation=rotation*blend
	flex(sin(PI*blend),0.)

func flex(spread,bend):
	# The vertical grip curls towards +Z, the horizontal grip towards +Y.
	var axis=Y if upright else -Z
	for i in 4:
		var angles=Vector3(.16,.29,.47)*spread*(1.-.05*i)-Vector3(0,.15,.85)*bend
		for j in 3:
			joints.set_bone_pose_rotation(1+i*3+j,Quaternion(axis,angles[j]))
	joints.set_bone_pose_rotation(13,Quaternion(Y,.22*spread))

func align_arms(model):
	for i in forearms.size():
		var arm=forearms[i]
		var parent=arm.get_parent()
		var frame=model.transform
		if parent.get_parent()==action: frame=frame*action.transform
		frame=frame*parent.transform
		var elbow=Vector3(-.32 if i==0 else .32,-.46,.06)
		var direction=(elbow-frame*arm.position).normalized()
		arm.basis=frame.basis.inverse()*Basis(Quaternion(Z,direction))

func return_wrist():
	if not remote or not hand: return Vector3.ZERO
	var p=hand.transform*wrist
	return action.transform*p if hand.get_parent()==action else p

func reset():
	if active:
		clip.transform=Transform3D.IDENTITY
		action.transform=Transform3D.IDENTITY
		bolt.transform=Transform3D.IDENTITY
		if hand:
			hand.transform=rest
			joints.reset_bone_poses()
		firing.transform=firing_rest
		if prop: prop.hide()
		active=false

func view(model,t):
	var lift=window(t,0.,.20,.80,1.)
	var sway=window(t,.20,.43,.48,.73)
	var rear=style in ["aug_smg","ram7","ksg","mp7"]
	var top=style in ["needler","p90","kar98","double_barrel"]
	var reach=.186 if rear else (.066 if style=="revolver" else .092)
	var height=.037 if top else (.178 if rear else .158)
	if style in ["pump","ksg"]:
		height=.115
		reach+=.059
	model.position+=Vector3(-.081+.018*sway,height+.019*sway,-reach)*lift
	if style in ["m4","kilo","m13","holger","origin12","railgun","mp7"]:
		model.position+=Vector3(-.055,-.015,-.14)*window(t,.70,.82,.91,1.)
	model.rotation+=Vector3((.025 if top else .11)+.046*sway,profile[3],profile[2]-.048*sway)*lift
	model.position.y+=.007*sin(PI*smoothstep(profile[1]-.023,profile[1]+.030,t))

func pose(t,empty,count):
	if t<=0. or t>=1.:
		reset()
		return return_wrist()
	active=true
	if prop: prop.hide()
	match style:
		"revolver": cylinder(t)
		"pump","ksg": tube(t,count,empty)
		"double_barrel": break_action(t)
		"kar98": stripper(t)
		_: exchange(t,empty)
	return return_wrist()

func cylinder(t):
	var swing=window(t,.08,.23,.74,.88)
	var axis=Vector3(0,-.006,-.088)
	var spin=smoothstep(.22,.37,t)
	clip.transform=hinge(axis,Z,spin*TAU)
	clip.position+=Vector3(-.078,-.023,.008)*swing
	var push=smoothstep(.46,.71,t)
	var back=smoothstep(.71,.81,t)
	prop.visible=t>.30 and t<.71
	prop.position=axis+Vector3(-.078,-.023,.008)+Vector3(-.088,-.130,.116)*(1.-push)+Z*.048
	if hand:
		grip_at(prop.position+Vector3(.012,-.002,.027)+Vector3(-.025,-.054,.031)*back,window(t,.16,.34,.77,.95),Vector3(.18,.22,-.13))

static func pump_travel(style,phase):
	if style not in ["pump","ksg"]: return 0.
	return (.075 if style=="ksg" else .095)*window(phase,.22,.54,.59,.9)

func tube(t,count,empty):
	var n=clampi(count,1,16)
	var cycle=clampf((t-.12)/.66,0.,1.)*n
	var f=fposmod(cycle,1.)
	var side=1. if int(cycle)%2 else -1.
	var port=Vector3(.014*side,-.081,.101) if style=="ksg" else Vector3(0,-.045,-.155)
	var push=window(f,.04,.78,.79,1.)
	var start=port+Vector3(-.068,-.124,.049)
	prop.position=start.lerp(port,smoothstep(.05,.78,f))
	prop.rotation.x=.39*(1.-push)
	prop.visible=t>=.12 and t<.78 and f<.80
	var grip=start.lerp(port,push)+Vector3(-.004,-.046,.009)
	action.position.z=(.075 if style=="ksg" else .095)*window(t,.855,.91,.92,.99) if empty else 0.
	grip_at(grip,window(t,.0,.12,.78,.85),Vector3(.19,.0,-.24))

func break_action(t):
	var open=window(t,.08,.26,.74,.91)
	action.transform=hinge(Vector3(0,-.036,-.268),X,-.72*open)
	var chamber=Vector3(0,.018,-.215)
	var seat=smoothstep(.42,.70,t)
	prop.transform=action.transform
	prop.position=action.transform*(chamber+Vector3(-.09,.062,.105)*(1.-seat)-Z*.034)
	prop.visible=t>.32 and t<.71
	grip_at(prop.position+Vector3(-.002,-.016,.035),window(t,.24,.41,.69,.81),Vector3(.18,.42,-.22))

func bolt_action(t,start,stop):
	var turn=window(t,start,start+.045,stop-.043,stop)
	var travel=window(t,start+.041,start+.108,stop-.108,stop-.04)
	bolt.transform=hinge(Vector3(0,.016,-.070),Z,1.02*turn)
	bolt.position.z+=.088*travel
	# Lift the firing hand off the stock only during the two bolt strokes.
	var reach=window(t,0.,start+.014,start+.098,start+.203)+window(t,stop-.205,stop-.105,stop-.012,1.)
	var handle=bolt.transform*Vector3(.053,-.03,-.049)
	firing.position=firing_rest.origin.lerp(handle+Vector3(.002,.079,.018),reach)
	firing.rotation=Vector3(-.22,.13,.34*turn)*reach

func stripper(t):
	bolt_action(t,.055,.94)
	var feed=smoothstep(.39,.68,t)
	prop.position=Vector3(0,.015,-.124)+Vector3(-.076,.125,.012)*(1.-feed)
	prop.visible=t>.24 and t<.69
	grip_at(prop.position+Y*.05,window(t,.16,.32,.68,.84),Vector3(.06,.12,-.16))

func exchange(t,empty):
	var seat=profile[1]
	var lift=window(t,.18,.38,seat-.19,seat)
	var away=window(t,.314,.415,seat-.17,seat-.095)
	var grasp=window(t,.02,.18,seat, .92)
	var offset=Vector3(0,-.145,0)*lift
	var stash=Vector3(-.095,-.26,.051)*away
	var spin=profile[4]*lift
	var roll=0.
	var contact=anchor
	var is_belt=style in ["m249","pkm"]
	match style:
		"p90":
			# Slide sideways clear of the bridge before tipping the magazine up.
			var tip=smoothstep(.55,1.,lift)
			offset=Vector3(-.092*lift,.105*tip,.041*tip)
			stash=Vector3(-.26,.038,.06)*away
			spin=profile[4]*tip
			roll=.51*tip
		"needler":
			offset=Vector3(-.068,.126,.041)*lift
			stash=Vector3(-.26,.038,.06)*away
			roll=.51*lift
		"mp7","vector":
			offset+=Vector3(0,-.018,.034)*lift
		"bizon":
			offset=Vector3(-.034,-.096,-.082)*lift
		"ram7","aug_smg":
			offset+=Vector3(-.015,.026,-.016)*lift
			stash.z=-.054*away
		"ak47","ebr14":
			offset+=Vector3(0,.023,-.059)*lift
		"aa12","holger","flak":
			roll=lift*(-.65 if style=="flak" else .34)
			stash.x-=.056*away
		"m249","pkm":
			action.transform=hinge(Vector3(0,.048,-.278),X,-.89*window(t,.035,.16,.77,.89))
			offset+=Vector3(-.068,0,0)*lift
		"railgun":
			roll=lift*1.12
			stash.x-=.044*away
	if remote: stash*=.29
	var b=Basis(Z,roll)*Basis(X,spin)
	clip.transform=Transform3D(b,anchor-b*anchor+offset+stash)
	clip.exchange(t,empty,seat,remote)
	# Keep the fingertips on the floor plate throughout the magazine's
	# translation and rotation. Top feeds are grasped from the side.
	var bottom=style not in ["p90","needler","bizon"]
	var hold=1. if bottom else 0.
	var palm=clip.transform*(contact-X*(width-.014))
	if bottom:
		var local=-X*maxf(0.,width-radius)
		if upright: local+=Y*.058-Z*.002
		palm=clip.transform*floor_grip*local
	if is_belt:
		var lid=window(t,.69,.76,.78,.85)
		palm=palm.lerp(action.transform*Vector3(-.026,.047,-.118),lid)
		hold*=1.-lid
		grasp=maxf(grasp,lid)
	if style in ["hdr","ax50"]:
		if empty: bolt_action(t,.04,.94)
	elif empty:
		var pull=window(t,.805 if not is_belt else .85,.899,.91,.945)
		var reach=window(t,seat,.80 if not is_belt else .85,.906,.998)
		bolt.position.z=(.065 if style=="p90" else .082)*pull
		# Reach the charging handle on the side where it actually sits.
		var handle=Vector3(-.029,.025,.008)
		match style:
			"mp5": handle=Vector3(-.049,.012,-.22)
			"vector","scar","aa12","ram7","aug_smg":
				handle=Vector3(-.05,.026,-.156 if style in ["vector","aug_smg"] else -.183)
			"ak47","bizon","pkm":
				handle=Vector3(.05,.011,-.121 if style=="bizon" else -.146)
			"p90": handle=Vector3(.032,.012,-.21)
			"ebr14","m249","needler","flak": handle=Vector3(-.048,.008,-.15)
		if handle.x>0:
			# Right-side lever. Support the front while the firing hand works it.
			firing.position=firing_rest.origin.lerp(handle+bolt.position+Vector3(.002,.078,.014),reach)
			firing.rotation=Vector3(-.23,-.20,.32)*reach
		else:
			palm=palm.lerp(handle+bolt.position,reach)
			hold*=1.-reach
			grasp=maxf(grasp,reach)
	var transfer=sin(PI*grasp)
	var release=window(t,.285 if empty else .37,.345 if empty else .41,.44,.51)
	var spread=maxf(release,maxf(transfer,sin(PI*hold)))
	var arc=Vector3(-.085,-.052,.018)*transfer-X*.052*sin(PI*hold)
	hand.position=rest.origin.lerp(palm,grasp)+arc
	var orientation=Basis.from_euler(Vector3(spin*.56,.21*lift,-.21+roll*.41))
	hand.basis=rest.basis.slerp(orientation.slerp(clip.basis*floor_grip.basis,hold),grasp)
	var bend=clampf((radius-width)*16.,-.18,.32)*hold*grasp
	flex(spread,bend*(1.-spread))

static func dual(model,t,second,revolver,locked,recoil,remote=false):
	var phase=Plan.dual_phase(t,second) if t>0. and t<1. else 0.
	var other=Plan.dual_phase(t,not second) if t>0. and t<1. else 0.
	dual_hand(model,phase,other,revolver,locked,recoil,remote)

static func dual_hand(model,phase,other,revolver,locked,recoil,remote=false):
	var clip=model.get_node("Magazine")
	var slide=model.get_node("Slide")
	var right=model.get_node_or_null("TriggerHand/Joints")
	var rail=Vector3(0,-1.,.245)
	if phase<=0. or phase>=1.:
		clip.transform=Transform3D.IDENTITY
		if not revolver: clip.exchange(0.,locked,.705,remote)
		slide.position.z=.043 if (locked and not revolver) else recoil*.045
		# Subtle guard shift only while the other hand dips and this hand is not firing.
		if other>0. and other<1.:
			var guard=window(other,.14,.34,.72,.94)*(1.-clampf(recoil*4.,0.,1.))
			model.position+=Vector3(-.018,-.014,.010)*guard
			model.rotation+=Vector3(-.05,.10,-.13)*guard
		if right:
			for j in 3:
				right.set_bone_pose_rotation(1+j,Quaternion(Vector3.UP,[.018,.035,.045][j]*recoil))
			right.set_bone_pose_rotation(4,Quaternion.IDENTITY)
			right.set_bone_pose_rotation(5,Quaternion.IDENTITY)
		return
	var dip_y=-.21 if remote else -.31
	var dip_x=-.038 if remote else -.064
	var dip_z=.035 if remote else .052
	var safe=window(phase,.02,.10,.86,.98)
	var thumb_act=0.
	if revolver:
		# Flick cylinder open & pitch muzzle up to dump casings, dip to belt speedloader, snap shut.
		var dump=window(phase,.02,.16,.24,.38)
		var dip=window(phase,.22,.39,.66,.84)
		var swing=window(phase,.06,.18,.72,.82)
		var thump=sin(PI*smoothstep(.61,.71,phase))
		var close_snap=sin(PI*smoothstep(.74,.86,phase))
		model.position+=Vector3(-.018*dump+dip_x*dip+.020*close_snap,.026*dump+dip_y*dip+.016*thump,-.014*dump+dip_z*dip)
		model.rotation+=Vector3(.54*dump+.42*dip+.08*thump,.18*dump+.22*dip,-.46*dump-.32*dip+.36*close_snap)
		var spin=smoothstep(.40,.66,phase)
		clip.transform=hinge(Vector3(0,-.006,-.088),Z,TAU*spin)
		clip.position+=Vector3(-.078,-.020,.010)*swing
		thumb_act=window(phase,.03,.11,.18,.26)
	else:
		# Flick inward & drop empty mag visibly, dip grip smoothly to belt pouch to seat fresh mag,
		# return to ready and snap the slide forward via thumb release when empty.
		var flick=window(phase,.0,.13,.24,.38)
		var dip=window(phase,.20,.38,.68,.86)
		var seat_jolt=sin(PI*smoothstep(.65,.75,phase))
		var settle=sin(PI*smoothstep(.78,.96,phase))
		var snap=sin(PI*smoothstep(.82,.92,phase)) if locked else 0.
		model.position+=Vector3(-.016*flick+dip_x*dip,.022*flick+dip_y*dip+.018*seat_jolt-.008*settle,-.014*flick+dip_z*dip-.016*snap)
		model.rotation+=Vector3(.26*flick+.60*dip+.09*seat_jolt-.13*snap,.16*flick+.22*dip,-.54*flick-.34*dip+.08*settle)
		var drop=smoothstep(.10,.30,phase) if locked else smoothstep(.30,.435,phase)
		var insert_dist=1.-smoothstep(.45,.705,phase)
		var travel=(.22 if locked else .16)*drop if phase<.435 else .16*insert_dist
		clip.transform=Transform3D(Basis.IDENTITY,rail*travel)
		clip.exchange(phase,locked,.705,remote)
		var slide_open=1.-smoothstep(.83,.90,phase)
		slide.position.z=.043*slide_open if locked else recoil*.045
		thumb_act=window(phase,.03,.10,.17,.25)+(window(phase,.76,.83,.89,.96) if locked else 0.)
	if right:
		var trigger_ang=Vector3(-.20,-.26,-.44)*safe+Vector3(.018,.035,.045)*recoil*(1.-safe)
		for j in 3:
			right.set_bone_pose_rotation(1+j,Quaternion(Vector3.UP,trigger_ang[j]))
		right.set_bone_pose_rotation(4,Quaternion(Vector3.RIGHT,.34*thumb_act))
		right.set_bone_pose_rotation(5,Quaternion(Vector3.RIGHT,.22*thumb_act))
