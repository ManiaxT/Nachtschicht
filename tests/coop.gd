extends SceneTree
# Run four isolated Godot processes with --script ../tests/coop.gd -- 0 through 3.
# The --script entry point uses the game's test profile, never a real save.
class Sample:
	extends "res://game.gd"
	var idx=0
	var count=4
	var visuals=false
	var scenario=false
	var timeout_test=false
	var target_id=-1
	var bought=false
	var power_sent=false
	var box_sent=false
	var fired=false
	var collected=false
	var verified_box=false
	var map_id=1
	func verify():
		var args=OS.get_cmdline_user_args()
		idx=int(args[0])
		count=int(args[1])
		map_id=int(args[2])
		visuals=args.has("pictures")
		scenario=args.has("scenario")
		timeout_test=args.has("timers")
		coop.lobby()
		coop.options=[map_id,1,2]
		coop.input_fields[0].text=["Adler","Fuchs","Luchs","Rabe"][idx]
		coop.input_fields[1].text="127.0.0.1"
		coop.input_fields[2].text="private-42"
		if visuals and idx==0: await screenshot("setup_net")
		coop.connect_party(idx==0)
		var launched=false
		var requested=false
		var loaded=false
		var checked=false
		var helped=false
		var peaked=0
		var down=false
		var selected_wave=0
		var proved=false
		var age=0.
		var summary=""
		var started=Time.get_ticks_msec()
		while Time.get_ticks_msec()-started<95000:
			await get_tree().physics_frame
			step(1./60.)
			var current=coop.phase+str(coop.roster.size())+" wave "+str(wave)
			if current!=summary:
				summary=current
				print(idx," ",summary," ",coop.note," / ",money," / ",kills)
			if coop.phase=="room" and coop.roster.size()==count:
				if not requested:
					requested=true
					coop.ready_up()
				if coop.can_start() and not launched:
					if visuals:
						coop.ips=["127.0.0.1"]
						await screenshot("room_net")
					launched=true
					coop.launch()
			if coop.phase=="fight":
				age+=1./60.
				if not loaded:
					loaded=true
					print("Spawn ",body.position," enemies ",spawn_list.size()," / ",coop.remaining)
					safe=1000.
					toggle_sandbox()
					if sandbox_mode: return fail("Sandbox")
				if scenario:
					if wave==1: probe(age)
					if wave==2 and idx==0: coop.leave()
					continue
				if idx==1 and age>.5 and not down:
					down=true
					safe=0
					damage(1000)
				if timeout_test and wave==1:
					if idx==0:
						safe=1000.
						yard.arrivals.next_warning=999.
					if age>1. and idx==1: coop.actors[coop.me].down=minf(.4,coop.actors[coop.me].down)
					if age>1. and idx==0:
						for id in coop.actors:
							if id!=1: coop.actors[id].down=minf(.4,coop.actors[id].down)
					if age>2.3 and idx==1 and not coop.actors[coop.me].out: return fail("spectator")
					if age>2.8 and idx==0:
						for z in enemies: apply_hit(z,0,5000.,1.,Vector3.FORWARD,z.node.position,false)
						spawn_list.clear()
					continue
				if timeout_test and wave==2:
					if not proved and (not coop.alive(coop.me) or hp<=0 or not view_model.visible or levels.max()!=1): return fail("respawn")
					if not proved:
						proved=true
						print("PASS timeout, spectator and respawn ",idx)
					if age>4.5 and hp>0:
						safe=0
						damage(5000)
					continue
				if idx==0 and age<6:
					coop.actors[1].hold=true
				if age>1.3 and not checked:
					if visuals:
						if idx==0: cam.look_at(coop.actors.values()[1].pos+Vector3.UP*.65)
						await screenshot("party"+str(idx))
					checked=true
					for id in coop.actors:
						if id!=coop.me and not coop.actors[id].gear: return fail("missing teammate gear")
				if age>5.5 and not helped:
					for id in coop.actors:
						if not coop.alive(id): return fail("revive")
					helped=true
					print("PASS rescue ",idx)
					if visuals and idx==0:
						cam.look_at(coop.actors.values()[1].pos+Vector3.UP*1.35)
						await screenshot("standing")
				peaked=maxi(peaked,enemies.size())
				if age>6. and idx==0 and wave==1:
					for z in enemies:
						apply_hit(z,0,10000.,1.,Vector3.FORWARD,z.node.position,false)
					yard.arrivals.next_warning=0.
				if wave>=2 and age>7.:
					if not proved:
						if levels.max()!=1 or peaked<1 or cleared!=1 or not helped: return fail("progress")
						print("PASS COOP ",idx," wave ",wave," peak ",peaked," HP ",hp)
						proved=true
					if idx==0 and age>9.: coop.leave()
			if coop.phase=="draft" and selected_wave!=wave:
				selected_wave=wave
				if timeout_test: coop.draft_left=.6
				else: choice(0)
			if state=="dead":
				if cleared!=1 or career.reward<2 or wave!=2: return fail("settlement")
				if timeout_test and (not proved or not coop.note.contains("gefallen")): return fail("defeat")
				print("PASS DISCONNECT & PAYOUT ",idx," ",career.reward)
				for i in 20:
					await get_tree().physics_frame
					coop.process_net(1./60.)
				get_tree().quit()
				return
		fail("LAN timeout "+summary+" "+coop.note)

	func probe(age):
		# Guest initiates the shared actions. Reposition both test actors between
		# scenarios, simulating travel time for the host's movement bounds check.
		if age<.35:
			money=10000
			yard.arrivals.next_warning=200.
		if age>.5 and idx==0 and target_id<0:
			var spot=yard.center(9)+Vector3(0,0,-.7)
			var z=Actor.zombie(yard,"Infizierter",spot,1.,coop.next_id+1)
			enemies.append(z)
			coop.spawned(z,spot,1.)
			z.speed=0.
			target_id=z.net_id
			apply_hit(z,4,1.,2.,Vector3.FORWARD,z.elbows[0].global_position,false)
		if age>1.3 and idx==1 and not fired and enemies.size()>0:
			var z=enemies[0]
			if z.get("impact_zone",-1)!=4: return fail("replicated arm hit")
			for i in 10: R.forge(gun(),2)
			equip()
			cam.look_at(z.node.position+Vector3.UP*1.16)
			shoot()
			shoot()
			fired=true
		if age>2.3 and not bought:
			if idx==1 and (kills!=1 or weapon_xp.is_empty()): return fail("guest shots")
			if idx==0 and coop.assists!=1: return fail("host assist")
			if idx==1:
				# A replayed reward must not grant a second kill or payout.
				var before=money
				coop.receive_host(["reward",1,coop.me,[],0,false,"Infizierter",false,1,Vector3.FORWARD])
				if kills!=1 or money!=before: return fail("duplicate reward")
			print("PASS guest damage / kill / assist ",idx," ",money)
			bought=true
			var door=yard.stations.filter(func(s): return s.kind=="door")[0]
			target_id=door.net_id
			move_test(door.p)
		if age>2.6 and age<3. and idx==1 and coop.station_list[target_id] in yard.stations:
			interact=coop.station_list[target_id]
			use()
		if age>3.4 and not power_sent:
			if coop.station_list[target_id] in yard.stations: return fail("shared door")
			power_sent=true
			var power=yard.stations.filter(func(s): return s.kind=="power")[0]
			target_id=power.net_id
			move_test(power.p)
		if age>3.7 and age<4. and idx==1 and not yard.power:
			interact=coop.station_list[target_id]
			use()
		if age>4.5 and not box_sent:
			if not yard.power: return fail("power")
			box_sent=true
			var chest=yard.stations.filter(func(s): return s.kind=="mystery")[0]
			target_id=chest.net_id
			move_test(chest.p)
		if age>4.9 and age<5.2 and idx==1 and yard.mystery.phase==yard.mystery.IDLE:
			interact=coop.station_list[target_id]
			use()
		if age>7.6 and idx==1 and not collected:
			if yard.mystery.phase!=yard.mystery.READY: return fail("box rolling")
			interact=coop.station_list[target_id]
			use()
			collected=true
		if age>8.6:
			if weapons.size()!=(1 if idx==0 else 2) or yard.mystery.phase==yard.mystery.READY: return fail("box claim")
			if not verified_box: print("PASS door + power + shared box ",idx," ",money)
			verified_box=true
			if idx==0 and age>9.: spawn_list.clear()

	func move_test(pos):
		body.position=pos+Vector3.UP*.3
		if idx==0:
			for p in coop.actors.values(): p.pos=body.position

func _initialize():
	root.add_child(Sample.new())
