extends SceneTree
# Run with Godot --headless --path Nachtschicht --script ../tests/frost_v2.gd -- --verify
class Test:
	extends "res://game.gd"
	var failures=0
	func check(ok,reason):
		if not ok:
			printerr("FAIL ",reason)
			failures+=1

	func walk(points):
		body.position=points[0]+Vector3.UP*.025
		var distance=0.
		for dest in points.slice(1):
			for i in 850:
				var dir=dest-body.position
				dir.y=0
				if dir.length()<.13: break
				var prev=body.position
				body.velocity=dir.normalized()*6-Vector3.UP*2
				body.move_and_slide()
				distance+=prev.distance_to(body.position)
			if dest.distance_to(body.position)>.35:
				for j in body.get_slide_collision_count():
					var col=body.get_slide_collision(j)
					var sh=col.get_collider_shape()
					print("HIT ",sh.global_position," ",sh.shape," ",col.get_normal())
				check(false,"stopped at %s heading for %s"%[body.position,dest])
				return
		print("PASS walk ",points[1]," distance ",roundi(distance),"m, sprint ~",snappedf(distance/(WALK_SPEED*SPRINT_FACTOR),.1),"s")

	func pursue(a,b):
		var loc=a
		var state_cache={}
		for i in 1300:
			if loc.distance_to(b)<.9: return
			var way=yard.lanes.target(state_cache,loc,b,1./30.)
			way.y=loc.y
			loc=yard.walk_surface(loc,loc.move_toward(way,.12))
		check(false,"no pursuit from %s to %s, stopped at %s"%[a,b,loc])

	func check_area():
		var graph=yard.lanes.graph
		var queue=[yard.lanes.reachable(yard.center(9))]
		var seen={}
		seen[queue[0]]=true
		var i=0
		while i<queue.size():
			var id=queue[i]
			for n in graph.get_point_connections(id):
				if n not in seen and not graph.is_point_disabled(n):
					seen[n]=true
					queue.append(n)
			i+=1
		print("Reachable square metres across all decks: ",seen.size())
		check(seen.size()>=5500 and seen.size()<=6800,"fortress area")

	func verify():
		location=3
		menu()
		coop.lobby()
		check(location==0 and coop.options[0]==0,"coop fallback")
		coop.leave()
		check(location==3 and yard is Fortress,"restore solo map")
		start(9214)
		await get_tree().physics_frame
		check(key_id()=="frost-v2-1","separate records")
		check(yard.start_room()==15 and last_room==15 and body.position.z>45.0,"bridge start spawn")
		check(yard.power==false and yard.gates.size()==2 and yard.gates.has(Vector2i(15,14)) and yard.gates.has(Vector2i(9,2)),"initial gates")
		check(yard.opened==[15],"only bridge sector open before buying Burgtor")
		var hub=Vector3(2.5,0,10)
		var upper=Vector3(0,5,-21)
		var outer_gate=yard.gates[Vector2i(15,14)]
		var gate=yard.gates[Vector2i(9,2)]
		var below=Vector3(0,-4,-11)
		check(not yard.lanes.clear_path(below,Vector3(0,1.5,-11)),"overlap")
		check(not yard.lanes.clear_path(Vector3(0,0,29),Vector3(0,0,24)),"closed outer gate")
		check(not yard.lanes.clear_path(Vector3(0,0,-6),Vector3(0,.5,-9)),"closed inner gate")
		# Check all starting bridge/outpost hatches & outer gate reachability BEFORE unlocking the castle.
		var bridge_hatches=yard.arrivals.hatches.filter(func(h): return h.room==15)
		check(bridge_hatches.size()>=5,"bridge start hatches")
		for h in bridge_hatches:
			check(yard.lanes.clear_path(h.p,h.exit),"bridge hatch %s"%h.p)
			pursue(h.p,yard.start_spawn())
		# Verify Burgtor is reachable from the bridge side and buy it open for 750.
		body.position=Vector3(0,0.06,28.5)
		cam.position=Vector3.UP*1.63
		cam.look_at(outer_gate.p+Vector3.UP*1.5)
		last_room=yard.room(body.position)
		find_station()
		check(interact==outer_gate,"reachable outer Burgtor from bridge")
		money=750
		interact=outer_gate
		use()
		check(not yard.gates.has(Vector2i(15,14)) and yard.gates.size()==1 and money==0,"outer gate purchase")
		await get_tree().create_timer(.6).timeout
		await get_tree().physics_frame
		check(9 in yard.opened and 14 in yard.opened and 15 in yard.opened,"castle unlocked after Burgtor")
		# Walk from the fortified south outpost around cover (truck at x=8.4, z=53.8) and across the widened bridge into the Burghof.
		walk([Vector3(0,0,48),Vector3(-7.5,0,50),Vector3(0,0,58.5),Vector3(11.5,0,58.5),Vector3(11.5,0,48),Vector3(0,0,46),Vector3(0,0,27),hub])
		for h in yard.arrivals.hatches:
			check(yard.lanes.clear_path(h.p,h.exit),"hatch %s"%h.p)
			pursue(h.p,hub)
		for p in yard.SPOTS:
			var grid=yard.lanes.graph
			var start_pt=grid.get_point_position(yard.lanes.reachable(p))
			pursue(start_pt,hub)
			pursue(hub,start_pt)
		walk([hub,Vector3(-3,0,11),Vector3(-21,0,11),Vector3(-21,0,-7),Vector3(-21,5,-20),upper])
		walk([hub,Vector3(4,0,2.77),Vector3(21,0,2.77),Vector3(21,0,-7),Vector3(21,5,-20),Vector3(23,5,-20),Vector3(23,5,-23),Vector3(23,5,-20),Vector3(14,5,-21),upper])
		walk([hub,Vector3(4,0,3),Vector3(14,0,3),Vector3(14,-4,-11),Vector3(-14,-4,-11),Vector3(-14,0,2),Vector3(-20,0,2),Vector3(-20,0,-3),Vector3(-20,0,10),hub])
		walk([Vector3(7,-4,-11),Vector3(7,-4,-18),Vector3(7,5,-33)])
		walk([Vector3(-22,0,10),Vector3(-22,5,24),Vector3(22,5,24),Vector3(22,0,10)])
		walk([Vector3(-29,5,-20),Vector3(-29,5,24),Vector3(29,5,24),Vector3(29,5,-20)])
		walk([hub,Vector3(0,0,48)])
		walk([Vector3(21,0,7),Vector3(22.67,0,10),Vector3(22.67,5,24),Vector3(29,5,24),Vector3(29,5,-4),Vector3(34,5,-4),Vector3(29,5,-4),Vector3(29,5,-20),Vector3(23,5,-20)])
		# Through the nave, both pairs of doors, barracks and second court.
		walk([upper,Vector3(0,5,-21),Vector3(0,5,-50),Vector3(0,5,-57.5),Vector3(21,5,-57.5),Vector3(21,5,-42.5),Vector3(0,5,-42.5),Vector3(0,5,-32)])
		walk([Vector3(-21,5,-25),Vector3(-21,5,-37),Vector3(-20.5,5,-45),Vector3(-23,5,-46),Vector3(-23,5,-53),Vector3(-19,5,-53),Vector3(-19,5,-57.5),Vector3(0,5,-57.5),Vector3(0,5,-42.5),Vector3(-19,5,-42.5)])
		walk([Vector3(14,-4,-11),Vector3(7,-4,-11),Vector3(7,-4,6),Vector3(-7,-4,6),Vector3(-7,-4,-11),Vector3(-14,-4,-11)])
		walk([Vector3(-31,5,0),Vector3(-42,5,0),Vector3(-42,5,-4),Vector3(-40,5,-4),Vector3(-40,5,-15),Vector3(-43,5,-15),Vector3(-43,5,-19)])
		walk([Vector3(32,5,-6),Vector3(33,5,-3),Vector3(46,5,-3),Vector3(46,5,-8),Vector3(42,5,-8),Vector3(42,5,-10),Vector3(32,5,-10)])
		for loc in [Vector3(-42,5,-14),Vector3(43,5,-9),Vector3(0,5,-49),Vector3(-23,5,-37),Vector3(21,5,-43),Vector3(6,-4,5),Vector3(0,0,48)]:
			pursue(hub,loc)
			pursue(loc,hub)
		for st in yard.stations:
			if st==outer_gate: continue
			var found=false
			for i in 16:
				var q=st.p+Vector3(sin(i*PI/8),0,cos(i*PI/8))*1.78
				if yard.lanes.nearest(q)<0 or absf(yard.ground(q)-q.y)>.2: continue
				body.position=q
				cam.position=Vector3.UP*1.63
				cam.look_at(st.p+Vector3.UP*1.36)
				last_room=yard.room(q)
				find_station()
				if interact==st:
					found=true
					break
			check(found,"unreachable %s at %s"%[st.kind,st.p])
		money=1200
		interact=gate
		use()
		check(yard.gates.is_empty() and money==0,"inner gate purchase")
		await get_tree().create_timer(.6).timeout
		await get_tree().physics_frame
		walk([Vector3(0,0,-4),Vector3(0,5,-21),Vector3(0,5,-32)])
		pursue(upper,hub)
		check_area()
		body.position=Vector3(0,5.02,-50)
		last_room=yard.room(body.position)
		yard.repath(last_room)
		wave=9
		next_wave()
		for i in 150: step(1./60)
		check(wave==10 and enemies.any(func(z): return z.boss and yard.ARENA.has_point(Vector2(z.node.position.x,z.node.position.z))),"boss in great hall")
		start(9214)
		activate_power(yard.stations.filter(func(s):return s.kind=="power")[0])
		check(yard.power and not yard.gates.has(Vector2i(9,2)) and yard.gates.has(Vector2i(15,14)),"power bypass keeps Burgtor closed")
		max_hp=10000
		hp=max_hp
		for i in 480: step(1./60)
		check(state=="fight" and enemies.size()>0 and wave==1,"first wave on bridge")
		check(enemies.all(func(z): return yard.room(z.node.position)==15),"wave 1 enemies stay in bridge start sector")
		location=0
		start(9214)
		check(key_id()=="frost-1-1" and yard.opened.size()==5,"legacy Frostwacht")
		print("Failures: ",failures)
		get_tree().quit(1 if failures else 0)
func _initialize(): root.add_child(Test.new())
