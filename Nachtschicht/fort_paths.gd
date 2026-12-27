extends RefCounted

# Each square metre can hold several decks. Connect adjacent squares only
# across a walkable slope. Dynamic gates disable cells, never entire floors.
var graph = AStar3D.new()
var columns = {}
var blocked = {}
var doors = {}
var revision = 0

func cell(p):
	return Vector2i(floori(p.x), floori(p.z))

func add_deck(rect, start_y, end_y):
	for z in range(rect.position.y,rect.end.y):
		var height = lerpf(start_y,end_y,(z+.5-rect.position.y)/rect.size.y)
		for x in range(rect.position.x,rect.end.x):
			var c = Vector2i(x,z)
			var id = graph.get_point_count()
			graph.add_point(id,Vector3(x+.5,height,z+.5))
			if not columns.has(c): columns[c]=[]
			columns[c].append(id)

func _obstacle(shape, ids):
	if shape.has_meta("deck"): return
	var xf = shape.global_transform
	var round_post = shape.shape is CylinderShape3D
	var half = Vector3.ZERO
	if round_post: half=Vector3(shape.shape.radius,shape.shape.height*.5,shape.shape.radius)
	elif shape.shape is BoxShape3D: half=shape.shape.size*.5
	else: return
	var span = xf.basis.x.abs()*half.x+xf.basis.y.abs()*half.y+xf.basis.z.abs()*half.z+Vector3.ONE*.4
	var lo=cell(xf.origin-span)
	var hi=cell(xf.origin+span)
	for x in range(lo.x,hi.x+1):
		for z in range(lo.y,hi.y+1):
			for id in columns.get(Vector2i(x,z),[]):
				var q = xf.affine_inverse()*graph.get_point_position(id)
				if q.y>=half.y-.06 or q.y+1.85<=-half.y: continue
				if round_post:
					if Vector2(q.x,q.z).length()>half.x+.37: continue
				elif absf(q.x)>half.x+.37 or absf(q.z)>half.z+.37: continue
				ids[id]=true

func build(yard):
	for col in yard.solid_body.get_children(): _obstacle(col,blocked)
	for id in blocked: graph.set_point_disabled(id)
	for c in columns:
		for id in columns[c]:
			if id in blocked: continue
			for axis in [Vector2i.RIGHT,Vector2i.DOWN]:
				for other in columns.get(c+axis,[]):
					if other not in blocked and absf(graph.get_point_position(id).y-graph.get_point_position(other).y)<.75:
						graph.connect_points(id,other)
	for gate in yard.gates.values():
		var ids={}
		for col in gate.node.get_children():
			if col is CollisionShape3D: _obstacle(col,ids)
		doors[Vector2i(gate.pair[0],gate.pair[1])]=ids
		for id in ids: graph.set_point_disabled(id)

func open_gate(pair):
	for id in doors[Vector2i(pair[0],pair[1])]:
		if id not in blocked: graph.set_point_disabled(id,false)
	revision+=1

func nearest(p, allow_blocked=false):
	var result=-1
	var delta=INF
	for id in columns.get(cell(p),[]):
		var dy=absf(p.y-graph.get_point_position(id).y)
		if dy<delta and (allow_blocked or not graph.is_point_disabled(id)):
			delta=dy
			result=id
	return result

func reachable(p):
	var id=nearest(p)
	if id>=0 and absf(graph.get_point_position(id).y-p.y)<1.9: return id
	return graph.get_closest_point(p)

func clear_path(a,b):
	var steps=maxi(1,ceili(a.distance_to(b)*3))
	var prev=nearest(a)
	if prev<0: return false
	for i in range(1,steps+1):
		var q=a.lerp(b,float(i)/steps)
		var id=nearest(q)
		if id<0 or absf(graph.get_point_position(id).y-q.y)>.85: return false
		if id!=prev and not graph.are_points_connected(prev,id):
			var p=graph.get_point_position(prev)
			var n=graph.get_point_position(id)
			if absf(p.y-n.y)>.75 or nearest(Vector3(p.x,p.y,n.z))<0 or nearest(Vector3(n.x,n.y,p.z))<0: return false
		prev=id
	return true

func target(z,loc,dest,dt):
	z.route_time=z.get("route_time",0.)-dt
	if z.route_time<=0 or z.get("revision",-1)!=revision or loc.distance_squared_to(z.next_turn)<.20:
		z.route_time=.35
		z.revision=revision
		z.next_turn=dest
		if loc.distance_squared_to(dest)>64 or not clear_path(loc,dest):
			var path=graph.get_point_path(reachable(loc),reachable(dest))
			if path.size()>1:
				var k=mini(7,path.size()-1)
				while k>1 and not clear_path(loc,path[k]): k-=1
				z.next_turn=path[k]
	return z.next_turn

func slide(loc,next):
	for q in [next,Vector3(next.x,loc.y,loc.z),Vector3(loc.x,loc.y,next.z)]:
		var id=nearest(q)
		if id>=0 and absf(graph.get_point_position(id).y-loc.y)<.8:
			q.y=graph.get_point_position(id).y
			return q
	return loc

func update_traffic(_enemies,_dt):
	pass
