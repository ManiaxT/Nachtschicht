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
		coop.options=[1,1,3]
		coop.update_option(2)
		if coop.options[2]!=4: return fail("dynamic lobby option")
		coop.update_option(0)
		if coop.options[2]!=0: return fail("non-town default")
		coop.options=[1,1,4]
		for i in 4: coop.add_member(i+1,coop.DEFAULT_NAMES[i],Vector3i.ZERO)
		coop.load_world()
		coop.begin_wave()
		world_step(0.)
		if not yard.daylight.dynamic or yard.daylight.wave != 1: return fail("dynamic game clock")
		if not check_shock(): return fail("protocol or Funkenschlag")
		print("PASS protocol 12, perk ownership, spent rounds, cooldown, repeated actions")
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

	func check_shock():
		var p=coop.actors[2]
		var current=coop.last_loadout.duplicate(true)
		if coop.VERSION!=12 or current.size()!=11: return false
		var old_groups=current.duplicate(true)
		old_groups[9].resize(18)
		coop.set_gear(2,old_groups)
		if p.gear: return false
		var previous=current.slice(0,10,1,true)
		previous[6].pop_back()
		coop.set_gear(2,previous)
		if p.gear: return false
		current[10]="1"
		coop.set_gear(2,current)
		if p.gear: return false
		current[10]=1
		current[6][career.VOLT_PERK]=3
		coop.set_gear(2,current)
		if not p.gear or p.gear.volt: return false
		var w=p.gear.weapon
		var tracks=[Vector4(0.,2.,0.,0.)]
		coop.receive_action(2,[1,w.id,1.,"shot",0,[],0])
		coop.receive_action(2,[2,w.id,2.,"reload",0,tracks,4])
		if p.cherry!=0.: return false
		var st=yard.stations.filter(func(s): return s.kind=="perk" and s.id==6)[0]
		p.pos=st.p
		coop.resolve_purchase(2,st.net_id,st.price,[], -1)
		if p.volt: return false
		yard.power=true
		coop.resolve_purchase(2,st.net_id,st.price,[], -1)
		if not p.volt or not p.gear.volt: return false
		coop.receive_action(2,[3,w.id,3.,"reload",0,tracks,4])
		if p.cherry!=0.: return false
		coop.receive_action(2,[4,w.id,4.,"shot",0,[],0])
		coop.receive_action(2,[5,w.id,5.,"reload",0,tracks,4])
		var until=p.cherry
		if not is_equal_approx(until,coop.clock+3.1): return false
		coop.clock+=.5
		coop.receive_action(2,[6,w.id,6.,"shot",0,[],0])
		coop.receive_action(2,[7,w.id,7.,"reload",0,tracks,4])
		coop.clock=until+1.
		coop.receive_action(2,[7,w.id,7.,"reload",0,tracks,4])
		coop.receive_action(2,[8,w.id,8.,"reload",0,tracks,4])
		return p.cherry==until

func _initialize():
	root.add_child(Sample.new())
