extends SceneTree
# Optional argument writes deterministic snapshots for comparison against the old model.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const Rig=preload("res://reload_rig.gd")
const Motion=preload("res://weapon_motion.gd")
var bad=0
var snapshots
var samples=0
func check(ok,reason):
	if not ok:
		bad+=1
		if bad<6: push_error(reason)

func _initialize():
	run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	if args.size(): snapshots=FileAccess.open(args[0],FileAccess.WRITE)
	var cases=[{},{"optic":2,"underbarrel":2,"magazine":2,"muzzle":2,"stock":3},{"optic":4,"magazine":3,"stock":2,"muzzle":3,"underbarrel":1}]
	for slot in Arsenal.SLOTS:
		for opt in Arsenal.options_for(16,slot):
			if opt.id>0:
				var entry={}
				entry[slot]=opt.id
				cases.append(entry)
	for cfg in cases:
		var g=Rules.gun(16,cfg)
		for slot in cfg: check(g.atts[slot]==cfg[slot],"Rejected "+slot)
		var parts=Guns.model(root,g)
		var model=parts[0]
		var rig=Rig.new(model,g)
		var motion=Motion.new()
		check(model.has_node("Glass")==bool(g.atts.optic),"Optic")
		check(parts[4].bodies.size()==2,"Magazine pair")
		for empty in [true,false]:
			for t in [0.,.16,.31,.405,.48,.56,.67,.73,.81,.9,.95,1.]:
				model.position=Guns.hip_position(g)
				model.rotation=Vector3(.048,.222,.084)
				rig.view(model,t)
				rig.pose(t,empty,3)
				rig.align_arms(model)
				record(model,parts)
			check(rig.clip.transform==Transform3D.IDENTITY and rig.bolt.transform==Transform3D.IDENTITY,"Reset")
		for phase in [0.,.33,.75]:
			model.position=Guns.hip_position(g)
			model.rotation=Vector3.ZERO
			motion.inspect_time=phase*Motion.LOOK_TIME
			motion.pose(model,g,0.,.04,.2,1.,false)
			record(model,parts)
		model.free()
	for skin in 14:
		var g=Rules.gun(16,{"pap_skin":maxi(0,skin-11)})
		g.camo=mini(skin,11)
		if skin>=12:
			g.level=3
			g.infusion=2
		var model=Guns.model(root,g,true)
		var checked=0
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			if mesh.get_parent() not in [model,model.get_node("Slide"),model.get_node("Magazine")]: continue
			var expected={"camo":float(skin)} if skin<12 else {"fracture":float(skin-12),"grade":3./Rules.FORGE_MAX}
			for key in expected:
				var value=mesh.get_instance_shader_parameter(key)
				if mesh.material_override: value=mesh.material_override.get_shader_parameter(key)
				check(is_equal_approx(float(value if value!=null else 0.),expected[key]),"Skin "+str(skin)+" "+key)
			checked+=1
		check(checked==5,"Missing frame, slide, stock or magazine pair")
		model.free()
	if snapshots: snapshots.close()
	print(cases.size()," configurations, ",samples," poses, 12 finishes, 2 PaP skins. Errors ",bad)
	quit(1 if bad else 0)

func record(model,parts):
	var values=[parts[5],Guns.mounts[16]]
	for node in [model,parts[1],parts[2],parts[3],parts[4],parts[4].bodies[0],parts[4].bodies[1],model.get_node("SupportHand"),model.get_node("TriggerHand"),model.get_node_or_null("Glass")]:
		if node:
			check(node.transform.is_finite(),"Invalid pose")
			values.append(node.transform)
			values.append(node.visible)
	if snapshots: snapshots.store_line(str(values))
	samples+=1
