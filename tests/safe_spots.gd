extends SceneTree

# Diagnostic scanner for jumpable cheese ledges and narrow nav-unreachable pockets
# (e.g. hedges near ammo boxes, gaps behind perk sheds). Intended as a verification
# tool for Codex when updating Nuketown colliders & assets.
# Run with:
#   godot --headless --path Nachtschicht --script ../tests/safe_spots.gd -- --verify
class Sample:
	extends "res://game.gd"

	const PLAYER_R=0.33
	const PLAYER_H=1.84
	const MELEE_HORIZ=1.35
	const MELEE_VERT=0.90

	func verify():
		location=1 # Nuketown
		start(104)
		await get_tree().physics_frame
		# Open all doors so navigation reflects a fully opened map.
		for st in yard.stations.duplicate():
			if st.kind=="door": yard.unlock(st)
		yard.repath(9)
		await get_tree().physics_frame
		var space=get_world_3d().direct_space_state
		var reachable_nav=_flood_nav(yard.center(9))
		print("Safe-Spot Scan (Nuketown): reachable nav cells = ",reachable_nav.size())
		var ledges=_scan_ledges(space,reachable_nav)
		var pockets=_scan_pockets(space,reachable_nav)
		print("=== ELEVATED JUMPABLE SAFE-SPOTS (player can stand above zombie reach): ",ledges.size()," ===")
		for item in ledges:
			print("  [LEDGE] sector=%s  pos=(%.2f, %.2f, %.2f)  top_y=%.2f  ground_y=%.2f  nav_d=%.2f m  size=(%.2f,%.2f,%.2f)"%[
				item.sector,item.pos.x,item.pos.y,item.pos.z,item.top_y,item.ground_y,item.nav_d,item.size.x,item.size.y,item.size.z])
		print("=== NARROW GROUND POCKETS (player fits, zombies nav-blocked >= 0.95 m): %d ==="%pockets.size())
		for item in pockets:
			print("  [POCKET] sector=%s  pos=(%.2f, %.2f, %.2f)  nearest_zombie_nav=%.2f m  count=%d"%[
				item.sector,item.pos.x,item.pos.y,item.pos.z,item.nav_d,item.count])
		print("SUMMARY: ledges=%d  pockets=%d"%[ledges.size(),pockets.size()])
		if OS.get_cmdline_user_args().has("--strict") and (not ledges.is_empty() or not pockets.is_empty()):
			return fail("safe spots remain: %d ledges, %d pockets"%[ledges.size(),pockets.size()])
		print("PASS SAFE-SPOT DIAGNOSTIC COMPLETE")
		get_tree().quit()

	func _flood_nav(origin:Vector3) -> Dictionary:
		var grid=yard.lanes.grid
		var start_c=yard.lanes.cell(origin)
		var seen={}
		var q=[start_c]
		seen[start_c]=true
		while not q.is_empty():
			var c=q.pop_back()
			for dx in [-1,0,1]:
				for dz in [-1,0,1]:
					if dx==0 and dz==0: continue
					var n=c+Vector2i(dx,dz)
					if seen.has(n) or not grid.is_in_boundsv(n) or grid.is_point_solid(n): continue
					seen[n]=true
					q.append(n)
		return seen

	func _nearest_nav_dist(p:Vector3,reachable_nav:Dictionary) -> float:
		var c0=yard.lanes.cell(p)
		var best=999.0
		for dx in range(-8,9):
			for dz in range(-8,9):
				var c=c0+Vector2i(dx,dz)
				if not reachable_nav.has(c): continue
				var wp=yard.lanes.center(c)
				wp.y=yard.ground(wp)
				var d2=Vector2(p.x-wp.x,p.z-wp.z).length()
				if d2<best: best=d2
		return best

	func _capsule_clear(space:PhysicsDirectSpaceState3D,foot:Vector3) -> bool:
		var q=PhysicsShapeQueryParameters3D.new()
		var cap=CapsuleShape3D.new()
		cap.radius=PLAYER_R-0.02
		cap.height=PLAYER_H-0.04
		q.shape=cap
		q.transform=Transform3D(Basis.IDENTITY,foot+Vector3.UP*(PLAYER_H*0.5+0.03))
		q.collision_mask=1
		return space.intersect_shape(q,1).is_empty()

	func _scan_ledges(space:PhysicsDirectSpaceState3D,reachable_nav:Dictionary) -> Array:
		var found=[]
		for col in yard.solid_body.get_children():
			if not col is CollisionShape3D or not col.shape is BoxShape3D: continue
			if col.has_meta("deck") or col.has_meta("nav_skip"): continue
			var sz:Vector3=col.shape.size
			if sz.x<0.30 or sz.z<0.30 or sz.y<0.40: continue
			var xf:Transform3D=col.transform
			var top_y=xf.origin.y+sz.y*0.5
			var g_y=yard.ground(xf.origin)
			var rel_h=top_y-g_y
			# Ledges between 0.55m and 1.95m above floor can be climbed directly or via 2-step prop hop.
			if rel_h<0.55 or rel_h>1.95: continue
			var foot=Vector3(xf.origin.x,top_y,xf.origin.z)
			if not Geometry2D.is_point_in_polygon(Vector2(foot.x,foot.z),yard.boundary): continue
			if not _capsule_clear(space,foot): continue
			var nav_d=_nearest_nav_dist(foot,reachable_nav)
			# Unsafe if standing on top places feet > MELEE_VERT above ground OR horizontally out of zombie nav reach.
			if rel_h>MELEE_VERT or nav_d>MELEE_HORIZ:
				var r_id=yard.room(foot)
				var sname=yard.NAMES[r_id] if r_id>=0 and r_id<yard.NAMES.size() else str(r_id)
				found.append({"sector":sname,"pos":foot,"top_y":top_y,"ground_y":g_y,"nav_d":nav_d,"size":sz})
		found.sort_custom(func(a,b): return a.sector<b.sector if a.sector!=b.sector else a.pos.x<b.pos.x)
		return found

	func _scan_pockets(space:PhysicsDirectSpaceState3D,reachable_nav:Dictionary) -> Array:
		# Sample full Nuketown ground footprint (0.60m grid) to locate tight crevices
		# where the player capsule fits (R=0.33m) while zombie nav (R=0.43m) is blocked.
		var min_x=INF; var max_x=-INF; var min_z=INF; var max_z=-INF
		for pt2 in yard.boundary:
			min_x=minf(min_x,pt2.x); max_x=maxf(max_x,pt2.x)
			min_z=minf(min_z,pt2.y); max_z=maxf(max_z,pt2.y)
		var step=0.45
		var raw=[]
		var gx0=floori(min_x/step)
		var gx1=ceili(max_x/step)
		var gz0=floori(min_z/step)
		var gz1=ceili(max_z/step)
		for gx in range(gx0,gx1+1):
			for gz in range(gz0,gz1+1):
				var p=Vector3(gx*step,0.0,gz*step)
				if not Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),yard.boundary): continue
				p.y=yard.ground(p)
				if p.y>0.25: continue
				var c=yard.lanes.cell(p)
				if reachable_nav.has(c): continue
				if not _capsule_clear(space,p): continue
				var nav_d=_nearest_nav_dist(p,reachable_nav)
				if nav_d>=0.95 and nav_d<12.0:
					raw.append({"pos":p,"nav_d":nav_d})
		# Cluster nearby points within 2.6m so each crevice reports cleanly once.
		var clusters=[]
		for pt in raw:
			var merged=false
			for cl in clusters:
				if cl.pos.distance_to(pt.pos)<2.6:
					cl.count+=1
					if pt.nav_d>cl.nav_d:
						cl.nav_d=pt.nav_d
						cl.pos=pt.pos
					merged=true
					break
			if not merged:
				var r_id=yard.room(pt.pos)
				var sname=yard.NAMES[r_id] if r_id>=0 and r_id<yard.NAMES.size() else str(r_id)
				clusters.append({"sector":sname,"pos":pt.pos,"nav_d":pt.nav_d,"count":1})
		clusters.sort_custom(func(a,b): return a.nav_d>b.nav_d)
		return clusters

func _initialize():
	root.add_child(Sample.new())
