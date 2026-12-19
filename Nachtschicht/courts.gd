extends RefCounted

# Survey distances from each landmark, clockwise from north. Recesses,
# projecting bastions and the long sides of the docks have independent depths.
const PROFILES=[
	[14,12,11,14,16,13,17,18], [17,13,11,12,16,14,12,13],
	[11,16,18,12,11,17,15,12], [15,16,15,14,13,14,15,16],
	[13,19,12,11,16,14,12,15], [12,14,16,18,12,12,14,13],
	[11,15,17,12,14,11,14,17], [12,12,18,18,15,11,11,14],
	[11,16,14,13,14,19,17,14], [13,15,16,12,15,17,12,11],
	[16,13,13,17,11,13,13,17], [14,19,16,14,12,13,11,13],
	[16,13,11,12,14,19,13,14], [12,14,17,12,12,13,16,12],
	[11,13,12,17,16,17,12,11], [14,15,15,11,12,15,15,16]]
const UP=Vector3.UP
const AXES=[Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT]
var outlines=[]
var bounds=[]
var mounts=[]
var winter=false

# Paired offsets for the bulky cover. Leave through traffic and hatch
# approaches free, with different short and long loops around each landmark.
const COVER=[
	Vector2(7.5,4.2),Vector2(5.5,5.5),Vector2(4.8,3.8),Vector2(6.7,6.1),
	Vector2(8.4,3.3),Vector2(5.8,5.1),Vector2(4.63,3.22),Vector2(6.1,7.3),
	Vector2(6.7,3.5),Vector2(5.35,5.65),Vector2(4.9,4.2),Vector2(7.35,4.9),
	Vector2(4.81,3.19),Vector2(5.55,6.65),Vector2(6.55,5.42),Vector2(8.15,3.92)]

func cover(i,signum):
	var k=(i if winter else i+5)%16
	var q=COVER[k if signum<0 else (k*5+4)%16]
	return Vector3(q.x,0,q.y)*signum

func distance_at(i,k):
	if winter: return float(PROFILES[i][k%8])
	return float(PROFILES[(i*7+3)%16][(k+2*(i%3))%8])

func radius(i,axis):
	return distance_at(i,2*AXES.find(axis))

func build(y):
	winter=y.winter
	for i in 16:
		var c=y.center(i)
		var poly=PackedVector2Array()
		var pad=[]
		for j in 4:
			var a=AXES[j]
			var b=AXES[(j+1)%4]
			var from=c+a*radius(i,a)
			var to=c+b*radius(i,b)
			var q=(a+b).normalized()
			var across=(b-a).normalized()
			var knee=c+q*distance_at(i,j*2+1)
			var path=[from-b*2.35,from+b*2.35]
			# Some arcs form deep coves, others are cut straight across for loading bays.
			var style=(i*3+j*5+i*j)%7
			var flanks=3 if winter else 2
			for n in range(1,flanks):
				var t=n/float(flanks)
				var v=path[1].lerp(knee-across*2.23,t)
				path.append(v+(v-c).normalized()*sin(PI*t)*[1.1,-1.7,.1,1.3,1.6,-.6,.6][style])
			path.append(knee-across*2.23)
			path.append(knee+across*2.23)
			for n in range(1,flanks):
				var t=n/float(flanks)
				var v=(knee+across*2.23).lerp(to+a*2.35,t)
				path.append(v+(v-c).normalized()*sin(PI*t)*[.9,1.1,-1.8,.1,.7,1.4,-1.3][style])
			path.append(to+a*2.35)
			pad.append({"p":knee,"normal":-q})
			for k in range(path.size()-1):
				var v=path[k]
				poly.append(Vector2(v.x,v.z))
				if k==0 and y.layout.ports[i].has(a): continue
				var feature=k==flanks+1
				var outlook=(not y.layout.ports[i].has(a) and k==0) or (style in [1,4,6] and k>0 and not feature)
				wall(y,i,v,path[k+1],j,feature,outlook)
		var rect=Rect2(poly[0],Vector2.ZERO)
		for point in poly: rect=rect.expand(point)
		bounds.append(rect.grow(.01))
		outlines.append(poly)
		mounts.append(pad)
		var indoor=y.covered(i)
		var finish=(y.TILE if indoor else y.PAVE) if winter else ["485762","455259","586164"][i%3]
		slab(y,c,poly,finish,true)
		if indoor: slab(y,c+UP*y.ceiling(i),poly,y.SHALE if winter else y.STEEL,false)

func vertex(q,h):
	return Vector3(q.x,h,q.y)

func slab(y,c,poly,code,flooring):
	# A star-shaped boundary allows a single fan, including the recessed bays.
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat=y.material(code)
	if flooring:
		mat=mat.duplicate()
		mat.set_shader_parameter("court_center",Vector2(c.x,c.z))
	surface.set_material(mat)
	var faces=PackedVector3Array()
	var lower=(-10.3 if winter else -3.55) if flooring else c.y-.32
	for k in poly.size():
		var a=vertex(poly[k],c.y)
		var b=vertex(poly[(k+1)%poly.size()],c.y)
		var bottom_a=Vector3(a.x,lower,a.z)
		var bottom_b=Vector3(b.x,lower,b.z)
		for v in [c,a,b]:
			surface.add_vertex(v)
			if flooring: faces.append(v-c)
		for v in [a,bottom_a,bottom_b,a,bottom_b,b]: surface.add_vertex(v)
		if not flooring:
			for v in [Vector3(c.x,lower,c.z),bottom_b,bottom_a]: surface.add_vertex(v)
	surface.generate_normals()
	var mesh=MeshInstance3D.new()
	mesh.mesh=surface.commit()
	y.add_child(mesh)
	if flooring:
		var col=CollisionShape3D.new()
		col.position=c
		var shape=ConcavePolygonShape3D.new()
		shape.set_faces(faces)
		col.shape=shape
		col.set_meta("deck",true)
		y.solid_body.add_child(col)

func wall(y,i,a,b,quadrant,feature,outlook):
	var mid=(a+b)*.5
	var side=(b-a).normalized()
	var normal=side.cross(UP)
	var frame=Basis(side,UP,normal)
	var length=a.distance_to(b)
	var indoor=y.covered(i)
	var h=y.ceiling(i) if indoor else (1.21 if outlook else (4.25 if feature else 3.17))
	if outlook and not indoor: y.guard_edge(mid,frame,length+.29,.62)
	var stone=y.STONE if winter else y.CONCRETE
	var rim=y.TRIM if winter else y.STEEL
	var cap=y.ICE if winter else y.RUST
	var face=mid+normal*.316
	y.angled(mid+UP*(h-.2)*.5,Vector3(length+.29,h+.2,.62),stone,frame,true)
	y.angled(mid+UP*.235,Vector3(length+.19,.47,.77),y.SHALE if winter else y.STEEL,frame)
	y.angled(mid+UP*.48,Vector3(length+.21,.082,.805),y.BRASS if winter else "be883d",frame)
	y.angled(mid+UP*(h-.13),Vector3(length+.22,.235,.79),rim,frame)
	y.angled(mid+UP*h,Vector3(length+.2,.116,.758),cap,frame)
	if winter:
		if not indoor and length>1.3:
			var count=mini(11,ceili(length*2.2))
			for j in count:
				var phase=mid.x*5.7+mid.z*11.3+j*63.3
				if sin(phase)<-.38: continue
				var tip=face+UP*(h-.012)+normal*.078+side*length*((j+.5)/count-.5)
				y.cone(tip,.024+.017*absf(sin(phase)),-.12-.29*pow(absf(cos(phase)),5.),"8dc9e1",false)
		if not indoor and not outlook:
			for j in maxi(1,roundi(length/2.1)):
				var p=a.lerp(b,(j+.5)/maxi(1,roundi(length/2.1)))
				y.angled(p+UP*(h+.39),Vector3(.88,.76,.65),stone,frame)
				y.angled(p+UP*(h+.8),Vector3(.99,.16,.76),cap,frame)
		if feature:
			y.angled(face+UP*(h-.54),Vector3(4.49,.21,.206),y.SHALE,frame)
			for j in range(-6,7):
				var root=face+UP*(h-.465)+side*j*.304
				y.angled(root,Vector3(.158,.24,.271),rim,frame)
				y.angled(root-UP*.136,Vector3(.111,.092,.225),y.BRASS,frame)
			for signum in [-1,1]:
				var p=face+side*1.95*signum
				y.pipe(p,p+UP*h,.19,rim)
				y.pipe(p+UP*(h-.62),p+UP*(h-.35),.238,y.BRASS)
				for v in [.58,.71,h-.91,h-.76]:
					y.pipe(p+UP*v,p+UP*(v+.08),.224,y.SHALE if v<.7 else y.BRASS)
				if not indoor or quadrant%2:
					var lamp=p+UP*2.62+normal*.34
					y.pipe(p+UP*2.36,lamp,.054,y.IRON)
					y.pipe(lamp-normal*.26,lamp,.043,y.BRASS)
					y.beacon(lamp)
			if not indoor or quadrant%2:
				y.light(face+normal*1.16+UP*2.98,"ffb36b",1.77,4.6)
			if quadrant%2:
				y.lancet(face+UP*.97,normal,1.49,i%3==1)
			elif indoor:
				y.pennant(face+normal*.2+UP*(h-.52),normal)
		if indoor and length>3.1 and not feature:
			y.lancet(face+UP*1.13,normal,1.57,i%2==0)
	else:
		if not feature: y.angled(face+UP*h*.5,Vector3(.14,h,.11),rim,frame)
		if not outlook:
			for height in [h-.58,h-.84]:
				var pipe_at=face+UP*height+normal*.075
				y.pipe(pipe_at-side*length*.5,pipe_at+side*length*.5,.089,y.DARK)
		if feature:
			for signum in [-1,1]:
				var p=face+side*1.92*signum
				for k in 6:
					var yoke=p+UP*(.67+.343*k)
					y.angled(yoke,Vector3(.296,.083,.28),y.RUST,frame)
					y.pipe(yoke+normal*.14,yoke+normal*.165,.035,"697675")
				for k in 4:
					var bracket=face+side*signum*(.72+.342*k)+normal*.075
					y.angled(bracket+UP*(h-.71),Vector3(.052,.51,.28),y.RUST,frame)
				y.angled(p+UP*h*.5,Vector3(.22,h,.22),rim,frame)
				y.angled(p+UP*2.85,Vector3(.115,.62,.241),y.LAMP,frame)
			var lamp=face+UP*2.94+normal*.36
			y.angled(lamp,Vector3(1.34,.139,.264),y.DARK,frame)
			y.angled(lamp-UP*.052+normal*.07,Vector3(1.178,.075,.174),"!ffe1ac",frame)
			for side_sign in [-1,1]:
				var anchor=lamp+side*side_sign*.559
				y.pipe(anchor-normal*.41+UP*.17,anchor,.029,y.STEEL)
				y.angled(anchor,Vector3(.046,.18,.317),y.STEEL,frame)
			var fill=y.light(lamp+normal*.46-UP*.1,"ffd596",.91,3.54)
			fill.light_specular=.18
			fill.omni_attenuation=1.48
			if quadrant%2: y.Dockworks.power_box(y,face+UP*1.85,normal,side)
