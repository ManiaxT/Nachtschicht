extends SceneTree
# Test a pursuit with competing routes, then inspect silhouettes at night.
class Sample:
	extends "res://game.gd"
	func check_traffic():
		var lanes=preload("res://routes.gd").new()
		var grid=lanes.grid
		grid.region=Rect2i(-15,-10,31,21)
		grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.update()
		for y in range(-10,11):
			if abs(y)!=4: grid.set_point_solid(Vector2i(0,y))
		var a=Vector2i(-12,0)
		var b=Vector2i(12,0)
		var gap=Vector2i(0,4)
		if not gap in grid.get_id_path(a,b): gap=-gap
		var crowd=[]
		for i in 4:
			var actor=Node3D.new()
			actor.position=lanes.center(gap)
			crowd.append({"node":actor,"rising":0.,"hp":1.})
		lanes.update_traffic(crowd,1.)
		for z in crowd: z.node.free()
		if not -gap in grid.get_id_path(a,b): return false
		grid.set_point_solid(-gap)
		if not gap in grid.get_id_path(a,b): return false
		lanes.update_traffic([],1.)
		return grid.get_point_weight_scale(gap)==1.

	func verify():
		if not check_traffic(): return fail("traffic at chokepoint")
		print("PASS alternate route, single exit and cleared traffic")
		for map in 3:
			location=map
			start(654 if map==1 else 752)
			await get_tree().physics_frame
			view_model.hide()
			hud.hide()
			yard.apply_time_of_day(3)
			var spot=yard.center(9)
			if DisplayServer.get_name()!="headless":
				cam.global_position=spot+Vector3(0,1.36,3.8)
				cam.look_at(spot+Vector3.UP*1.25)
				cam.fov=49.
				for group in [["Läufer","Rufer","Kletterer","Zünder","Brecher"],["Taucher","Lotsin","Echogeber"]]:
					for i in group.size():
						var x=(i-(group.size()-1)*.5)*(1. if group.size()==5 else 1.53)
						var z=Actor.zombie(yard,group[i],spot+Vector3.RIGHT*x,1.,i)
						z.node.rotation.y=PI+.12
						Actor.animate(z,.016,0.)
						enemies.append(z)
					await screenshot("silhouette%d_%d"%[map,group.size()],6)
					clear_zombies()
			for gate in yard.gates.values(): yard.unlock(gate)
			yard.repath(9)
			last_room=9
			body.position=spot
			spawn_list=[]
			yard.arrivals.next_warning=9999.
			var from=yard.at(1,33.,10.,yard.LEVEL) if town else yard.center(0)
			for i in 6:
				var p=from+Vector3(.32*(i%3-1),0,.38*(i/3))
				p.y=yard.ground(p)
				var enemy=Actor.zombie(yard,"Infizierter",p,1.,i)
				enemy.speed=3.
				enemies.append(enemy)
			safe=1000.
			var reached=0
			for tick in 5400:
				if enemies.is_empty(): break
				var prev={}
				for z in enemies: prev[z.node]=z.node.position
				world_step(1./60.)
				for z in enemies.duplicate():
					var delta=z.node.position-prev[z.node]
					if Vector2(delta.x,delta.z).length()>.24: return fail("teleport")
					if z.node.position.distance_to(spot)<1.9:
						reached+=1
						enemies.erase(z)
						z.node.free()
			print("Pursuit ",map," reached ",reached)
			if reached!=6: return fail("horde")
		get_tree().quit()
func _initialize():
	root.add_child(Sample.new())
