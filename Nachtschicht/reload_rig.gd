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
		var bounds=clip.get_child(0).mesh.get_aabb()
		anchor=bounds.get_center()
		width=clampf(bounds.size.x*.5,.014,.066)
	firing=root.get_node("TriggerHand")
	firing_rest=firing.transform
	hand=root.get_node_or_null("SupportHand")
	if not hand: hand=action.get_node_or_null("SupportHand")
	if hand:
		rest=hand.transform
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
		if hand: hand.transform=rest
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
	grip_at(grip,window(t,.0,.12,.78,.88),Vector3(.19,.0,-.24))
	action.position.z=.084*window(t,.84,.91,.92,.99) if empty else 0.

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
	var palm=clip.transform*(contact-X*(width-.014))
	if is_belt:
		var lid=window(t,.69,.76,.78,.85)
		palm=palm.lerp(action.transform*Vector3(-.026,.047,-.118),lid)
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
			grasp=maxf(grasp,reach)
	grip_at(palm,grasp,Vector3(spin*.56,.21*lift,-.21+roll*.41))

static func dual(model,t,second,revolver,locked,recoil):
	var phase=Plan.dual_phase(t,second)
	var lift=window(phase,0.,.26,.71,1.)
	var move=window(phase,.19,.43,.49,.705)
	var clip=model.get_node("Magazine")
	var slide=model.get_node("Slide")
	model.rotation+=Vector3(.41,.19,-.72)*lift
	model.position+=Vector3(.014,.034,-.028)*lift
	if revolver:
		clip.transform=hinge(Vector3(0,-.006,-.088),Z,TAU*smoothstep(.29,.64,phase))
		clip.position+=Vector3(-.082,-.022,.014)*move
	else:
		clip.transform=Transform3D(Basis.IDENTITY,Vector3(0,-.37,.09)*move)
		clip.exchange(phase,locked,.43/.61)
		var pull=window(t,.83,.917,.928,.98) if locked else 0.
		model.rotation.x+=pull*.24
		model.position.z+=pull*.028
		slide.position.z=.043*(1.-smoothstep(.928,.98,t))+.019*pull if locked else recoil*.045
