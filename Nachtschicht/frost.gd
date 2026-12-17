extends "res://yard.gd"

const NAMES=["Westturm","Kapelle","Zinnen","Sternwarte","Tannengang","Torhaus","Galerie","Ostturm","Zwinger","Burghof","Schmiede","Ostwall","Ossuarium","Gruft","Eiskeller","Zisterne"]
const HEIGHT=[3.6,1.8,0.0,-2.4]
const STONE="636678"
const TRIM="98939a"
const SHALE="393d50"
const PAVE="74788a"
const TILE="494756"
const TIMBER="78432b"
const ICE="c6d9eb"
const BRASS="b88b49"
const IRON="272534"
const RED="8d2138"
const FLAME="!ff8e29"
const MASON=preload("res://masonry.gdshader")
const POLAR=preload("res://polar.gdshader")
const BLOCKED=[Vector2i(2,6)]
const OPEN=[Vector2i(0,1),Vector2i(6,10),Vector2i(7,11)]
const COVERED=[1,6,10,12,13,14,15]
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var decor_rng=RandomNumberGenerator.new()
var cones={}
var boughs=SurfaceTool.new()
var orbit=[]

func _process(dt):
	if power:
		for n in orbit.size():
			orbit[n].rotate_y(dt*(0.11+0.07*n))

func globe(at,r,c):
	var b=MeshInstance3D.new()
	var ball=SphereMesh.new()
	ball.radius=r
	ball.height=2*r
	ball.material=material(c)
	b.mesh=ball
	b.position=at
	add_child(b)
	return b

func center(i):
	return Vector3(i%4*14,HEIGHT[i>>2],(i>>2)*14)

func material(code):
	if not code in [STONE,TRIM,SHALE,PAVE,TILE,TIMBER]: return super.material(code)
	if materials.has(code): return materials[code]
	var m=ShaderMaterial.new()
	m.shader=MASON
	m.set_shader_parameter("tint",Color(code))
	m.set_shader_parameter("patina",paint)
	m.set_shader_parameter("outside",code==PAVE)
	m.set_shader_parameter("paving",code in [PAVE,TILE])
	m.set_shader_parameter("planks",code==TIMBER)
	materials[code]=m
	return m

func build(value):
	winter=true
	map_seed=value
	rng.seed=value
	decor_rng.seed=44291
	night=true
	add_child(solid_body)
	atmosphere()
	var polar=ShaderMaterial.new()
	polar.shader=POLAR
	polar.set_shader_parameter("wisps",paint)
	environment.sky.sky_material=polar
	environment.ambient_light_color=Color("acc8f8")
	environment.ambient_light_energy=0.43
	environment.tonemap_exposure=0.83
	environment.glow_intensity=0.43
	environment.glow_bloom=0.028
	environment.fog_density=0.009
	environment.fog_light_color=Color("7188ae")
	for node in get_children():
		if node is DirectionalLight3D:
			node.rotation_degrees=Vector3(-39,-42,0)
			node.light_energy=1.04
			node.light_color=Color("a3c8ff")
	boughs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var needles=StandardMaterial3D.new()
	needles.vertex_color_use_as_albedo=true
	needles.cull_mode=BaseMaterial3D.CULL_DISABLED
	boughs.set_material(needles)
	# Place relays, upgrade benches and perks in consistent locations.
	rooms=[4,8,2,11,14,6,0,7,12,3,10,15,13,1,5]
	for i in 16: linked[i]=[]
	for i in 16:
		flooring(i)
		if i%4==0: curtain(i,-1,-X)
		if i<4: curtain(i,-1,-Z)
		curtain(i,i+1 if i%4<3 else -1,X)
		curtain(i,i+4 if i<12 else -1,Z)
		room_details(i)
	supplies(5)
	skyline()
	for code in cones:
		var mesh=CylinderMesh.new()
		mesh.top_radius=0.0
		mesh.bottom_radius=1.0
		mesh.height=1.0
		mesh.radial_segments=12
		mesh.rings=1
		mesh.material=material(code)
		var m=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=mesh
		m.instance_count=cones[code].size()
		for n in m.instance_count: m.set_instance_transform(n,cones[code][n])
		var draw=MultiMeshInstance3D.new()
		draw.multimesh=m
		add_child(draw)
	cones.clear()
	boughs.generate_normals()
	var trees=MeshInstance3D.new()
	trees.mesh=boughs.commit()
	add_child(trees)
	complete_map()
	lanes.build(self)

func cone(base,radius,h,c):
	if not cones.has(c): cones[c]=[]
	cones[c].append(Transform3D(Basis.from_scale(Vector3(radius,h,radius)),base +U*h*0.5))

func angled(p,size,code,b,solid=false):
	if not batches.has(code): batches[code]=[]
	batches[code].append(Transform3D(b*Basis.from_scale(size),p))
	if solid:
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		col.shape.size=size
		col.transform=Transform3D(b,p)
		solid_body.add_child(col)

func connects(i,j):
	return j>=0 and j<16 and not Vector2i(mini(i,j),maxi(i,j)) in BLOCKED

func ground(p):
	var i=room(p)
	var off=p-center(i)
	if absf(off.x)<2.16 and absf(off.z)>4.0:
		var other=i+4*int(signf(off.z))
		if connects(i,other): return lerpf(center(i).y,center(other).y,(absf(off.z)-4.0)/6.0)
	return center(i).y

# A section is extruded between vertical end faces. Both the paving and
# the parapet therefore stop at the seam, even on a steep descent.
func section(x,width,z0,z1,top0,top1,bottom0,bottom1,code,solid=false):
	var verts=PackedVector3Array()
	for s in [-1,1]:
		var inner=x+s*width*0.5
		verts.append_array(PackedVector3Array([Vector3(inner,bottom0,z0),Vector3(inner,top0,z0),Vector3(inner,top1,z1),Vector3(inner,bottom1,z1)]))
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	surface.set_material(material(code))
	for face in [[0,1,2,3],[7,6,5,4],[1,5,6,2],[0,4,5,1],[3,2,6,7],[0,3,7,4]]:
		for idx in [0,1,2,0,2,3]:
			surface.add_vertex(verts[face[idx]])
	surface.generate_normals()
	var node=MeshInstance3D.new()
	node.mesh=surface.commit()
	add_child(node)
	if solid:
		var col=CollisionShape3D.new()
		var hull=ConvexPolygonShape3D.new()
		col.position=Vector3(x,bottom0,(z0+z1)*0.5)
		for i in verts.size(): verts[i]-=col.position
		hull.points=verts
		col.shape=hull
		solid_body.add_child(col)

func flooring(i):
	var p=center(i)
	var stone=TILE if i in COVERED else PAVE
	box(self,p-U*0.17,Vector3(14,0.34,8),stone,true)
	for k in [-1,1]:
		var j=i+4*k
		if not connects(i,j):
			box(self,p+Z*k*5.5-U*0.17,Vector3(14,0.34,3),stone,true)
			continue
		for s in [-1,1]:
			box(self,p+Vector3(s*4.68,-0.17,5.5*k),Vector3(4.64,0.34,3),stone,true)
			var x=p.x+s*2.235
			var foot=p.z+k*4.0
			var stop=p.z+k*6.53
			var a=minf(foot,stop)
			var b=maxf(foot,stop)
			var pitch=(center(j).y-p.y)/6.0
			var h0=maxf(0,(a-foot)*k*pitch)+p.y
			var h1=maxf(0,(b-foot)*k*pitch)+p.y
			var base=p.y+minf(0,pitch*3.0)-0.25
			section(x,0.37,a,b,h0+0.69,h1+0.69,base,base,SHALE,true)
			section(x,0.421,a,b,h0+0.82,h1+0.82,h0+0.69,h1+0.69,TRIM)
			section(x,0.425,a,b,h0+0.85,h1+0.85,h0+0.82,h1+0.82,BRASS)
			var post=Vector3(x,p.y,foot)
			box(self,post+U*0.49,Vector3(0.47,0.98,0.45),STONE,true)
			box(self,post+U*1.03,Vector3(0.51,0.1,0.49),BRASS)
			box(self,post+U*1.12,Vector3(0.23,0.08,0.23),"!ffc65a")
		if k<0: continue
		var b=center(j)
		section(p.x,4.14,p.z+4,b.z-4,p.y,b.y,p.y-0.31,b.y-0.31,stone,true)

# Open courts join two sectors. Keep the end walls as short curved wings.
const COURTS=[2,5,8,12,14]
const BAYS=[0,3,4,7,8,11]
const LIFTS=[Vector2i(6,7),Vector2i(13,14)]
var lanes=preload("res://routes.gd").new()

func rotunda(p,r,h,code):
	var col=CollisionShape3D.new()
	col.shape=CylinderShape3D.new()
	col.shape.radius=r
	col.shape.height=h
	col.position=p+U*h*0.5
	solid_body.add_child(col)
	pipe(p,p+U*h,r,code)

func island(p,r,kind):
	rotunda(p,r,0.93,SHALE)
	pipe(p+U*0.17,p+U*0.28,r*1.04,TRIM)
	pipe(p+U*0.87,p+U*0.98,r*1.045,BRASS)
	pipe(p+U*0.98,p+U,0.94*r,TILE if kind==2 else ICE)
	if kind==0:
		# A frozen fountain with an illuminated central jet.
		pipe(p+U,p+U*1.045,r*0.89,"548699")
		pipe(p+U,p+U*1.96,0.3,TRIM)
		pipe(p+U*1.84,p+U*2.08,r*0.58,TRIM)
		globe(p+U*2.39,0.31,"!5fbbb9")
		for n in 14:
			var dir=Vector3(cos(n*TAU/14),0,sin(n*TAU/14))
			var prev=p+dir*0.19+U*2.22
			for i in range(1,9):
				var t=i/8.0
				var next=p+dir*lerpf(0.19,r*0.84,t)+U*(2.22+0.9*t-2.08*t*t)
				pipe(prev,next,0.027,"8ed7e2")
				prev=next
		light(p+U*2.53,"56d8ff",2.5,5)
	elif kind==1:
		pine(p+U,4.7)
	elif kind==2:
		rotunda(p+U,r*0.69,4.87,STONE)
		for y in [1.23,1.66,4.72,5.04]:
			pipe(p+U*y,p+U*(y+0.19),r*0.82,TRIM)
		for s in [-1,1]: torch(p+X*s*(0.69*r)+U*2.7,X*s)
	else:
		for n in 12:
			var dir=Vector3(cos(n*TAU/12),0,sin(n*TAU/12))
			var q=p+dir*r*0.47+U
			cone(q,0.28,1.17+0.38*cos(n*4.2),FLAME)
			cone(q+dir*0.14,0.17,0.89,"!ffdd71")
		light(p+U*1.9,"ff7325",4.0,6)

func plaza(i,p):
	linked[i].append(i+1)
	linked[i+1].append(i)
	var indoor=i>=12
	var tall=5.81 if indoor else 3.06
	for k in [-1,1]:
		var end=p+Z*k*5.99
		box(self,end+U*tall*0.5,Vector3(0.7,tall,2.02),STONE,true)
		var post=p+Z*k*4.98
		rotunda(post,0.54,tall,STONE)
		for y in [0.26,tall-0.36]:
			pipe(post+U*y,post+U*(y+0.17),0.66,TRIM)
		if not indoor:
			pipe(post+U*tall,post+U*(tall+0.16),0.61,ICE)
			pipe(post+U*(tall+0.16),post+U*(tall+1.62),0.036,BRASS)
			globe(post+U*(tall+1.62),0.109,"!ffb856")
		for side in [-1,1]:
			torch(post+X*side*0.55+U*2.03,X*side)
	if i==5:
		for k in [-1,1]:
			rotunda(p+Z*k*2.78,0.45,5.85,TRIM)
		box(self,p+U*5.61,Vector3(0.98,0.44,10.36),SHALE)
	elif i==8: island(p+Z*0.27,1.43,0)
	elif i==2: island(p-Z*0.67,1.14,3)
	elif i==12: island(p+Z*0.74,1.24,2)
	else: island(p-Z*0.68,1.05,2)

func balcony(i,p,axis):
	var r=5.12
	var outline=PackedVector3Array()
	var floor_mesh=SurfaceTool.new()
	floor_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	floor_mesh.set_material(material(PAVE))
	var last=p-Z*r
	for n in 25:
		var theta=PI*n/24
		var point=p+axis*r*sin(theta)-Z*r*cos(theta)
		outline.append(point)
		outline.append(point-U*0.36)
		if n==0: continue
		var mid=(point+last)*0.5
		var along=(point-last).normalized()
		var frame=Basis(along,U,along.cross(U))
		var length=point.distance_to(last)
		for v in ([p,last,point] if axis.x>0 else [p,point,last]): floor_mesh.add_vertex(v)
		angled(mid+U*0.54,Vector3(length+0.05,1.28,0.44),STONE,frame,true)
		angled(mid+U*1.19,Vector3(length+0.074,0.13,0.54),TRIM,frame)
		angled(mid+U*1.29,Vector3(length+0.074,0.072,0.55),ICE,frame)
		if n%4==0:
			rotunda(point,0.43,1.84,STONE)
			pipe(point+U*1.84,point+U*1.96,0.48,BRASS)
			globe(point+U*2.15,0.175,"!ffbb57")
		last=point
	var col=CollisionShape3D.new()
	var hull=ConvexPolygonShape3D.new()
	col.position=p
	for index in outline.size(): outline[index]-=p
	hull.points=outline
	col.shape=hull
	solid_body.add_child(col)
	var mesh=MeshInstance3D.new()
	mesh.mesh=floor_mesh.commit()
	add_child(mesh)
	for s in [-1,1]:
		var end=p+Z*s*6.05
		box(self,end+U*1.51,Vector3(0.73,3.02,1.9),STONE,true)
		box(self,end+U*3.06,Vector3(0.84,0.16,1.97),ICE)
	if i in [3,8,11]: island(p+axis*0.69,1.13,1 if i==8 else 3)

func unlock(st):
	lanes.open_gate(st.pair)
	super.unlock(st)

func lift_grilles(origin):
	for key in LIFTS:
		if gates.has(key): unlock(gates[key])
	repath(origin)

func walk_surface(loc,next):
	var result=lanes.slide(loc,next)
	result.y=ground(result)
	return result

func path_target(_pos,end): return end

func curtain(i,j,axis):
	var side=Vector3(axis.z,0,-axis.x)
	var w=side.abs()
	var d=axis.abs()
	var mid=center(i)+axis*7.0
	if j>=0: mid=(center(i)+center(j))*0.5
	if j==i+1 and i in COURTS:
		plaza(i,mid)
		return
	if j<0 and axis.x!=0 and i in BAYS:
		balcony(i,mid,axis)
		return
	var diff=absf(center(i).y-center(j).y) if j>=0 else 0.0
	var vault=i in COVERED or j in COVERED
	var base=mid-U*diff*0.5
	var height=(5.3 if vault else 3.48)+diff
	var outside=j<0 and i not in COVERED
	var open=connects(i,j)
	if outside: height=2.75
	for s in [-1,1]:
		if diff>0:
			box(self,base+side*s*2.235+U*1.61,Vector3(0.39,3.22,0.96),TRIM,true)
		var at=base+side*s*4.55
		box(self,at+U*height/2,w*4.9+U*height+d*0.61,STONE,true)
		box(self,at+U*(height-0.18),w*4.91+d*0.78+U*0.23,TRIM)
		box(self,at+U*height,w*4.92+d*0.73+U*0.15,ICE)
		for n in 3:
			var q=at+side*(n-1)*1.71+U*height
			box(self,q+U*0.45,w*0.95+d*0.67+U*0.81,STONE)
			box(self,q+U*0.89,w*1.04+d*0.75+U*0.17,ICE)
		for m in [2.4,6.51]:
			var q=base+side*s*m
			box(self,q+U*(height*0.5),w*0.51+d*0.95+U*height,SHALE)
			box(self,q+U*(height-0.36),w*0.65+d*1.01+U*0.28,TRIM)
		if not outside:
			var q=base+side*s*2.39
			box(self,q+U*1.51,w*0.56+d*1.05+U*3.02,TRIM)
			for y in [0.24,2.77]:
				box(self,q+U*y,w*0.68+d*1.13+U*0.27,SHALE)
	if not open:
		if outside:
			box(self,mid+U*0.67,w*4.24+U*1.34+d*0.7,STONE,true)
			box(self,mid+U*1.35,w*4.38+U*0.17+d*0.91,ICE)
			for s in [-1,1]:
				box(self,mid+side*s*1.5+U*1.82,w*0.74+U*0.81+d*0.65,STONE)
				box(self,mid+side*s*1.5+U*2.27,w*0.84+U*0.13+d*0.78,ICE)
		else:
			box(self,base+U*height*0.5,w*4.3+U*height+d*0.72,STONE,true)
			rose(mid-axis*0.41+U*2.65,axis,side,1.52)
			if j>=0: rose(mid+axis*0.41+U*2.65,-axis,-side,1.52)
		return
	var top=mid+U*3.13
	arch(top,axis,side,2.15,0.42,1.04)
	# Bars in the fanlight let the sky show through above the timber doors.
	for n in range(-5,6):
		var h=sqrt(4.44-pow(n*0.38,2))
		box(self,top+side*n*0.38+U*h*0.5,w*0.052+U*h+d*0.075,IRON)
	box(self,top,w*4.32+d*0.67+U*0.2,TIMBER)
	if vault:
		box(self,mid+U*5.36,w*4.38+d*0.7+U*1.36,STONE)
	for s in [-1,1]:
		for t in [-1,1]:
			var face=mid+side*s*2.36+axis*t*0.59+U*2.27
			torch(face,axis*t)
	if i==5 and j==9:
		dial(top+Z*0.37+U*0.87,0.93)
	if Vector2i(i,j) in OPEN:
		linked[i].append(j)
		linked[j].append(i)
		return
	var price=600 if i==START or j==START else (1000 if diff>0 else 800)
	var gate=StaticBody3D.new()
	gate.position=mid
	add_child(gate)
	box(gate,U*1.45,w*4.23+d*0.32+U*3.42,TIMBER,true)
	for k in [-1,1]:
		for y in [0.38,1.38,2.79]:
			box(gate,U*y+side*k*1.04,w*2.02+d*0.39+U*0.155,IRON)
			for x in [0.32,1.83]:
				box(gate,U*y+side*k*x,w*0.075+U*0.075+d*0.425,BRASS)
		box(gate,side*k*0.09+U*1.54,w*0.097+d*0.41+U*3.08,IRON)
		box(gate,side*k*0.32+U*1.12,w*0.13+d*0.56+U*0.21,BRASS)
	box(gate,U*1.98,w*3.28+d*0.48+U*0.55,IRON)
	for s in [-1,1]:
		box(gate,U*(1.98+s*0.255),w*3.29+d*0.5+U*0.028,BRASS)
	var labels=[]
	for k in [-1,1]:
		var nameplate=NAMES[j if k<0 else i].to_upper()+"   /   "+str(price)
		var lbl=text3(gate,U*1.98+axis*0.277*k,nameplate,"ffe7ab",0.0065)
		lbl.billboard=BaseMaterial3D.BILLBOARD_DISABLED
		lbl.double_sided=false
		lbl.rotation.y=atan2(axis.x*k,axis.z*k)
		labels.append(lbl)
	var st={"p":mid,"kind":"door","id":0,"price":price,"pair":[i,j],"node":gate,"label":labels[0],"back":labels[1]}
	if Vector2i(i,j) in LIFTS:
		for lbl in labels: lbl.text="NETZTOR  /  STROM"
	else: stations.append(st)
	gates[Vector2i(i,j)]=st

func dial(pos,r):
	pipe(pos-Z*0.13,pos,r,IRON)
	for i in 48:
		var frame=Basis(Z,i*TAU/48.0)
		angled(pos+frame.y*r+Z*0.04,Vector3(0.135*r,0.072,0.13),BRASS,frame)
		angled(pos+frame.y*(r*0.86)+Z*0.035,Vector3(0.032,0.146 if i%4==0 else 0.058,0.054),"!ffca79" if i%4==0 else BRASS,frame)
	for i in 8:
		var frame=Basis(Z,i*PI/4)
		var spike=0.72 if i%2==0 else 0.48
		var point=pos+frame.y*spike*r+Z*0.057
		for k in [-1,1]:
			pipe(point,pos+(frame.y+frame.x*k)*0.141*r+Z*0.057,0.024,BRASS)
	pipe(pos,pos+Z*0.096,r*0.158,"!71ebef")

func arch(origin,axis,side,r,b,span):
	for n in 17:
		var a=(n+0.5)*PI/17.0
		var up=U*sin(a)+side*cos(a)
		var pos=origin+up*r
		var frame=Basis(up.cross(axis),up,axis)
		angled(pos,Vector3((r+0.15)*0.187,b if n!=8 else b*1.5,span),TRIM if n%2==0 else STONE,frame)
		angled(pos+up*(b*0.55+0.04),Vector3((r+b)*0.188,0.105,span*1.03),ICE if n>2 and n<14 else SHALE,frame)

func rose(at,axis,side,r):
	for n in 24:
		var a=TAU*n/24
		var up=U*cos(a)+side*sin(a)
		var basis=Basis(up.cross(axis),up,axis)
		angled(at+up*r,Vector3(r*0.286,0.23,0.33),TRIM,basis)
		angled(at+up*r*0.66,Vector3(r*0.128,r*0.43,0.06),"!ff8031" if n%2 else "!71bbc5",basis)
		angled(at+up*r*0.36,Vector3(0.13,0.23,0.08),BRASS,basis)
	pipe(at-axis*0.01,at-axis*0.12,r*0.21,"!ffcb74")

func torch(at,normal):
	var p=at+normal*0.22
	pipe(at-U*0.47,p,0.055,TIMBER)
	pipe(p-U*0.09,p+U*0.065,0.128,IRON)
	pipe(p+U*0.05,p+U*0.11,0.152,BRASS)
	cone(p+U*0.11,0.132,0.54,FLAME)
	cone(p+U*0.12+normal*0.05,0.109,0.35,"!ffdb74")
	light(p+normal*0.29+U*0.27,"ff802d",2.5,4.35)

func pennant(p,normal):
	var side=Vector3(normal.z,0,-normal.x)
	pipe(p-side*0.85,p+side*0.85,0.05,BRASS)
	var frame=Basis(side,U,normal)
	angled(p-U*1.31,Vector3(1.33,2.6,0.044),RED,frame)
	for k in [-1,1]:
		angled(p-U*1.31+side*k*0.591,Vector3(0.052,2.6,0.058),BRASS,frame)
		var q=p-U*1.23+normal*0.047
		for t in [-1,1]:
			pipe(q+U*k*0.64,q+side*t*0.41,0.035,BRASS)
	pipe(p-U*1.6+normal*0.06,p-U*0.85+normal*0.06,0.062,"!ffb550")

func pine(p,h):
	pipe(p,p+U*h*0.82,h*0.031,TIMBER)
	# Layer irregular, snow-laden branches around a tapered trunk.
	for i in 9:
		var q=p+U*h*(0.14+i*0.094)
		var r=h*(0.216-i*0.021)
		var count=13-i
		var tip=q+U*h*(0.232-i*0.012)
		for j in count:
			var a=j*TAU/count+i*1.72
			var d=Vector3(cos(a),0,sin(a))
			var width=d.cross(U)*r*3.88/count
			var out=q+d*r*decor_rng.randf_range(0.68,1.15)+U*h*decor_rng.randf_range(-0.027,0.026)
			var mid=tip.lerp(out,0.77)
			var left=mid-width-U*0.04*h
			var right=mid+width-U*0.04*h
			var peak=mid+U*0.024*h
			var blue=Color("acc4d7" if j%3 else "90aec4").srgb_to_linear()
			for tri in [[tip,peak,left],[tip,right,peak],[left,peak,out],[peak,right,out]]:
				boughs.set_color(blue)
				for v in tri: boughs.add_vertex(v)
				boughs.set_color(Color("143037").srgb_to_linear())
				for v in tri: boughs.add_vertex(v-U*0.024*h+d*r*0.06)
	cone(p+U*0.83*h,0.054*h,0.16*h,"1a383c")
	cone(p+U*0.86*h,0.051*h,0.15*h,ICE)

func snow(p):
	var flakes=GPUParticles3D.new()
	flakes.position=p+U*7.9
	flakes.amount=780
	flakes.lifetime=5.9
	flakes.preprocess=5.9
	flakes.visibility_aabb=AABB(Vector3(-9,-12,-9),Vector3(18,13,18))
	flakes.visibility_range_end=31
	flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var emit=ParticleProcessMaterial.new()
	emit.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	emit.emission_box_extents=Vector3(6.99,0.12,6.99)
	emit.gravity=Vector3(0,-0.13,0)
	emit.direction=Vector3(0.13,-1,0.04)
	emit.spread=12.0
	emit.initial_velocity_min=1.15
	emit.initial_velocity_max=1.75
	emit.scale_min=0.38
	emit.scale_max=1.4
	flakes.process_material=emit
	var flake=QuadMesh.new()
	flake.size=Vector2(0.041,0.041)
	var crystal=StandardMaterial3D.new()
	crystal.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	crystal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	crystal.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	crystal.albedo_color=Color(0.91,0.96,1.0,0.87)
	var tex=GradientTexture2D.new()
	tex.width=16
	tex.height=16
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(0.5,0.5)
	tex.fill_to=Vector2(0.0,0.5)
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	crystal.albedo_texture=tex
	flake.material=crystal
	flakes.draw_pass_1=flake
	rain_emitters.append(flakes)
	add_child(flakes)

func turret(p,r,h):
	pipe(p,p+U*h,r,STONE)
	for level in [0.26,0.63,0.9,0.95]:
		pipe(p+U*level*h,p+U*(level*h+0.25),r*1.065,TRIM)
	for n in 10:
		var a=TAU*(n+0.5)/10
		var face=Vector3(sin(a),0,cos(a))
		var frame=Basis(U,a)
		for y in [0.46,0.78]:
			var q=p+face*r*0.963+U*(h*y)
			angled(q,Vector3(0.46,h*0.164,0.16),SHALE,frame)
			angled(q+face*0.095,Vector3(0.224,h*0.129,0.04),"!ffb65c" if n%4 else IRON,frame)
			angled(q+face*0.126,Vector3(0.38,0.09,0.055),IRON,frame)
	pipe(p+U*h,p+U*(h+0.22),r*1.29,TIMBER)
	cone(p+U*(h+0.22),r*1.33,4*r,"243048")
	cone(p+U*(h+0.56),r*1.26,3.98*r,"8295af")
	var tip=p+U*(h+4*r)
	pipe(tip,tip+U*2.7,0.055,BRASS)
	cone(tip+U*2.7,0.133,0.36,BRASS)
	box(self,tip+U*2.04+X*0.91,Vector3(1.84,0.76,0.056),RED)
	box(self,tip+U*1.8+X*0.92,Vector3(1.84,0.06,0.068),BRASS)

func vaulted(i,p):
	var chapel=i==1
	var height=8.9 if chapel else 5.85
	box(self,p+U*height,Vector3(14,0.44,14),SHALE,true)
	if chapel:
		for side in [-1,1]:
			box(self,p+U*6.92+X*6.91*side,Vector3(0.4,4.0,14),STONE)
			box(self,p+U*6.92+Z*6.91*side,Vector3(14,4.0,0.4),STONE)
			rose(p+U*6.99+Z*6.65*side,Z*side,X,1.45)
	var c=p+U*(height-0.44)
	for k in [-1,1]:
		for t in [-1,1]:
			var foot=p+Vector3(k*5.45,0,t*5.41)
			if k==t:
				pipe(foot,foot+U*(height-1.6),0.66,STONE)
				for y in [0.14,0.54,height-2.7,height-2.19]:
					pipe(foot+U*y,foot+U*(y+0.22),0.84,TRIM)
			var last=foot+U*2.85
			for n in range(1,10):
				var u=n*PI/18
				var next=c+Vector3(k*5.45*cos(u),(2.85-height+0.44)*(1.0-sin(u)),t*5.41*cos(u))
				pipe(last,next,0.21,TRIM)
				last=next
	for k in [-1,1]:
		if (i if k==1 else i-1) in COURTS: continue
		for offset in [-4.5,4.5]:
			pennant(p+X*k*6.41+Z*offset+U*4.86,-X*k)
	var q=p+U*(height-1.93)
	pipe(c+U*0.44,q,0.061,IRON)
	for n in 16:
		var pt=q+Vector3(cos(n*PI/8),0,sin(n*PI/8))*1.13
		var next=q+Vector3(cos((n+1)*PI/8),0,sin((n+1)*PI/8))*1.13
		pipe(pt,next,0.083,BRASS)
		if n%2==0:
			pipe(q+U*0.89,pt,0.023,IRON)
			pipe(pt,pt+U*0.24,0.055,"ffe6ba")
			cone(pt+U*0.24,0.048,0.16,"!ffbf53")
	light(q-U*0.3,"ffa448",5.2,8.0)
	if i>=12:
		for k in [-1,1]:
			var alcove=p+Vector3(k*5.48,0,k*5.43)
			for s in 7:
				var pos=alcove+Vector3(cos(s*0.898),0,sin(s*0.898))*0.97
				var h=decor_rng.randf_range(0.36,0.72)
				pipe(pos,pos+U*h,0.065,"f3dcac")
				cone(pos+U*h,0.058,0.19,"!ffba4a")
			light(alcove+U*1.06,"ff7d32",2.3,4.0)
		light(p+U*2.65,"3789bb",1.3,6.0)

func room_details(i):
	var p=center(i)
	if i in COVERED:
		vaulted(i,p)
	else:
		snow(p)
		for k in [-1,1]:
			var q=p+Vector3(k*5.41,0,k*5.43)
			if i in [0,3,7]:
				rotunda(q,0.94,1.98,STONE)
				turret(q,0.96,9.1 if k==1 else 12.35)
			else:
				pine(q,decor_rng.randf_range(4.5,7.3))
		for t in [-1,1]:
			var neighbour=i if t==1 else i-1
			if (i in BAYS and (i%4==0 if t<0 else i%4==3)) or (neighbour in COURTS and neighbour/4==i/4): continue
			pennant(p+X*t*6.39+Z*t*3.86+U*3.38,-X*t)
	# Opposite corners are occupied by the deep column or pine bases.
	for k in [-1,1]:
		var q=p+Vector3(k*5.42,0,k*5.43)
		rotunda(q,0.86,0.68,SHALE)
		box(self,q+U*0.28,Vector3(1.84,0.56,1.84),SHALE,true)
		box(self,q+U*0.59,Vector3(1.96,0.1,1.96),TRIM if i in COVERED else ICE)
	if i==5:
		for k in [-1,1]:
			var q=p+Vector3(k*5.46,3.35,6.87)
			turret(q,1.19,5.6 if k<0 else 6.85)
			pennant(q+Z*1.34+U*3.38,Z)
	if i==9:
		light(p+U*4.0,"8aabff",1.1,7)
		light(p-X*4.5+U*2,"ff8537",1.6,6)
		for k in [-1,1]:
			pennant(p-Z*6.38-X*k*3.39+U*4.76,Z)
	if i==3:
		# Brass orrery suspended over the observatory platform.
		var hub=p+U*5.7
		for n in 3:
			var system=Node3D.new()
			system.position=hub
			add_child(system)
			orbit.append(system)
			var frame=Node3D.new()
			system.add_child(frame)
			frame.rotation=Vector3(0.55+0.59*n,n*1.3,0.31*n)
			var r=1.96+n*0.21
			var ring=MeshInstance3D.new()
			var band=TorusMesh.new()
			band.inner_radius=r-0.041
			band.outer_radius=r+0.041
			band.material=material(BRASS)
			ring.mesh=band
			frame.add_child(ring)
			for j in 4:
				var pos=Vector3(cos(j*PI/2),0,sin(j*PI/2))*r
				var planet=globe(hub,0.126 if j>0 else 0.21,"!66cde2" if j>0 else "!ffb751")
				planet.reparent(frame,false)
				planet.position=pos
		globe(hub,0.48,"!ffc782")
		light(hub,"66dfff",4.2,9)
		for s in [-1,1]:
			var column=p+X*6.58*s
			pipe(column+U*2.7,column+U*5.87,0.145,IRON)
			globe(column+U*5.93,0.22,BRASS)
			pipe(column+U*5.75,hub,0.045,BRASS)
	if i==10:
		for s in [-1,1]:
			var q=p+Vector3(s*5.42,0.68,s*5.42)
			for k in range(10):
				var t=TAU*k/10
				var at=q+Vector3(sin(t),0,cos(t))*0.84
				cone(at,0.24,decor_rng.randf_range(0.44,1.21),FLAME)
				cone(at+X*0.069,0.19,0.53,"!ffca67")
			light(q+U*1.8,"ff5615",6.4,6.0)
	if i in [14,15]:
		for k in 70:
			var q=p+Vector3(decor_rng.randf_range(-6.3,6.3),5.68,decor_rng.randf_range(-6.3,6.3))
			cone(q,decor_rng.randf_range(0.07,0.34),-decor_rng.randf_range(0.32,1.92),"8dc9e1")
		light(p+U*3.74,"45cfff",2.4,7)
	if i==1 or i==10:
		for s in [-1,1]:
			box(self,p+Vector3(0,0.014,2.1*s),Vector3(2.62,0.025,4.2),RED)
			for t in [-1,1]:
				box(self,p+Vector3(t*1.2,0.032,2.1*s),Vector3(0.033,0.012,4.14),BRASS)

func skyline():
	var origin=Vector3(21,0,21)
	for i in 85:
		var a=TAU*i/85
		var p=origin+Vector3(cos(a),0,sin(a))*decor_rng.randf_range(41,52)-U*6
		if i%13==0: turret(p,2.3,decor_rng.randf_range(15.0,25.0))
		else: pine(p,decor_rng.randf_range(9.0,19.5))
	var terrain=SurfaceTool.new()
	terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	terrain.set_material(mat)
	for tier in 2:
		var rings=[]
		for n in 145:
			var a=TAU*n/144.0
			var direction=Vector3(cos(a),0,sin(a))
			var height=22+tier*20+sin(a*9+tier)*9+cos(a*22)*5+decor_rng.randf_range(-4,4)
			var crest=origin+direction*(69+tier*33)+U*height
			var foot=origin+direction*(42+tier*27)-U*12
			var edge=crest.lerp(foot,decor_rng.randf_range(0.19,0.45))
			rings.append([foot,edge,crest])
		rings[144]=rings[0]
		for n in 144:
			for band in 2:
				var col=Color("8899ae" if band else "273248").srgb_to_linear()
				for q in [rings[n][band],rings[n+1][band],rings[n][band+1],rings[n+1][band],rings[n+1][band+1],rings[n][band+1]]:
					terrain.set_color(col)
					terrain.add_vertex(q)
	terrain.generate_normals()
	var mountains=MeshInstance3D.new()
	mountains.mesh=terrain.commit()
	add_child(mountains)
