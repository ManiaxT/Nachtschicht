extends SceneTree
# Exercise first-person skinning across the entire roster, including paired pistols.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Rig=preload("res://reload_rig.gd")
const Pistol=preload("res://pistol_motion.gd")
const Steps=160
var failures=0
var samples=0
var cases=0
var angles={}
var jumps={}

func check(ok,msg):
	if ok: return
	failures+=1
	if failures<=10: printerr(msg)

func _initialize():
	run.call_deferred()

func exercise(id,variant):
	var high=variant%2==0
	var g=Rules.gun(id%32,{"stock":4 if id>=32 else 0,"magazine":variant,"underbarrel":[0,1,2,4][variant]})
	var parts=Guns.model(root,g,false,"605f49",high)
	var model=parts[0]
	var hands=[model.get_node("TriggerHand")]
	if g.akimbo:
		check(not model.has_node("SupportHand"),"extra Akimbo glove")
	else:
		var hand=model.get_node_or_null("SupportHand")
		if not hand: hand=parts[3].get_node("SupportHand")
		hands.append(hand)
	var rig=null
	if not g.akimbo and not Pistol.supported(g): rig=Rig.new(model,g)
	var rests=[]
	var tris=0
	for h in hands:
		var mesh=h.joints.get_node("Glove")
		tris+=mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
		check(h.joints.get_bone_count()==23 and mesh.skin.get_bind_count()==23,g.style+" skin")
		rests.append(h.transform)
	check(tris*(2 if g.akimbo else 1)<=(12000 if high else 5000),g.style+" budget")
	for locked in [true,false]:
		var last={}
		for index in range(Steps+1):
			var t=float(index)/Steps
			var loaded=t>=Rules.ReloadPlan.PROFILES[g.style][1]
			parts[4].set_feed(int(loaded),loaded or not locked)
			model.position=Guns.hip_position(g)
			model.rotation=Vector3(.048,.254 if g.group==0 else .222,-.084)
			if g.akimbo:
				model.position=Vector3(.208,-.137,-.39)
				model.rotation=Vector3(.046,.28,-.12)
				Rig.dual_hand(model,t,0.,g.style=="revolver",locked,0.)
				Pistol.align_wrist(model,true)
			elif rig:
				rig.view(model,t)
				rig.pose(t,locked,3 if Rules.ReloadPlan.tube(g) else 1)
				rig.align_arms(model)
			else:
				Pistol.pose(model,parts[4],parts[2],t,locked,g.atts.magazine,0.)
				var phase=Pistol.lift(t)
				var profile=Rules.ReloadPlan.PROFILES[g.style]
				model.position+=Vector3(-.026,.13,-.048)*phase
				model.rotation+=Vector3(.14,profile[3],profile[2])*phase
				Pistol.align_wrist(model)
				Pistol.align_wrist(model,true)
			samples+=1
			for i in hands.size():
				var h=hands[i]
				var local=h.transform*h.anchor
				if h.get_parent()==parts[3]: local=parts[3].transform*local
				var wrist=model.transform*local
				var sleeve=wrist.basis*Basis(h.joints.get_bone_pose_rotation(1))
				var label="%s %d %d %s %.4f"%[g.style,variant,i,locked,t]
				check(wrist.is_finite() and sleeve.is_finite(),label+" invalid")
				check(rad_to_deg(wrist.basis.z.angle_to(sleeve.z))<65.1,label+" bend")
				if index==Steps: check(h.transform.is_equal_approx(rests[i]),label+" rest")
				if last.has(i):
					var delta=last[i][0].distance_to(local.origin)
					var angle=rad_to_deg(last[i][1].angle_to(sleeve.get_rotation_quaternion()))
					if delta>jumps.get(g.style,[0])[0]: jumps[g.style]=[delta,label]
					if angle>angles.get(g.style,[0])[0]: angles[g.style]=[angle,label]
				last[i]=[local.origin,sleeve.get_rotation_quaternion()]
		cases+=1
	model.free()

func run():
	for id in 37:
		for variant in 4: exercise(id,variant)
	for key in jumps:
		check(jumps[key][0]<=.074 and angles[key][0]<=20.,str(key," step ",jumps[key]," rotation ",angles[key]))
	print(cases," cycles / ",samples," poses, ",failures," failures")
	quit(1 if failures else 0)
