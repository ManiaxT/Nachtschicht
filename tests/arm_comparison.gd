extends SceneTree
# Run with --path Nachtschicht --script ../tests/arm_comparison.gd -- --capture
class Sample:
	extends "res://game.gd"
	func verify():
		location=1
		start(654)
		await get_tree().physics_frame
		hud.visible=false
		var doc=GLTFDocument.new()
		var data=GLTFState.new()
		if doc.append_from_file("res://../tests/arms.glb",data)!=OK:
			get_tree().quit(1)
			return
		var scene=doc.generate_scene(data)
		var frames=[]
		var rigs=[]
		for side in ["Left","Right"]:
			var arm=held.get_node(("SupportHand" if side=="Left" else "TriggerHand")+"/Forearm")
			var cuff=preload("res://workshop.gd").new()
			Actor.Guns.cuff_band(cuff,Vector3.ZERO,Basis.IDENTITY,side=="Left")
			frames.append([arm,arm.mesh,cuff.finish_mesh()])
			var sleeve=scene.get_node(side)
			sleeve.owner=null
			sleeve.reparent(arm,false)
			rigs.append(sleeve)
		scene.free()
		gun().ammo=0
		reload_weapon()
		for variant in [0,1,1,0]:
			for i in 2:
				frames[i][0].mesh=frames[i][1+variant]
				rigs[i].visible=variant==1
			var begin=0
			for i in 150:
				var t=float(i%75)/75.
				reload_time=reload_total*(1.-t)
				position_gun()
				if variant:
					for rig in rigs:
						var sk=rig.get_node("Skeleton3D")
						sk.set_bone_pose_rotation(sk.find_bone("Forearm"),Quaternion(Vector3.UP,.085*sin(t*PI)))
				await RenderingServer.frame_post_draw
				if i==29: begin=Time.get_ticks_usec()
			print("arm variant ",variant," FPS ",120000000./(Time.get_ticks_usec()-begin))
			for j in [0,18,47,83]:
				reload_time=reload_total*(1.-j*.01)
				position_gun()
				await screenshot("sleeve%d_%d"%[variant,j],2)
		get_tree().quit()
func _initialize():
	root.add_child(Sample.new())
