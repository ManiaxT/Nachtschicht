extends SceneTree

# Use the actual damage, forge, solo rewards and local co-op payout paths.
class Sample:
	extends "res://game.gd"

	func verify():
		location=1
		start(104)
		for d in 3:
			difficulty=d
			safe=0.
			hp=100.
			hurt_target(coop.me,22.)
			var hit=100.-hp
			if ceili(100./hit)!=[6,5,4][d]: return fail("melee difficulty")
			var wallet=money
			kill_reward(-1,false,"Infizierter",false)
			var points=money-wallet
			if points!=[125,100,100][d]: return fail("base reward")
			wallet=money
			levels[16]=2
			kill_reward(-1,false,"Taucher",true)
			if money-wallet!=points+420: return fail("boss + Hafenlohn")
			wallet=money
			coop.pay(["reward",1,coop.me,[],-1,true,"Taucher",true,0,Vector3.ZERO,false])
			if money-wallet!=points+445: return fail("coop boss + headshot")
			levels[16]=0
			var income=0
			for n in range(1,11):
				income+=R.wave(n,d,104).queue.size()*points
			print("Difficulty ",d," damage=",hit," base income through wave 10=",income)
			if d<2 and absf(income/34000.-1.)>.02: return fail("early income")
		for seed_value in 8:
			var prev=0.
			for n in range(1,1001):
				var scale=R.health_scale(n,seed_value)
				var original=(1.+.11*(n-1)+.0065*pow(maxf(0,n-8),2))*R.buff_factor(R.buff_ranks(n,seed_value),R.TOUGH)
				if n<=25 and not is_equal_approx(scale,original): return fail("early curve")
				if n>25 and scale>=original: return fail("late curve")
				if not is_finite(scale) or scale<=prev: return fail("health progression")
				prev=scale
				if seed_value==0 and n in [25,40,80,100]:
					print("Wave ",n," HP ",original*120.," -> ",scale*120.)
		var dps=[]
		for id in R.NAMES.size():
			var w=R.gun(id)
			var burst=R.damage(w,0)*w.pellets/R.shot_delay(w,0)
			var cycle=R.damage(w,0)*w.pellets*w.mag/(R.shot_delay(w,0)*w.mag+w.reload)
			if burst<=0 or cycle<=0 or cycle>=burst: return fail("weapon damage")
			if dps.size()==w.group: dps.append([])
			dps[w.group].append(burst)
			if not R.forge(w,0) or R.damage(w,0)*w.pellets/R.shot_delay(w,0)<=burst:
				return fail("first forge")
		for i in 6:
			# Within standard classes, keep perfect-hit burst DPS within 20%.
			if dps[i].max()/dps[i].min()>1.20: return fail(R.CLASS_NAMES[i])
		print("PASS balance: difficulties, rewards, 8000 health steps, 32 weapons")
		get_tree().quit()

func _initialize(): root.add_child(Sample.new())
