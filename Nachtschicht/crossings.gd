extends RefCounted

# A port is a physical doorway on one of the four walls, independent of room IDs.
const E=Vector3.RIGHT
const W=Vector3.LEFT
const N=Vector3.FORWARD
const S=Vector3.BACK
const UP=Vector3.UP
# Staggered terraces. The southern approaches wrap around the crypt and the docks.
const RIDGE=[Vector2(-87,-57),Vector2(-39,-78),Vector2(12,-57),Vector2(54,-76),
	Vector2(-55,-11),Vector2(9,-10),Vector2(58,-26),Vector2(101,-35),
	Vector2(-34,29),Vector2(14,32),Vector2(64,27),Vector2(114,12),
	Vector2(-62,103),Vector2(-10,80),Vector2(51,110),Vector2(102,68)]
const PORT=[Vector2(-92,-36),Vector2(-47,-67),Vector2(-1,-82),Vector2(46,-64),
	Vector2(-49,6),Vector2(14,-18),Vector2(64,-21),Vector2(109,-9),
	Vector2(-32,50),Vector2(14,28),Vector2(55,41),Vector2(113,35),
	Vector2(-72,105),Vector2(-19,91),Vector2(40,119),Vector2(91,83)]
var POS=PORT
var courts=preload("res://courts.gd").new()
const LEVELS=[3.6,3.6,3.6,3.6,1.8,1.8,1.8,1.8,0.,0.,0.,0.,-2.4,-2.4,-2.4,-2.4]
# The final two numbers are the bend and the extra width at the widest point.
const ROUTES=[
	[0,1,E,W,2.,2.8],[1,2,E,W,-1.7,2.4],[2,3,E,W,-1.7,3.],
	[0,4,S,W,0.,1.5],[1,4,S,N,1.8,2.8],[2,5,S,N,1.6,2.4],[3,6,S,N,-1.5,2.2],[3,7,E,N,0.,2.],
	[4,5,E,W,.2,2.9],[5,6,E,W,2.4,2.],[6,7,E,W,.3,2.5],
	[4,8,S,N,1.2,3.2],[5,9,S,N,0.,2.2],[6,10,S,N,-1.3,2.8],[7,11,S,N,-6.2,4.7],
	[8,9,E,W,.8,4.6],[9,10,E,W,-.55,3.8],[10,11,E,W,-1.2,3.8],
	[8,12,S,N,1.5,3.1],[9,13,S,N,-.9,2.4],[10,14,S,N,1.3,2.6],[11,15,S,N,-1.4,2.2],
	[12,13,E,W,-4.,3.2],[13,14,E,W,-4.8,5.1],[14,15,E,S,0.,3.2]]
const FORKS=[Vector2i(8,9),Vector2i(7,11),Vector2i(9,10),Vector2i(13,14)]
var LINKS=[]
var ports=[]
var spans={}
var bridge_mat
var winter=false

func connect_rooms():
	# The ridge detours west of the pine grove. The dock loop turns into the dry dock.
	for route in ROUTES:
		if winter and route[0]==0 and route[1]==4: LINKS.append([0,8,S,W,0.,4.7])
		elif not winter and route[0]==10 and route[1]==14: LINKS.append([10,15,S,W,0.,3.1])
		else: LINKS.append(route)
	for i in POS.size(): ports.append({})
	for link in LINKS:
		var a=link[0]
		var b=link[1]
		ports[a][link[2]]=b
		ports[b][link[3]]=a

func center(i):
	return Vector3(POS[i].x,LEVELS[i] if winter else 0.,POS[i].y)

func mouth(i,axis):
	return center(i)+axis*courts.radius(i,axis)

func build(y):
	winter=y.winter
	POS=RIDGE if winter else PORT
	connect_rooms()
	y.box(y,Vector3(14,-10.25 if winter else -3.48,21),Vector3(380,.45,380),"9dafc8" if winter else "123a48")
	courts.build(y)
	for link in LINKS:
		var a=link[0]
		var b=link[1]
		y.wall(a,b,link[2])
		# A paid gate sits at the first mouth only. The opposite arch stays open.
		y.wall(b,a,link[3],true)
		make_span(y,link)
	if winter: valley(y)

# Plant only below and clear of all courts, rails and overlooks.
func valley(y):
	var random=RandomNumberGenerator.new()
	random.seed=70989
	for i in 350:
		var q=Vector2(random.randf_range(-109.,139.),random.randf_range(-105.,138.))
		var clear=true
		for c in POS:
			if q.distance_squared_to(c)<465.:
				clear=false
				break
		if not clear: continue
		for data in spans.values():
			if data.bounds.grow(4.5).has_point(q):
				clear=false
				break
		if clear:
			y.pine(Vector3(q.x,-10.04,q.y),random.randf_range(11.,19.))

func anchor(p):
	var q=Vector2(p.x,p.z)
	for i in courts.outlines.size():
		if courts.bounds[i].has_point(q) and Geometry2D.is_point_in_polygon(q,courts.outlines[i]): return i
	return -1

func nearest(p):
	var best=INF
	var found=0
	for i in POS.size():
		var d=POS[i].distance_squared_to(Vector2(p.x,p.z))
		if d<best:
			best=d
			found=i
	return found

func on_span(p):
	# Signed distance to each cross-section also gives an accurate elevation
	# along the ramps, including their inner and outer bends.
	var q=Vector2(p.x,p.z)
	for data in spans.values():
		if not data.bounds.has_point(q): continue
		for i in range(1,data.points.size()):
			var r0=data.normals[i-1]
			var r1=data.normals[i]
			var d0=(q-data.points[i-1]).dot(r0)
			var d1=(q-data.points[i]).dot(r1)
			if d0<-.025 or d1>.025: continue
			var k=clampf(d0/maxf(.001,d0-d1),0.,1.)
			var dist=q.distance_to(data.points[i-1].lerp(data.points[i],k))
			if dist>lerpf(data.width[i-1],data.width[i],k)+.25: continue
			return Vector3(data.key.x,data.key.y,(i-1+k)/(data.points.size()-1))
	return Vector3(-1,-1,0)

func room(p,gates):
	var id=anchor(p)
	if id>=0: return id
	var s=on_span(p)
	if s.x<0: return nearest(p)
	if gates.has(Vector2i(int(s.x),int(s.y))): return int(s.y)
	return int(s.x if s.z<.5 else s.y)

func ground(p):
	if not winter: return 0.
	var id=anchor(p)
	if id>=0: return LEVELS[id]
	var s=on_span(p)
	return LEVELS[nearest(p)] if s.x<0 else lerpf(LEVELS[int(s.x)],LEVELS[int(s.y)],s.z)

func make_span(y,link):
	var a=link[0]
	var b=link[1]
	var key=Vector2i(a,b)
	var out=link[2]
	var into=-link[3]
	var start=mouth(a,out)
	var end=mouth(b,-into)
	var lateral=out.cross(UP)
	var delta=end-start
	var bend=link[4]
	var count=28 if delta.length()>62 else (16 if delta.length()>24 else 12)
	var data={"key":key,"points":[],"normals":[],"width":[],"bounds":Rect2(Vector2(start.x,start.z),Vector2.ZERO)}
	var floor_mesh=SurfaceTool.new()
	floor_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	if bridge_mat==null:
		bridge_mat=y.material(y.PAVE if winter else "455259").duplicate()
		bridge_mat.set_shader_parameter("bridge",true)
	floor_mesh.set_material(bridge_mat)
	var prev=[]
	for step in count+1:
		var t=float(step)/count
		var m=sin(PI*t)
		var q=start.lerp(end,t)
		var forward=out
		if out==into:
			# Widen across the driving axis, not the tangent. The deck stays
			# planar through each bend and has no collision ridges.
			var drift=delta.dot(lateral)
			q+=lateral*((smoothstep(.0,1.,t)-t)*drift+bend*m*m)
		else:
			var corner=start+out*delta.dot(out)
			q=start.bezier_interpolate(start.lerp(corner,.68),end.lerp(corner,.68),end,t)
			forward=out.lerp(into,t).normalized()
		q.y=lerpf(start.y,end.y,t)
		var wing=forward.cross(UP)
		var width=2.34+link[5]*m*m
		var ends=[q-wing*width,q+wing*width]
		data.points.append(Vector2(q.x,q.z))
		data.normals.append(Vector2(forward.x,forward.z))
		data.width.append(width)
		for edge in ends: data.bounds=data.bounds.expand(Vector2(edge.x,edge.z))
		if step>0:
			deck(y,floor_mesh,prev,ends,step,count,delta.length())
			for side in 2: parapet(y,prev[side],ends[side],step)
		if step==count/2 and key in FORKS:
			if winter:
				y.island(q,1.43 if a==8 else 1.19,0 if a==8 else (1 if a==9 else 3))
			else:
				var tank=CollisionShape3D.new()
				tank.shape=CylinderShape3D.new()
				tank.shape.radius=1.06
				tank.shape.height=2.24
				tank.position=q+UP*1.04
				y.solid_body.add_child(tank)
				y.pipe(q-UP*.15,q+UP*2.15,1.04,y.STEEL)
				for h in [.22,1.62,2.13]:
					y.pipe(q+UP*h,q+UP*(h+.16),1.11,y.RUST)
				y.pipe(q+UP*1.85,q+UP*1.95,1.06,y.LAMP)
				y.pipe(q+UP*2.15,q+UP*2.61,.62,y.DARK)
		prev=ends
	data.bounds=data.bounds.grow(.5)
	spans[key]=data
	var mesh=MeshInstance3D.new()
	floor_mesh.generate_normals()
	mesh.mesh=floor_mesh.commit()
	y.add_child(mesh)

func deck(y,surface,lo,hi,step,count,distance):
	var points=PackedVector3Array([lo[0],lo[1],hi[1],hi[0]])
	for i in 4: points.append(points[i]-UP*.46)
	for face in [[0,1,2,3],[7,6,5,4],[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]]:
		for idx in [0,2,1,0,3,2]:
			var corner=face[idx]%4
			var pair=lo if corner<2 else hi
			var lateral=pair[0].distance_to(pair[1])*(.5 if corner in [1,2] else -.5)
			var progress=(step-1 if corner<2 else step)/float(count)
			surface.set_uv(Vector2(lateral,progress*distance))
			surface.add_vertex(points[face[idx]])
	var floor_col=CollisionShape3D.new()
	floor_col.position=(lo[0]+hi[1])*.5
	for i in points.size(): points[i]-=floor_col.position
	var shape=ConvexPolygonShape3D.new()
	shape.points=points
	floor_col.shape=shape
	floor_col.set_meta("deck",true)
	y.solid_body.add_child(floor_col)

func parapet(y,a,b,step):
	var along=b-a
	along.y=0
	var axis=along.normalized()
	var frame=Basis(axis,UP,axis.cross(UP))
	var p=(a+b)*.5
	var length=along.length()+.085
	y.guard_edge(p,frame,length,.38)
	y.angled(p+UP*.41,Vector3(length,1.21,.38),y.STONE if winter else y.STEEL,frame,true)
	y.angled(p+UP*1.04,Vector3(length+.015,.13,.48),y.TRIM if winter else y.RUST,frame)
	y.angled(p+UP*1.122,Vector3(length,.054,.462),y.ICE if winter else "bf933e",frame)
	if step%4==2:
		y.pipe(Vector3(p.x,-10.32 if winter else -3.52,p.z),p+UP*1.32,.326,y.SHALE if winter else y.DARK)
		if winter: y.beacon(p+UP*1.32)
		else:
			y.pipe(p+UP*1.32,p+UP*1.46,.234,y.LAMP)
			y.pipe(p+UP*1.46,p+UP*1.53,.262,y.DARK)
		if step==6: y.light(p+UP*1.86,"ffab59" if winter else "77ceff",1.3,5.)
