extends "res://yard.gd"

# Coordinates in metres, origin at the turning circle. Each house uses the
# same right-handed frame: x into its yard, -z towards its attached garage.
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const H=preload("res://workshop.gd")
const Details=preload("res://nevada_details.gd")
const Vehicles=preload("res://test_vehicles.gd")
const NAMES=["Westgarten","Gartenhaus","Haus Mint","Mint · oben","Westgarage","Heckenweg","Westzufahrt","Feuerwache","Wendeplatz","Südtor","Ostzufahrt","Haus Sonne","Sonne · oben","Ostgarage","Ostgarten","Schutzraum"]
const CREAM="eee3ca"
const MINT="49afa3"
const YELLOW="efb239"
const RED="b03931"
const INK="262d34"
const WOOD="82503a"
const ROOF="424a50"
const PANE="273c48"
const BRICK="9d5141"
const STUCCO="d6c3a3"
const HEDGE="536633"
const LEVEL=3.45
const ENTRY=22.
const DOOR=4.4
const MARKS=[[-1,49,0],[-1,54,11],[-1,25.9,1.8],[-1,28,10],[-1,28,-7],[-1,30,-15],[-1,14,2],[0,0,-20],[0,0,0],[0,0,18],[1,14,2],[1,25.9,1.8],[1,28,10],[1,28,-7],[1,50,0],[1,54,-10]]
var boundary=PackedVector2Array()
var plan_shapes=[]
var scenery=RandomNumberGenerator.new()
var frames={}
var truck_frame=Transform3D(Basis(U,Vehicles.YAW),Vehicles.TRUCK_POS)
var bus_frame=Transform3D(Basis(U,Vehicles.BUS_YAW),Vehicles.BUS_POS)
var pending_rails=[]
var pop_label: Label3D
static var desert_ridge: ArrayMesh

func frame(s): return frames[s]
func at(s,x,z,h=0.): return frames[s]*Vector3(x,h,z)
func flat(p): return Vector2(p.x,p.z)
func center(i):
	var a=MARKS[i]
	return at(a[0],a[1],a[2],LEVEL if i in [3,12] else 0.)

func room(p):
	if absf(p.x)<9 and p.z<=-16: return 7
	if absf(p.x)<9 and p.z>11: return 9
	var s=-1 if p.x<0 else 1
	var q=p*frames[s]
	if q.x>=ENTRY and q.x<=34 and q.z>=-12 and q.z< -2: return 4 if s<0 else 13
	if q.x>=18 and q.x<=38 and q.z>=-2 and q.z<=12:
		if q.z>=5 and (q.x<=28 or q.z>=8): return 3 if s<0 else 12
		return 2 if s<0 else 11
	if q.x>38:
		if q.z>=8 and q.z<=12 and q.x<44: return 3 if s<0 else 12
		if s<0: return 1 if q.z>6 else 0
		return 15 if q.z< -6 and q.x>46 else 14
	if q.x>19 and q.z< -12 and s<0: return 5
	if q.x>=11: return 6 if s<0 else 10
	return 8

# Single-valued walk surface. The two flights run on opposite sides of a
# solid spine, so navigation and physical collision share the same heights.
func ground(p):
	var bh=Vehicles.bus_height(bus_frame.affine_inverse()*p)
	if bh>0.: return bh
	if absf(p.x)<9 and p.z<0: return Vehicles.cargo_height(truck_frame.affine_inverse()*p)
	var q=p*frames[-1 if p.x<0 else 1]
	if q.z<5 or q.z>12 or q.x<18: return 0.
	if q.z<8: return LEVEL*clampf((31.-q.x)/6.,0.,1.)
	return LEVEL*clampf((47.-q.x)/6.,0.,1.)

func walk_surface(loc,next):
	var result=super.walk_surface(loc,next)
	var bh=Vehicles.bus_climbing_height(bus_frame.affine_inverse()*result)
	if bh>0.:
		result.y=bh
		return result
	if absf(result.x)<9 and result.z<0:
		result.y=Vehicles.climbing_height(truck_frame.affine_inverse()*result)
	return result

func material(code):
	if materials.has(code): return materials[code]
	if code not in [MINT,YELLOW,CREAM,WOOD,ROOF,RED,BRICK,STUCCO,HEDGE,PANE,"75513a","afb198","ce9c62","e2c28e","c9a882","8ab5ac","d4a589","a6b89e","d8c088","9cb3ba"]: return super.material(code)
	var m=ShaderMaterial.new()
	m.shader=preload("res://siding.gdshader")
	m.set_shader_parameter("tint",Color(code))
	m.set_shader_parameter("grain",paint)
	var kind=0
	if code==BRICK: kind=1
	elif code==ROOF: kind=2
	elif code==WOOD: kind=3
	elif code in ["75513a","ce9c62"]: kind=7
	elif code=="e2c28e": kind=8
	elif code==PANE: kind=4
	elif code==HEDGE: kind=5
	elif code in [MINT,YELLOW,RED,"c9a882","8ab5ac","d4a589","a6b89e","d8c088","9cb3ba"]: kind=6
	m.set_shader_parameter("kind",kind)
	materials[code]=m
	return m

func build(value):
	map_seed=value
	rng.seed=value
	scenery.seed=2325
	frames={-1:Basis(U,PI-.33),1:Basis(U,.257),0:I}
	add_child(solid_body)
	atmosphere()
	sunlight()
	layout.POS=[]
	for i in 16:
		linked[i]=[]
		layout.POS.append(flat(center(i)))
	for pair in [[0,1],[0,2],[0,5],[0,6],[1,3],[2,3],[2,6],[5,6],[6,8],[6,9],[8,9],[8,10],[9,10],[10,11],[10,14],[11,12],[11,14],[12,14],[14,15],[10,15]]:
		linked[pair[0]].append(pair[1])
		linked[pair[1]].append(pair[0])
	terrain()
	for s in [-1,1]:
		home(s)
		accents(s)
		backyard(s)
	firehouse()
	avenue()
	services()
	mannequins()
	Details.install(self)
	surroundings()
	entries()
	bake()
	lanes.build(self)
	for r in pending_rails: lanes.paint(r[0],r[1],false)
	for col in solid_body.get_children():
		if col.has_meta("upper_furniture"): lanes.paint(col.transform,col.shape.size,false)
	repath(START)

func sunlight():
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://fallout.gdshader")
	sky.set_shader_parameter("grain",paint)
	environment.sky.sky_material=sky
	environment.ambient_light_color=Color("ccd9e9")
	environment.ambient_light_energy=.54
	environment.fog_density=.0035
	environment.fog_light_color=Color("c7b097")
	environment.fog_sky_affect=.055
	environment.glow_intensity=.38
	environment.tonemap_exposure=.786
	environment.volumetric_fog_density=.0018
	for n in get_children():
		if n is DirectionalLight3D:
			n.basis=Basis.looking_at(Vector3(.56,-.63,.65).normalized(),U)
			n.light_energy=1.72
			n.light_color=Color("ffdfb8")
			n.directional_shadow_max_distance=93.

func mark(p,size,b,col):
	var poly=PackedVector2Array()
	for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		poly.append(flat(p+b.x*d.x*size.x*.5+b.z*d.y*size.z*.5))
	plan_shapes.append([poly,Color(col)])

func block(p,size,c,b=I,solid=false):
	angled(p,size,c,b,solid)
	if solid and size.y>.49 and p.y-size.y*.5<2.6:
		mark(p,size,b,"89a7aa" if size.y>2.2 else "57757a")

func part(s,x,y,z,w,h,d,c,solid=false,rot=I):
	block(at(s,x,z,y),Vector3(w,h,d),c,frames[s]*rot,solid)

func signboard(p,normal,word,width,ink="ffebbd",font="display"):
	var turn=Basis(U,atan2(normal.x,normal.z))
	var label=H.lettering(self,p,word,ink,.003,font,turn)
	label.pixel_size=width/maxf(1.,label.font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x)
	label.visibility_range_end=93.
	return label

func fence(a,b,height,code,open_slats=false):
	var dir=a.direction_to(b)
	var basis=Basis(dir,U,dir.cross(U))
	var mid=(a+b)*.5
	var length=a.distance_to(b)
	var count=ceili(length/2.35)
	for j in count+1:
		var post=a.lerp(b,float(j)/count)
		angled(post+U*(height+.17)*.5,Vector3(.158,height+.17,.158),code,basis)
		angled(post+U*(height+.18),Vector3(.196,.064,.196),CREAM,basis)
	for h in [.26,height-.19]:
		angled(mid+U*h,Vector3(length,.119,.135),code,basis)
	var pickets=ceili(length/(.247 if open_slats else .215))
	for j in pickets:
		var p=a.lerp(b,(j+.5)/pickets)
		var h=height+scenery.randf_range(-.035,.035)
		angled(p+U*h*.5,Vector3(length/pickets*(.56 if open_slats else .945),h,.081),code,basis)
		if open_slats:
			var size=length/pickets*.396
			angled(p+U*h,Vector3(size,size,.081),code,basis*Basis(Z,PI*.25))
	# A solid boundary also prevents dash escapes through decorative gaps.
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(length+.15,height,.148)
	col.transform=Transform3D(basis,mid+U*height*.5)
	solid_body.add_child(col)
	guard_edge(mid,basis,length+.15,.15,7.0)

func terrain():
	var plane=MeshInstance3D.new()
	plane.mesh=PlaneMesh.new()
	plane.mesh.size=Vector2(435,435)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://suburb.gdshader")
	mat.set_shader_parameter("grain",paint)
	plane.mesh.material=mat
	add_child(plane)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(157,.25,82)
	col.position=U*-.125
	col.set_meta("deck",true)
	solid_body.add_child(col)
	var corners=[Vector3(-8,0,25),Vector3(-8,0,12.5),
		at(-1,15,-18),at(-1,43,-18),at(-1,43,-14),at(-1,61,-14),at(-1,61,13),at(-1,56,13),at(-1,56,18),at(-1,16,18),
		Vector3(-9,0,-26),Vector3(9,0,-26),
		at(1,16,-18),at(1,44,-18),at(1,44,-14),at(1,61,-14),at(1,61,14),at(1,54,14),at(1,54,18),at(1,16,18),
		Vector3(8,0,12.5),Vector3(8,0,25)]
	for i in corners.size():
		var a=corners[i]
		var b=corners[(i+1)%corners.size()]
		boundary.append(flat(a))
		var low=i in [0,1,19,20]
		fence(a,b,1.22 if low else 2.21,CREAM if low else WOOD,low)
	layout.courts.bounds=[Rect2(-66,-35,132,65)]
	for s in [-1,1]:
		part(s,26,.017,-7,31,.026,10.7,STUCCO)
		part(s,16,.021,1,9,.03,3.8,STUCCO)
		part(s,28,.022,5,20,.034,14.,"75513a")
		mark(at(s,28,5),Vector3(20,0,14),frame(s),"19343d")
		mark(at(s,28,-7),Vector3(12,0,10),frame(s),"19343d")
	mark(Vector3(0,0,-21),Vector3(17,0,10),I,"19343d")

func gate(p,normal,a,b,cost):
	var root=StaticBody3D.new()
	add_child(root)
	root.position=p
	root.rotation.y=atan2(normal.x,normal.z)
	box(root,U*1.52,Vector3(DOOR+.08,3.04,.22),"435663",true)
	for j in 11:
		box(root,U*(.14+j*.274),Vector3(DOOR,.05,.252),INK)
	for j in range(-5,6):
		box(root,X*j*.38+U*.36,Vector3(.2,.19,.276),"f3ab33")
	box(root,U*1.79,Vector3(3.88,.61,.298),INK)
	for j in [-1,1]: box(root,U*(1.79+j*.296),Vector3(3.91,.039,.32),"f9b443")
	var title=NAMES[b].to_upper()+"   /   "+str(cost)+" P"
	var front=signboard_local(root,1,title)
	var back=signboard_local(root,-1,title)
	var st={"p":p,"kind":"door","id":0,"price":cost,"pair":[a,b],"node":root,"label":front,"back":back,"normal":normal,"shutter":true}
	stations.append(st)
	gates[Vector2i(a,b)]=st

func signboard_local(root,side,word):
	return H.lettering(root,Vector3(0,1.79,.168*side),word,"ffda8b",.00345,"mono",Basis(U,0. if side==1 else PI))

func stairs(s,start,v,width,direction):
	# A smooth inclined collider carries footsteps over the visible treads.
	var mid=start+direction*3.
	var slope=atan2(LEVEL,6.)*direction
	var b=frame(s)*Basis(Z,slope)
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=Vector3(Vector2(6,LEVEL).length(),.14,width)
	shape.transform=Transform3D(b,at(s,mid,v,LEVEL*.5)-b.y*.07)
	shape.set_meta("deck",true)
	solid_body.add_child(shape)
	for j in 20:
		var h=(j+.5)*LEVEL/20.
		part(s,start+(j+.5)*.30*direction,h*.5,v,.302,h,width,WOOD)
		part(s,start+(j+.5)*.30*direction,h-.019,v,.328,.04,width+.012,CREAM)
	mark(at(s,mid,v),Vector3(6,0,width),frame(s),"d09b55")

func platform(s,x,v,width,depth):
	part(s,x,LEVEL*.5,v,width,LEVEL,depth,WOOD,true)
	solid_body.get_child(-1).set_meta("deck",true)
	plan_shapes.pop_back()
	part(s,x,LEVEL-.022,v,width,.045,depth,"ce9c62")

func rail(s,x1,x2,v,h1,h2):
	var a=at(s,x1,v,h1)
	var b=at(s,x2,v,h2)
	var count=ceili(absf(x2-x1)/.32)
	for k in count+1:
		var base=a.lerp(b,float(k)/count)
		pipe(base,base+U*1.13,.031,CREAM)
	for h in [.15,1.12]: pipe(a+U*h,b+U*h,.069,CREAM)
	# One sloped Layer-4 guard lets bullets pass between balusters while blocking jumps.
	# Paint the footprint on the A* grid so zombies stay on the same side.
	var dx=x2-x1
	var dh=h2-h1
	var span=Vector2(dx,dh).length()
	var slope=atan2(dh,dx)
	var mid_h=(h1+h2)*.5
	var col_mid=at(s,(x1+x2)*.5,v,mid_h+.58)
	var col_b=frame(s)*Basis(Z,slope)
	guard_edge(col_mid-U*(0.5+(span*0.0+1.16)*0.5),col_b,span+.08,.16,1.16)
	var ground_mid=at(s,(x1+x2)*.5,v)
	pending_rails.append([Transform3D(frame(s),ground_mid),Vector3(absf(dx)+.08,1.2,.16)])

func window(s,x,y,v,w,h,facing,open=false):
	# Tall picture windows set in cream aluminium frames with projecting sill & drip cap.
	var dx=.17*facing
	if not open: part(s,x+dx,y,v,.08,h,w,PANE)
	for k in [-1,1]:
		part(s,x+dx*1.35,y+h*.5*k,v,.25,.115,w+.28,CREAM)
		part(s,x+dx*1.3,y,v+w*.5*k,.17,h,.116,CREAM)
	part(s,x+dx*1.85,y-h*.5-.065,v,.34,.085,w+.42,CREAM)
	part(s,x+dx*1.65,y+h*.5+.085,v,.29,.075,w+.38,CREAM)
	if not open:
		for j in [-1,1]:
			part(s,x+dx*1.36,y,v+w*.222*j,.061,h,.075,CREAM)
		part(s,x+dx*1.32,y+.21,v,.076,.058,w,CREAM)
		for j in range(5):
			part(s,x+dx*1.29,y+h*.41-j*.102,v,.046,.048,w-.08,"afb198")

func home(s):
	var b=frame(s)
	var wall=MINT if s<0 else YELLOW
	# Front porch, rear kitchen door and the ribbon of windows on the upper floor.
	for x in [18.,38.]:
		var f=-1 if x==18 else 1
		part(s,x,1.58,-1.23,.32,3.16,1.54,BRICK,true)
		part(s,x,1.58,3.76,.32,3.16,2.52,STUCCO,true)
		part(s,x,3.11,1.,.32,.62,3.13,wall,true)
		solid_body.get_child(-1).set_meta("nav_skip",true)
		for k in [-1,1]: part(s,x,1.4,1.+1.47*k,.39,2.8,.098,CREAM)
		part(s,x,5.04,1.5,.32,3.88,7.,wall,true)
		solid_body.get_child(-1).set_meta("nav_skip",true)
		if f<0:
			part(s,x,1.71,8.5,.32,3.42,7.,wall,true)
			# Sill 44 cm above the floor, with clearance for a full jump.
			part(s,x,3.65,8.5,.34,.48,7.,wall,true)
			solid_body.get_child(-1).set_meta("nav_skip",true)
			part(s,x,6.69,8.5,.34,.66,7.,wall,true)
			solid_body.get_child(-1).set_meta("nav_skip",true)
			for k in [-1,1]:
				part(s,x,5.125,8.5+2.89*k,.34,2.47,1.25,wall,true)
				solid_body.get_child(-1).set_meta("nav_skip",true)
			window(s,x,5.125,8.5,4.55,2.47,f,true)
			window(s,x,1.71,8.5,4.,1.62,f)
		else:
			# Keep z∈[8,12] clear of wall nav blockers so the rear stairs stay open.
			part(s,x,1.71,6.5,.32,3.42,3.,wall,true)
			part(s,x,4.94,6.5,.32,4.12,3.,wall,true)
			solid_body.get_child(-1).set_meta("nav_skip",true)
			part(s,x,6.55,10,.32,.94,4.,wall,true)
			solid_body.get_child(-1).set_meta("nav_skip",true)
		window(s,x,5.16,1.55,4.64,1.69,f)
		part(s,x+f*.42,3.32,5,1.27,.18,14.4,CREAM)
		part(s,x+f*1.01,3.23,5,.12,.19,14.42,WOOD)
		for v in [-1.94,12.]:
			part(s,x,3.46,v,.46,6.92,.298,CREAM)
		for v in [-.94,3.26]:
			part(s,x+f*2.35,1.55,v,.17,3.1,.17,CREAM,true)
			part(s,x+f*2.35,.27,v,.34,.54,.34,BRICK)
			# Decorative mid-century wrought-iron porch filigree column (non-blocking, inward of post).
			var fv=v+(.28 if v<1. else -.28)
			pipe(at(s,x+f*2.35,fv,.54),at(s,x+f*2.35,fv,3.04),.018,INK)
			for ji in 5:
				var fy=.76+ji*.46
				pipe(at(s,x+f*2.35,v,fy-.18),at(s,x+f*2.35,fv,fy+.18),.013,INK)
				pipe(at(s,x+f*2.35,fv,fy-.18),at(s,x+f*2.35,v,fy+.18),.013,INK)
		part(s,x+f*1.6,3.12,1.16,3.01,.156,4.99,CREAM)
		part(s,x+f*3.06,3.06,1.16,.16,.21,5.,wall)
		part(s,x+f*1.42,.017,1.16,3.,.03,4.95,STUCCO)
		part(s,x+f*.24,2.22,2.984,.21,.43,.21,"!ffbd6e")
		light(at(s,x+f*1.1,2.98,2.18),"ffb66c",.97,3.3)
	for z in [-2.,12.]:
		if z<0:
			part(s,28.,3.45,z,20.,6.9,.299,wall,true)
		else:
			# Split the outside wall at each accessible upstairs window.
			part(s,28.,1.945,z,20.,3.89,.299,wall,true)
			part(s,28.,6.63,z,20.,.54,.299,wall,true)
			for post in [[19.125,2.25],[25.,2.5],[31.,2.5],[36.875,2.25]]:
				part(s,post[0],5.125,z,post[1],2.47,.299,wall,true)
		part(s,28.,3.39,z,20.36,.22,.441,CREAM)
		for xx in [22.,28.,34.]:
			for h in [1.73,5.25]:
				if z<0 and h<2: continue
				if z>0 and h>2:
					for k in [-1,1]:
						part(s,xx,5.125+k*1.235,z,3.74,.11,.46,CREAM)
						part(s,xx+1.75*k,5.125,z,.12,2.47,.42,CREAM)
					continue
				var side=signf(z)
				part(s,xx,h,z+side*.16,3.5,1.53,.1,PANE)
				for k in [-1,1]:
					part(s,xx,h+k*.772,z+side*.23,3.65,.095,.15,CREAM)
					part(s,xx+1.79*k,h,z+side*.23,.108,1.58,.15,CREAM)
				part(s,xx,h-.835,z+side*.30,3.82,.08,.24,CREAM)
				part(s,xx,h+.845,z+side*.27,3.78,.07,.20,CREAM)
				part(s,xx,h,z+side*.212,.061,1.53,.062,CREAM)
				part(s,xx,h+.135,z+side*.212,3.5,.053,.062,CREAM)
	# A shallow pitched roof with bargeboards, gutters, downspouts, chimney flues & aerial.
	for k in [-1,1]:
		var pitch=Basis(X,k*.189)
		part(s,28,7.61,5+k*3.94,21.64,.211,8.17,ROOF,false,pitch)
		part(s,28,6.84,5+k*7.9,21.78,.27,.189,CREAM)
		part(s,28,6.72,5+k*8.02,21.82,.16,.20,CREAM)
		for f in [-1,1]:
			part(s,28+f*10.83,7.56,5+k*3.91,.158,.428,8.24,CREAM,false,pitch)
			for j in 7:
				var hh=j*.19
				part(s,28+f*10,6.97+hh,5,.31,.215,14.-hh*10.,wall)
	for cx in [18.08,37.92]:
		for cz in [-2.14,12.14]:
			pipe(at(s,cx,cz,6.72),at(s,cx,cz,.22),.055,CREAM)
			pipe(at(s,cx,cz,.24),at(s,cx+(-0.35 if cx<28. else 0.35),cz,.12),.05,CREAM)
	part(s,28,8.38,5,21.8,.19,.29,INK)
	part(s,33.5,7.68,1.66,1.54,3.12,1.15,BRICK)
	part(s,33.5,9.08,1.66,1.72,.18,1.32,BRICK)
	part(s,33.5,9.25,1.66,1.8,.22,1.39,CREAM)
	for fl in [-.36,.36]:
		pipe(at(s,33.5+fl,1.66,9.34),at(s,33.5+fl,1.66,9.72),.17,"b85f3e")
		pipe(at(s,33.5+fl,1.66,9.68),at(s,33.5+fl,1.66,9.76),.20,CREAM)
	pipe(at(s,25.8,8.8,7.65),at(s,25.8,8.8,8.65),.055,INK)
	pipe(at(s,23,4,7.45),at(s,23,4,11.06),.039,INK)
	for j in 5: pipe(at(s,23,3.23,10.+.24*j),at(s,23,4.77,10.+.24*j),.02,INK)
	# Downstairs living area and a raised gallery with two separate exits.
	part(s,28,3.31,1.55,19.86,.17,6.92,CREAM,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(s,24.5,3.45,5.,13.,6.9,.26,STUCCO,true)
	part(s,31.5,3.45,8.,13.,6.9,.26,STUCCO,true)
	part(s,28,6.74,8.5,20,.17,7.,CREAM,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(s,34.5,3.31,6.5,7.,.17,3.,CREAM,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	platform(s,21.5,6.5,7.,3.)
	platform(s,29.5,10,23.,4.)
	stairs(s,31,6.5,3.,-1.)
	stairs(s,47,10,4.,-1.)
	for z in [8.,12.]:
		rail(s,38,41,z,LEVEL,LEVEL)
		rail(s,41,47,z,LEVEL,0.)
		# Clean mid-century steel support post, knee-brace and angled wood stair stringer (non-blocking).
		part(s,40.85,1.72,z,.18,3.44,.18,CREAM)
		part(s,40.85,.16,z,.32,.32,.32,BRICK)
		pipe(at(s,40.85,z,2.25),at(s,38.3,z,3.35),.065,CREAM)
		part(s,44.0,1.72,z,6.88,.22,.11,WOOD,false,Basis(Z,-atan2(3.27,6.0)))
	for u in [21.,28.,35.]:
		var z=2. if u<32 else 4.
		light(at(s,u,z,2.55),"ffd6a2",.48,7.2)
	for x in [23.,31.]:
		light(at(s,x,10.,5.65),"ffe6c4",.56,8.0)
	light(at(s,28.,6.5,5.40),"ffcc91",.56,6.4)
	lounge(s,wall)
	# Single car garage. The roller shutter is its only entrance.
	var id=4 if s<0 else 13
	part(s,28.,1.81,-12.,12.22,3.62,.31,wall,true)
	part(s,34.,1.81,-7.,.31,3.62,10.,wall,true)
	for k in [-1,1]:
		part(s,ENTRY,1.81,-7.+k*3.6,.31,3.62,2.8,wall,true)
		part(s,ENTRY-.21,1.5,-7.+k*2.31,.215,3.,.22,CREAM)
	part(s,ENTRY,3.27,-7.,.33,.68,4.46,CREAM,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(s,28.,3.68,-7.,13.24,.24,10.81,ROOF,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(s,ENTRY-.63,3.54,-7.,.188,.38,10.85,CREAM)
	part(s,ENTRY-.75,3.40,-7.,.18,.15,10.90,CREAM)
	for gz in [-9.42,-4.58]:
		part(s,ENTRY-.28,2.45,gz,.20,.38,.20,INK)
		part(s,ENTRY-.34,2.45,gz,.13,.24,.13,"!ffca7a")
		part(s,ENTRY-.28,2.67,gz,.24,.06,.24,INK)
	gate(at(s,ENTRY,-7),-b.x,6 if s<0 else 10,id,600 if s<0 else 950)
	if s<0:
		var pst=stations[-1]
		pst.label.text="STROM   /   600 P"
		pst.back.text=pst.label.text
		pst.label.modulate=Color("71ffe2")
		pst.back.modulate=Color("71ffe2")
		light(at(s,ENTRY-1.1,-7,2.7),"51ffc3",2.4,5.5)
	light(at(s,27,-7,3.13),"ffbc7c",2.1,5.4)
	for k in [-1,1]:
		part(s,28.,3.44,-7.+k*2.39,3.26,.14,.208,"!ffefcc")
		for i in 3:
			part(s,32.9,.22+i*.388,-7.+k*3.32,1.44,.369,1.24,WOOD,true)

func lounge(s,wall):
	# Invisible collider + minimap footprint matching the slatted walnut divider from interiors.gd.
	var dcol=CollisionShape3D.new()
	dcol.shape=BoxShape3D.new()
	dcol.shape.size=Vector3(.246,2.42,2.84)
	dcol.transform=Transform3D(frame(s),at(s,27.,-.57,1.21))
	solid_body.add_child(dcol)
	mark(at(s,27.,-.57,1.21),Vector3(.246,2.42,2.84),frame(s),"89a7aa")
	preload("res://interiors.gd").new().install(self,s)
	for i in 16:
		for j in 6:
			part(s,28.22+i*.607,.044,-1.57+j*.615,.593,.004,.6,CREAM if (i+j)%2 else ("407574" if s<0 else "374457"))
	part(s,34.,.516,-1.24,6.8,1.04,1.11,wall,true)
	# Stone counter around the sink opening, on top of the original cabinet collider.
	for section in [[30.51,32.66,-1.9,-.58],[33.54,37.49,-1.9,-.58],[32.66,33.54,-1.9,-1.56],[32.66,33.54,-.96,-.58]]:
		part(s,(section[0]+section[1])*.5,1.093,(section[2]+section[3])*.5,section[1]-section[0],.11,section[3]-section[2],CREAM)
	part(s,21.6,3.94,5.63,3.62,.98,.938,WOOD,true)
	solid_body.get_child(-1).set_meta("upper_furniture",true)
	part(s,21.6,4.47,5.68,3.77,.13,1.15,CREAM)

func accents(s):
	var b=frame(s)
	var f=-b.x
	var color="197870" if s<0 else "ae542a"
	# Louvred shutters, timber skirt and a contrasting planter beside the entry.
	for z in [-1.23,4.27,5.69,11.31]:
		part(s,17.737,5.24,z,.163,2.06,.646,color)
		for i in 12: part(s,17.634,4.334+i*.161,z,.063,.071,.584,WOOD)
	for v in [3.81,10.48]:
		part(s,17.451,.282,v,.837,.564,1.74,BRICK,true)
		part(s,17.451,.574,v,.917,.081,1.82,CREAM)
	part(s,17.79,1.86,-1.23,.192,.939,1.046,INK)
	signboard(at(s,17.673,-1.23,1.9),f,"61" if s<0 else "62",.75)
	# Small details on the street side. Keep the centre of each drive clear.
	var post=at(s,13.,-2.62)
	block(post+U*.581,Vector3(.116,1.162,.116),CREAM,b,true)
	# Surface striping gives the driveway a poured-slab grid.
	for i in 6: part(s,11.12+i*1.985,.033,-7.,.033,.005,10.53,"887e71")
	for i in 4: part(s,16.18,.033,-10.97+i*2.682,10.63,.005,.033,"887e71")

func backyard(s):
	var b=frame(s)
	var f=-s
	var color=MINT if s<0 else STUCCO
	# Garden shed and concrete shelter with an open bay facing the lawn.
	var v=f*9.3
	part(s,58,1.66,v,.25,3.32,7.,color,true)
	for j in [-1,1]:
		part(s,55.25,1.66,v+3.46*j,5.75,3.32,.22,color,true)
		part(s,52.4,1.66,v+2.76*j,.22,3.32,1.49,color,true)
		part(s,52.2,1.64,v+2.03*j,.22,3.28,.136,CREAM)
	part(s,55.25,3.42,v,6.83,.24,7.83,ROOF,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(s,55.25,.019,v,5.81,.031,7.,STUCCO)
	part(s,52,2.95,v,.3,.162,3.05,"!ffdd88")
	light(at(s,54,v,2.85),"ffc381",2.63,5.)
	signboard(at(s,51.8,v,3.42),-b.x,"GARDEN SUPPLY" if s<0 else "FALLOUT SHELTER",3.9)
	# Manicured layered mid-century hedgerows (front corner hedge tucked along outer fence, clear of window [22,12]).
	for a in [[39.,-10.3,1.74,4.2],[48.,-4.1*f,5.7,1.45],[59.7,-8.*f,1.84,8.],[37.6,17.2,3.18,1.15],[18.2,17.35,2.8,.95]]:
		var hcol=CollisionShape3D.new()
		hcol.shape=BoxShape3D.new()
		hcol.shape.size=Vector3(a[2],1.35,a[3])
		hcol.transform=Transform3D(b,at(s,a[0],a[1],.675))
		solid_body.add_child(hcol)
		mark(at(s,a[0],a[1]),hcol.shape.size,b,"57757a")
		# Low timber landscape edging curb at base.
		part(s,a[0],.07,a[1],a[2]+.08,.14,a[3]+.08,WOOD)
		# Stepped trimmed hedge body + inset crown.
		part(s,a[0],.70,a[1],a[2]-.04,1.18,a[3]-.04,HEDGE)
		part(s,a[0],1.34,a[1],a[2]-.20,.20,a[3]-.20,HEDGE)
		Details.hedge(self,at(s,a[0],a[1]),b,a[2],a[3])
	for j in 17:
		part(s,20+j*1.25,.017,-14.5+cos(j*.34)*.62,.87,.027,1.18,STUCCO,false,Basis(U,.22*sin(j*.47)))
	for j in 7:
		part(s,41.8+j*1.29,.017,1.2+sin(j*.37)*1.32,.99,.029,1.15,STUCCO)
	# A-frame swing with raised timber sandpit border, gussets & suspended seats.
	var u=51. if s<0 else 52.
	var z=-10. if s<0 else 5.2
	part(s,u,.019,z,5.75,.032,4.3,"e2c28e")
	for k in [-1,1]:
		part(s,u,.09,z+k*2.15,5.92,.18,.18,WOOD)
		part(s,u+k*2.88,.09,z,.18,.18,4.48,WOOD)
		var apex=at(s,u+k*2.35,z,3.04)
		for j in [-1,1]: pipe(apex,at(s,u+k*2.35,z+j*1.48),.069,RED)
		part(s,u+k*2.35,2.94,z,.24,.28,.24,CREAM)
		part(s,u+k*2.35,.86,z,.095,.082,2.2,CREAM)
		for j in [-1,1]: pipe(at(s,u+k*1.03+j*.48,z,3.),at(s,u+k*1.03+j*.48,z-.31*k,.74),.015,INK)
		part(s,u+k*1.03,.71,z-.31*k,1.095,.12,.51,WOOD)
	part(s,u,3.03,z,5.1,.139,.136,RED)
	# Leave the metal frame passable under its crossbar.
	for k in [-1,1]: part(s,u+k*2.35,1.51,z,.13,3.,.13,RED,true)
	# Exact invisible patio table colliders + cached slatted redwood table, chairs, umbrella & kettle grill.
	for a in [[44.,.47,-4.55,.47,.94,.46],[44.,.966,-4.55,2.36,.138,1.66]]:
		var pcol=CollisionShape3D.new()
		pcol.shape=BoxShape3D.new()
		pcol.shape.size=Vector3(a[3],a[4],a[5])
		pcol.transform=Transform3D(b,at(s,a[0],a[2],a[1]))
		solid_body.add_child(pcol)
		mark(at(s,a[0],a[2],a[1]),pcol.shape.size,b,"57757a")
	var pkey="patio set "+str(s)
	var pm=H.new()
	if not H.cache.has(pkey):
		# Slatted redwood tabletop & steel pedestal base.
		pm.box(U*.04,Vector3(.52,.08,.52),INK,H.STEEL,.03)
		pm.cyl(U*.48,.11,.88,INK,H.STEEL,H.VERTICAL,14)
		pm.box(U*.93,Vector3(2.36,.07,1.66),INK,H.STEEL,.05,I,.02)
		for si in 9:
			pm.box(Vector3(0,.985,-.72+si*.18),Vector3(2.32,.042,.15),WOOD,H.WOOD,.012,I,.006)
		pm.ring(U*1.01,.07,.045,.04,CREAM,H.ENAMEL,H.VERTICAL,14)
		# 4 tucked wire-frame patio chairs flush inside the table footprint.
		for cx in [-.62,.62]:
			for cz in [-1,1]:
				var cp=Vector3(cx,0,cz*.58)
				pm.box(cp+U*.48,Vector3(.48,.05,.44),CREAM if cz>0 else color,H.ENAMEL,.02)
				pm.box(cp+Vector3(0,.78,cz*.22),Vector3(.48,.34,.04),CREAM if cz>0 else color,H.ENAMEL,.02)
				for lx in [-.19,.19]:
					for lz in [-.18,.18]:
						pm.rod(cp+Vector3(lx,0,lz),cp+Vector3(lx,.46,lz),.015,INK,H.STEEL,6)
		# Turned wood umbrella pole, 12-ribbed scalloped canopy & brass finial.
		pm.turned(Vector3.ZERO,H.VERTICAL,[[3.18,.045,.85],[3.08,.032],[1.0,.032]],WOOD,H.WOOD,14)
		pm.cyl(U*3.22,.05,.08,"d69f52",H.BRASS,H.VERTICAL,12,.02)
		for i in 12:
			var rot=Basis(U,i*TAU/12.)
			var dir=rot.z
			pm.box(Vector3(dir.x*.94,2.80,dir.z*.94),Vector3(.58,.04,1.94),CREAM if i%2 else color,H.CLOTH,.012,rot*Basis(X,.25))
			pm.rod(U*2.55,Vector3(dir.x*1.82,2.55,dir.z*1.82),.012,WOOD,H.WOOD,6)
		for i in 3:
			pm.cyl(U*(3.02-i*.09),.32+i*.34,.08,color,H.CLOTH,H.VERTICAL,18)
		# Retro 1950s charcoal kettle grill at local x=-1.75 (world at(s, 42.25, -4.55), clear of hedges on both yards!).
		var gp=Vector3(-1.75,0,0)
		pm.turned(gp+U*.72,H.VERTICAL,[[.08,.36],[.0,.35],[-.18,.26],[-.28,.12],[-.31,.03]],"c43b2f" if s<0 else INK,H.ENAMEL,22)
		pm.ring(gp+U*.80,.365,.34,.025,INK,H.STEEL,H.VERTICAL,22)
		pm.cyl(gp+U*.77,.28,.025,"231614",H.RUBBER,H.VERTICAL,18)
		pm.cyl(gp+U*.785,.18,.02,"ff5a18",H.LIGHT,H.VERTICAL,14)
		for gi in 7:
			pm.rod(gp+Vector3(-.30,.80,(gi-3)*.085),gp+Vector3(.30,.80,(gi-3)*.085),.006,"ced7da",H.CHROME,6)
		for li in 3:
			var ang=li*TAU/3.
			var top=gp+Vector3(cos(ang)*.18,.48,sin(ang)*.18)
			var bot=gp+Vector3(cos(ang)*.34,.08 if li<2 else 0.,sin(ang)*.34)
			pm.rod(top,bot,.018,"ced7da",H.CHROME,8)
			if li<2:
				var wb=Basis(U,PI*.5-ang)
				pm.cyl(bot,.08,.04,"1a1e22",H.RUBBER,wb,14,.012)
				pm.cyl(bot+Vector3(cos(ang)*.024,0,sin(ang)*.024),.048,.012,CREAM,H.ENAMEL,wb,12)
		pm.turned(gp+U*.28,H.VERTICAL,[[.03,.24],[.0,.23],[-.02,.18]],"b8c2c5",H.STEEL,16)
		# Cocked domed lid resting off the side rim with wood handle.
		var lrot=Basis(Z,.58)
		var lp=gp+Vector3(-.38,1.02,0)
		pm.turned(lp,lrot*H.VERTICAL,[[.24,.06],[.20,.19],[.11,.31],[.0,.36]],"c43b2f" if s<0 else INK,H.ENAMEL,20)
		pm.box(lp+lrot*U*.28,Vector3(.16,.04,.05),WOOD,H.WOOD,.012,lrot)
	var pnode=pm.attach(self,pkey)
	pnode.transform=Transform3D(b,at(s,44.,-4.55))
	pnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func firehouse():
	for k in [-1,1]:
		part(0,8.52*k,2.29,-21,.34,4.58,10.,RED,true)
		part(0,5.34*k,2.29,-16,6.28,4.58,.33,RED,true)
		part(0,5.35*k,2.13,-15.82,5.37,2.9,.063,"75513a")
		for j in range(10): part(0,5.35*k,.82+j*.288,-15.77,5.28,.028,.049,RED)
		for j in [-1,1]: part(0,5.35*k+2.81*j,2.19,-15.71,.174,4.38,.17,CREAM)
		for j in range(4): part(0,5.35*k-1.91+j*1.27,3.02,-15.724,1.12,.52,.06,PANE)
		part(0,2.47*k,2.82,-15.47,.208,.356,.292,"!ffb951")
		part(0,4.5*k,4.31,-21,2.24,.099,.36,"!ffdd95")
		light(Vector3(4*k,3.75,-20),"ffcf92",2.6,7.7)
	part(0,0,2.29,-25.72,17.,4.58,.34,BRICK,true)
	part(0,0,3.79,-16,4.42,1.58,.33,RED,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(0,0,4.62,-21,18.75,.246,11.31,ROOF,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	part(0,0,4.54,-15.33,18.84,.261,.15,CREAM)
	part(0,0,4.74,-15.85,17.4,.18,.48,CREAM)
	# Mounted brass alarm bell & red roof revolving siren/beacon light.
	pipe(Vector3(-2.47,3.35,-15.82),Vector3(-2.47,3.35,-15.65),.05,"d69f52")
	pipe(Vector3(-2.47,3.35,-15.66),Vector3(-2.47,3.35,-15.56),.18,"d69f52")
	pipe(Vector3(0,4.74,-15.55),Vector3(0,4.90,-15.55),.14,"ced7da")
	pipe(Vector3(0,4.90,-15.55),Vector3(0,5.20,-15.55),.13,"!ff3222")
	part(0,0,.013,-20,17.,.024,11.75,STUCCO)
	# Cached sculpted 1950s red cast-iron fire hydrant on safe corner of firehouse apron (non-blocking).
	var hkey="fire hydrant"
	var hm=H.new()
	if not H.cache.has(hkey):
		hm.cyl(U*.04,.24,.08,RED,H.ENAMEL,H.VERTICAL,16,.012)
		for bi in 6:
			var a=bi*TAU/6.
			hm.cyl(Vector3(cos(a)*.19,.085,sin(a)*.19),.022,.025,"ced7da",H.CHROME,H.VERTICAL,6)
		hm.turned(Vector3.ZERO,H.VERTICAL,[[.86,.06],[.80,.18,.80],[.72,.20],[.66,.16],[.10,.17],[.04,.22]],RED,H.ENAMEL,18)
		hm.cyl(U*.90,.06,.09,"d69f52",H.BRASS,H.VERTICAL,6)
		for s in [-1,1]:
			hm.cyl(Vector3(s*.19,.52,0),.08,.12,RED,H.ENAMEL,H.SIDE,14)
			hm.cyl(Vector3(s*.26,.52,0),.062,.05,"d69f52",H.BRASS,H.SIDE,6)
		hm.cyl(Vector3(0,.48,.20),.10,.12,RED,H.ENAMEL,H.FRONT,14)
		hm.cyl(Vector3(0,.48,.27),.078,.05,"d69f52",H.BRASS,H.FRONT,6)
	var hnode=hm.attach(self,hkey)
	hnode.position=Vector3(-8.15,0,-15.10)
	hnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	signboard(Vector3(0,3.79,-15.697),Z,"FIRE   •   03",3.55)
	gate(Vector3(0,0,-16),Z,8,7,950)

func avenue():
	Vehicles.place(self,Vehicles.BUS_POS,Vehicles.BUS_YAW,"bus")
	Vehicles.place(self,Vehicles.TRUCK_POS,Vehicles.YAW,"truck")
	Vehicles.place(self,at(-1,15,-7),-1.9,"aqua")
	Vehicles.place(self,at(1,15,-7),1.83,"rose")
	Vehicles.place(self,Vehicles.CAR_POS,1.55,"ivory")
	for s in [-1,1]:
		for i in 4:
			if s==1 and i==2: continue
			part(0,7.49*s,.49,13.43+3.26*i,.41,.98,.46,BRICK,true)
			part(0,7.49*s,1.02,13.43+3.26*i,.52,.105,.52,CREAM)
		for z in [12.,-12.]:
			var p=Vector3(s*9.79,0,z)
			pipe(p,p+U*10.4,.136,WOOD)
			block(p+U*4.85,Vector3(.191,9.7,.191),WOOD,I,true)
			for h in [8.52,9.91]:
				block(p+U*h,Vector3(3.48,.128,.21),WOOD)
				for k in [-1,1]: pipe(p+X*1.47*k+U*h,p+X*1.47*k+U*(h+.33),.095,CREAM)
			pipe(p+U*6.6,p+U*7.31-X*s*2.47,.064,INK)
			block(p+U*7.28-X*s*2.47,Vector3(.85,.22,.464),INK)
			block(p+U*7.15-X*s*2.47,Vector3(.67,.084,.359),"!ffdb92")
		for dx in [-1.47,1.47]:
			for j in 3:
				var p=Vector3(9.79*s+dx,10.22,-36.+24*j)
				var prev=p
				for k in range(1,13):
					var next=p+Z*2*k-U*sin(PI*k/12.)*1.38
					pipe(prev,next,.022,INK)
					prev=next
	# Mid-century roadside marquee with chrome boomerang trim, marquee bulbs & 3D Sputnik starburst.
	var b=Basis(U,.659)
	var p=Vector3(-6.78,0,10.95)
	for k in [-1,1]:
		block(p+b.x*1.24*k+U*1.76,Vector3(.17,3.52,.17),CREAM,b,true)
	block(p+U*2.99,Vector3(4.56,1.94,.20),"ced7da",b)
	block(p+U*2.99,Vector3(4.42,1.82,.23),CREAM,b)
	block(p+U*2.99,Vector3(4.24,1.66,.26),"1a635c",b)
	block(p+U*2.74+b.z*.14,Vector3(4.12,.061,.038),"!ffb636",b)
	for bi in 12:
		var bx=-1.98+bi*(3.96/11.)
		for by in [2.14,3.84]:
			block(p+b.x*bx+U*by+b.z*.145,Vector3(.08,.08,.08),"!ffde8a",b)
	signboard(p+U*3.59+b.z*.15,b.z,"Welcome to",1.82,"ffdf99","script")
	signboard(p+U*3.068+b.z*.15,b.z,"NUKETOWN",3.73)
	pop_label=signboard(p+U*2.421+b.z*.15,b.z,"NEVADA  •  POP 00",3.32,"ffdb95","mono")
	var star=p+U*4.04-b.x*1.87+b.z*.201
	var skey="nuketown sputnik"
	var sm=H.new()
	if not H.cache.has(skey):
		sm.turned(Vector3.ZERO,H.VERTICAL,[[.24,.04],[.19,.16],[.0,.25],[-.19,.16],[-.24,.04]],RED,H.ENAMEL,20)
		for ob in [Basis(X,.45)*Basis(Z,.55),Basis(X,-.55)*Basis(Z,-.45)]:
			sm.ring(Vector3.ZERO,.68,.64,.032,"ced7da",H.CHROME,ob,28)
			sm.cyl(ob.x*.66,.065,.065,"ffcb48",H.LIGHT,H.FRONT,12,.02)
		for i in 12:
			var ang=i*TAU/12.+.16
			var d=Vector3(cos(ang),sin(ang),0)
			var ln=.94 if i%2==0 else .58
			sm.rod(d*.22,d*ln,.028 if i%2==0 else .018,"ffac32",H.BRASS,8)
			sm.cyl(d*ln,.055 if i%2==0 else .038,.065,"ffe0ab",H.LIGHT,Basis(Z,ang),10,.02)
	var snode=sm.attach(self,skey)
	snode.transform=Transform3D(b,star)
	snode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	part(0,7.48,1.317,19.5,.26,2.634,3.7,WOOD,true)

func services():
	# Compensate for Armory.mount's +0.53*normal and Mystery.build's +1.52*normal
	# so every rack and the Mystery Box sit flush against its wall face.
	Armory.mount(self,9,{"p":Vector3(7.61,0,19.5),"normal":-X},5,750)
	Armory.mount(self,8,{"p":Vector3(5.35,0,-16.005),"normal":Z},rng.randi_range(12,15),1550)
	for s in [-1,1]:
		var b=frame(s)
		var west=s<0
		var v=-s*9.3
		Armory.mount(self,6 if west else 10,{"p":at(s,18.02,6.17),"normal":-b.x},11 if west else rng.randi_range(16,21),1000 if west else 1300)
		Armory.mount(self,3 if west else 12,{"p":at(s,32.,7.99,LEVEL),"normal":b.z},rng.randi_range(22,25) if west else rng.randi_range(29,31),1950)
		Armory.mount(self,0 if west else 14,{"p":at(s,37.90,4.),"normal":b.x},rng.randi_range(6,10) if west else rng.randi_range(26,28),1700)
		station(at(s,57.,v),"perk",0 if west else 1,R.PRICES[0 if west else 1],-b.x)
		station(at(s,29.24,4.14),"perk",2 if west else 3,R.PRICES[2 if west else 3],-b.z)
		if west: station(at(s,29.,-12.93),"perk",4,R.PRICES[4],-b.z)
		else: station(at(s,28.,-11.07),"perk",5,R.PRICES[5],b.z)
		Armory.supply(self,at(s,40.7,-6.3))
	station(at(-1,32.96,-7),"power",0,0,-frame(-1).x)
	station(at(1,32.85,-7),"bench",0,R.forge_price(0),-frame(1).x)
	add_child(mystery)
	mystery.build(self,{"p":Vector3(0,0,-26.42),"normal":Z})

func mannequins():
	# Sculpted, non-blocking 1950s atomic-test mannequins (cached male & female silhouettes).
	var poses=[
		[Vector3(-7.0,0,10.0),0.6,"c94f3d"],
		[Vector3(6.9,0,8.1),-1.1,"2c8c83"],
		[at(-1,46.0,4.5),1.9,"d8a43e"],
		[at(1,46.5,-2.5),-2.1,"5c7b99"],
		[at(-1,23.5,2.2,.06),0.2,"e0d4be"],
		[at(1,23.8,1.9,.06),-0.3,"b85360"]]
	var skin="e3d3bc"
	var hair_m="4b3426"
	var hair_f="78492c"
	for idx in poses.size():
		var item=poses[idx]
		var coat=item[2]
		var female=idx%2==1
		var key="mannequin "+("f " if female else "m ")+coat
		var mm=H.new()
		if not H.cache.has(key):
			# Chamfered round steel display plinth.
			mm.cyl(U*.025,.28,.05,"52575c",H.STEEL,H.VERTICAL,22,.012)
			mm.ring(U*.05,.25,.22,.015,"ced7da",H.CHROME,H.VERTICAL,20)
			if not female:
				# 1950s Dad: pressed trousers, shoes, rounded suit jacket + shirt V + tie, waving arm & fedora-ish hair.
				for k in [-1,1]:
					mm.box(Vector3(k*.11,.08,.05),Vector3(.10,.08,.22),"261e1a",H.ENAMEL,.03,I,.015)
					mm.turned(X*k*.106,H.VERTICAL,[[.943,.086],[.72,.094],[.51,.072],[.411,.075],[.382,.064],[.152,.069],[.116,.074],[.087,.067]],"303842",H.CLOTH,12)
					mm.rod(Vector3(k*.106,.131,.068),Vector3(k*.106,.67,.085),.005,"555e62",H.CLOTH,4)
				mm.box(Vector3(0,.88,0),Vector3(.38,.18,.24),"2f363d",H.PAINT,.07,I,.03)
				mm.turned(Vector3.ZERO,H.VERTICAL.scaled(Vector3(1.,1.,.594)),[[1.496,.077],[1.439,.219],[1.39,.25],[1.30,.216],[1.106,.178],[.954,.204],[.866,.197]],coat,H.CLOTH,20)
				mm.cyl(U*1.488,.085,.047,CREAM,H.CLOTH,H.VERTICAL,16)
				for k in [-1,1]:
					mm.rod(Vector3(k*.086,1.45,.107),Vector3(k*.014,1.135,.121),.013,coat,H.CLOTH,6)
					mm.box(Vector3(.117*k,1.019,.091),Vector3(.112,.034,.027),coat,H.CLOTH,.008,Basis(U,.38*k))
				for j in 3: mm.cyl(Vector3(0,.958+j*.067,.119),.014,.016,"c99246",H.BRASS,I,8)
				mm.box(Vector3(0,1.31,.11),Vector3(.14,.28,.04),"f5efe2",H.ENAMEL,.02)
				mm.box(Vector3(0,1.25,.134),Vector3(.05,.26,.02),RED,H.PAINT,.012)
				for k in [-1,1]:
					mm.box(Vector3(k*.10,1.31,.12),Vector3(.09,.22,.03),coat,H.PAINT,.015,Basis(Z,-k*.25))
				# Right arm raised waving (+X), left arm relaxed at side (-X).
				mm.rod(Vector3(.22,1.38,0),Vector3(.38,1.52,.04),.055,coat,H.PAINT,10)
				mm.rod(Vector3(.38,1.52,.04),Vector3(.42,1.78,.10),.044,coat,H.PAINT,10)
				mm.turned(Vector3(.42,1.81,.11),H.VERTICAL,[[.06,.03],[.02,.045],[-.04,.032]],skin,H.ENAMEL,12)
				mm.rod(Vector3(-.22,1.38,0),Vector3(-.28,1.10,.02),.055,coat,H.PAINT,10)
				mm.rod(Vector3(-.28,1.10,.02),Vector3(-.24,.84,.08),.044,coat,H.PAINT,10)
				mm.turned(Vector3(-.24,.80,.09),H.VERTICAL,[[.04,.03],[-.04,.035],[-.07,.02]],skin,H.ENAMEL,12)
				# Neck, smooth ovoid plaster head & sculpted 1950s hair wave.
				mm.cyl(Vector3(0,1.52,0),.062,.14,skin,H.ENAMEL,H.VERTICAL,14)
				mm.turned(Vector3(0,1.69,0),H.VERTICAL,[[.14,.04],[.11,.09],[.04,.115],[-.05,.105],[-.11,.075],[-.14,.03]],skin,H.ENAMEL,18)
				mm.turned(Vector3(0,1.73,-.02),H.VERTICAL,[[.11,.05],[.07,.105],[.0,.118],[-.05,.105]],hair_m,H.ENAMEL,16)
			else:
				# 1950s Mom: pumps, tapered calves, flared A-line skirt, waist belt, pearl necklace & bouffant bob.
				for k in [-1,1]:
					mm.box(Vector3(k*.09,.07,.04),Vector3(.085,.07,.19),"241e1d",H.ENAMEL,.026,I,.012)
					mm.turned(X*k*.089,H.VERTICAL,[[.548,.061],[.368,.062],[.176,.038],[.102,.031],[.076,.038]],skin,H.ENAMEL,12)
				mm.turned(Vector3.ZERO,H.VERTICAL,[[1.04,.16],[.86,.24],[.68,.33],[.50,.40],[.46,.38]],coat,H.PAINT,22)
				mm.ring(U*1.04,.175,.15,.045,"f2e8d2",H.ENAMEL,H.VERTICAL,20)
				mm.turned(Vector3.ZERO,H.VERTICAL.scaled(Vector3(1.,1.,.686)),[[1.471,.073],[1.433,.193],[1.373,.207],[1.314,.184],[1.165,.151],[1.047,.138],[1.02,.16]],"f2e8d2",H.CLOTH,20)
				mm.box(U*1.038+Z*.173,Vector3(.097,.058,.022),"c29750",H.BRASS,.009)
				for j in 4: mm.cyl(Vector3(0,1.147+j*.069,.104+j*.011),.013,.018,coat,H.ENAMEL,I,8)
				for j in 20:
					var v=Basis(U,j*TAU/20.).z
					mm.rod(v*.238+U*.86,v*.394+U*.516,.011,coat,H.CLOTH,5)
				mm.ring(Vector3(0,1.44,.01),.088,.070,.022,"f7f3ea",H.ENAMEL,Basis(X,.22),16)
				# Left arm hand-on-hip (-X), right arm raised softly (+X).
				mm.rod(Vector3(-.18,1.38,0),Vector3(-.32,1.20,-.02),.044,"f2e8d2",H.PAINT,10)
				mm.rod(Vector3(-.32,1.20,-.02),Vector3(-.19,1.03,.04),.036,skin,H.ENAMEL,10)
				mm.rod(Vector3(.18,1.38,0),Vector3(.34,1.34,.08),.044,"f2e8d2",H.PAINT,10)
				mm.rod(Vector3(.34,1.34,.08),Vector3(.38,1.58,.14),.036,skin,H.ENAMEL,10)
				mm.turned(Vector3(.38,1.62,.15),H.VERTICAL,[[.05,.028],[.01,.040],[-.04,.028]],skin,H.ENAMEL,12)
				# Neck, smooth ovoid head & 1950s bouffant bob coiffure.
				mm.cyl(Vector3(0,1.50,0),.054,.14,skin,H.ENAMEL,H.VERTICAL,14)
				mm.turned(Vector3(0,1.66,0),H.VERTICAL,[[.13,.035],[.10,.085],[.03,.108],[-.05,.098],[-.10,.070],[-.13,.025]],skin,H.ENAMEL,18)
				mm.turned(Vector3(0,1.70,-.03),H.VERTICAL,[[.12,.055],[.07,.118],[-.02,.135],[-.11,.125],[-.15,.085]],hair_f,H.ENAMEL,18)
			# Moulded ears, brows, nose, jaw and period sunglasses on the display heads.
			var head=U*(1.66 if female else 1.69)
			var hair=hair_f if female else hair_m
			for k in [-1,1]:
				var eye=head+X*.05*k+Z*.106
				mm.cyl(head+X*.105*k-U*.009,.031,.023,skin,H.ENAMEL,H.SIDE,12,.006)
				mm.rod(head+X*.085*k-U*.059+Z*.014,head+X*.031*k-U*.104+Z*.062,.023,skin,H.ENAMEL)
				mm.box(eye,Vector3(.097,.058,.033),hair,H.ENAMEL,.022,Basis(Z,k*.131),.006)
				mm.box(eye+Z*.017,Vector3(.081,.042,.016),"243339",H.GLASS,.017,Basis(Z,k*.131))
				mm.rod(eye+X*k*.046,head+X*k*.114+U*.013,.008,hair,H.ENAMEL,6)
				if female:
					mm.cyl(head+X*.108*k-U*.049+Z*.014,.014,.025,CREAM,H.ENAMEL,I,8)
			mm.rod(head+Z*.124-U*.031,head+Z*.093+U*.012,.017,skin,H.ENAMEL)
			mm.rod(head+Z*.11+U*.012-X*.028,head+Z*.11+U*.012+X*.028,.009,INK,H.ENAMEL,6)
			mm.rod(head+Z*.084-U*.07-X*.027,head+Z*.084-U*.07+X*.027,.006,RED if female else "a37962",H.ENAMEL,6)
			if not female:
				var brim=head+U*.096
				mm.turned(brim,H.VERTICAL,[[.125,.085],[.092,.114],[.015,.134],[.006,.189],[-.007,.191]],"736047",H.CLOTH,22)
				mm.ring(brim+U*.036,.136,.112,.034,"42302a",H.CLOTH,H.VERTICAL,20)
			var palm=Vector3(.38,1.62,.15) if female else Vector3(.42,1.81,.11)
			for j in 4:
				mm.rod(palm+X*(j-1.5)*.016,palm+U*(.107-.014*absf(j-1.3))+X*(j-1.5)*.024,.011,skin,H.ENAMEL,6)
			mm.rod(palm-X*.015,palm-X*.062+U*.047,.015,skin,H.ENAMEL,8)
		var mn=mm.attach(self,key)
		mn.transform=Transform3D(Basis(U,item[1]),item[0])
		mn.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func aerial(p,h):
	var tip=p+U*h
	for i in 3:
		var b=Basis(U,i*TAU/3)
		var a=p+b.z*h*.099
		var c=p+(Basis(U,TAU/3)*b.z)*h*.099
		pipe(a,tip,.097,INK)
		for j in 10:
			var start=a.lerp(tip,j*.09)
			pipe(start,c.lerp(tip,j*.09),.052,INK)
			pipe(start,c.lerp(tip,(j+1)*.09),.043,INK)
	pipe(tip,tip+U*.35,.129,"!ff4121")

func outside_clear(q,pad,avoid_rects,avoid_pts):
	if absf(q.x)<10.5 and q.y>10.: return false
	for off in [Vector2.ZERO,Vector2(pad,pad),Vector2(-pad,pad),Vector2(pad,-pad),Vector2(-pad,-pad)]:
		if Geometry2D.is_point_in_polygon(q+off,boundary): return false
	for r in avoid_rects:
		if absf(q.x-r[0])<r[2] and absf(q.y-r[1])<r[3]: return false
	for pt in avoid_pts:
		if q.distance_squared_to(Vector2(pt[0],pt[1]))<pt[2]: return false
	return true

func surroundings():
	aerial(Vector3(-6,0,-29),19.)
	aerial(Vector3(49,0,-53),32.)
	aerial(Vector3(-82,0,15),35.)
	# 12 pastel mid-century bungalows framing the outer neighborhood (purely visual, no colliders).
	var pastels=["c9a882","8ab5ac","d4a589","a6b89e","d8c088","9cb3ba"]
	var bpositions=[
		Vector3(-24,0,32),Vector3(24,0,32),
		Vector3(-33,0,-44),Vector3(33,0,-44),
		Vector3(-79,0,-16),Vector3(79,0,-16),
		Vector3(-24,0,56),Vector3(24,0,56),
		Vector3(-56,0,22),Vector3(56,0,22),
		Vector3(-68,0,-48),Vector3(68,0,-48)
	]
	var avoid_rects=[]
	for bi in bpositions.size():
		var pos=bpositions[bi]
		var sid=pastels[bi%pastels.size()]
		var face_z=-1. if pos.z>0 else 1.
		avoid_rects.append([pos.x,pos.z,13.5,11.5])
		block(pos+U*2.15,Vector3(19,4.3,15),sid)
		for k in [-1,1]:
			block(pos+U*4.8+Z*k*4,Vector3(20,.27,8.35),ROOF,Basis(X,k*.16))
			block(pos+U*4.18+Z*k*8.05,Vector3(20.1,.24,.18),CREAM)
			block(pos+Z*k*7.52+U*2.1,Vector3(13,1.67,.1),PANE)
			for i in range(-4,5): block(pos+Z*k*7.6+U*2.1+X*1.6*i,Vector3(.1,1.88,.14),CREAM)
		# Covered porch overhang, cream support posts, front door & glowing warm porch lamp.
		block(pos+Vector3(0,2.75,face_z*8.8),Vector3(5.6,.18,2.6),CREAM)
		for px in [-2.55,2.55]:
			block(pos+Vector3(px,1.38,face_z*9.85),Vector3(.16,2.76,.16),CREAM)
		block(pos+Vector3(0,1.15,face_z*7.56),Vector3(1.25,2.3,.12),WOOD)
		block(pos+Vector3(1.25,1.85,face_z*7.68),Vector3(.18,.32,.18),"!ffca7a")
		# Brick chimney & cap.
		block(pos+Vector3(4.5,5.5,-1.5),Vector3(1.4,2.6,1.2),BRICK)
		block(pos+Vector3(4.5,6.85,-1.5),Vector3(1.65,.22,1.45),CREAM)
		# Poured concrete driveway slab, visual yard hedges & flanking low white picket fence segments.
		var drv_s=-1. if pos.x>0 else 1.
		block(pos+Vector3(drv_s*6.2,.02,face_z*11.2),Vector3(4.6,.04,7.8),STUCCO)
		avoid_rects.append([pos.x+drv_s*6.2,pos.z+face_z*11.2,3.4,5.0])
		block(pos+Vector3(-drv_s*9.8,.62,0),Vector3(.95,1.24,14.8),HEDGE)
		block(pos+Vector3(0,.55,face_z*10.8)-X*drv_s*3.2,Vector3(9.0,1.1,.12),CREAM)
		# Park cached classic 1950s cars on 6 bungalow driveways (purely visual, zero colliders).
		if bi in [0,1,2,3,6,9]:
			var ckey=["nevada aqua","nevada rose","nevada ivory"][bi%3]
			if H.cache.has(ckey):
				var parked=H.new().attach(self,ckey)
				parked.transform=Transform3D(Basis(U,0. if face_z>0 else PI),pos+Vector3(drv_s*6.2,.03,face_z*11.2))
				parked.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bi<4 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Continue utility poles & sagging power lines down the southern approach avenue (z=36, 60).
	for s in [-1,1]:
		for z in [36.,60.]:
			var pp=Vector3(s*9.79,0,z)
			pipe(pp,pp+U*10.4,.136,WOOD)
			block(pp+U*4.85,Vector3(.191,9.7,.191),WOOD)
			for h in [8.52,9.91]:
				block(pp+U*h,Vector3(3.48,.128,.21),WOOD)
				for k in [-1,1]: pipe(pp+X*1.47*k+U*h,pp+X*1.47*k+U*(h+.33),.095,CREAM)
			pipe(pp+U*6.6,pp+U*7.31-X*s*2.47,.064,INK)
			block(pp+U*7.28-X*s*2.47,Vector3(.85,.22,.464),INK)
			block(pp+U*7.15-X*s*2.47,Vector3(.67,.084,.359),"!ffdb92")
		for dx in [-1.47,1.47]:
			for z0 in [12.,36.]:
				var start_p=Vector3(9.79*s+dx,10.22,z0)
				var prev_p=start_p
				for k in range(1,13):
					var next_p=start_p+Z*2.*k-U*sin(PI*k/12.)*1.38
					pipe(prev_p,next_p,.022,INK)
					prev_p=next_p
	# Southern Road Security Checkpoint outside south fence (z=30.5..36.2, purely visual).
	var booth=Vector3(-9.5,0,30.5)
	block(booth+U*.55,Vector3(2.4,1.1,2.4),CREAM)
	block(booth+U*1.65,Vector3(2.26,1.1,2.26),PANE)
	block(booth+U*1.65,Vector3(1.1,.7,.15),"!ffd58a")
	for cx in [-1.1,1.1]:
		for cz in [-1.1,1.1]:
			block(booth+Vector3(cx,1.65,cz),Vector3(.16,1.12,.16),CREAM)
	block(booth+U*2.42,Vector3(3.25,.28,3.25),ROOF)
	block(booth+U*2.28,Vector3(3.32,.14,3.32),CREAM)
	pipe(booth+U*2.56,booth+U*2.90,.13,"!ff3b22")
	# Striped drop-arm barrier & concrete jersey blocks across south road at z=32.5.
	block(Vector3(-6.2,.55,32.5),Vector3(.42,1.1,.42),INK)
	for j in 12:
		block(Vector3(-5.5+j*.85,.98,32.5),Vector3(.82,.14,.10),YELLOW if j%2==0 else INK)
	for jx in [-7.2,7.2]:
		block(Vector3(jx,.42,32.5),Vector3(1.8,.84,.68),STUCCO)
	if H.cache.has("nevada ivory"):
		var patrol=H.new().attach(self,"nevada ivory")
		patrol.transform=Transform3D(Basis(U,-.35),Vector3(3.2,0,36.2))
		patrol.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	avoid_rects.append([-9.5,30.5,3.5,3.5])
	# Iconic Nevada Test Site landmarks (purely visual, no colliders).
	# 1) Municipal Water Tower at (-18, 0, -58), height ~25m.
	var wt_pos=Vector3(-18,0,-58)
	var wt_key="nevada water tower"
	var wm=H.new()
	if not H.cache.has(wt_key):
		for lx in [-1,1]:
			for lz in [-1,1]:
				var bot=Vector3(lx*4.6,0,lz*4.6)
				var top=Vector3(lx*3.2,16.0,lz*3.2)
				wm.rod(bot,top,.22,"586268",H.STEEL,10)
				wm.box(bot+U*.28,Vector3(.9,.56,.9),STUCCO,H.PAINT,.04)
		for level in [5.5,11.0]:
			var frac=level/16.0
			var hw=lerpf(4.6,3.2,frac)
			for s in [-1,1]:
				wm.rod(Vector3(-hw,level,s*hw),Vector3(hw,level,s*hw),.10,"4e575d",H.STEEL,8)
				wm.rod(Vector3(s*hw,level,-hw),Vector3(s*hw,level,hw),.10,"4e575d",H.STEEL,8)
		for s in [-1,1]:
			wm.rod(Vector3(-4.6,0,s*4.6),Vector3(3.9,5.5,s*3.9),.07,"4e575d",H.STEEL,6)
			wm.rod(Vector3(4.6,0,s*4.6),Vector3(-3.9,5.5,s*3.9),.07,"4e575d",H.STEEL,6)
			wm.rod(Vector3(-3.9,5.5,s*3.9),Vector3(3.55,11.,s*3.55),.07,"4e575d",H.STEEL,6)
			wm.rod(Vector3(3.9,5.5,s*3.9),Vector3(-3.55,11.,s*3.55),.07,"4e575d",H.STEEL,6)
		wm.cyl(U*7.0,.62,14.0,"6e787e",H.STEEL,H.VERTICAL,18)
		wm.ring(U*15.9,4.65,3.80,.14,"586268",H.STEEL,H.VERTICAL,28)
		wm.ring(U*17.0,4.62,4.52,.07,"ced7da",H.CHROME,H.VERTICAL,28)
		for j in 12:
			var a=j*TAU/12.
			wm.rod(Vector3(cos(a)*4.57,15.9,sin(a)*4.57),Vector3(cos(a)*4.57,17.0,sin(a)*4.57),.045,"ced7da",H.CHROME,6)
		# Tank rows strictly top-to-bottom for outward normals.
		wm.turned(U*16.0,H.VERTICAL,[[9.0,.08],[8.5,.65],[7.0,2.15],[5.5,3.55],[4.6,3.95],[4.3,3.82],[.0,3.82],[-.8,3.62],[-1.7,2.85],[-2.3,1.55],[-2.55,.45]],"dcd6c8",H.ENAMEL,28)
		wm.cyl(U*25.25,.18,.45,"ff3b22",H.LIGHT,H.VERTICAL,12,.04)
	var wt_node=wm.attach(self,wt_key)
	wt_node.position=wt_pos
	wt_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	signboard(wt_pos+Vector3(0,18.2,3.90),Z,"SITE B",4.2,"b03931")
	# 2) Atomic Shot / Blast-Monitoring Gantry Tower at (16, 0, -64), height ~30m.
	var st_pos=Vector3(16,0,-64)
	for lx in [-1,1]:
		for lz in [-1,1]:
			var b0=st_pos+Vector3(lx*3.6,0,lz*3.6)
			var t0=st_pos+Vector3(lx*1.7,27.0,lz*1.7)
			pipe(b0,t0,.14,INK)
			for lv in [6.5,13.0,19.5,26.0]:
				var hw=lerpf(3.6,1.7,lv/27.0)
				if lx==1: pipe(st_pos+Vector3(-hw,lv,lz*hw),st_pos+Vector3(hw,lv,lz*hw),.07,INK)
				if lz==1: pipe(st_pos+Vector3(lx*hw,lv,-hw),st_pos+Vector3(lx*hw,lv,hw),.07,INK)
	for s in [-1,1]:
		for lv in [0.,6.5,13.0,19.5]:
			var h0=lerpf(3.6,1.7,lv/27.0)
			var h1=lerpf(3.6,1.7,(lv+6.5)/27.0)
			pipe(st_pos+Vector3(-h0,lv,s*h0),st_pos+Vector3(h1,lv+6.5,s*h1),.05,INK)
			pipe(st_pos+Vector3(h0,lv,s*h0),st_pos+Vector3(-h1,lv+6.5,s*h1),.05,INK)
	block(st_pos+U*28.5,Vector3(4.6,3.2,4.6),ROOF)
	block(st_pos+U*27.0,Vector3(5.6,.18,5.6),CREAM)
	block(st_pos+U*28.7+Z*2.32,Vector3(3.2,1.1,.12),PANE)
	pipe(st_pos+U*30.1,st_pos+U*33.5,.09,INK)
	pipe(st_pos+U*33.5,st_pos+U*34.0,.18,"!ff3b22")
	# 3) Concrete Blast-Observation Bunker at (4, 0, -40).
	var bk_pos=Vector3(4,0,-40)
	block(bk_pos+U*1.55,Vector3(10.5,3.1,6.2),STUCCO)
	block(bk_pos+U*3.22,Vector3(11.3,.32,7.0),ROOF)
	block(bk_pos+Vector3(0,2.25,3.12),Vector3(7.6,.48,.16),INK)
	block(bk_pos+Vector3(-3.8,1.15,3.14),Vector3(1.25,2.3,.12),WOOD)
	pipe(bk_pos+Vector3(2.8,3.38,-1.2),bk_pos+Vector3(2.8,4.6,-1.2),.22,INK)
	pipe(bk_pos+Vector3(2.8,4.6,-1.2),bk_pos+Vector3(2.8,4.85,-1.2),.34,CREAM)
	pipe(bk_pos+Vector3(-1.5,3.38,0),bk_pos+Vector3(-1.5,5.2,0),.09,INK)
	block(bk_pos+Vector3(-1.5,5.3,.25),Vector3(.9,.65,.22),CREAM,Basis(X,-.28))
	var avoid_pts=[[-6,-29,64.],[49,-53,64.],[-82,15,64.],[-18,-58,64.],[16,-64,64.],[4,-40,64.]]
	# Layered, stratified red-rock Nevada mesas outside bungalows and landmarks, statically cached.
	if desert_ridge==null:
		var ridges=FastNoiseLite.new()
		ridges.seed=141
		ridges.frequency=.021
		ridges.fractal_octaves=5
		var mesh=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var bands=[]
		# Eroded talus slopes below three bands of steep escarpments.
		var radii=[90.,104.,111.,114.,115.,117.,121.,129.,135.,137.,138.,140.,145.,151.,157.,159.,160.,161.,165.,177.,183.,188.,194.,198.,204.,226.]
		var heights=[-1.5,1.1,3.,4.,6.,6.4,6.6,7.5,9.,11.,14.,14.5,14.7,15.5,16.,17.,20.,22.,23.,23.4,25.,26.,29.,30.,30.,12.]
		var slices=480
		for j in radii.size():
			var ring=[]
			for i in slices:
				var a=TAU*i/slices
				var dir=Vector3(sin(a),0,cos(a))
				var spine=dir*156.
				var fold=ridges.get_noise_2d(spine.x,spine.z)
				var ravine=ridges.get_noise_2d(spine.x*4.,spine.z*4.)
				var p=dir*(radii[j]+fold*15.+ravine*5.)
				var rough=ridges.get_noise_2d(p.x,p.z)
				var cap=clampf(1.+rough*.67+.23*sin(9.*a)+ravine*.14,.55,1.22)
				p.y=heights[j]*cap+.57*ridges.get_noise_2d(p.z*3.,p.x*3.)
				ring.append(p)
			bands.append(ring)
		for j in range(1,bands.size()):
			for i in slices:
				var k=(i+1)%slices
				for p in [bands[j-1][i],bands[j-1][k],bands[j][i],bands[j][i],bands[j-1][k],bands[j][k]]:
					var layer=smoothstep(-1.,1.,sin(p.y*1.19+p.x*.045))
					var crest=smoothstep(10.,26.,p.y)
					var c=Color("7d4d38").lerp(Color("ba855c"),layer).lerp(Color("d4aa82"),crest*.48).srgb_to_linear()
					mesh.set_color(c)
					mesh.add_vertex(p)
		mesh.generate_normals()
		var rock=StandardMaterial3D.new()
		rock.vertex_color_use_as_albedo=true
		rock.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.set_material(rock)
		desert_ridge=mesh.commit()
	var ridge=MeshInstance3D.new()
	ridge.mesh=desert_ridge
	ridge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ridge)
	# Cached suburban shade trees filling green outer yard strips around bungalows.
	var tkey="suburb tree"
	var tm=H.new()
	if not H.cache.has(tkey):
		tm.turned(Vector3.ZERO,H.VERTICAL,[[3.3,.16],[2.1,.24],[.3,.32],[.0,.42]],"6d4c37",H.PAINT,12)
		for br in 3:
			var ang=br*TAU/3.+.35
			var tip=Vector3(cos(ang)*1.35,4.35,sin(ang)*1.35)
			tm.rod(U*2.55,tip,.12,"6d4c37",H.PAINT,8)
			Details.crown(tm,tip+U*.58,178+br)
		tm.rod(U*3.1,U*5.4,.109,"6d4c37",H.WOOD,8)
		Details.crown(tm,U*5.8,796)
	# Independent of the cached ridge mesh and of fence geometry.
	scenery.seed=8154
	var placed_trees=0
	for attempt in 90:
		if placed_trees>=26: break
		var tp=Vector3(scenery.randf_range(-78.,78.),0,scenery.randf_range(-52.,64.))
		if not outside_clear(Vector2(tp.x,tp.z),4.2,avoid_rects,avoid_pts): continue
		var tn=tm.attach(self,tkey)
		var sc=scenery.randf_range(.85,1.30)
		tn.transform=Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(sc,sc,sc)),tp)
		tn.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if tp.length()<68. else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		placed_trees+=1
	# Cached desert sandstone boulders across 360° perimeter desert floor.
	var rkeys=["desert rock a","desert rock b"]
	for ri in 2:
		var rm=H.new()
		if not H.cache.has(rkeys[ri]):
			var col="a97655" if ri==0 else "8e5e43"
			rm.box(U*.85,Vector3(3.0,1.7,2.4),col,H.PAINT,.55,Basis(U,.3)*Basis(Z,.12),.28,2)
			rm.box(Vector3(1.4,.52,.8),Vector3(1.8,1.04,1.6),"8e5e43" if ri==0 else "a97655",H.PAINT,.35,Basis(U,-.45),.2,2)
			rm.box(Vector3(-1.1,.42,-.9),Vector3(1.4,.84,1.3),col,H.PAINT,.28,Basis(X,.18),.18,2)
			rm.finish_mesh(rkeys[ri])
	var placed_rocks=0
	for attempt in 130:
		if placed_rocks>=48: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(52.,92.)
		var rp=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if not outside_clear(Vector2(rp.x,rp.z),4.0,avoid_rects,avoid_pts): continue
		var rn=H.new().attach(self,rkeys[placed_rocks%2])
		var rsc=scenery.randf_range(.75,1.85)
		rn.transform=Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(rsc,rsc*scenery.randf_range(.7,1.25),rsc)),rp)
		rn.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		placed_rocks+=1
	# Cached desert scrub & yucca bushes across entire 360° perimeter.
	var sckey="desert scrub"
	var scm=H.new()
	if not H.cache.has(sckey):
		for si in 7:
			var ang=si*TAU/7.
			var tilt=Basis(U,ang)*Basis(X,.48)
			scm.box(Vector3(cos(ang)*.32,.36,sin(ang)*.32),Vector3(.26,.72,.16),"5d6e43" if si%2==0 else "738052",H.PAINT,.08,tilt)
		scm.turned(U*.42,H.VERTICAL,[[.42,.18],[.22,.56],[-.12,.68],[-.38,.32]],"5d6e43",H.PAINT,10)
	var placed_scrub=0
	for attempt in 220:
		if placed_scrub>=95: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(46.,94.)
		var sp=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if not outside_clear(Vector2(sp.x,sp.z),3.5,avoid_rects,avoid_pts): continue
		var sn=scm.attach(self,sckey)
		var ssc=scenery.randf_range(.7,1.55)
		sn.transform=Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(ssc,ssc,ssc)),sp)
		sn.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		placed_scrub+=1
	# Expanded 360° Joshua trees filling east, west, north & south flanks.
	for j in 115:
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(48.,92.)
		var p=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if not outside_clear(Vector2(p.x,p.z),4.5,avoid_rects,avoid_pts): continue
		var h=scenery.randf_range(2.2,5.4)
		var fork=p+U*h
		pipe(p,fork,.177,WOOD)
		for a in 4:
			var d=Basis(U,j+a*2.39).z
			var branch=fork+d*scenery.randf_range(.27,1.66)+U*scenery.randf_range(-.26,.77)
			var tip=branch+U*scenery.randf_range(.36,1.63)
			pipe(fork-U*(h*.22),branch,.117,WOOD)
			pipe(branch,tip,.11,WOOD)
			for k in 8:
				var turn=Basis(U,k*2.399)*Basis(X,scenery.randf_range(-1.,1.))
				angled(tip+turn.y*.371,Vector3(.191,1.37,.124),HEDGE,turn)

func entries():
	# Exit vectors point away from the border, into clear space.
	for s in [-1,1]:
		for a in [[58,0,-1,0],[44,14.7,-1,0],[36,-15.,-1,0],[31.,2.26,1,0],[27.,-8.9,0,1],[25,14.8,-1,0],[19,-14.8,0,1],[13,5.75,0,-1],[49,1.2,-1,0],[43,-10,0,1],[33.,10.11,-1,0]]:
			hatch(s,a)
	hatch(1,[54.2,-9.3,-1,0])
	for a in [[-4.9,19,0,-1],[5.3,10.,-1,0],[6.36,-13.,-1,0],[-8.75,-2.36,1,0],[-5.66,-21.,1,0]]:
		hatch(0,a)

func hatch(s,a):
	var p=at(s,a[0],a[1])
	p.y=ground(p)
	var dir=frame(s)*Vector3(a[2],0,a[3])*3.7
	arrivals.add_hatch(self,room(p),p+dir,-dir,atan2(dir.x,dir.z))

func draw_plan(hud,here):
	var outline=PackedVector2Array()
	for q in boundary: outline.append(hud.projected(q))
	hud.draw_colored_polygon(outline,Color("28493e"))
	outline.append(outline[0])
	hud.draw_polyline(outline,Color("85aba1"),1.8,true)
	var origin=hud.projected(Vector2.ZERO)
	hud.draw_line(origin,hud.projected(Vector2(0,24.9)),Color("476168"),hud.map_scale*13)
	hud.draw_circle(origin,12.6*hud.map_scale,Color("476168"))
	for shape in plan_shapes:
		var poly=PackedVector2Array()
		for q in shape[0]: poly.append(hud.projected(q))
		hud.draw_colored_polygon(poly,shape[1])
	for gate_data in gates.values(): hud.draw_circle(hud.projected(flat(gate_data.p)),4.7,hud.MUTED)
	for i in 16:
		var p=hud.projected(flat(center(i)))
		if i==here: p+=Vector2(-18,-11)
		hud.draw_circle(p,11,Color("103040") if i!=here else Color("ad562a"))
		hud.txt(p.x,p.y+5,"%02d"%(i+1),14,Color.WHITE if i in opened else hud.MUTED,hud.mono,.5)

