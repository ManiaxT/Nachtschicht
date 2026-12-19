extends "res://yard.gd"

# Coordinates in metres, origin at the turning circle. Each house uses the
# same right-handed frame: x into its yard, -z towards its attached garage.
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const H=preload("res://workshop.gd")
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
	if absf(p.x)<9 and p.z<0: return Vehicles.cargo_height(truck_frame.affine_inverse()*p)
	var q=p*frames[-1 if p.x<0 else 1]
	if q.z<5 or q.z>12 or q.x<18: return 0.
	if q.z<8: return LEVEL*clampf((31.-q.x)/6.,0.,1.)
	return LEVEL*clampf((47.-q.x)/6.,0.,1.)

func walk_surface(loc,next):
	var result=super.walk_surface(loc,next)
	if absf(result.x)<9 and result.z<0:
		result.y=Vehicles.climbing_height(truck_frame.affine_inverse()*result)
	return result

func material(code):
	if materials.has(code): return materials[code]
	if code not in [MINT,YELLOW,CREAM,WOOD,ROOF,RED,BRICK,STUCCO,HEDGE,PANE,"75513a","afb198","ce9c62","65766a"]: return super.material(code)
	var m=ShaderMaterial.new()
	m.shader=preload("res://siding.gdshader")
	m.set_shader_parameter("tint",Color(code))
	m.set_shader_parameter("grain",paint)
	var kind=0
	if code==BRICK: kind=1
	elif code==ROOF: kind=2
	elif code==WOOD: kind=3
	elif code in ["75513a","ce9c62"]: kind=7
	elif code==PANE: kind=4
	elif code==HEDGE: kind=5
	elif code in [MINT,YELLOW,RED]: kind=6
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
	surroundings()
	entries()
	bake()
	lanes.build(self)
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
	# A solid boundary also prevents dash escapes through decorative gaps.
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(length+.15,height,.148)
	col.transform=Transform3D(basis,mid+U*height*.5)
	solid_body.add_child(col)
	guard_edge(mid,basis,length+.15,.15)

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
	var st={"p":p,"kind":"door","id":0,"price":cost,"pair":[a,b],"node":root,"label":front,"back":back,"normal":normal}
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
	# Extend to the ground to keep pathfinding on the same side as the player.
	var segments=1 if h1==h2 else 16
	var length=absf(x2-x1)/segments
	for k in segments:
		var t=(k+.5)/segments
		var p=at(s,lerpf(x1,x2,t),v)
		var top=lerpf(h1,h2,t)
		var shape=CollisionShape3D.new()
		shape.shape=BoxShape3D.new()
		shape.shape.size=Vector3(length+.018,top+1.16,.145)
		shape.transform=Transform3D(frame(s),p+U*shape.shape.size.y*.5)
		solid_body.add_child(shape)
		guard_edge(p+U*top,frame(s),length+.018,.16)

func window(s,x,y,v,w,h,facing,open=false):
	# Tall picture windows set in cream aluminium frames.
	var dx=.17*facing
	if not open: part(s,x+dx,y,v,.08,h,w,PANE)
	for k in [-1,1]:
		part(s,x+dx*1.35,y+h*.5*k,v,.25,.115,w+.28,CREAM)
		part(s,x+dx*1.3,y,v+w*.5*k,.17,h,.116,CREAM)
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
		for k in [-1,1]: part(s,x,1.4,1.+1.47*k,.39,2.8,.098,CREAM)
		part(s,x,5.04,1.5,.32,3.88,7.,wall,true)
		part(s,x,1.71,8.5,.32,3.42,7.,wall,true)
		if f<0:
			# Sill 44 cm above the floor, with clearance for a full jump.
			part(s,x,3.65,8.5,.34,.48,7.,wall,true)
			part(s,x,6.69,8.5,.34,.66,7.,wall,true)
			for k in [-1,1]: part(s,x,5.125,8.5+2.89*k,.34,2.47,1.25,wall,true)
			window(s,x,5.125,8.5,4.55,2.47,f,true)
			window(s,x,1.71,8.5,4.,1.62,f)
		else:
			part(s,x,4.94,6.5,.32,4.12,3.,wall,true)
			part(s,x,6.55,10,.32,.94,4.,wall,true)
			window(s,x,1.75,9.97,2.5,1.42,f)
		window(s,x,5.16,1.55,4.64,1.69,f)
		part(s,x+f*.42,3.32,5,1.27,.18,14.4,CREAM)
		part(s,x+f*1.01,3.23,5,.12,.19,14.42,WOOD)
		for v in [-1.94,12.]:
			part(s,x,3.46,v,.46,6.92,.298,CREAM)
		for v in [-.94,3.26]:
			part(s,x+f*2.35,1.55,v,.17,3.1,.17,CREAM,true)
			part(s,x+f*2.35,.27,v,.34,.54,.34,BRICK)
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
				part(s,xx,h,z+side*.212,.061,1.53,.062,CREAM)
				part(s,xx,h+.135,z+side*.212,3.5,.053,.062,CREAM)
	# A shallow pitched roof with bargeboards, chimney, aerial and eaves.
	for k in [-1,1]:
		var pitch=Basis(X,k*.189)
		part(s,28,7.61,5+k*3.94,21.64,.211,8.17,ROOF,false,pitch)
		part(s,28,6.84,5+k*7.9,21.78,.27,.189,CREAM)
		for f in [-1,1]:
			part(s,28+f*10.83,7.56,5+k*3.91,.158,.428,8.24,CREAM,false,pitch)
			for j in 7:
				var hh=j*.19
				part(s,28+f*10,6.97+hh,5,.31,.215,14.-hh*10.,wall)
	part(s,28,8.38,5,21.8,.19,.29,INK)
	part(s,33.5,7.68,1.66,1.54,3.12,1.15,BRICK)
	part(s,33.5,9.25,1.66,1.8,.22,1.39,CREAM)
	pipe(at(s,23,4,7.45),at(s,23,4,11.06),.039,INK)
	for j in 5: pipe(at(s,23,3.23,10.+.24*j),at(s,23,4.77,10.+.24*j),.02,INK)
	# Downstairs living area and a raised gallery with two separate exits.
	part(s,28,3.31,1.55,19.86,.17,6.92,CREAM,true)
	part(s,24.5,3.45,5.,13.,6.9,.26,STUCCO,true)
	part(s,31.5,3.45,8.,13.,6.9,.26,STUCCO,true)
	part(s,28,6.74,8.5,20,.17,7.,CREAM,true)
	part(s,34.5,3.31,6.5,7.,.17,3.,CREAM,true)
	platform(s,21.5,6.5,7.,3.)
	platform(s,29.5,10,23.,4.)
	stairs(s,31,6.5,3.,-1.)
	stairs(s,47,10,4.,-1.)
	for z in [8.,12.]:
		rail(s,38,41,z,LEVEL,LEVEL)
		rail(s,41,47,z,LEVEL,0.)
		for j in 5:
			part(s,39.46,2.16,z,.124,4.3,.12,CREAM,false,Basis(Z,(j-2)*.22))
	for u in [21.,28.,35.]:
		var z=2. if u<32 else 4.
		part(s,u,3.17,z,1.44,.084,.26,"!ffe8bb")
		light(at(s,u,z,2.91),"ffd6a2",.89,6.3)
		light(at(s,u,10.,6.11),"ffe6c4",.9,6.45)
	for x in [23.,31.]:
		part(s,x,6.62,10.,1.25,.092,.314,"!fff2c4")
	light(at(s,28.,6.5,5.55),"ffcc91",1.18,5.9)
	lounge(s,wall)
	# Single car garage. The roller shutter is its only entrance.
	var id=4 if s<0 else 13
	part(s,28.,1.81,-12.,12.22,3.62,.31,wall,true)
	part(s,34.,1.81,-7.,.31,3.62,10.,wall,true)
	for k in [-1,1]:
		part(s,ENTRY,1.81,-7.+k*3.6,.31,3.62,2.8,wall,true)
		part(s,ENTRY-.21,1.5,-7.+k*2.31,.215,3.,.22,CREAM)
	part(s,ENTRY,3.27,-7.,.33,.68,4.46,CREAM,true)
	part(s,28.,3.68,-7.,13.24,.24,10.81,ROOF,true)
	part(s,ENTRY-.63,3.54,-7.,.188,.38,10.85,CREAM)
	gate(at(s,ENTRY,-7),-b.x,6 if s<0 else 10,id,600 if s<0 else 950)
	light(at(s,27,-7,3.13),"ffbc7c",3.9,7.8)
	for k in [-1,1]:
		part(s,28.,3.44,-7.+k*2.39,3.26,.14,.208,"!ffefcc")
		for i in 3:
			part(s,32.9,.22+i*.388,-7.+k*3.32,1.44,.369,1.24,WOOD,true)

func lounge(s,wall):
	# Walnut dividers, a tufted couch, television and kitchen counter.
	part(s,27.,1.21,-.57,.246,2.42,2.84,WOOD,true)
	for k in 6: part(s,27.,2.85,-1.82+k*.44,.119,.84,.111,WOOD)
	preload("res://interiors.gd").new().install(self,s)
	for i in 16:
		for j in 6:
			part(s,28.22+i*.607,.041,-1.57+j*.615,.593,.003,.6,CREAM if (i+j)%2 else ("407574" if s<0 else "374457"))
	part(s,34.,.516,-1.24,6.8,1.04,1.11,wall,true)
	part(s,34.,1.093,-1.24,6.98,.11,1.32,CREAM)
	for j in 6:
		part(s,31.23+j*1.088,.56,-.664,1.025,.842,.07,STUCCO)
		part(s,31.48+j*1.088,.77,-.611,.33,.041,.067,INK)
	part(s,33.1,1.22,-1.26,.98,.17,.81,INK)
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
		for j in 7:
			var h=scenery.randf_range(.824,1.04)
			part(s,17.442,h-.15,v-.73+.24*j,.677,.52,.33,HEDGE,false,Basis(X,.196*cos(j)))
			part(s,17.371,h+.119,v-.73+.24*j,.17,.117,.127,RED if j%2 else YELLOW)
	part(s,17.79,1.86,-1.23,.192,.939,1.046,INK)
	signboard(at(s,17.673,-1.23,1.9),f,"61" if s<0 else "62",.75)
	# Clock and a geometric print over the sofa.
	part(s,23,2.148,4.821,3.98,1.28,.074,WOOD)
	part(s,23,2.148,4.776,3.85,1.162,.041,CREAM)
	for i in 6:
		part(s,21.56+i*.58,2.148,4.745,.314,.788,.035,[color,"b2573b","dc9946"][i%3],false,Basis(Z,.48))
	var clock=at(s,27.15,-.514,1.918)
	pipe(clock,clock+b.x*.075,.39,INK)
	pipe(clock+b.x*.075,clock+b.x*.088,.351,CREAM)
	for d in [U*.289,(-b.z+U)*.138]: pipe(clock+b.x*.107,clock+b.x*.107+d,.019,INK)
	# Small details on the street side. Keep the centre of each drive clear.
	var post=at(s,13.,-2.62)
	block(post+U*.581,Vector3(.116,1.162,.116),CREAM,b,true)
	block(post+U*1.232,Vector3(.77,.42,.424),color,b)
	block(post-b.x*.396+U*1.232,Vector3(.045,.405,.414),INK,b)
	block(post+U*1.458+b.z*.227,Vector3(.04,.374,.043),RED,b)
	block(post+U*1.636+b.z*.227+b.x*.081,Vector3(.19,.132,.044),RED,b)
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
	part(s,55.25,.019,v,5.81,.031,7.,STUCCO)
	part(s,52,2.95,v,.3,.162,3.05,"!ffdd88")
	light(at(s,54,v,2.85),"ffc381",2.63,5.)
	signboard(at(s,51.8,v,3.42),-b.x,"GARDEN SUPPLY" if s<0 else "FALLOUT SHELTER",3.9)
	# Broken hedgerows and a staggered line of paving stones around the garage.
	for a in [[39.,-10.3,1.74,4.2],[48.,-4.1*f,5.7,1.45],[59.7,-8.*f,1.84,8.],[37.6,17.2,3.18,1.15],[16.,12.45,1.02,2.4]]:
		part(s,a[0],.674,a[1],a[2],1.348,a[3],HEDGE,true)
		part(s,a[0],1.35,a[1],a[2]-.16,.135,a[3]-.16,HEDGE)
	for j in 17:
		part(s,20+j*1.25,.017,-14.5+cos(j*.34)*.62,.87,.027,1.18,STUCCO,false,Basis(U,.22*sin(j*.47)))
	for j in 7:
		part(s,41.8+j*1.29,.017,1.2+sin(j*.37)*1.32,.99,.029,1.15,STUCCO)
	# A-frame swing with two suspended seats and sand underneath.
	var u=51. if s<0 else 52.
	var z=-10. if s<0 else 5.2
	part(s,u,.019,z,5.75,.032,4.3,"ce9c62")
	for k in [-1,1]:
		var apex=at(s,u+k*2.35,z,3.04)
		for j in [-1,1]: pipe(apex,at(s,u+k*2.35,z+j*1.48),.069,RED)
		part(s,u+k*2.35,.86,z,.095,.082,2.2,CREAM)
		for j in [-1,1]: pipe(at(s,u+k*1.03+j*.48,z,3.),at(s,u+k*1.03+j*.48,z-.31*k,.74),.015,INK)
		part(s,u+k*1.03,.71,z-.31*k,1.095,.12,.51,WOOD)
	part(s,u,3.03,z,5.1,.139,.136,RED)
	# Leave the metal frame passable under its crossbar.
	for k in [-1,1]: part(s,u+k*2.35,1.51,z,.13,3.,.13,RED,true)
	# Neighbourhood landmarks and a patio table.
	part(s,44,.47,-4.55,.47,.94,.46,INK,true)
	part(s,44,.966,-4.55,2.36,.138,1.66,WOOD,true)
	pipe(at(s,44,-4.55,1.),at(s,44,-4.55,3.04),.042,CREAM)
	for i in 12:
		var rot=Basis(U,i*TAU/12)
		var d=rot.z
		part(s,44+d.x*.95,2.76,-4.55+d.z*.95,.59,.064,1.97,CREAM if i%2 else color,false,rot*Basis(X,.254))
	for i in 3:
		part(s,44,2.95-i*.082,-4.55,.62+i*.66,.144,.62+i*.66,color)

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
	part(0,0,4.62,-21,18.75,.246,11.31,ROOF,true)
	part(0,0,4.54,-15.33,18.84,.261,.15,CREAM)
	part(0,0,.013,-20,17.,.024,11.75,STUCCO)
	signboard(Vector3(0,3.833,-15.78),Z,"FIRE   •   03",3.79)
	gate(Vector3(0,0,-16),Z,8,7,950)

func avenue():
	Vehicles.place(self,Vector3(-3.78,0,3.96),.246,"bus")
	Vehicles.place(self,Vehicles.TRUCK_POS,Vehicles.YAW,"truck")
	Vehicles.place(self,at(-1,15,-7),-1.9,"aqua")
	Vehicles.place(self,at(1,15,-7),1.83,"rose")
	Vehicles.place(self,Vehicles.CAR_POS,1.55,"ivory")
	for s in [-1,1]:
		for i in 4:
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
	# Mid-century roadside marque with a pinwheel of neon rays.
	var b=Basis(U,.659)
	var p=Vector3(-6.78,0,10.95)
	for k in [-1,1]:
		block(p+b.x*1.24*k+U*1.76,Vector3(.17,3.52,.17),CREAM,b,true)
	block(p+U*2.99,Vector3(4.44,1.84,.215),CREAM,b)
	block(p+U*2.99,Vector3(4.26,1.69,.251),"1a635c",b)
	block(p+U*2.74+b.z*.135,Vector3(4.13,.061,.038),"!ffb636",b)
	signboard(p+U*3.59+b.z*.14,b.z,"Welcome to",1.82,"ffdf99","script")
	signboard(p+U*3.068+b.z*.14,b.z,"NUKETOWN",3.73)
	signboard(p+U*2.421+b.z*.14,b.z,"NEVADA    •    TEST SITE",3.32,"ffdb95","mono")
	var star=p+U*4.04-b.x*1.87+b.z*.201
	for i in 8:
		var d=b*Basis(Z,PI*i/4.+.16)*X
		pipe(star,star+d*(.86 if i%2==0 else .525),.048,"!ffac32")
	pipe(star-b.z*.064,star+b.z*.064,.256,RED)
	pipe(star+b.z*.066,star+b.z*.09,.158,"!ffe0ab")
	part(0,7.48,1.317,19.5,.26,2.634,3.7,WOOD,true)

func services():
	# Keep two reliable starting guns and roll the other six by family.
	Armory.mount(self,9,{"p":Vector3(7.23,0,19.5),"normal":-X},5,750)
	Armory.mount(self,8,{"p":Vector3(5.35,0,-15.58),"normal":Z},rng.randi_range(12,15),1550)
	for s in [-1,1]:
		var b=frame(s)
		var west=s<0
		var v=-s*9.3
		Armory.mount(self,6 if west else 10,{"p":at(s,17.73,6.17),"normal":-b.x},11 if west else rng.randi_range(16,21),1000 if west else 1300)
		Armory.mount(self,3 if west else 12,{"p":at(s,32.,8.18,LEVEL),"normal":b.z},rng.randi_range(22,25) if west else rng.randi_range(29,31),1950)
		Armory.mount(self,0 if west else 14,{"p":at(s,38.26,4.),"normal":b.x},rng.randi_range(6,10) if west else rng.randi_range(26,28),1700)
		station(at(s,57.,v),"perk",0 if west else 1,R.PRICES[0 if west else 1],-b.x)
		station(at(s,29.24,4.14),"perk",2 if west else 3,R.PRICES[2 if west else 3],-b.z)
		if west: station(at(s,29.,-12.93),"perk",4,R.PRICES[4],-b.z)
		else: station(at(s,28.,-11.07),"perk",5,R.PRICES[5],b.z)
		Armory.supply(self,at(s,40.,-8.))
		station(at(s,36.68,6.56),"radio",0 if west else 1,0)
	station(at(-1,32.96,-7),"power",0,0)
	station(at(1,32.85,-7),"bench",0,R.forge_price(0),-frame(1).x)
	station(Vector3(6.96,0,-23.9),"radio",2,0)
	station(Vector3(-5.54,0,-14.53),"tower",0,0)
	add_child(mystery)
	mystery.build(self,{"p":Vector3(0,0,-25.34),"normal":Z})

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

func surroundings():
	aerial(Vector3(-6,0,-29),19.)
	aerial(Vector3(49,0,-53),32.)
	aerial(Vector3(-82,0,15),35.)
	for s in [-1,1]:
		# Low bungalows on the other side of the fences.
		for pos in [Vector3(24*s,0,32),Vector3(33*s,0,-44),Vector3(79*s,0,-16)]:
			block(pos+U*2.15,Vector3(19,4.3,15),STUCCO)
			for k in [-1,1]:
				block(pos+U*4.8+Z*k*4,Vector3(20,.27,8.35),ROOF,Basis(X,k*.16))
				block(pos+Z*k*7.52+U*2.1,Vector3(13,1.67,.1),PANE)
				for i in range(-4,5): block(pos+Z*k*7.6+U*2.1+X*1.6*i,Vector3(.1,1.88,.14),CREAM)
	# Layered, wind-eroded ridges. Vary radius and elevation independently
	# so the silhouettes break up even from the first-floor windows.
	var ridges=FastNoiseLite.new()
	ridges.seed=141
	ridges.frequency=.021
	ridges.fractal_octaves=5
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bands=[]
	var radii=[66.,78.,90.,97.,108.,121.,140.,164.,186.]
	var heights=[-1.,1.4,3.,4.6,3.,6.,9.,12.,7.]
	for j in radii.size():
		var ring=[]
		for i in 300:
			var a=TAU*i/300.
			var dir=Vector3(sin(a),0,cos(a))
			var p=dir*(radii[j]+scenery.randf_range(-2.,2.))
			var rough=ridges.get_noise_2d(p.x,p.z)
			p.y=heights[j]*(1.+rough*.83+.24*sin(9.*a))+.67*ridges.get_noise_2d(p.z*4.,p.x*4.)
			ring.append(p)
		bands.append(ring)
	for j in range(1,bands.size()):
		for i in 300:
			var k=(i+1)%300
			for p in [bands[j-1][i],bands[j-1][k],bands[j][i],bands[j][i],bands[j-1][k],bands[j][k]]:
				var layer=smoothstep(-1.,1.,sin(p.y*1.77+p.x*.18))
				var c=Color("895f47").lerp(Color("c3986f"),layer).srgb_to_linear()
				mesh.set_color(c)
				mesh.add_vertex(p)
	mesh.generate_normals()
	var rock=StandardMaterial3D.new()
	rock.vertex_color_use_as_albedo=true
	rock.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.set_material(rock)
	var ridge=MeshInstance3D.new()
	ridge.mesh=mesh.commit()
	add_child(ridge)
	# Sparse clusters of Joshua trees around the dry lots.
	for j in 59:
		var p=Vector3(scenery.randf_range(-74,74),0,scenery.randf_range(29,39) if j%2 else scenery.randf_range(-43,-32))
		if absf(p.x)<10: continue
		var h=scenery.randf_range(2.,5.)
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
	for a in [[-4.9,19,0,-1],[5.3,10.,-1,0],[6.36,-13.,-1,0],[-8.75,-2.36,1,0],[-5.66,-21.,1,0]]:
		hatch(0,a)

func hatch(s,a):
	var p=at(s,a[0],a[1])
	p.y=ground(p)
	var dir=frame(s)*Vector3(a[2],0,a[3])*3.7
	arrivals.add_hatch(self,room(p),p+dir,-dir)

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

