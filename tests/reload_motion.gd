extends SceneTree
# Sample both sides of the magazine visibility change independently of frame rate.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Rig=preload("res://reload_rig.gd")
var failures=0
var cases=0
var worst=0.
var largest_step=0.

func check(ok,reason):
	if ok: return
	failures+=1
	if failures<=6: printerr(reason)

func _initialize():
	run.call_deferred()

func sample(model,rig,t,empty,count=1):
	var seated=t>=rig.profile[1]
	rig.clip.set_feed(int(seated),seated or not empty)
	model.position=model.get_meta("hip")
	model.rotation=Vector3(.048,.222,-.084)
	rig.view(model,t,count==0)
	rig.pose(t,empty,count)
	rig.align_arms(model)
	var wrist=rig.hand.transform*rig.forearms[0].position
	check(wrist.is_finite() and rig.hand.basis.is_finite(),rig.style+" invalid wrist")
	var sleeve=model.basis*rig.hand.basis*rig.forearms[0].basis
	check(sleeve.z.y<0.,rig.style+" sleeve pointing up at "+str(t))
	return wrist

func run():
	for id in range(5,Rules.NAMES.size()):
		for under in [0,1,2]:
			var g=Rules.gun(id,{"underbarrel":under,"magazine":[0,3,2][under]})
			if g.style in ["pump","ksg","double_barrel","kar98"]: continue
			var model=Guns.model(root,g)[0]
			model.set_meta("hip",Guns.hip_position(g))
			var rig=Rig.new(model,g)
			for empty in [true,false]:
				var prev=sample(model,rig,0.,empty)
				for i in range(1,201):
					var wrist=sample(model,rig,i/200.,empty)
					var step=prev.distance_to(wrist)
					largest_step=maxf(largest_step,step)
					check(step<.075,"%s wrist step %.4f at %d"%[g.style,step,i])
					prev=wrist
				check(rig.hand.transform.is_equal_approx(rig.rest),g.style+" did not return")
				var a=sample(model,rig,.43499,empty)
				var b=sample(model,rig,.43501,empty)
				var jump=a.distance_to(b)
				if id==16 and under==0 and empty: print("M4 swap delta mm ",jump*1000.)
				worst=maxf(worst,jump)
				check(jump<.0005,g.style+" magazine switch jump "+str(jump))
				rig.reset()
				check(rig.clip.bodies[0].visible and not rig.clip.bodies[1].visible,g.style+" stale spare after cancel")
				check(rig.hand.transform.is_equal_approx(rig.rest),g.style+" hand after cancel")
				cases+=1
			rig.clip.set_feed(1,true)
			rig.pose(.36,true,0)
			check(rig.clip.transform.is_equal_approx(Transform3D.IDENTITY) and rig.clip.bodies[1].visible,g.style+" moved seated magazine")
			sample(model,rig,rig.profile[1],true,0)
			check(model.position.is_equal_approx(model.get_meta("hip")),g.style+" resumed out of hip pose")
			check(rig.hand.transform.is_equal_approx(rig.rest),g.style+" resumed at magazine")
			rig.reset()
			model.free()
	print("Reload motion cases ",cases," largest step (m) ",largest_step," max swap delta (mm) ",worst*1000.," failures ",failures)
	quit(1 if failures else 0)
