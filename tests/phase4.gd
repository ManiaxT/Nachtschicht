extends SceneTree
# Run with --headless for assertions or with a window for reproducible UI captures.
class Sample:
	extends "res://game.gd"
	const Career=preload("res://career.gd")

	func verify():
		if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../tmp")) != OK:
			return fail("create test output directory")
		if not check_profiles(): return fail("migration, tasks and prestige")
		if not check_offers(): return fail("quality, forge and threats")
		location=1
		start(104)
		await get_tree().physics_frame
		if not check_augments(): return fail("combat augments")
		if not check_pulses(): return fail("element synergies")
		if not check_threats(): return fail("wave effects")
		if not check_balance(): return fail("balance")
		if not check_field_upgrades(): return fail("field upgrades and resets")
		if DisplayServer.get_name()!="headless": await captures()
		print("PASS PHASE 4")
		get_tree().quit()

	func check_profiles():
		var monday=4*86400
		for legacy in [true,false]:
			var config=ConfigFile.new()
			if legacy:
				var prior=[]
				prior.resize(18)
				prior.fill(1)
				config.set_value("karriere","raenge",prior)
				config.set_value("karriere","marken",1500)
				config.set_value("profil","rekorde",{"town-1-1":17})
				Arsenal.write_to(config,{0:Arsenal.threshold(12)},{0:{"stock":4}})
				var path=ProjectSettings.globalize_path("res://../tmp/test-profile-%d.cfg"%Time.get_ticks_usec())
				if config.save(path)!=OK or not Career.backup_legacy(config,path,path): return false
				if FileAccess.get_file_as_bytes(path)!=FileAccess.get_file_as_bytes(path+".vor-phase4"): return false
			var book=Career.new()
			book.restore(config,monday)
			if book.rank_count()!=(18 if legacy else 0) or book.ranks[18]!=0: return false
			if not legacy:
				if book.promote(): return false
				book.begin_run()
				book.settle(3,10,2,0,monday)
				if not book.buy(18) or book.balance!=1: return false
				book.balance+=1500
				for i in 9:
					if not book.buy(i): return false
			if not book.buy(21): return false
			var initial=book.balance
			book.begin_run()
			if book.promote(): return false
			book.settle(30,60,15,2,monday)
			book.settle(30,60,15,2,monday)
			if book.balance!=initial+108 or book.extra!=42 or book.news.size()!=2: return false
			book.camo=2
			book.write_to(config)
			var copy=ConfigFile.new()
			if copy.parse(config.encode_to_text())!=OK: return false
			var restored=Career.new()
			restored.restore(copy,monday)
			if restored.camo!=2 or restored.best!=book.best or restored.ranks!=book.ranks: return false
			restored.begin_run()
			restored.settle(30,70,15,2,monday)
			if restored.extra!=0 or restored.balance!=initial+175: return false
			if not restored.promote() or restored.promote() or restored.rank_count()!=0: return false
			restored.write_to(copy)
			book.restore(copy,monday)
			if not book.prestige or book.camo!=3 or book.balance!=initial+175 or book.best!=[70,15,30,2]: return false
			if legacy:
				if copy.get_value("profil","rekorde").size()!=1 or Arsenal.restore_from(copy).loadouts[0].stock!=4: return false
			book.begin_run()
			book.settle(35,51,14,2,monday+86400)
			if book.extra!=6: return false
			book.begin_run()
			book.settle(30,50,15,2,monday+7*86400)
			if book.extra!=42: return false
			book.refresh(monday)
			if book.progress!=[50,15,30,2]: return false
		print("PASS new and legacy profiles, backup, purchase, tasks, calendar rollover, achievements, prestige and restart")
		return true

	func check_offers():
		var rates=[0,0,0,0]
		for i in 100: rates[Aug.roll(i)]+=1
		if rates!=[55,30,12,3]: return false
		for n in range(1,1001):
			var tiers=Aug.draft(n)
			if tiers.size()!=3 or tiers.min()<0 or tiers.max()>3 or ((n==1 or n%5==0) and tiers.max()<1): return false
			for s in 8:
				var danger=R.threat(n,s)
				if (danger<0)!=(n<5): return false
				var expected=R.buff_ranks(n-1,s)
				if n%5==0: expected[danger]+=1
				var actual=R.buff_ranks(n,s)
				if actual!=expected or actual[R.FAST]>4 or actual[R.FRENZY]>4: return false
				if n%20==0 and n<=80 and actual.min()!=actual.max(): return false
		for id in 32:
			var quality=Aug.wall_quality(614,id)
			if quality!=Aug.wall_quality(614,id): return false
			var original=R.gun(id,{"barrel":1})
			for tier in 4:
				var found=R.gun(id,original.atts,tier)
				for i in 20: R.forge(found,i%5)
				var standard=original.duplicate(true)
				standard.level=20
				if not is_equal_approx(R.damage(found,3)/R.damage(standard,3),[1.,1.08,1.16,1.28][tier]): return false
		for id in 27:
			var seen=[]
			for tier in 4:
				var label=R.card(id,0,tier)[1]
				if label in seen: return false
				seen.append(label)
		print("PASS 27 card offers x 4 distinct bonuses, 32 weapons, 8,000 wave transitions")
		return true

	func check_augments():
		wave=4
		finish_wave()
		picks=[0,5,20]
		qualities=[Aug.RARE,Aug.EPIC,Aug.LEGENDARY]
		choice(2)
		if state!="fight" or wave!=5 or buffs!=[1,0,0,0] or augments.counts[Aug.PULSE_DAMAGE]!=1: return false
		if not is_equal_approx(scale_hp,1.44*1.25): return false
		var point=yard.center(9)
		var primary=Actor.zombie(yard,"Infizierter",point,2.,1)
		var other=Actor.zombie(yard,"Infizierter",point+Vector3.RIGHT,2.,2)
		enemies=[primary,other]
		if levels[20]!=0 or apply_card(20,Aug.LEGENDARY): return false
		for entry in [[0,2],[0,3],[6,1],[9,1],[10,2],[11,1],[7,1],[7,2],[7,3],[5,1],[15,2],[3,3],[4,1],[10,1],[23,1],[23,3]]:
			if not apply_card(entry[0],entry[1]): return false
		if augments.counts.count(1)!=17 or not augments.valid_for(levels) or levels.max()!=0: return false
		var invalid=Aug.new()
		invalid.counts[Aug.RUPTURE]=2
		if invalid.valid_for(levels): return false
		hp=10
		gun().reserve=0
		dash_cooldown=1.
		apply_hit(primary,0,500.,2.,Vector3.FORWARD,primary.head.global_position,false)
		eliminate(primary)
		if hp!=13 or gun().reserve!=5 or other.hp!=other.max-90 or not is_equal_approx(dash_cooldown,.75): return false
		other.hp=30.
		apply_hit(other,1,8.,2.,Vector3.FORWARD,Flux.chest(other),true)
		if other.slow<3. or not is_equal_approx(other.hp,18.): return false
		var third=Actor.zombie(yard,"Infizierter",point,2.,3)
		enemies.append(third)
		apply_hit(other,1,500.,2.,Vector3.FORWARD,Flux.chest(other),true)
		eliminate(other)
		if hp!=16 or third.hp!=third.max-160: return false
		augments.on_dash(self)
		if hp!=24 or safe<.6 or gun().reserve!=10: return false
		safe=0.
		augments.on_dash(self)
		if safe>0. or hp!=32: return false
		augments.on_wave(self)
		if safe<4. or gun().reserve<=13: return false
		cast_pulse()
		if hp!=52 or third.hp>0 or third.slow<3.8 or dash_cooldown>0: return false
		apply_card(11)
		for i in 12: kill_reward(-1,true,"Infizierter",false)
		if hp!=52: return false
		augments.tick(1.)
		kill_reward(-1,true,"Infizierter",false)
		if hp!=56: return false
		for i in 10: kill_reward(-1,true,"Infizierter",false)
		if hp!=58: return false
		augments.tick(1.)
		hp=0
		kill_reward(-1,true,"Infizierter",false)
		if hp!=0: return false
		var before=money
		apply_card(25,Aug.LEGENDARY)
		if money!=before+1500: return false
		clear_zombies()
		augments=Aug.new()
		levels.fill(0)
		print("PASS independent variants, no duplicate picks, secondary hits, supply, instant next wave")
		return true

	func check_pulses():
		var spot=yard.center(9)
		var z=Actor.zombie(yard,"Infizierter",spot,10.,1)
		var z2=Actor.zombie(yard,"Infizierter",spot+Vector3.RIGHT,10.,2)
		enemies=[z,z2]
		for affinity in 5:
			element=affinity
			levels.fill(0)
			augments=Aug.new()
			var w=gun()
			R.forge(w,affinity)
			var base=Flux.COOLDOWN[affinity]
			if augments.cooldown(base,w,element,levels)!=base: return false
			apply_card(20,Aug.EPIC)
			if not is_equal_approx(augments.cooldown(base,w,element,levels),base/1.50): return false
			for target in enemies:
				target.hp=target.max
				target.slow=0.
				Flux.extinguish(target)
			pulse_at(spot+Vector3.BACK*2.)
			for target in enemies:
				Flux.tick(target,2.)
				match affinity:
					0: if target.slow<2.5: return false
					1: if target.hp!=target.max-56.: return false
					2: if target.hp!=target.max-45.: return false
					3: if target.push.length()<22.: return false
					4: if target.hp!=target.max-25.: return false
			print("PULSE ",R.ELEMENTS[affinity]," dmg/target=",z.max-z.hp," slow=",z.slow," push=",z.push.length()," cooldown=",augments.cooldown(base,w,element,levels))
		clear_zombies()
		augments=Aug.new()
		levels.fill(0)
		return true

	func check_threats():
		safe=0.
		hp=100.
		buffs=R.buff_ranks(20,game_seed)
		hurt_target(0,20.)
		if not is_equal_approx(hp,77.0) or hurt_time!=4.: return false
		safe=0.
		buffs=R.buff_ranks(40,game_seed)
		hurt_target(0,20.)
		if not is_equal_approx(hp,51.0): return false
		body.position=yard.center(9)+Vector3.BACK*3.
		var distance=[]
		for n in [1,40]:
			buffs=R.buff_ranks(n,game_seed)
			var z=Actor.zombie(yard,"Infizierter",yard.center(9),1.,1)
			z.speed=1.6
			var before=z.node.position
			advance_enemy(z,1./60.)
			distance.append((z.node.position-before).length())
			z.node.free()
		if absf(distance[1]/distance[0]-1.18)>.01: return false
		for n in [1,20,40,80]:
			buffs=R.buff_ranks(n,game_seed)
			var z=Actor.zombie(yard,"Infizierter",body.position+Vector3.FORWARD*.9,1.,1)
			z.delay=0.
			hp=100.
			safe=0.
			var last=hp
			var hits=[]
			for frame in 130:
				advance_enemy(z,1./60.)
				safe-=1./60.
				if hp<last: hits.append(frame)
				last=hp
				if hits.size()==2: break
			z.node.free()
			if hits.size()!=2: return false
			var interval=(hits[1]-hits[0])/60.
			if absf(interval-.90/(1.+.10*floori(n/20.)))>.034: return false
			if n==1 and hp!=56: return false
			print("MELEE wave=",n," interval=",interval," damage=",(100.-hp)/2.)
		print("PASS permanent health, speed, damage and melee bonuses")
		return true

	func check_balance():
		# Same map seed, flat street, stationary player, one normal pursuer.
		var w=R.gun(0)
		for n in [1,15,40]:
			wave=n
			var plan=R.wave(n,1,game_seed)
			var basic=R.damage(w,0)
			var quality=R.damage(R.gun(0,{},3),0)
			var z=Actor.zombie(yard,"Infizierter",yard.center(9),plan.scale,1)
			z.speed=1.6
			enemies=[z]
			var frames=0
			max_hp=100
			hp=100.
			buffs=R.buff_ranks(n,game_seed)
			safe=0.
			var hits=0
			var first_hit=0
			while hp>0 and frames<900:
				var before=hp
				advance_enemy(z,1./60.)
				safe-=1./60.
				frames+=1
				if hp<before:
					if hits==0: first_hit=frames
					hits+=1
			var book=Career.new()
			book.begin_run()
			book.settle(n,100,0,0,86400)
			print("BALANCE wave=",n," hp=",z.max," damage=",basic," / ",quality," shots=",ceili(z.max/basic)," / ",ceili(z.max/quality)," hits=",hits," seconds=",frames/60.," marks=",book.reward)
			if hp>0 or hits!=(5 if n==1 else 4) or first_hit<30: return false
			var interval=(frames-first_hit)/(60.*(hits-1))
			if absf(interval-(.75 if n==40 else .90))>.034: return false
			if book.reward!=2*n+16+(20 if n>=30 else 0): return false
			clear_zombies()
			change("fight")
		return true

	func check_field_upgrades():
		career=Career.new()
		career.balance=30
		for i in career.tab_ids(3):
			if not career.buy(i): return false
		if not career.buy(career.VOLT_PERK) or career.perk(6)!=1: return false
		apply_card(3,Aug.LEGENDARY)
		start(104)
		if augments.counts.max()!=0 or buffs.max()!=0 or levels.max()!=0: return false
		if money!=550 or hp!=105 or gun().reserve!=76 or not is_equal_approx(ability_delay(2.4),2.304): return false
		print("PASS field upgrades and new-run reset")
		return true

	func captures():
		career=Career.new()
		element=0
		start(104)
		wave=4
		finish_wave()
		picks=[0,4,20]
		qualities=[1,2,3]
		pad_index=2
		await screenshot("p4draft")
		choice(2)
		acquire_weapon(16,3)
		position_gun()
		await screenshot("p4threat")
		wave=19
		next_wave()
		await screenshot("p4stacked")
		apply_card(0,1)
		apply_card(4,2)
		change("pause")
		await screenshot("p4pause")
		cleared=10
		kills=92
		head_kills=32
		boss_kills=1
		end_run()
		await screenshot("p4end")
		career.balance=116
		for i in 10: career.buy(i)
		career.buy(19)
		change("career")
		for i in [3,4,5]:
			career_tab=i
			await screenshot("p4career"+str(i))
		confirm_prestige=true
		await screenshot("p4confirm")
		if not career.promote(): return fail("prestige preview")
		menu()
		editor_weapon=16
		open_editor()
		editor_pivot.rotation=Vector3(.1,-.38,0)
		for i in [3,2,1]:
			career.camo=i
			rebuild_editor_preview()
			await screenshot("p4editor"+str(i))

func _initialize():
	root.add_child(Sample.new())
