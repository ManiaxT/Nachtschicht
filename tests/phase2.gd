extends SceneTree
# godot --path Nachtschicht --script ../tests/phase2.gd -- --verify
# In a window this also captures the same group under both lighting presets.
class Sample:
	extends "res://game.gd"
	func verify():
		location=1
		start(654)
		await get_tree().physics_frame
		view_model.hide()
		hud.hide()
		var a=yard.arrivals
		a.next_warning=9999.
		var count=0
		for h in a.hatches:
			var initial=h.plates.map(func(leaf): return leaf.transform)
			a.warn(h,self)
			# Test the moving geometry without consuming the wave queue.
			h.reserved=false
			a.waiting=0
			a.tick(self,a.WARNING)
			for i in h.plates.size():
				if initial[i].is_equal_approx(h.plates[i].transform): return fail("opening "+h.style)
			a.tick(self,a.RELEASE+.1)
			for i in h.plates.size():
				if not initial[i].is_equal_approx(h.plates[i].transform): return fail("closing "+h.style)
			count+=1
		if count!=28: return fail("entry count")
		print("PASS open and close ",count)
		cam.global_position=Vector3(0,1.05,9.3)
		cam.look_at(Vector3(0,1.01,5.55))
		cam.fov=39.
		for i in 5:
			var pos=Vector3((i-2)*.82,0,5.76-abs(i-2)*.32)
			var enemy=Actor.zombie(yard,"Läufer" if i==4 else "Infizierter",pos,1.,i)
			enemy.node.look_at(Vector3(0,0,9.3))
			enemy.t=i*1.74+.12
			enemies.append(enemy)
		for frame in 36:
			for z in enemies:
				Actor.animate(z,1./60.,4.7 if z.kind=="Läufer" else 2.4)
			if DisplayServer.get_name()!="headless" and frame in [2,17,33]:
				yard.apply_time_of_day(1)
				await screenshot("hordeday"+str(frame),5)
				yard.apply_time_of_day(3)
				await screenshot("hordenight"+str(frame),6)
		for z in enemies:
			for i in 60: Actor.animate(z,1./60.,0.)
			if z.motion>.001: return fail("idle")
			z.wind=.32
			for i in 18: Actor.animate(z,1./60.,0.)
			if maxf(z.arms[0].rotation.x,z.arms[1].rotation.x)<1.65: return fail("reach")
			Actor.interrupt_attack(z)
			Actor.animate(z,1./60.,0.)
			if z.attack_time<.66: return fail("interrupt")
		print("PASS idle, reach and interrupt")
		get_tree().quit()
func _initialize():
	root.add_child(Sample.new())
