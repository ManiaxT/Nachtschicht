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
	var action_stage=0
	var ping_sent=false
	var ping_seen=false
	var observed={}
	var map_id=1
	var interruptions=0
	var seat=0
	var resumed_at=0.
	func verify():
		var args=OS.get_cmdline_user_args()
		idx=int(args[0])
		count=int(args[1])
		map_id=int(args[2])
		visuals=args.has("pictures")
		scenario=args.has("scenario")
		timeout_test=args.has("timers")
		var actions=args.has("actions")
		var reconnect=args.has("reconnect")
		var phase4=args.has("phase4")
		var check_wave=0
		var wave_age=0.
		var outfits=[Vector3i(1,2,1),coop.Avatar.Style.change(Vector3i(5,1,3),1,4,14),Vector3i(0,0,4),Vector3i(1,1,2)]
		coop.outfit=outfits[idx] if idx!=1 else Vector3i.ZERO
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
					if idx==1:
						coop.edit_outfit()
						coop.preview.look=outfits[idx]
						coop.close_outfit(true)
					if idx==0:
						var guest=coop.roster.keys().filter(func(id): return id!=coop.me)[0]
						var before=coop.roster[guest].outfit
						coop.receive_client(guest,["outfit",Vector3i(3,-1,88)])
						if coop.roster[guest].outfit!=before: return fail("invalid outfit")
					coop.ready_up()
				if coop.can_start() and not launched:
					if visuals:
						coop.ips=["127.0.0.1"]
						await screenshot("room_net")
					launched=true
					coop.launch()
			if reconnect and coop.phase=="reconnect" and state=="reconnect":
				money=0
				gun().ammo=0
				if career.paid: return fail("early payout")
			if coop.phase=="fight":
				age+=1./60.
				if not loaded:
					loaded=true
					for id in coop.roster:
						var member=coop.roster[id]
						var expected=outfits[coop.DEFAULT_NAMES.find(member.nick)]
						if member.outfit!=expected: return fail("roster outfit")
						if id==coop.me: continue
						var model=coop.actors[id].model
						if model.outfit!=expected or model.tint!=coop.Avatar.COLORS[member.slot] or model.badge.text!=member.nick:
							return fail("teammate outfit")
					print("PASS roster, outfits and team colours ",idx)
					print("Spawn ",body.position," enemies ",spawn_list.size()," / ",coop.remaining)
					safe=1000.
					toggle_sandbox()
					if sandbox_mode: return fail("Sandbox")
				if phase4:
					if wave!=check_wave:
						check_wave=wave
						wave_age=0.
						if buffs!=R.buff_ranks(wave,coop.build_seed) or augments.rank(levels,20)!=mini(wave-1,5): return fail("wave and card")
						if wave in [5,10]:
							if buffs.count(1)!=floori(wave/5.): return fail("missing permanent buff")
							print("PASS wave ",wave," / ",buffs," / ",scale_hp)
					yard.arrivals.next_warning=999.
					wave_age+=1./60.
					if wave_age>.45:
						for id in coop.actors:
							if id==coop.me: continue
							var gear=coop.actors[id].gear
							if not gear or gear.augments.counts[Aug.PULSE_DAMAGE]!=int(wave>1) or gear.augments.rank(gear.levels,20)!=mini(wave-1,5): return fail("remote bonus")
						if wave==11:
							if idx==0 and wave_age>1.: coop.leave()
						elif idx==0: spawn_list.clear()
					continue
				if reconnect:
					probe_reconnect(age)
					continue
				if actions and wave==1:
					probe_actions(age)
					continue
				if actions and wave==2:
					if idx==0: coop.leave()
					continue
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
					if coop.actors[1].revives!=1: return fail("revive counter")
					helped=true
					print("PASS rescue ",idx)
					if visuals and idx==0:
						cam.look_at(coop.actors.values()[1].pos+Vector3.UP*1.35)
						await screenshot("standing")
						coop.test_board=true
						await screenshot("team")
						coop.test_board=false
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
				if phase4:
					picks[0]=20 if wave<=5 else 0
					qualities[0]=[Aug.LEGENDARY,Aug.RARE,Aug.EPIC,Aug.COMMON,Aug.COMMON][(wave-1)%5]
					choice(0)
				elif timeout_test: coop.draft_left=.6
				else: choice(0)
			if state=="dead":
				if reconnect and not verified_box: return fail("missing reconnect")
				var expected=10 if phase4 else 1
				if cleared!=expected or career.reward<2*expected or wave!=expected+1: return fail("settlement")
				if timeout_test and (not proved or not coop.note.contains("gefallen")): return fail("defeat")
				print("PASS DISCONNECT & PAYOUT ",idx," ",career.reward)
				for i in 20:
					await get_tree().physics_frame
					coop.process_net(1./60.)
				get_tree().quit()
				return
		fail("LAN timeout "+summary+" "+coop.note)

	func probe_reconnect(age):
		yard.arrivals.next_warning=999.
		var machine=yard.stations.filter(func(s): return s.kind=="perk" and s.id==6)[0]
		if seat==0:
			activate_power(yard.stations.filter(func(s): return s.kind=="power")[0])
			seat=coop.roster.keys().filter(func(id): return id!=1)[0]
			coop.actors[seat].pos=machine.p+Vector3.UP*.15
			if idx==1:
				money=7777+machine.price
				acquire_weapon(16)
				gun().ammo=8
				max_hp=175.
				hp=175.
				perks=[1,4]
		if wave==1 and coop.wave_size!=2: return fail("size changed mid-wave")
		if idx==1:
			if coop.me!=seat: return fail("seat replaced")
			if coop.link.get_unique_id()==seat:
				body.position=machine.p+Vector3.UP*.15
				if age>.55 and not bought:
					interact=machine
					use()
					bought=true
				if 6 in perks and not fired:
					shoot()
					reload_weapon()
					if cherry_cooldown<=0. or money!=7777: return fail("local shock purchase")
					fired=true
				return
			if wave==1 and kills==1 and interrupts_ok():
				if enemies.size()!=1 or yard.mystery.phase==yard.mystery.IDLE or not yard.power: return fail("world restore")
				if coop.station_list.filter(func(st): return st.kind=="door" and st not in yard.stations).is_empty(): return fail("gate restore")
				if interruptions==0:
					interruptions=1
					print("PASS live reconnect, gear, world, reward ",money)
			if wave==2 and not verified_box:
				if not interrupts_ok() or interruptions!=1 or coop.wave_size!=1 or levels.count(1)!=1: return fail("second reconnect")
				print("PASS wave transition, no duplicate reward")
				verified_box=true
			return
		if not coop.roster.has(seat): return fail("seat dropped")
		if coop.roster[seat].offline:
			if interruptions==0:
				interruptions=1
				var spot=yard.center(9)+Vector3(0,0,-.7)
				for i in 2:
					var z=Actor.zombie(yard,"Infizierter",spot,1.,coop.next_id+1)
					enemies.append(z)
					coop.spawned(z,spot,1.)
					z.speed=0.
					if i==0:
						coop.credit(z,seat)
						eliminate(z)
				var door=yard.stations.filter(func(s): return s.kind=="door")[0]
				yard.unlock(door)
				yard.mystery.start([],yard.stations,controls.label("use"))
				coop.box_owner=1
			elif interruptions==2 and wave==1:
				for z in enemies.duplicate(): eliminate(z)
				spawn_list.clear()
			return
		if interruptions==0 and not fired:
			var guest=coop.actors[seat]
			if guest.cherry<=0.:
				if age>6.: return fail("missing reload shock")
				return
			if not guest.volt or not guest.gear.volt: return fail("unconfirmed perk")
			print("PASS verified guest purchase and reload shock")
			fired=true
			coop.link.disconnect_peer(seat)
		if interruptions==1:
			if resumed_at==0.: resumed_at=age
			if age>resumed_at+1.:
				if not coop.actors[seat].gear.volt: return fail("lost perk after reconnect")
				if coop.actors[seat].money!=7877 or not coop.recovery.outstanding[seat].is_empty(): return fail("acknowledgement")
				interruptions=2
				coop.link.disconnect_peer(coop.recovery.peers[seat])
		if wave==2 and interruptions==2:
			if coop.wave_size!=1: return fail("wave scaling")
			if not verified_box:
				verified_box=true
				resumed_at=age
				print("PASS two reconnects and locked wave size")
			if age>resumed_at+.8: coop.leave()

	func interrupts_ok():
		return money==7877 and weapons.size()==2 and gun().id==16 and gun().ammo==7 and perks==[1,4,6] and hp==max_hp and max_hp>=175. and kills==1 and not career.paid

	func probe_actions(age):
		yard.arrivals.next_warning=999.
		if age>.35 and not ping_sent:
			cam.rotation.x=-1.
			action_pressed("ping")
			ping_sent=true
		if age>1.3 and not ping_seen:
			if pings.marks.size()!=count: return fail("missing team ping "+str(pings.marks.keys()))
			for id in coop.actors:
				if not pings.marks.has(id) or pings.marks[id].kind!="place": return fail("ping owner")
			ping_seen=true
			print("PASS simultaneous team pings ",idx)
		if age>6.8 and not pings.marks.is_empty(): return fail("ping expiry")
		# Each peer both acts and observes. In a three-player party this
		# exercises guest -> host -> guest as well as both direct paths.
		if action_stage==0:
			var dual=R.gun(0,{"stock":4})
			fill_gun(dual)
			dual.reserve=60
			weapons=[loaded(16),dual]
			slot=0
			equip()
			action_stage=1
		elif action_stage==1 and age>.65:
			gun().ammo=0
			reload_weapon()
			action_stage=2
		elif action_stage==2 and age>1.3:
			begin_knife(true)
			action_stage=3
		elif action_stage==3 and age>2.2:
			gun().ammo=1
			reload_weapon()
			action_stage=4
		elif action_stage==4 and age>2.65:
			swap()
			action_stage=5
		elif action_stage==5 and age>3.1:
			gun().ammo_l=0
			gun().ammo=gun().ammo_r
			reload_weapon(1)
			action_stage=6
		elif action_stage==6 and age>3.45:
			shoot(false)
			action_stage=7
		elif action_stage==7 and age>5.1:
			shoot(true)
			action_stage=8
		for id in coop.actors:
			if id==coop.me: continue
			var p=coop.actors[id]
			if not observed.has(id): observed[id]={}
			var seen=observed[id]
			var a=p.action
			if a.kind=="reload" and a.tracks.size()==1 and p.model.hand_phase>.04: seen.reload=true
			if a.kind=="knife" and a.detail==2 and p.model.blade.visible and p.model.slash>.2:
				if not a.tracks.is_empty() or p.flags&4: return fail("knife did not cancel reload")
				seen.stab=true
			if a.kind=="equip" and p.model.dual and p.gear.weapon.id==0:
				coop.read_pose(p,4|8|64,a.sequence-1,a.stamp-.1)
				if p.flags&(4|8|64) or not a.tracks.is_empty(): return fail("stale pose after swap")
				seen.swap=true
			if a.kind=="shot" and a.detail==0 and a.progress(1)>.05 and a.progress(0)==0.:
				seen.right=true
			if a.kind=="shot" and a.detail==1 and p.model.left_shot:
				if a.accept([a.sequence,0,a.stamp,"shot",0,[],0],p.gear.weapon,coop.clock): return fail("replayed shot")
				if a.accept([a.sequence+1,16,a.stamp,"shot",0,[],0],p.gear.weapon,coop.clock): return fail("wrong gun")
				seen.left=true
		if age>6.1 and action_stage==8:
			if observed.size()!=count-1 or not observed.values().all(func(s): return s.size()==5):
				return fail("remote actions "+str(observed))
			print("PASS actions ",idx," ",observed)
			action_stage=9
		if idx==0 and age>7.: spawn_list.clear()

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
		if age>.88 and idx==1 and not ping_sent and not enemies.is_empty():
			cam.look_at(enemies[0].node.position+Vector3.UP*1.16)
			action_pressed("ping")
			ping_sent=true
		if not ping_seen and not pings.marks.is_empty():
			var owner=pings.marks.keys()[0]
			var mark=pings.marks[owner]
			if owner==1 or mark.kind!="enemy" or mark.enemy!=enemies[0]: return fail("guest ping target")
			if idx==0:
				coop.receive_client(owner,["ping",wave,coop.actors[owner].pos+Vector3.UP,Vector3.DOWN])
				if pings.marks[owner].kind!="enemy": return fail("host ping throttle")
			ping_seen=true
		if age>1.3 and idx==1 and not fired and enemies.size()>0:
			var z=enemies[0]
			if z.get("impact_zone",-1)!=4: return fail("replicated arm hit")
			apply_card(20,Aug.LEGENDARY)
			gun().quality=Aug.EPIC
			gun().camo=1
			for i in 10: R.forge(gun(),2)
			equip()
			cam.look_at(z.node.position+Vector3.UP*1.16)
			shoot()
			shoot()
			fired=true
		if age>2.3 and not bought:
			if not ping_seen or not pings.marks.is_empty(): return fail("guest ping and kill")
			print("PASS shared enemy ping cleared on kill ",idx)
			if idx==1 and (kills!=1 or weapon_xp.is_empty()): return fail("guest shots")
			if idx==1 and (coop.actors[coop.me].kills!=1 or coop.actors[coop.me].damage<=0): return fail("team stats")
			if idx==0 and coop.assists!=1: return fail("host assist")
			if idx==0:
				var guest=coop.actors.values().filter(func(a): return a.model!=null)[0]
				if guest.gear.weapon.quality!=Aug.EPIC or guest.gear.weapon.camo!=1 or guest.gear.augments.counts[Aug.PULSE_DAMAGE]!=1:
					return fail("guest quality, camo and augment")
				print("PASS guest quality, camo and augment")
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
			if idx==1 and gun().quality!=yard.mystery.quality: return fail("box quality")
			if idx==0:
				var guest=coop.actors.values().filter(func(a): return a.model!=null)[0]
				if guest.gear.weapon.quality!=yard.mystery.quality: return fail("box quality on host")
			if not verified_box: print("PASS door + power + shared box ",idx," ",money)
			verified_box=true
			if idx==0 and age>9.: spawn_list.clear()

	func move_test(pos):
		body.position=pos+Vector3.UP*.3
		if idx==0:
			for p in coop.actors.values(): p.pos=body.position

func _initialize():
	# Build the selected lobby before opening the connection, even on slower devices.
	var sample=Sample.new()
	sample.location=int(OS.get_cmdline_user_args()[2])
	root.add_child(sample)
