extends RefCounted
# Per-instance animation. Model pivots move, shared gun meshes never change.
const Arsenal=preload("res://arsenal.gd")
const FPHand=preload("res://m4_hand.gd")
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
var articulated=false
var carry="box"
var lever_grip=0.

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
		if style in ["p90","needler"]: carry="rack"
		elif style=="bizon": carry="support"
		elif width>.037 or style in ["m249","pkm","flak"]: carry="tray"
		elif style in ["mp5","mp7","vector","aug_smg"]:
			carry="narrow"
			if style in ["vector","mp7"]:
				floor_grip.basis=Basis(X,-.24)
				if style=="vector": floor_grip.origin.z-=.022
	firing=root.get_node("TriggerHand")
	firing_rest=firing.transform
	hand=root.get_node_or_null("SupportHand")
	if not hand: hand=action.get_node_or_null("SupportHand")
	if hand:
		rest=hand.transform
		articulated=hand is FPHand
		joints=hand.get_node("Joints")
		radius=hand.get_meta("grip_radius")
		upright=g.group==0 or g.atts.underbarrel==2
		if remote: wrist=rest.affine_inverse()*grip
		else:
			forearms=[hand.get_node("Forearm"),root.get_node("TriggerHand/Forearm")]
	if style in ["pump","ksg","double_barrel","kar98","revolver"]:
		prop=cartridges(root,g.atts.magazine)

func cartridges(root,magazine):
	var m=H.new()
	var key="reload rounds/"+style
	var chambers=Arsenal.revolver_chambers(magazine)
	if style=="revolver": key+="/"+str(chambers)
	if not H.cache.has(key):
		var loader=style=="revolver"
		var strip=style=="kar98"
		var count=chambers if loader else (5 if strip else (2 if style=="double_barrel" else 1))
		for i in count:
			var p=Vector3.ZERO
			if loader: p=Vector3(Arsenal.revolver_radius(count),0,0).rotated(Z,TAU*i/count)
			elif strip: p=Y*.011*i
			elif count==2: p=-Y*.032*i
			var radius=.005 if loader or strip else .010
			var length=.036 if loader else .061
			m.cyl(p,radius,length,"b28541" if strip or loader else "ad3324",H.BRASS if strip or loader else H.RUBBER,Basis.IDENTITY,14)
			m.cyl(p+Z*(length*.5),radius*1.14,.010,"eab45b",H.BRASS,Basis.IDENTITY,16)
			m.cyl(p+Z*(length*.5+.005),radius*.41,.001,"bebaba",H.CHROME,Basis.IDENTITY,10)
			if strip: m.smooth_ellipsoid(p-Z*.033,Vector3(.004,.004,.009),"ba7049",H.BRASS)
		if strip: m.box(Vector3(0,.022,.037),Vector3(.014,.064,.005),"676e71",H.STEEL,.001)
		if loader: m.cyl(Z*.031,.029 if chambers==8 else .027,.021,"343638",H.RUBBER,Basis.IDENTITY,18)
	var node=m.attach(root,key)
	node.visible=false
	return node

static func window(t,a,b,c,d):
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

static func hinge(point,axis,angle):
	var b=Basis(axis,angle)
	return Transform3D(b,point-b*point)

func grip_at(target,blend,rotation=Vector3.ZERO):
	if articulated:
		# Place the cartridge between the index and thumb, in the moving
		# action's coordinate space for pumps and break-action shotguns.
		var center=prop.position
		var carry_pose="shell"
		var tube_load=style in ["pump","ksg"]
		if tube_load: center=target+Vector3(.004,.046,-.009)
		if style=="revolver":
			center=target-Vector3(.012,-.002,.027)+Z*.025
			carry_pose="post"
		if style=="kar98": center+=Y*.023
		var turn=Basis.from_euler(rotation)
		var pad=Vector3(.032,.024,-.096)
		if tube_load:
			# Rest the round along the top of the curled index finger.
			turn=prop.basis*Basis(Z,-.52)
			pad=Vector3(.028,.048,-.099)
		var pickup=Transform3D(turn,center-turn*pad)
		if hand.get_parent()==action: pickup=action.transform.affine_inverse()*pickup
		var spread=hand.transfer(rest,pickup*hand.anchor.affine_inverse(),blend,Vector3(-.085,-.037,.018))
		hand.pose(spread,blend,0.,0.,0.,carry_pose)
		return
	# A support glove normally cups the forend. Approach from the outside
	# before wrapping it around the replacement magazine.
	var arc=Vector3(-.085,-.037,.018)*sin(PI*blend)
	var contact=target+Vector3(-.007,.016,0)
	if hand.get_parent()==action:
		contact=action.transform.affine_inverse()*contact
	hand.position=rest.origin.lerp(contact,blend)+arc
	hand.rotation=rotation*blend
	flex(sin(PI*blend),0.)

func flex(spread,bend,hook=0.,wrap=0.):
	# The vertical grip curls towards +Z, the horizontal grip towards +Y.
	var axis=Y if upright else -Z
	for i in 4:
		# The index opens first. Keep the two outer fingers tucked at the lever.
		var opening=clampf(spread*(1.12-.07*i)-i*.035,0.,1.)
		var curl=bend+hook*(.21 if i<2 else .48)
		var angles=Vector3(.16,.29,.47)*opening-Vector3(.05,.21,.78)*curl
		for j in 3:
			joints.set_bone_pose_rotation(1+i*3+j,Quaternion(axis,angles[j]))
	var thumb=Quaternion(Y,.30*spread-.14*hook)
	if not upright: thumb=Quaternion(X,.32*wrap)*thumb
	joints.set_bone_pose_rotation(13,thumb)

func align_arms(model,kick=0.):
	if not articulated: return
	if lever_grip<=0.: firing.trigger(clampf(kick,0.,1.))
	for i in forearms.size():
		var parent=forearms[i].get_parent()
		var frame=model.transform
		if parent.get_parent()==action: frame=frame*action.transform
		frame=frame*parent.transform
		var elbow=Vector3(-.32 if i==0 else .32,-.46,.06)
		var joint=frame*forearms[i].position
		elbow.y=minf(elbow.y,joint.y-.18)
		if i==0: elbow.x+=minf(0.,joint.x+.24)*.65
		parent.aim_sleeve(frame,elbow)

func return_wrist():
	if not remote or not hand: return Vector3.ZERO
	var p=hand.transform*wrist
	return action.transform*p if hand.get_parent()==action else p

func reset():
	if active:
		clip.transform=Transform3D.IDENTITY
		clip.exchange(0.,false,profile[1],remote)
		action.transform=Transform3D.IDENTITY
		bolt.transform=Transform3D.IDENTITY
		if hand:
			hand.transform=rest
			joints.reset_bone_poses()
			if articulated: hand.pose(0.,0.,0.)
		firing.transform=firing_rest
		if articulated and lever_grip>0.: firing.pose(0.,0.,0.)
		lever_grip=0.
		if prop: prop.hide()
		active=false

func view(model,t,resuming=false):
	var lift=window(t,0.,.20,.80,1.)
	if resuming: lift*=smoothstep(profile[1],.81,t)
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
		model.position+=Vector3(-.055,-.015,-.14)*window(t,maxf(.70,profile[1]),.82,.91,1.)
	model.rotation+=Vector3((.025 if top else .11)+.046*sway,profile[3],profile[2]-.048*sway)*lift
	if not resuming: model.position.y+=.007*sin(PI*smoothstep(profile[1]-.023,profile[1]+.030,t))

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
		_: exchange(t,empty,count==0)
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
	prop.position=axis+Vector3(-.078,-.023,.008)+Vector3(-.088,-.130,.116)*(1.-push)+Z*.052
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
	var finish=.875 if style=="ksg" else .85
	grip_at(grip,window(t,.0,.12,.78,finish) if count>0 else 0.,Vector3(.19,.0,-.24))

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
	right_lever(handle,reach,Vector3(-.22,.13,.34*turn))

func right_lever(handle,reach,rotation):
	if articulated:
		lever_grip=reach
		var turn=Basis.from_euler(rotation)
		var target=Transform3D(turn,handle+turn*Vector3(.034,-.019,.091))
		var opening=firing.transfer(firing_rest,target*firing.anchor.affine_inverse(),reach,Vector3(.055,.014,0))
		firing.pose(opening,0.,reach)
	else:
		firing.position=firing_rest.origin.lerp(handle+Vector3(.002,.079,.018),reach)
		firing.rotation=rotation*reach

func stripper(t):
	bolt_action(t,.055,.94)
	var feed=smoothstep(.39,.68,t)
	prop.position=Vector3(0,.015,-.124)+Vector3(-.076,.125,.012)*(1.-feed)
	prop.visible=t>.24 and t<.69
	grip_at(prop.position+Y*.05,window(t,.16,.32,.68,.84),Vector3(.06,.12,-.16))

# Follow the lower third of a box magazine. The cradle glove starts palms-up,
# whereas fingers on a vertical grip are already stacked along the magazine.
func magazine_hand():
	if articulated:
		var frame=clip.transform*Transform3D(Basis.IDENTITY,anchor)
		match carry:
			"rack": return hand.top_target(frame,width)
			"support": return hand.cradle_target(clip.transform*floor_grip,0.)
			"tray": return hand.cradle_target(clip.transform*floor_grip,width*.52,true)
			_: return hand.magazine_target(clip.transform*floor_grip,width,carry=="narrow")
	if style in ["p90","needler","bizon"]:
		return clip.transform*Transform3D(Basis(Z,-.21),anchor-X*(width-.014))
	var grip=clip.transform*floor_grip
	if width>.037 or style in ["m249","pkm","railgun","flak"]:
		# Support wide boxes from below instead of reaching through them.
		return grip*Transform3D(Basis.IDENTITY,-X*(width-radius)+Y*(.058 if upright else 0.))
	if upright:
		return grip*Transform3D(Basis(X,-.09),Vector3(.016-width,.091,-.019))
	var wrap=Basis(X,1.37)*Basis(Y,-.10)
	return grip*Transform3D(wrap,Vector3((radius-width)*.45,.043,-.030))

# Move the wrist around the outside of the receiver. Lead with the rotation
# so the fingers already face the contact surface when the palm arrives.
func transfer_hand(start,finish,u,clearance):
	if articulated: return hand.transfer(start,finish,u,clearance)
	var angle=clampf(u+.42*u*(1.-u),0.,1.)
	var p=start.origin.lerp(finish.origin,u)+clearance*sin(PI*u)
	hand.transform=Transform3D(start.basis.slerp(finish.basis,angle),p)
	return sin(PI*u)

func exchange(t,empty,resuming=false):
	var seat=profile[1]
	# The teammate interpolates from idle and may send phases before the seat.
	# During a resumed stroke the replacement is already in the receiver.
	if resuming: t=maxf(t,seat)
	var lift=window(t,.18,.38,seat-.19,seat)
	var away=window(t,.287,.421,.433,seat-.052)
	var offset=Vector3(0,-.145,0)*lift
	var stash=Vector3(.083,-.455,.105)*away
	var spin=profile[4]*lift
	var roll=0.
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
	# Swing out of the way of the falling magazine and turn the spare
	# towards the receiver before insertion. No pivot change at visibility swap.
	var draw=window(t,.34,.435,.45,seat-.062)
	if remote: stash*=.205
	else: stash+=Vector3(-.064,0,-.045)*draw
	var b=Basis(Z,roll)*Basis(Y,.32*draw)*Basis(X,spin)
	clip.transform=Transform3D(b,anchor-b*anchor+offset+stash)
	clip.exchange(t,empty,seat,remote,true)
	var target=magazine_hand() if not resuming else rest
	var clearance=Vector3(-.092,-.069,.016)
	var travel=0.
	if t<seat:
		travel=transfer_hand(rest,target,smoothstep(.018,.174,t),clearance)
	var release=window(t,.282 if empty else .371,.342 if empty else .408,.426,.484)
	var spread=maxf(release,travel)
	var wrap=window(t,.117,.18,seat,seat+.056)*(1.-release) if not resuming else 0.
	var hook=0.
	var handle_pose=null
	var support_by=.981
	if is_belt and not resuming and t>=seat:
		var lid_center=action.transform*Vector3(-.026,.047,-.118)
		var lid=Transform3D(Basis(Z,-.48),lid_center)
		if articulated:
			lid=hand.top_target(Transform3D(Basis.IDENTITY,lid_center),.016)
		if t<.795:
			spread=transfer_hand(target,lid,smoothstep(seat,.795,t),Vector3(-.132,0,0))
		else: target=lid
	if style in ["hdr","ax50"]:
		if empty:
			bolt_action(t,.04,.94)
			support_by=.782
	elif empty:
		var pull=window(t,.805 if not is_belt else .85,.899,.91,.945)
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
			support_by=.862 if is_belt else .801
			var reach=window(t,support_by-.013,support_by+.046,.906,.998)
			right_lever(handle+bolt.position,reach,Vector3(-.23,-.20,.32))
		else:
			hook=window(t,.784 if not is_belt else .828,.85 if is_belt else .815,.89,.929)
			var wrist_turn=Basis(X,-.16 if upright else 1.17)*Basis(Z,-.14)
			var side=Vector3(-.018,.04 if upright else -.021,-.014)
			# Release at the back of the pull. The glove does not ride the
			# spring-driven return of the bolt.
			var stroke=bolt.position if t<.906 else Z*.082
			handle_pose=Transform3D(wrist_turn,handle+stroke+side)
			if articulated: handle_pose=hand.lever_target(handle+stroke)
	var leave=.795 if is_belt and not resuming else seat
	if t>=leave:
		if handle_pose:
			if t<.906:
				travel=transfer_hand(target,handle_pose,smoothstep(leave,.85 if is_belt else .80,t),Vector3(-.109,-.012,0))
			else:
				travel=transfer_hand(handle_pose,rest,smoothstep(.906,1.,t),clearance)
		else:
			if resuming: hand.transform=rest
			else: travel=transfer_hand(target,rest,smoothstep(leave,support_by,t),clearance)
		spread=maxf(spread,travel)
	var bend=clampf((radius-width)*16.,-.18,.32)*wrap
	if articulated:
		var box=carry in ["box","narrow"] and not resuming
		var away_time=.108 if not empty else minf(.047,(support_by-seat)*.35)
		var oppose=window(t,.065,.132,seat+away_time,seat+away_time+.068) if box else 0.
		var close=window(t,.144,.181,seat-.006,seat+.028)
		close*=1.-window(t,.268 if empty else .36,.306 if empty else .412,.435,.486)
		hand.pose(spread,wrap,hook,oppose,close,carry)
		if is_belt and not resuming:
			hand.blend_pose("rack",window(t,seat,.795,.795,.837))
	else:
		flex(spread,bend*(1.-spread),hook,wrap if width<=.037 and not clip.top_feed else 0.)

static func dual(model,t,second,revolver,locked,recoil,remote=false):
	var phase=Plan.dual_phase(t,second) if t>0. and t<1. else 0.
	var other=Plan.dual_phase(t,not second) if t>0. and t<1. else 0.
	dual_hand(model,phase,other,revolver,locked,recoil,remote)

static func dual_hand(model,phase,other,revolver,locked,recoil,remote=false):
	var clip=model.get_node("Magazine")
	var slide=model.get_node("Slide")
	var firing_hand=model.get_node("TriggerHand")
	var right=firing_hand.get_node_or_null("Joints")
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
		if firing_hand is FPHand:
			firing_hand.trigger(recoil)
		elif right:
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
	if firing_hand is FPHand:
		firing_hand.trigger(recoil,safe,thumb_act)
	elif right:
		var trigger_ang=Vector3(-.20,-.26,-.44)*safe+Vector3(.018,.035,.045)*recoil*(1.-safe)
		for j in 3:
			right.set_bone_pose_rotation(1+j,Quaternion(Vector3.UP,trigger_ang[j]))
		right.set_bone_pose_rotation(4,Quaternion(Vector3.RIGHT,.34*thumb_act))
		right.set_bone_pose_rotation(5,Quaternion(Vector3.RIGHT,.22*thumb_act))
