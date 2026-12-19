extends RefCounted

# A single horizontal grid suffices because the terraces never overlap.
# Obstacles are rasterised from the level's actual collision shapes.
const CELL=0.375
const RADIUS=0.43
var grid=AStarGrid2D.new()
var blockers={}
var version=0

func cell(p):
	return Vector2i(roundi(p.x/CELL),roundi(p.z/CELL))

func center(c):
	return Vector3(c.x*CELL,0,c.y*CELL)

func build(yard):
	grid.region=Rect2i(-320,-288,704,688)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for col in yard.solid_body.get_children():
		if col.has_meta("deck"): continue
		var size
		var frame=col.transform
		if col.shape is ConvexPolygonShape3D:
			var bounds=AABB(col.shape.points[0],Vector3.ZERO)
			for v in col.shape.points: bounds=bounds.expand(v)
			if bounds.size.x>1: continue
			size=bounds.size
			frame.origin+=bounds.get_center()
		elif col.shape is CylinderShape3D:
			size=Vector3(col.shape.radius*2,col.shape.height,col.shape.radius*2)
		elif col.shape is BoxShape3D:
			size=col.shape.size
			# The harbor lintels have colliders above the walkable opening.
			if size.y<.5 or (not yard.winter and frame.origin.y-size.y*.5>2.6): continue
		else: continue
		paint(frame,size,col.shape is CylinderShape3D)
	for gate in yard.gates.values():
		var col=gate.node.get_child(1)
		blockers[gate.pair[0]*16+gate.pair[1]]=paint(gate.node.transform*col.transform,col.shape.size,false,true)

func paint(frame,size,round_shape,temporary=false):
	var half=size*0.5
	var rect=frame*AABB(-half,size)
	var start=cell(rect.position-Vector3.ONE*0.54)
	var end=cell(rect.end+Vector3.ONE*0.54)
	var inv=frame.affine_inverse()
	var touched=[]
	for x in range(start.x,end.x+1):
		for z in range(start.y,end.y+1):
			var c=Vector2i(x,z)
			var p=inv*center(c)
			var off=Vector2(absf(p.x),absf(p.z))
			var dist=off.length()-half.x if round_shape else (off-Vector2(half.x,half.z)).max(Vector2.ZERO).length()
			if dist<RADIUS and not grid.is_point_solid(c):
				grid.set_point_solid(c)
				if temporary: touched.append(c)
	return touched

func open_gate(pair):
	var key=pair[0]*16+pair[1]
	for c in blockers[key]: grid.set_point_solid(c,false)
	blockers.erase(key)
	version+=1

func free_cell(p):
	var origin=cell(p)
	if grid.is_in_boundsv(origin) and not grid.is_point_solid(origin): return origin
	for r in range(1,6):
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				var c=origin+Vector2i(x,y)
				if grid.is_in_boundsv(c) and not grid.is_point_solid(c): return c
	return origin

func clear_path(a,b):
	var d=Vector2(b.x-a.x,b.z-a.z)
	var count=ceili(d.length()/0.115)
	for k in range(1,count+1):
		if grid.is_point_solid(cell(a.lerp(b,k/float(count)))): return false
	return true

func target(z,loc,dest,dt):
	var goal=free_cell(dest)
	var start=free_cell(loc)
	if start.distance_squared_to(goal)<900 and clear_path(loc,dest): return dest
	z.path_time=z.get("path_time",0.0)-dt
	if z.path_time<=0 or z.get("revision",-1)!=version or z.get("waypoint",loc).distance_squared_to(loc)<0.14:
		# Follow the saved corridor until a turn, a gate change or a moving
		# target warrants another long search across the terraces.
		var path=z.get("corridor",PackedVector2Array())
		var cursor=z.get("cursor",0)
		var fresh=path.is_empty() or z.get("revision",-1)!=version
		if not fresh:
			fresh=Vector2(goal).distance_squared_to(path[-1])>196 or cursor>=path.size()-2
		if not fresh:
			while cursor+1<path.size() and Vector2(start).distance_squared_to(path[cursor+1])<=Vector2(start).distance_squared_to(path[cursor]):
				cursor+=1
			fresh=Vector2(start).distance_squared_to(path[cursor])>16
		if fresh:
			path=grid.get_point_path(start,goal)
			cursor=0
			z.corridor=path
		z.cursor=cursor
		z.path_time=.38
		z.revision=version
		z.waypoint=loc
		if path.size()==1: z.waypoint=dest
		elif path.size()>1:
			var k=mini(cursor+18,path.size()-1)
			while k>cursor+1 and not clear_path(loc,center(path[k])): k-=1
			z.waypoint=center(path[k])
	z.waypoint.y=loc.y
	return z.waypoint

func slide(loc,next):
	if not grid.is_point_solid(cell(next)): return next
	var along_x=Vector3(next.x,loc.y,loc.z)
	var along_z=Vector3(loc.x,loc.y,next.z)
	if not grid.is_point_solid(cell(along_x)) and along_x.x!=loc.x: return along_x
	if not grid.is_point_solid(cell(along_z)): return along_z
	return loc
