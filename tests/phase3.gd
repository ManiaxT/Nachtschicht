extends SceneTree

class Sample:
	extends "res://game.gd"

	func verify():
		var config=ConfigFile.new()
		config.set_value("option","tasten",{"map":KEY_TAB})
		controls.restore(config)
		if controls.keys.map!=KEY_M or controls.keys.team!=KEY_TAB: return fail("migration")
		config.set_value("option","tasten",{"map":KEY_TAB,"use":KEY_M})
		controls.restore(config)
		if controls.keys.map!=KEY_TAB or controls.keys.use!=KEY_M or controls.keys.team==KEY_TAB: return fail("custom bindings")
		controls.reset()
		for i in 4:
			coop.wave_size=i+1
			for number in [1,10,15,30,40,100]:
				var plan=R.wave(number,1)
				var scale=plan.scale
				var total=plan.queue.size()-int(plan.boss!="")
				coop.scale_wave(plan)
				if plan.queue.size()!=roundi(total*coop.COUNTS[i])+int(plan.boss!=""): return fail("wave count")
				if not is_equal_approx(plan.scale,scale*coop.HEALTH[i]): return fail("health")
				if plan.boss!="":
					if plan.queue.count(plan.boss)!=1 or not is_equal_approx(plan.scale*coop.boss_factor(),scale*coop.BOSSES[i]): return fail("boss")
			var frame=PackedFloat32Array()
			frame.resize(coop.ACTIVE[i]*6)
			if var_to_bytes(["world",100,frame,500]).size()>1300: return fail("snapshot size")
		print("PASS controls, 24 wave plans, boss health and network packet budget")
		coop.me=1
		coop.host=true
		coop.options=[1,1,1]
		for i in 4: coop.add_member(i+1,coop.DEFAULT_NAMES[i],Vector3i.ZERO)
		coop.load_world()
		coop.begin_wave()
		for i in 4:
			var p=coop.actors[i+1]
			p.kills=[23,19,17,8][i]
			p.damage=[3820.,2941.,2791.,1180.][i]
			p.revives=[2,1,0,1][i]
			coop.roster[i+1].ping=[0,32,118,210][i]
		coop.knock(3)
		coop.recovery.reserve(coop,4)
		if coop.alive(4) or coop.wave_size!=4: return fail("offline seat")
		if DisplayServer.get_name()!="headless":
			coop.test_board=true
			await screenshot("phase3_team")
			change("controls")
			await screenshot("phase3_keys")
			coop.recovery.until=coop.clock+60.
			change("reconnect")
			await screenshot("phase3_retry")
		coop.clock+=61.
		coop.recovery.expire(coop)
		if coop.roster.has(4) or coop.actors.has(4) or coop.recovery.tickets.has(4): return fail("expired seat")
		coop.begin_wave()
		if coop.wave_size!=3: return fail("next wave")
		print("PASS seat expiry and next wave")
		coop.leave()
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
