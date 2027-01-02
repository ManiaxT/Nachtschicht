extends SceneTree
# Run two headless processes with --script ../tests/exfil_rejoin.gd -- host / guest.
# Add "radio" on both peers to test the normal evacuation instead.
# The guest misses the launch, rejoins during the countdown and watches the
# cinematic after the host skips it. Both profiles must get the same ending.
class Sample:
	extends "res://game.gd"

	func verify():
		var server=OS.get_cmdline_user_args().has("host")
		var radio=OS.get_cmdline_user_args().has("radio")
		coop.lobby()
		coop.options=[1,1,2]
		coop.input_fields[0].text="Adler" if server else "Fuchs"
		coop.input_fields[1].text="127.0.0.1"
		coop.connect_party(server)
		if not coop.link: return fail("could not connect")
		var stage=0
		var guest=0
		var age=0.0
		var until=Time.get_ticks_msec()+90000
		while Time.get_ticks_msec()<until:
			await get_tree().physics_frame
			step(1.0/60.0)
			if coop.phase=="room" and coop.roster.size()==2:
				if stage==0:
					coop.ready_up()
					stage=1
				if server and coop.can_start(): coop.launch()
			if coop.phase=="fight":
				if stage==1:
					safe=1000.0
					if radio:
						wave=15
						exfil.on_wave(self)
					else:
						yard.power=true
						for i in 6: yard.targets.remove(i)
						yard.bunker.advance_gate(yard,yard.bunker.OPEN_TIME)
						yard.bunker.apply_generator_state(7,3,true)
					if server:
						guest=coop.roster.keys().filter(func(id): return id!=coop.me)[0]
					else:
						if radio: exfil.interact(self)
						else: exfil.interact_nuke(self)
					stage=2
				if server:
					if stage==2 and (exfil.vote_count if radio else exfil.nuke_vote_count)==1:
						if exfil.active or exfil.vote_needed!=2: return fail("solo launch")
						coop.link.disconnect_peer(coop.recovery.peers[guest])
						stage=3
					elif stage==3 and coop.roster[guest].offline:
						if exfil.nuke_vote_count+exfil.vote_count!=0: return fail("offline vote")
						if radio: exfil.interact(self)
						else: exfil.interact_nuke(self)
						if not exfil.active: return fail("launch")
						exfil.timer=49.0
						stage=4
					elif stage==4 and not coop.roster[guest].offline:
						age+=1.0/60.0
						if age>1.0:
							clear_zombies()
							stage=5
				elif stage==3:
					if not exfil.active or exfil.nuke_mode==radio or exfil.timer>49.0 or exfil.duration_max!=(60.0 if radio else 75.0):
						return fail("guest countdown after reconnect")
					if radio and not is_instance_valid(exfil.beam): return fail("guest beacon missing")
					print("PASS restored countdown at ",exfil.timer)
					stage=5
			if not server and coop.phase=="reconnect": stage=3
			if state=="cutscene" and server and nuke_cutscene.elapsed>=0.9: finish_nuke_cutscene()
			if state=="dead":
				if stage!=5 or not run_summary.get("exfil",false) or run_summary.nuke_exfil==radio:
					return fail("wrong ending")
				var base=2*cleared+floori(kills/10.)+career.extra
				var bonus=maxi(5,ceili(base*.5)) if radio else maxi(10,base)
				if career.titan_clears!=int(not radio) or run_summary.marks_exfil!=bonus:
					return fail("wrong final payout")
				print("PASS result after rejoin, host=",server," bonus=",bonus)
				for i in 20:
					await get_tree().physics_frame
					coop.process_net(1./60.)
				get_tree().quit()
				return
		fail("rejoin timeout: %s stage %d %s"%[coop.phase,stage,coop.note])

func _initialize():
	var sample=Sample.new()
	sample.location=1
	root.add_child(sample)
