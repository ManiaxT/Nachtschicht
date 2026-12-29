extends SceneTree

class Sample:
	extends "res://game.gd"

	func verify():
		seed(1547)
		location=1
		start(104)
		await get_tree().physics_frame
		if not check_drafts(): return fail("draft, rank or variant")
		if not check_hits(): return fail("hit triggers")
		if not check_defenses(): return fail("armor, rescue or triage")
		if not check_weapons(): return fail("ammo, dash or reload")
		if not check_rewards(): return fail("streak, bounty or supply")
		print("PASS AUGMENTS")
		get_tree().quit()

	func reset_book():
		levels.fill(0)
		augments=Aug.new()
		hp=100.
		max_hp=100.
		safe=0.
		kills=0

	func check_drafts():
		var seen={}
		for id in 27:
			for tier in 4:
				var entry=R.card(id,0,tier)
				if seen.has(entry[0]) or entry[1].is_empty(): return false
				seen[entry[0]]=true
				for line in hud.augment_lines(entry[1]):
					if hud.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x>332: return false
		for id in 24:
			for tier in range(1,4):
				if not apply_card(id,tier) or apply_card(id,tier) or levels[id]!=0: return false
			if not apply_card(id) or not apply_card(id) or apply_card(id): return false
			if augments.rank(levels,id)!=5 or levels[id]!=2: return false
		if augments.counts.count(1)!=72 or not augments.valid_for(levels): return false
		levels[4]=3
		if augments.valid_for(levels): return false
		for run in 12:
			reset_book()
			for n in range(1,121):
				var last=augments.previous
				roll_cards(n)
				if picks.size()!=3 or picks[0]==picks[1] or picks[0]==picks[2] or picks[1]==picks[2]: return false
				for i in 3:
					var id=picks[i]
					if n<10 and id in last: return false
					if id<24 and augments.rank(levels,id)>=5: return false
					if id<24 and qualities[i] and augments.counts[id*3+qualities[i]-1]: return false
				if not apply_card(picks[0],qualities[0]) or not augments.valid_for(levels): return false
			roll_cards(121)
			if picks!=[24,25,26]: return false
		print("PASS 108 named choices, 72 single-use variants, 12 complete drafts and fallback")
		return true

	func check_hits():
		reset_book()
		var pt=yard.center(9)
		var a=Actor.zombie(yard,"Infizierter",pt,12.,1)
		var b=Actor.zombie(yard,"Infizierter",pt+Vector3.RIGHT,12.,2)
		enemies=[a,b]
		apply_card(0,1)
		apply_card(1,3)
		apply_card(13,3)
		var hit=augments.hit(self,a,100.,0,3.,Vector3.FORWARD,false,1,0)
		if not is_equal_approx(hit,135.) or a.delay<1.5: return false
		a.hp-=hit
		a.delay=0.
		if not is_equal_approx(augments.hit(self,a,100.,1,3.,Vector3.FORWARD,false,1,0),145.): return false
		if a.delay!=0. or augments.hit(self,a,100.,1,3.,Vector3.FORWARD,false,2,0)!=100.: return false
		time+=3.1
		if augments.hit(self,a,100.,1,3.,Vector3.FORWARD,false,1,0)!=100.: return false
		for el in 5:
			reset_book()
			apply_card(21,2)
			a.hp=a.max
			a.push=Vector3.ZERO
			Flux.extinguish(a)
			for i in 4: augments.hit(self,a,1.,1,4.,Vector3.FORWARD,false,1,el)
			match el:
				0: if a.rime<2.: return false
				1: if a.fire<=0. or a.card_dps!=70.: return false
				2: if a.hp!=a.max-120.: return false
				3: if a.push.length()<19.: return false
				4: if a.hp!=a.max-90.: return false
		reset_book()
		for id in 24:
			for tier in range(1,4): apply_card(id,tier)
		a.hp=a.max
		a.last_gun=0
		for zone in 6:
			augments.hit(self,a,10.,zone,12.,Vector3.FORWARD,false,1,2)
		augments.hit(self,a,10.,1,1.,Vector3.FORWARD,true,1,2)
		if b.hp>=b.max: return false
		var before=b.hp
		a.direct_hit=false
		augments.on_eliminate(self,a,1,2)
		if b.hp!=before: return false
		# Regression: lethal elemental imbue proc (Kopfimpuls + Blitz) via apply_hit
		# must preserve headshot credit, weapon XP, direct_hit and RUPTURE splash.
		reset_book()
		element=2
		apply_card(20,1)
		apply_card(0,3)
		var c=Actor.zombie(yard,"Infizierter",pt,12.,3)
		c.hp=40.
		b.hp=b.max
		enemies=[c,b]
		var cash_before=money
		var xp_before=int(weapon_xp.get(gun().id,0))
		apply_hit(c,0,20.,3.,Vector3.FORWARD,pt+Vector3.UP*1.5,false)
		if c.hp>0. or not c.last_head or not c.direct_hit or c.last_gun!=gun().id: return false
		if money!=cash_before+25: return false
		var b_before=b.hp
		eliminate(c)
		if int(weapon_xp.get(gun().id,0))<=xp_before: return false
		if b.hp>=b_before or b.get("direct_hit",false): return false
		clear_zombies()
		print("PASS target marks, owner isolation, 5 elemental triggers, splash, recursion guard and imbue credit")
		return true

	func check_defenses():
		reset_book()
		for id in [14,4]: apply_card(id,3)
		apply_card(4,2)
		augments.on_wave(self)
		damage(90)
		if hp!=100 or augments.armor_ready: return false
		safe=0.
		damage(80)
		if hp!=55 or augments.triage_ready: return false
		safe=0.
		damage(110)
		if hp!=1 or safe<2. or augments.rescue_ready: return false
		augments.on_wave(self)
		return augments.armor_ready and augments.rescue_ready and augments.triage_ready

	func check_weapons():
		reset_book()
		for entry in [[2,1],[2,2],[5,2],[19,3],[19,2],[8,3]]: apply_card(entry[0],entry[1])
		var w=gun()
		w.ammo=0
		w.reserve=50
		dash_cooldown=2.
		reload_weapon()
		if not is_equal_approx(reload_total,R.ReloadPlan.duration(w,mag(w),1.)*.7): return false
		advance_reload(reload_total+.1)
		if dash_cooldown!=0 or w.ammo!=mag(w): return false
		var dual=R.gun(0,{"stock":4})
		weapons=[dual]
		fill_gun(dual)
		dual.ammo=0
		dual.ammo_l=0
		dual.ammo_r=0
		dual.reserve=60
		pulse_cooldown=4.
		for i in 2:
			dash_cooldown=2.
			augments.on_dash(self)
			if not is_equal_approx(dash_cooldown,DASH_DURATION if i==0 else 2.): return false
		if dual.ammo!=dual.ammo_l+dual.ammo_r or dual.ammo+dual.reserve!=60 or pulse_cooldown!=1.: return false
		weapons=[w]
		return true

	func check_rewards():
		reset_book()
		for entry in [[6,3],[8,3],[16,3],[5,3]]: apply_card(entry[0],entry[1])
		var start_money=money
		gun().ammo=1
		pulse_cooldown=5.
		for i in 10: kill_reward(-1,i<3,"Infizierter",false)
		if money!=start_money+600+10*R.kill_points(difficulty,false,0): return false
		if pulse_cooldown>0. or gun().ammo!=mag(gun()) or not is_equal_approx(augments.fire_rate(),1.4): return false
		gun().ammo-=1
		reload_weapon()
		if augments.fire_rate()!=1.: return false
		advance_reload(reload_total+.1)
		for id in range(24,27):
			for tier in 4:
				if not apply_card(id,tier): return false
		return levels.max()==0

func _initialize(): root.add_child(Sample.new())
