extends SceneTree
# godot --path Nachtschicht --script ../tests/phase2_combat.gd -- --verify
class Sample:
	extends "res://game.gd"
	func verify():
		location=1
		start(654)
		await get_tree().physics_frame
		view_model.hide()
		hud.hide()
		var render=DisplayServer.get_name()!="headless"
		if render:
			for s in [-1,1]:
				cam.global_position=yard.at(s,27.5,6.45,3.98)
				cam.look_at(yard.at(s,31.,6.5,3.8))
				await screenshot("stairwall"+str(s),5)
		var spot=yard.center(9)
		body.position=spot+Vector3.BACK*3.
		cam.position=Vector3.UP*1.6
		cam.rotation=Vector3.ZERO
		if R.wave(30,1).boss!="Echogeber" or not "Zünder" in R.wave(6,1).queue: return fail("roster")
		for kind in ["Zünder","Echogeber"]:
			var z=Actor.zombie(yard,kind,spot,5.,1)
			z.node.rotation.y=PI
			z.special=0.
			enemies=[z]
			advance_enemy(z,1./60.)
			if z.rush<=1. or not is_instance_valid(z.get("warning")): return fail("telegraph")
			var core=Actor.core_position(z)
			var dir=cam.global_position.direction_to(core)
			var trace=Actor.trace(z,cam.global_position,dir,12.)
			if trace.is_empty() or trace[2]!=Actor.CORE: return fail("core "+kind)
			if render:
				cam.look_at(core)
				await screenshot("warning"+kind,4)
			var before=z.hp
			apply_hit(z,Actor.CORE,10.,3.,dir,core,false)
			if z.rush>0. or before-z.hp<29.: return fail("interrupt "+kind)
			safe=0.
			hp=100.
			detonate(z)
			if hp>=100.: return fail("blast")
			body.position+=Vector3.BACK*6.
			safe=0.
			var after=hp
			detonate(z)
			if hp!=after: return fail("dodge")
			body.position=spot+Vector3.BACK*3.
			z.node.free()
			enemies=[]
		print("PASS roster, core, interrupt, blast and dodge")
		for kind in ["stone","metal","wood","soft","blood"]:
			for i in 15:
				impacts.stamp(yard,{"position":spot+Vector3.RIGHT*.02*i,"normal":Vector3.UP},kind)
		if impacts.marks.size()!=impacts.CAP: return fail("impact budget")
		impacts.tick(13.)
		if not impacts.marks.is_empty(): return fail("expiry")
		# Use the flat strip behind the ivory car for the floor-height test.
		spot+=Vector3.BACK*3.6
		var last
		for i in 8:
			var z=Actor.zombie(yard,"Infizierter",spot+Vector3.RIGHT*(i-4)*.69,1.,i)
			z.node.rotation.y=PI
			z.t=0.
			Actor.animate(z,.016,0.)
			for zone in 6:
				var p=[z.head.global_position,z.body.to_global(Vector3.UP*.34),z.knees[0].global_position,z.knees[1].global_position,z.elbows[0].global_position,z.elbows[1].global_position][zone]
				var hit=Actor.trace(z,p+Vector3.BACK*2.,Vector3.FORWARD,3.)
				if hit.is_empty() or hit[2]!=zone:
					print("wanted ",zone," got ",hit[2] if hit else -1)
					return fail("zone")
			apply_hit(z,i%6,500.,3.,Vector3.FORWARD,z.head.global_position,false)
			last=remains.drop(z)
			for part in last.get_children():
				if part is RigidBody3D and (part.collision_layer!=0 or part.collision_mask!=1): return fail("collision")
		if remains.active.size()!=remains.LIMIT: return fail("ragdoll limit")
		var chest=last.get_child(0)
		var height=chest.global_position.y
		await get_tree().create_timer(1.3).timeout
		if chest.global_position.y>height-.2 or chest.global_position.y<spot.y-.25: return fail("fall")
		if render:
			cam.global_position=spot+Vector3(0,2.1,3.2)
			cam.look_at(spot)
			await screenshot("remains",4)
		await get_tree().create_timer(3.).timeout
		if is_instance_valid(last): return fail("corpse expiry")
		print("PASS hit zones, impact budget, ragdoll collision, fall and expiry")
		get_tree().quit()
func _initialize():
	root.add_child(Sample.new())
