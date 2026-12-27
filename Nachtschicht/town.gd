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
var mesa_mat: ShaderMaterial
var current_tod=0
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

func casing_surface(hit):
	var p=hit.position
	if hit.normal.y>.55:
		if absf(p.x)<9 and p.y>.15: return "metal"
		if p.y<.14:
			var q=p*frames[-1 if p.x<0 else 1]
			if q.x>=18 and q.x<=38 and q.z>=-2 and q.z<=12: return "wood"
			if q.x>38 or (q.x>11 and q.z>12): return "soft"
		elif room(p) in [2,3,11,12]: return "wood"
	return super.casing_surface(hit)

func material(code):
	if materials.has(code): return materials[code]
	if code not in [MINT,YELLOW,CREAM,WOOD,ROOF,RED,BRICK,STUCCO,HEDGE,PANE,"75513a","afb198","ce9c62","e2c28e","efe5cd","407574","374457","c9a882","8ab5ac","d4a589","a6b89e","d8c088","9cb3ba"]: return super.material(code)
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
	elif code in ["efe5cd","407574","374457"]: kind=9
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
	use_ssr=false
	use_vol_fog=false
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://fallout.gdshader")
	sky.set_shader_parameter("grain",paint)
	environment.sky.sky_material=sky
	default_sky_mat=sky
	apply_time_of_day(0)

func apply_time_of_day(mode:int):
	if environment==null or environment.sky==null: return
	var sky=environment.sky.sky_material as ShaderMaterial
	var sun:DirectionalLight3D=null
	for n in get_children():
		if n is DirectionalLight3D: sun=n; break
	var effective=0 if mode in [0,1] else (1 if mode==2 else 2)
	current_tod=effective
	if sky: sky.set_shader_parameter("tod",effective)
	if mesa_mat: mesa_mat.set_shader_parameter("tod",effective)
	if effective==1:
		# Mojave Golden Sunset (Abend)
		if sky: sky.set_shader_parameter("sun_dir",Vector3(-.82,.22,-.52))
		environment.ambient_light_color=Color("b87b68")
		environment.ambient_light_energy=.42
		environment.fog_density=.0040
		environment.fog_light_color=Color("b37359")
		environment.fog_sky_affect=.08
		environment.glow_intensity=.48
		environment.tonemap_exposure=.85
		if sun:
			sun.basis=Basis.looking_at(Vector3(.82,-.22,.52).normalized(),U)
			sun.light_energy=1.45
			sun.light_color=Color("ff9a52")
			sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun.directional_shadow_split_1=.26
			sun.directional_shadow_max_distance=76.
	elif effective==2:
		# Starlit Moonlit Mojave Night (Nacht) — streetlamps, marquee & house lights pop dramatically!
		if sky: sky.set_shader_parameter("sun_dir",Vector3(-.48,.55,-.68))
		environment.ambient_light_color=Color("355078")
		environment.ambient_light_energy=.28
		environment.fog_density=.0048
		environment.fog_light_color=Color("18263b")
		environment.fog_sky_affect=.10
		environment.glow_intensity=.62
		environment.tonemap_exposure=.94
		if sun:
			sun.basis=Basis.looking_at(Vector3(.48,-.55,.68).normalized(),U)
			sun.light_energy=.58
			sun.light_color=Color("8ab8ff")
			sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun.directional_shadow_split_1=.26
			sun.directional_shadow_max_distance=72.
	else:
		# Bright Sunny Nevada Afternoon (Standard / Tag)
		if sky: sky.set_shader_parameter("sun_dir",Vector3(-.56,.63,-.65))
		environment.ambient_light_color=Color("ccd9e9")
		environment.ambient_light_energy=.54
		environment.fog_density=.0035
		environment.fog_light_color=Color("c7b097")
		environment.fog_sky_affect=.055
		environment.glow_intensity=.38
		environment.tonemap_exposure=.786
		environment.volumetric_fog_density=.0018
		if sun:
			sun.basis=Basis.looking_at(Vector3(.56,-.63,.65).normalized(),U)
			sun.light_energy=1.72
			sun.light_color=Color("ffdfb8")
			sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun.directional_shadow_split_1=.26
			sun.directional_shadow_max_distance=72.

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

func gate(p,normal,a,b,cost,width=DOOR,height=3.04):
	var root=StaticBody3D.new()
	add_child(root)
	root.position=p
	root.rotation.y=atan2(normal.x,normal.z)
	box(root,U*(height*.5),Vector3(width+.08,height,.22),"435663",true)
	if width>=3.5:
		for j in 11:
			box(root,U*(.14+j*.274),Vector3(width,.05,.252),INK)
		for j in range(-5,6):
			box(root,X*j*.38+U*.36,Vector3(.2,.19,.276),"f3ab33")
		box(root,U*1.79,Vector3(3.88,.61,.298),INK)
		for j in [-1,1]: box(root,U*(1.79+j*.296),Vector3(3.91,.039,.32),"f9b443")
	else:
		# Paneled 1950s garage-to-backyard service door with steel stile frame, push-bar & safety kickplate.
		for k in [-1,1]:
			box(root,Vector3(k*(width*.5-.08),height*.5,0),Vector3(.14,height-.04,.24),INK)
		for hy in [.16,1.18,height-.12]:
			box(root,U*hy,Vector3(width-.06,.12,.24),INK)
		for py in [.66,2.14]:
			box(root,U*py,Vector3(width-.44,.72,.245),"374854")
		for j in range(-2,3):
			box(root,X*j*.38+U*.28,Vector3(.20,.16,.264),"f3ab33")
		for side in [-1,1]:
			box(root,Vector3(0,1.18,side*.16),Vector3(width-.62,.06,.07),CREAM)
		box(root,U*1.68,Vector3(width-.20,.54,.29),INK)
		for j in [-1,1]: box(root,U*(1.68+j*.26),Vector3(width-.18,.036,.31),"f9b443")
	var title=NAMES[b].to_upper()+"   /   "+str(cost)+" P"
	var label_y=1.79 if width>=3.5 else 1.68
	var label_px=.00345 if width>=3.5 else .0023
	var front=signboard_local(root,1,title,label_y,label_px)
	var back=signboard_local(root,-1,title,label_y,label_px)
	var st={"p":p,"kind":"door","id":0,"price":cost,"pair":[a,b],"node":root,"label":front,"back":back,"normal":normal,"shutter":true}
	stations.append(st)
	gates[Vector2i(a,b)]=st

func signboard_local(root,side,word,y=1.79,px=.00345):
	return H.lettering(root,Vector3(0,y,.168*side),word,"ffda8b",px,"mono",Basis(U,0. if side==1 else PI))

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
		var sx=start+(j+.5)*.30*direction
		part(s,sx,h*.5,v,.302,h,width,WOOD)
		part(s,sx,h-.019,v,.334,.038,width+.016,CREAM)
		part(s,sx,h+.002,v,.260,.008,width-.06,"75513a")
		part(s,sx-direction*.145,h+.004,v,.032,.010,width-.02,INK)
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
			# Split the shared house/garage wall cleanly around the 2.30m connecting door at x=29.0!
			part(s,22.925,3.45,z,9.85,6.9,.299,wall,true)
			part(s,34.075,3.45,z,7.85,6.9,.299,wall,true)
			part(s,29.0,4.81,z,2.34,4.18,.299,wall,true)
			solid_body.get_child(-1).set_meta("nav_skip",true)
			for k in [-1,1]:
				part(s,29.0+k*1.12,1.37,z,.12,2.74,.37,CREAM)
			part(s,29.0,2.75,z,2.36,.14,.38,CREAM)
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
	# Close the service void above the ground-floor landing. The staircase
	# runs from x=31 down to x=25 in plan, so leave its entire slope clear.
	part(s,31.,5.04,6.5,.26,3.46,3.18,STUCCO,true)
	part(s,34.5,5.04,5.,7.,3.46,.26,STUCCO,true)
	part(s,30.85,3.49,6.5,.055,.18,2.77,CREAM)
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
	# Single car garage with front roller shutter AND rear backyard service door at z=-9.7!
	var id=4 if s<0 else 13
	part(s,28.,1.81,-12.,12.22,3.62,.31,wall,true)
	# Rear garage wall (x=34) split cleanly around the 2.50m backyard service door at z=-9.7 (clear of power/bench at z=-7)!
	part(s,34.,1.81,-11.475,.31,3.62,1.05,wall,true)
	part(s,34.,1.81,-5.225,.31,3.62,6.45,wall,true)
	part(s,34.,3.19,-9.7,.31,.86,2.54,wall,true)
	solid_body.get_child(-1).set_meta("nav_skip",true)
	for k in [-1,1]:
		part(s,34.,1.38,-9.7+k*1.21,.38,2.76,.12,CREAM)
	part(s,34.,2.77,-9.7,.39,.14,2.56,CREAM)
	for k in [-1,1]:
		part(s,ENTRY,1.81,-7.+k*3.6,.31,3.62,2.8,wall,true)
		# Proud wraparound cream jamb trim — zero coplanar overlap with the garage wall!
		part(s,ENTRY-.01,1.5,-7.+k*2.25,.38,3.,.16,CREAM)
	part(s,ENTRY,3.27,-7.,.38,.68,4.38,CREAM,true)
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
	gate(at(s,34.,-9.7),b.x,0 if s<0 else 14,id,600 if s<0 else 950,2.38,2.72)
	gate(at(s,29.0,-2.0),b.z,2 if s<0 else 11,id,600 if s<0 else 950,2.22,2.68)
	if s<0:
		for idx_g in [-3,-2,-1]:
			var pst=stations[idx_g]
			pst.label.text="STROM   /   600 P"
			pst.back.text=pst.label.text
			pst.label.modulate=Color("71ffe2")
			pst.back.modulate=Color("71ffe2")
		light(at(s,ENTRY-1.1,-7,2.7),"51ffc3",2.4,5.5)
		light(at(s,35.0,-9.7,2.55),"51ffc3",1.8,4.6)
		light(at(s,29.0,-1.0,2.55),"51ffc3",1.5,4.0)
	light(at(s,27,-7,3.13),"ffbc7c",2.1,5.4)
	for k in [-1,1]:
		part(s,28.,3.44,-7.+k*2.39,3.26,.14,.208,"!ffefcc")
	# Keep corner crate clear of the new rear garage door (z=-9.7) while keeping front-corner stack.
	for i in 3:
		part(s,32.9,.22+i*.388,-3.68,1.44,.369,1.24,WOOD,true)
		part(s,26.2,.22+i*.388,-11.1,1.44,.369,1.24,WOOD,true)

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
			part(s,28.22+i*.607,.044,-1.57+j*.615,.601,.005,.608,"efe5cd" if (i+j)%2 else ("407574" if s<0 else "374457"))
	part(s,33.36,.516,-1.24,5.64,1.04,1.11,wall,true)
	# Stone counter around the sink opening, shortened cleanly to x=36.20 for the corner Glacier fridge.
	for section in [[30.51,32.66,-1.9,-.58],[33.54,36.20,-1.9,-.58],[32.66,33.54,-1.9,-1.56],[32.66,33.54,-.96,-.58]]:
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
		if j in [12,13,14]: continue # Broken paving at the breach near x=36.
		part(s,20+j*1.25,.017,-14.5+cos(j*.34)*.62,.87,.027,1.18,STUCCO,false,Basis(U,.22*sin(j*.47)))
	for j in 5:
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
	# Rich 1950s Fire Station Interior Props (flush along walls — central bay & hatch completely unobstructed!).
	var fkey="firehouse interior"
	var fm=H.new()
	if not H.cache.has(fkey):
		# 1) Ceiling steel roof trusses & vintage green-enamel industrial pendant lamps.
		for tz in [-23.4,-21.0,-18.6]:
			fm.box(Vector3(0,4.36,tz),Vector3(16.6,.18,.14),"2d343a",H.STEEL)
		for lx in [-4.5,4.5]:
			fm.rod(Vector3(lx,4.42,-21.0),Vector3(lx,3.88,-21.0),.026,"2d343a",H.STEEL,8)
			fm.turned(Vector3(lx,3.88,-21.0),H.VERTICAL,[[.08,.07],[-.06,.34],[-.10,.36]],"205446",H.ENAMEL,16)
			fm.cyl(Vector3(lx,3.76,-21.0),.12,.08,"fff1c4",H.LIGHT,H.VERTICAL,12)
		# 2) Floor safety bay boundary stripes + flush cast-iron floor drain trench grates!
		for sx in [-6.8,-2.2,2.2,6.8]:
			fm.box(Vector3(sx,.029,-20.7),Vector3(.12,.008,7.4),"e6b132",H.PAINT)
		for gx in [-4.55,4.55]:
			fm.box(Vector3(gx,.027,-20.7),Vector3(.42,.008,6.8),"24292e",H.STEEL)
			for gi in 18:
				fm.box(Vector3(gx,.032,-23.9+gi*.38),Vector3(.38,.006,.12),"4d565e",H.STEEL)
		# Interior red/cream wall chair-rail wainscoting trim & center doorway steel columns.
		fm.box(Vector3(0,1.02,-25.52),Vector3(16.6,.09,.06),"e8dfc8",H.ENAMEL)
		for side_w in [-1,1]:
			fm.box(Vector3(side_w*8.32,1.02,-20.9),Vector3(.06,.09,9.3),"e8dfc8",H.ENAMEL)
			fm.box(Vector3(side_w*2.42,2.22,-16.28),Vector3(.26,4.44,.26),"b02a24",H.STEEL,.015)
			fm.box(Vector3(side_w*2.42,.18,-16.28),Vector3(.34,.36,.34),"e6b132",H.ENAMEL,.01)
		# Bright orange safety cones & red fire sand buckets flanking the bay apron!
		for cp in [Vector3(-2.85,0,-16.85),Vector3(-3.45,0,-16.95),Vector3(2.85,0,-16.85),Vector3(-6.45,0,-24.65)]:
			fm.box(cp+U*.04,Vector3(.34,.04,.34),"1a1e22",H.RUBBER,.02)
			fm.turned(cp+U*.05,H.VERTICAL,[[.52,.04],[.34,.085],[.18,.125],[.0,.155]],"f05e1a",H.ENAMEL,12)
			fm.cyl(cp+U*.32,.10,.09,"f4f0e4",H.ENAMEL,H.VERTICAL,12)
		for bp in [Vector3(-2.85,0,-17.55),Vector3(2.85,0,-17.55)]:
			fm.turned(bp+U*.02,H.VERTICAL,[[.38,.17],[.0,.13]],"c42822",H.ENAMEL,14)
			fm.cyl(bp+U*.36,.155,.04,"d6b888",H.CLOTH,H.VERTICAL,12)
		# Left-bay Equipment Workbench (x=-7.68, z=-22.5, cleanly clear of manhole hatch at -5.66,-21.0)!
		fm.box(Vector3(-7.68,.84,-22.45),Vector3(.88,.08,1.76),"9e6f46",H.WOOD,.015)
		for wl in [-.78,.78]:
			fm.box(Vector3(-7.68,.42,-22.45+wl),Vector3(.80,.80,.08),"2d343a",H.STEEL)
		fm.box(Vector3(-7.68,.26,-22.45),Vector3(.76,.05,1.60),"3a444d",H.STEEL)
		fm.box(Vector3(-7.62,1.02,-22.95),Vector3(.34,.26,.54),"c22b24",H.ENAMEL,.018)
		fm.box(Vector3(-7.44,1.04,-22.95),Vector3(.03,.03,.32),"d8e0e2",H.CHROME)
		fm.turned(Vector3(-7.62,.89,-22.02),H.VERTICAL,[[.18,.04],[.14,.13],[.04,.16],[.0,.20]],"e6b132",H.ENAMEL,12)
		fm.box(Vector3(-7.35,.93,-21.75),Vector3(.18,.12,.14),"3c4852",H.STEEL,.01)
		# 3) RIGHT WALL (x=+7.88): 4-bay Open Steel Turnout Gear Lockers w/ yellow coats, red fire helmets & boots!
		for li in 4:
			var lz=-23.7+li*1.18
			# Open-front locker bay: rear steel panel, top/bottom shelves & vertical dividers (coats/helmets fully visible!).
			fm.box(Vector3(8.26,1.10,lz),Vector3(.08,2.20,1.16),"262e34",H.STEEL)
			fm.box(Vector3(7.98,2.18,lz),Vector3(.60,.06,1.16),"3a454e",H.STEEL,.01)
			fm.box(Vector3(7.98,.05,lz),Vector3(.60,.08,1.16),"3a454e",H.STEEL,.01)
			for side_d in [-.56,.56]:
				fm.box(Vector3(7.98,1.10,lz+side_d),Vector3(.58,2.18,.045),"3a454e",H.STEEL,.008)
			fm.box(Vector3(7.98,1.72,lz),Vector3(.54,.04,1.08),"4f5b64",H.STEEL)
			fm.box(Vector3(7.98,.40,lz),Vector3(.54,.04,1.08),"4f5b64",H.STEEL)
			# Hanging yellow/navy turnout coat with reflective stripes.
			var c_col="d8a42b" if li%2==0 else "23354a"
			fm.box(Vector3(7.98,1.10,lz),Vector3(.24,.94,.52),c_col,H.CLOTH,.04)
			fm.box(Vector3(7.85,.84,lz),Vector3(.03,.08,.53),"f2d458",H.ENAMEL)
			fm.box(Vector3(7.85,1.20,lz),Vector3(.03,.08,.53),"f2d458",H.ENAMEL)
			# Sculpted red firefighter helmet on upper shelf.
			fm.turned(Vector3(7.96,1.75,lz),H.VERTICAL,[[.20,.05],[.16,.14],[.06,.17],[.0,.22]],"c22d26",H.ENAMEL,14)
			fm.box(Vector3(7.79,1.86,lz),Vector3(.04,.10,.08),"e8bd4c",H.BRASS,.008)
			# Pair of rubber fire boots on lower shelf.
			for bk in [-.14,.14]:
				fm.cyl(Vector3(7.96,.21,lz+bk),.07,.32,"1c2024",H.RUBBER,H.VERTICAL,10)
				fm.cyl(Vector3(7.96,.35,lz+bk),.074,.05,"e6b132",H.RUBBER,H.VERTICAL,10)
		# Brass Firehouse Pole & Red Rolling Tool Chest on right front corner (x=+7.55, z=-17.6).
		fm.cyl(Vector3(7.35,2.24,-17.55),.058,4.48,"d9aa4e",H.BRASS,H.VERTICAL,16)
		fm.ring(Vector3(7.35,4.44,-17.55),.36,.24,.09,"d9aa4e",H.BRASS,H.VERTICAL,20)
		fm.ring(Vector3(7.35,.04,-17.55),.22,.08,.06,"24292e",H.RUBBER,H.VERTICAL,16)
		fm.box(Vector3(7.92,.56,-17.65),Vector3(.64,1.02,1.24),"b82d26",H.ENAMEL,.02)
		for dr in 4:
			fm.box(Vector3(7.58,.24+dr*.21,-17.65),Vector3(.04,.15,1.12),"9e231d",H.ENAMEL,.008)
			fm.box(Vector3(7.55,.24+dr*.21,-17.65),Vector3(.03,.026,.46),"d6dfe2",H.CHROME,.006)
		# 4) LEFT WALL FRONT (x=-7.7, z=-18.0): 1950s Fire Chief's Dispatch Desk + Red Phone + Sector Alarm Callboard!
		fm.box(Vector3(-7.68,.76,-18.0),Vector3(.92,.07,1.92),"6b452d",H.WOOD,.015)
		for dl in [-.84,.84]:
			fm.box(Vector3(-7.68,.38,-18.0+dl),Vector3(.82,.72,.12),"543624",H.WOOD,.01)
		fm.box(Vector3(-7.68,.38,-17.35),Vector3(.78,.68,.56),"5d3c28",H.WOOD,.01)
		# Red rotary dispatch telephone + green banker's desk lamp + clipboard.
		fm.box(Vector3(-7.56,.85,-18.35),Vector3(.22,.10,.26),"c82c24",H.ENAMEL,.02)
		fm.rod(Vector3(-7.56,.93,-18.48),Vector3(-7.56,.93,-18.22),.03,"c82c24",H.ENAMEL,10)
		fm.cyl(Vector3(-7.56,.82,-17.52),.09,.04,"d9aa4e",H.BRASS,H.VERTICAL,12)
		fm.rod(Vector3(-7.56,.84,-17.52),Vector3(-7.56,1.18,-17.52),.016,"d9aa4e",H.BRASS,8)
		fm.box(Vector3(-7.56,1.21,-17.52),Vector3(.16,.09,.28),"1e7446",H.ENAMEL,.02)
		fm.box(Vector3(-7.56,1.16,-17.52),Vector3(.10,.03,.18),"ffefb8",H.LIGHT)
		fm.box(Vector3(-7.62,.80,-17.95),Vector3(.26,.02,.34),"e8dcc2",H.PAINT)
		# Vintage swivel office chair tucked cleanly beside desk.
		fm.box(Vector3(-6.95,.48,-18.0),Vector3(.46,.08,.46),"3a2e28",H.CLOTH,.03)
		fm.box(Vector3(-6.75,.78,-18.0),Vector3(.08,.46,.44),"3a2e28",H.CLOTH,.03)
		fm.cyl(Vector3(-6.95,.24,-18.0),.04,.44,"2a3036",H.STEEL,H.VERTICAL,8)
		# Glowing Wall-Mounted Emergency Alarm Callboard above dispatch desk!
		fm.box(Vector3(-8.28,2.15,-18.0),Vector3(.08,1.18,2.10),"222930",H.STEEL,.015)
		fm.box(Vector3(-8.24,2.15,-18.0),Vector3(.05,1.06,1.98),"151b20",H.ENAMEL)
		for row in 2:
			for col_i in 6:
				var lcol=["ff3828","ffb836","46e69a"][(row+col_i)%3]
				fm.cyl(Vector3(-8.20,2.35-row*.36,-18.75+col_i*.30),.045,.04,lcol,H.LIGHT,H.SIDE,10)
		# 5) LEFT WALL REAR (x=-8.1, z=-24.1): Coiled Fire Hose Rack + Twin Red CO2 Extinguishers!
		fm.box(Vector3(-8.26,1.55,-23.85),Vector3(.12,1.10,.96),"a82922",H.ENAMEL,.015)
		for hi in 6:
			fm.box(Vector3(-8.12,1.25+hi*.11,-23.85),Vector3(.22,.075,.72),"e6d8b8",H.CLOTH,.02)
		fm.turned(Vector3(-8.04,1.12,-23.42),H.VERTICAL,[[.18,.045],[.0,.032],[-.12,.024]],"d9aa4e",H.BRASS,12)
		for ex in [-24.65,-24.98]:
			fm.cyl(Vector3(-8.08,.44,ex),.11,.68,"c92822",H.ENAMEL,H.VERTICAL,14,.02)
			fm.cyl(Vector3(-8.08,.82,ex),.038,.12,"d9aa4e",H.BRASS,H.VERTICAL,10)
			fm.rod(Vector3(-8.08,.76,ex),Vector3(-7.92,.58,ex+.06),.018,"1a1e22",H.RUBBER,6)
			fm.turned(Vector3(-7.90,.54,ex+.07),H.VERTICAL,[[.08,.025],[-.08,.065]],"1a1e22",H.RUBBER,10)
		# 6) REAR BRICK WALL (z=-25.44, cleanly between Mystery Box x=0 and hose cabinets at x=±5.35):
		# Left (x=-2.65): Crossed Fire Axes Plaque + Vintage Brass Station Clock.
		fm.box(Vector3(-2.65,1.72,-25.48),Vector3(1.42,1.12,.06),"6b432a",H.WOOD,.015)
		for asgn in [-1,1]:
			var ab=Basis(Z,asgn*.62)
			fm.box(Vector3(-2.65,1.72,-25.42),Vector3(.055,1.02,.04),"c49a68",H.WOOD,.01,ab)
			fm.box(Vector3(-2.65,1.72,-25.41)+ab*Vector3(asgn*.10,.40,0),Vector3(.26,.14,.04),"c62c24",H.STEEL,.01,ab)
		fm.cyl(Vector3(-2.65,3.02,-25.45),.34,.08,"d9aa4e",H.BRASS,H.FRONT,20,.012)
		fm.cyl(Vector3(-2.65,3.02,-25.40),.29,.02,"f4ebd6",H.DIAL,H.FRONT,20)
		fm.box(Vector3(-2.65,3.11,-25.38),Vector3(.024,.18,.012),"1a1f24",H.STEEL)
		fm.box(Vector3(-2.57,3.02,-25.38),Vector3(.16,.022,.012),"1a1f24",H.STEEL)
		# Right (x=+2.65): SCBA Oxygen Breathing-Apparatus Tanks & Coiled Yellow Rescue Rope Rack.
		fm.box(Vector3(2.65,1.62,-25.46),Vector3(1.96,1.34,.08),"353f47",H.STEEL,.015)
		for ti in 3:
			var tx=2.04+ti*.38
			fm.cyl(Vector3(tx,1.52,-25.32),.095,.76,"e6b132",H.ENAMEL,H.VERTICAL,14,.025)
			fm.cyl(Vector3(tx,1.95,-25.32),.034,.10,"d9aa4e",H.BRASS,H.VERTICAL,10)
		fm.ring(Vector3(3.26,1.62,-25.36),.24,.16,.08,"e6b63c",H.CLOTH,H.FRONT,18)
		fm.finish_mesh(fkey)
	var fnode=H.new().attach(self,fkey)
	fnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Classic 1950s Red Fire Engine ("ENGINE 2") parked cleanly in the right firehouse bay!
	var fekey="nuketown fire engine"
	if not H.cache.has(fekey):
		var em=H.new()
		var fred="c42822"
		# Heavy chassis frame, chrome front/rear bumpers & diamond-plate side running boards.
		em.box(Vector3(0,.44,0),Vector3(1.86,.22,5.10),"1a1f24",H.STEEL,.04)
		em.box(Vector3(0,.46,2.64),Vector3(2.22,.22,.22),"ced7da",H.CHROME,.04,I,.02)
		em.box(Vector3(0,.42,-2.68),Vector3(2.18,.18,.38),"ced7da",H.CHROME,.03,I,.015)
		for ks in [-1,1]:
			em.box(Vector3(ks*1.04,.46,0),Vector3(.26,.08,2.24),"b6c0c4",H.STEEL,.01)
			em.ring(Vector3(ks*.66,.46,2.78),.06,.035,.04,fred,H.ENAMEL,H.SIDE,10)
		# Sculpted 1950s front hood, chrome radiator grille, headlights & forward cab.
		em.box(Vector3(0,1.08,1.88),Vector3(1.56,.82,1.38),fred,H.ENAMEL,.14,I,.05)
		em.box(Vector3(0,1.04,2.58),Vector3(1.18,.72,.08),"ced7da",H.CHROME,.05)
		for gi in 7:
			em.box(Vector3(0,.78+gi*.088,2.63),Vector3(1.06,.026,.04),"22272c",H.STEEL)
		em.box(Vector3(0,1.45,.88),Vector3(2.12,1.58,1.42),fred,H.ENAMEL,.12,I,.05)
		em.box(Vector3(0,1.76,1.59),Vector3(1.88,.68,.06),"1d2b36",H.GLASS,.04)
		for ks in [-1,1]:
			em.box(Vector3(ks*1.07,1.76,.92),Vector3(.05,.62,.96),"1d2b36",H.GLASS,.03)
			em.cyl(Vector3(ks*.86,1.06,2.56),.14,.10,"ced7da",H.CHROME,H.FRONT,14)
			em.cyl(Vector3(ks*.86,1.06,2.62),.11,.03,"fff0c4",H.LIGHT,H.FRONT,12)
			# Front fenders cleanly above front tires (y=0.98..1.24).
			em.box(Vector3(ks*.92,1.08,1.78),Vector3(.42,.24,1.38),fred,H.ENAMEL,.08,I,.03)
			# Twin chrome roof air horns & side mirrors.
			em.turned(Vector3(ks*.56,2.34,1.22),H.FRONT,[[.28,.07],[.12,.038],[-.22,.026]],"ced7da",H.CHROME,12)
			em.box(Vector3(ks*1.20,1.66,1.32),Vector3(.06,.30,.12),"ced7da",H.CHROME,.015)
			em.rod(Vector3(ks*1.04,1.66,1.32),Vector3(ks*1.18,1.66,1.32),.016,"ced7da",H.CHROME,6)
		# Roof rotating red emergency beacon + gold trim stripe.
		em.cyl(Vector3(0,2.30,1.15),.14,.09,"ced7da",H.CHROME,H.VERTICAL,14)
		em.cyl(Vector3(0,2.46,1.15),.11,.22,"ff2e22",H.LIGHT,H.VERTICAL,14,.03)
		# Midship stainless pump control panel (z=-0.28) with pressure gauges & brass valves!
		em.box(Vector3(0,1.26,-.28),Vector3(2.06,1.18,.88),"b4bec2",H.STEEL,.04)
		for ks in [-1,1]:
			for pi in 4:
				em.cyl(Vector3(ks*1.04,1.64,-.56+pi*.19),.062,.025,"f2ece0",H.DIAL,H.SIDE,12)
				em.cyl(Vector3(ks*1.06,1.18,-.56+pi*.19),.048,.09,"d9aa4e",H.BRASS,H.SIDE,10)
		# Rear pumper body, gold pinstripe, open hose bed with stacked cream hoses & rear grab rails!
		em.box(Vector3(0,1.24,-1.64),Vector3(2.12,1.16,1.88),fred,H.ENAMEL,.06,I,.03)
		for ks in [-1,1]:
			em.box(Vector3(ks*1.07,1.22,-1.64),Vector3(.03,.11,1.86),"e8be48",H.BRASS)
			em.box(Vector3(ks*1.07,1.22,.88),Vector3(.03,.11,1.40),"e8be48",H.BRASS)
			em.rod(Vector3(ks*.88,.54,-2.60),Vector3(ks*.88,1.84,-2.60),.022,"ced7da",H.CHROME,8)
			em.cyl(Vector3(ks*.86,.96,-2.59),.09,.04,"ff3222",H.LIGHT,H.FRONT,10)
		for hi in 5:
			em.box(Vector3(-0.62+hi*.31,1.86,-1.64),Vector3(.22,.22,1.66),"e6d9bb",H.CLOTH,.04)
		# Silver aluminum extension ladder racked along the right flank (x=+1.16)!
		for ly in [1.42,1.82]:
			em.box(Vector3(1.16,ly,-1.05),Vector3(.05,.06,3.45),"ced7da",H.CHROME,.01)
		for lr in 10:
			em.rod(Vector3(1.16,1.44,-2.60+lr*.34),Vector3(1.16,1.80,-2.60+lr*.34),.016,"ced7da",H.CHROME,6)
		# Four rubber fire-engine tires with chrome rims & red hubcaps (resting flush on floor y=0).
		for az in [-1.68,1.72]:
			for ks in [-1,1]:
				em.cyl(Vector3(ks*1.02,.44,az),.44,.28,"15181c",H.RUBBER,H.SIDE,22,.03)
				em.cyl(Vector3(ks*1.16,.44,az),.24,.04,"ced7da",H.CHROME,H.SIDE,16)
				em.cyl(Vector3(ks*1.18,.44,az),.12,.03,fred,H.ENAMEL,H.SIDE,12)
		em.finish_mesh(fekey)
	var fenode=H.new().attach(self,fekey)
	fenode.position=Vector3(4.55,.025,-20.5)
	fenode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var fecol=CollisionShape3D.new()
	fecol.shape=BoxShape3D.new()
	fecol.shape.size=Vector3(2.28,2.45,5.42)
	fecol.position=Vector3(4.55,1.24,-20.5)
	solid_body.add_child(fecol)
	mark(Vector3(4.55,0,-20.5),Vector3(2.28,0,5.42),I,"b83a34")
	signboard(Vector3(-8.16,2.88,-18.0),X,"SITE B ALARM",1.65,"ffda8b","mono")
	signboard(Vector3(2.65,2.52,-25.40),Z,"SAFETY FIRST",1.65,"ffda8b","mono")
	signboard(Vector3(0,3.79,-15.697),Z,"FIRE   •   03",3.55)
	gate(Vector3(0,0,-16),Z,8,7,950)

func avenue():
	Vehicles.place(self,Vehicles.BUS_POS,Vehicles.BUS_YAW,"bus")
	Vehicles.place(self,Vehicles.TRUCK_POS,Vehicles.YAW,"truck")
	Vehicles.place(self,at(-1,15,-7,.031),-1.9,"aqua")
	Vehicles.place(self,at(1,15,-7,.031),1.83,"rose")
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
	part(0,7.48,1.317,19.5,.26,2.634,3.7,WOOD,true)
	south_marquee()

func south_marquee():
	# One local frame for the whole billboard, between the fence and the checkpoint.
	# Outside the arena, so the posts need no collision or minimap footprint.
	var size=2.25
	var b=Basis(U,PI)
	var pose=Transform3D(b.scaled(Vector3.ONE*size),Vector3(0,0,27.))
	Details.marquee(self,pose.origin,pose.basis)
	for k in [-1,1]:
		block(pose*Vector3(1.24*k,1.76,0),Vector3(.17,3.52,.17)*size,CREAM,b)
	var center=pose*(U*2.99)
	block(center,Vector3(4.56,1.94,.20)*size,"ced7da",b)
	block(center,Vector3(4.42,1.82,.23)*size,CREAM,b)
	block(center,Vector3(4.24,1.66,.26)*size,"1a635c",b)
	block(pose*Vector3(0,2.74,.14),Vector3(4.12,.061,.038)*size,"!ffb636",b)
	for bi in 12:
		var bx=-1.98+bi*(3.96/11.)
		for by in [2.14,3.84]:
			block(pose*Vector3(bx,by,.145),Vector3.ONE*.08*size,"!ffde8a",b)
	signboard(pose*Vector3(0,3.59,.15),b.z,"Welcome to",1.82*size,"ffdf99","script")
	signboard(pose*Vector3(0,3.068,.15),b.z,"NUKETOWN",3.73*size)
	pop_label=signboard(pose*Vector3(0,2.421,.15),b.z,"NEVADA  •  POP 00",3.32*size,"ffdb95","mono")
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
	snode.transform=pose*Transform3D(I,Vector3(-1.87,4.04,.201))
	snode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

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
	station(Vector3(4.6,0,-25.02),"perk",6,R.PRICES[6],Z)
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
				# Neck & smooth ovoid plaster head; hair sweeps cleanly behind the forehead/ears.
				mm.cyl(Vector3(0,1.53,0),.056,.16,skin,H.ENAMEL,H.VERTICAL,18)
				mm.turned(Vector3(0,1.69,0),H.VERTICAL,[[.138,.032],[.118,.076],[.078,.104],[.025,.114],[-.035,.108],[-.086,.086],[-.118,.056],[-.132,.024]],skin,H.ENAMEL,24)
				mm.turned(Vector3(0,1.74,-.038),H.VERTICAL.rotated(X,-.24),[[.106,.038],[.078,.092],[.032,.118],[-.028,.120],[-.088,.098]],hair_m,H.ENAMEL,22)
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
				# Clean pearl necklace resting around the blouse collar without clipping the chest.
				for j in 11:
					var ang=lerpf(-1.05,1.05,float(j)/10.)
					var pz=Vector3(sin(ang)*.072,1.472-.014*cos(ang),cos(ang)*.068+.006)
					mm.box(pz,Vector3.ONE*.019,"f8f3ea",H.ENAMEL,.0095)
				# Left arm hand-on-hip (-X), right arm raised softly (+X).
				mm.rod(Vector3(-.18,1.38,0),Vector3(-.32,1.20,-.02),.044,"f2e8d2",H.PAINT,10)
				mm.rod(Vector3(-.32,1.20,-.02),Vector3(-.19,1.03,.04),.036,skin,H.ENAMEL,10)
				mm.rod(Vector3(.18,1.38,0),Vector3(.34,1.34,.08),.044,"f2e8d2",H.PAINT,10)
				mm.rod(Vector3(.34,1.34,.08),Vector3(.38,1.58,.14),.036,skin,H.ENAMEL,10)
				mm.turned(Vector3(.38,1.62,.15),H.VERTICAL,[[.05,.028],[.01,.040],[-.04,.028]],skin,H.ENAMEL,12)
				# Neck, smooth ovoid head & sculpted bouffant bob strictly framing behind the face plane.
				mm.cyl(Vector3(0,1.50,0),.048,.16,skin,H.ENAMEL,H.VERTICAL,18)
				mm.turned(Vector3(0,1.66,0),H.VERTICAL,[[.132,.030],[.112,.072],[.072,.098],[.020,.108],[-.036,.100],[-.084,.078],[-.112,.050],[-.124,.022]],skin,H.ENAMEL,24)
				# Upper bouffant crown tilted back so the forehead stays completely clear.
				mm.turned(Vector3(0,1.725,-.034),H.VERTICAL.rotated(X,-.26),[[.112,.042],[.084,.098],[.040,.124],[-.010,.128],[-.048,.116]],hair_f,H.ENAMEL,24)
				# Rear bob shell offset cleanly to z=-0.062 so it NEVER clips nose/cheeks/chin.
				mm.turned(Vector3(0,1.648,-.062),H.VERTICAL,[[.136,.042],[.096,.106],[.030,.126],[-.048,.118],[-.112,.106],[-.160,.084],[-.176,.052]],hair_f,H.ENAMEL,24)
				# Sleek curled side-bob locks framing behind each ear.
				for k in [-1,1]:
					mm.rod(Vector3(k*.098,1.718,-.020),Vector3(k*.112,1.622,-.026),.036,hair_f,H.ENAMEL,12)
					mm.rod(Vector3(k*.112,1.622,-.026),Vector3(k*.102,1.515,-.036),.034,hair_f,H.ENAMEL,12)
			# Moulded ears, neat brows, nose, lips & period sunglasses seated cleanly proud of the face.
			var head=U*(1.66 if female else 1.69)
			var hair=hair_f if female else hair_m
			var face_z=.108 if female else .114
			for k in [-1,1]:
				var eye=head+X*.042*k+U*.018+Z*(face_z-.001)
				mm.cyl(head+X*(.102 if female else .108)*k-U*.006-Z*.008,.026,.020,skin,H.ENAMEL,H.SIDE,14,.005)
				mm.box(eye,Vector3(.068,.042,.018),hair,H.ENAMEL,.014,Basis(Z,k*.085),.004)
				mm.box(eye+Z*.009,Vector3(.056,.030,.010),"1f2d33",H.GLASS,.011,Basis(Z,k*.085))
				mm.rod(eye+X*k*.032,head+X*k*(.104 if female else .110)+U*.016-Z*.022,.0065,hair,H.ENAMEL,8)
				mm.rod(head+X*k*.024+U*.050+Z*(face_z-.010),head+X*k*.058+U*.046+Z*(face_z-.022),.0065,hair,H.ENAMEL,8)
				if female:
					mm.box(head+X*.105*k-U*.036-Z*.004,Vector3.ONE*.020,CREAM,H.ENAMEL,.010)
			# Delicate sunglasses bridge.
			mm.rod(head-X*.014+U*.022+Z*(face_z+.006),head+X*.014+U*.022+Z*(face_z+.006),.0055,hair,H.ENAMEL,6)
			mm.rod(head+Z*(face_z+.010)-U*.024,head+Z*(face_z-.004)+U*.012,.013,skin,H.ENAMEL,10)
			mm.rod(head+Z*(face_z-.012)-U*.054-X*.024,head+Z*(face_z-.012)-U*.054+X*.024,.0055,RED if female else "a37962",H.ENAMEL,8)
			if not female:
				var brim=head+U*.092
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
	if absf(q.x)<10.8 and q.y>10. and q.y<60.: return false
	var zc=55.0+sin(q.x*0.032)*5.8
	if absf(q.y-zc)<10.2 and absf(q.x)<66.: return false
	if q.distance_to(Vector2(-62.0,49.6))<15.2: return false
	if q.distance_to(Vector2(62.0,60.4))<15.2: return false
	if absf(q.y-(-46.+sin(q.x*.022)*1.4))<6.0 and absf(q.x)<92.: return false
	for off in [Vector2.ZERO,Vector2(pad,pad),Vector2(-pad,pad),Vector2(pad,-pad),Vector2(-pad,-pad)]:
		if Geometry2D.is_point_in_polygon(q+off,boundary): return false
	for r in avoid_rects:
		if absf(q.x-r[0])<r[2] and absf(q.y-r[1])<r[3]: return false
	for pt in avoid_pts:
		if q.distance_squared_to(Vector2(pt[0],pt[1]))<pt[2]: return false
	return true

# Multi-part mid-century homes modeled after the playable Nuketown houses (3 distinct archetypes).
# Local +Z always faces the street / cul-de-sac.
func place_suburb_home(pos,yaw,sid,style,drv_side,has_car,idx,avoid_rects):
	var b=Basis(U,yaw)
	avoid_rects.append([pos.x,pos.z,13.0,12.5])
	var trim_col=RED if idx%3==0 else (MINT if idx%3==1 else YELLOW)
	if style==0:
		# Style 0: Two-story Split-Level w/ attached flat-roof garage & striped awning (Nuketown 61/62 cousin!).
		block(pos+b*Vector3(-drv_side*2.2,3.15,-.5),Vector3(14.2,6.3,9.8),sid,b)
		for k in [-1,1]:
			block(pos+b*(Vector3(-drv_side*2.2,6.75,-.5)+Z*k*2.7),Vector3(15.2,.26,5.8),ROOF,b*Basis(X,k*.18))
			block(pos+b*(Vector3(-drv_side*2.2,6.18,-.5)+Z*k*5.45),Vector3(15.3,.24,.18),CREAM,b)
		# Lower picture window + upper ribbon windows + striped 1950s awning on street face (+Z).
		block(pos+b*Vector3(-drv_side*3.6,1.85,4.44),Vector3(5.6,1.8,.12),PANE,b)
		block(pos+b*Vector3(-drv_side*2.2,4.85,4.44),Vector3(9.8,1.5,.12),PANE,b)
		for i in range(-3,4): block(pos+b*Vector3(-drv_side*2.2+i*1.5,4.85,4.50),Vector3(.10,1.6,.12),CREAM,b)
		for k in 7:
			block(pos+b*Vector3(-drv_side*2.2+(k-3)*.76,5.85,4.96),Vector3(.72,.14,1.08),CREAM if k%2==0 else trim_col,b*Basis(X,.42))
		# Covered porch, front door, brick planter & glowing porch lamp.
		block(pos+b*Vector3(-drv_side*.2,2.75,5.55),Vector3(4.6,.18,2.4),CREAM,b)
		for px in [-2.1,2.1]: block(pos+b*Vector3(-drv_side*.2+px,1.38,6.55),Vector3(.16,2.76,.16),CREAM,b)
		block(pos+b*Vector3(-drv_side*.2,1.15,4.46),Vector3(1.25,2.3,.12),WOOD,b)
		block(pos+b*Vector3(-drv_side*.2+1.15,1.85,4.56),Vector3(.18,.32,.18),"!ffca7a",b)
		block(pos+b*Vector3(-drv_side*4.0,.40,4.95),Vector3(4.4,.80,.95),BRICK,b)
		block(pos+b*Vector3(-drv_side*4.0,.84,4.95),Vector3(4.5,.10,1.02),CREAM,b)
		# Attached single-car garage offset forward/side with paneled door & flanking carriage lamps.
		var gx=drv_side*7.2
		block(pos+b*Vector3(gx,1.75,.4),Vector3(6.6,3.5,8.4),sid,b)
		block(pos+b*Vector3(gx,3.62,.4),Vector3(7.2,.24,9.0),ROOF,b)
		block(pos+b*Vector3(gx,3.46,.4),Vector3(7.3,.18,9.1),CREAM,b)
		block(pos+b*Vector3(gx,1.40,4.64),Vector3(4.2,2.8,.12),INK,b)
		for rl in 5: block(pos+b*Vector3(gx,.42+rl*.52,4.72),Vector3(4.0,.05,.06),CREAM,b)
		for lx in [-2.45,2.45]: block(pos+b*Vector3(gx+lx,2.25,4.70),Vector3(.16,.28,.16),"!ffca7a",b)
		block(pos+b*Vector3(-drv_side*5.2,7.3,-2.2),Vector3(1.3,2.4,1.2),BRICK,b)
		block(pos+b*Vector3(-drv_side*5.2,8.55,-2.2),Vector3(1.55,.20,1.45),CREAM,b)
		# Enclosed wood backyard fence behind the house (like Nuketown backyards!).
		block(pos+b*Vector3(0,.92,-10.2),Vector3(19.5,1.84,.16),WOOD,b)
		for sx in [-9.6,9.6]: block(pos+b*Vector3(sx,.92,-7.6),Vector3(.16,1.84,5.4),WOOD,b)
	elif style==1:
		# Style 1: L-Shaped Mid-Century Ranch w/ terracotta brick front wing & courtyard porch!
		block(pos+b*Vector3(0,2.15,-1.2),Vector3(16.2,4.3,9.2),sid,b)
		for k in [-1,1]:
			block(pos+b*(Vector3(0,4.65,-1.2)+Z*k*2.5),Vector3(17.2,.26,5.4),ROOF,b*Basis(X,k*.15))
			block(pos+b*(Vector3(0,4.12,-1.2)+Z*k*5.0),Vector3(17.3,.22,.18),CREAM,b)
		# Forward L-wing in brick & pastel framing an inviting entry courtyard.
		var lx=-drv_side*4.6
		block(pos+b*Vector3(lx,2.05,4.4),Vector3(6.8,4.1,5.6),BRICK,b)
		block(pos+b*Vector3(lx,4.24,4.4),Vector3(7.4,.24,6.2),ROOF,b)
		block(pos+b*Vector3(lx,4.08,4.4),Vector3(7.5,.18,6.3),CREAM,b)
		block(pos+b*Vector3(lx,2.10,7.24),Vector3(4.2,1.6,.12),PANE,b)
		# Courtyard glass wall, wood door & carport overhang on driveway side.
		block(pos+b*Vector3(drv_side*1.2,1.95,3.44),Vector3(4.8,2.1,.12),PANE,b)
		block(pos+b*Vector3(drv_side*4.5,1.15,3.44),Vector3(1.25,2.3,.12),WOOD,b)
		block(pos+b*Vector3(drv_side*3.3,1.85,3.52),Vector3(.18,.32,.18),"!ffca7a",b)
		block(pos+b*Vector3(drv_side*7.2,2.95,4.8),Vector3(5.4,.22,6.4),CREAM,b)
		for pz in [2.2,7.4]: block(pos+b*Vector3(drv_side*9.6,1.48,pz),Vector3(.18,2.96,.18),CREAM,b)
		block(pos+b*Vector3(0,5.2,-3.2),Vector3(1.4,2.3,1.2),BRICK,b)
		block(pos+b*Vector3(0,6.4,-3.2),Vector3(1.65,.20,1.45),CREAM,b)
		# Enclosed rear yard fence & colorful backyard umbrella.
		block(pos+b*Vector3(0,.92,-10.0),Vector3(17.5,1.84,.16),WOOD,b)
		for sx in [-8.6,8.6]: block(pos+b*Vector3(sx,.92,-7.8),Vector3(.16,1.84,4.6),WOOD,b)
	else:
		# Style 2: Iconic 1950s Palm-Springs Butterfly-Roof Atomic Home w/ brick fireplace & carport!
		block(pos+b*Vector3(-drv_side*1.4,2.25,0),Vector3(14.5,4.5,10.2),sid,b)
		# Butterfly V-roof sloping outward & upward!
		block(pos+b*Vector3(-drv_side*1.4-3.8,4.95,0),Vector3(8.2,.24,11.4),ROOF,b*Basis(Z,-.15))
		block(pos+b*Vector3(-drv_side*1.4+3.8,4.95,0),Vector3(8.2,.24,11.4),ROOF,b*Basis(Z,.15))
		block(pos+b*Vector3(-drv_side*1.4,4.38,5.55),Vector3(15.6,.22,.18),CREAM,b)
		block(pos+b*Vector3(-drv_side*2.2,2.15,5.14),Vector3(8.4,2.0,.12),PANE,b)
		for i in range(-2,3): block(pos+b*Vector3(-drv_side*2.2+i*1.9,2.15,5.20),Vector3(.10,2.1,.12),CREAM,b)
		block(pos+b*Vector3(-drv_side*1.4,1.15,5.16),Vector3(1.25,2.3,.12),WOOD,b)
		block(pos+b*Vector3(-drv_side*1.4+1.2,1.85,5.26),Vector3(.18,.32,.18),"!ffca7a",b)
		block(pos+b*Vector3(-drv_side*8.6,2.85,0),Vector3(1.6,5.7,3.4),BRICK,b)
		block(pos+b*Vector3(drv_side*6.8,3.15,1.8),Vector3(5.6,.22,8.4),CREAM,b)
		for pz in [-1.8,5.4]: block(pos+b*Vector3(drv_side*9.3,1.58,pz),Vector3(.18,3.16,.18),CREAM,b)
		block(pos+b*Vector3(0,.92,-9.6),Vector3(18.0,1.84,.16),WOOD,b)
	# Concrete driveway leading straight from garage/carport toward the street/cul-de-sac!
	var drv_loc=Vector3(drv_side*7.0,.02,8.8)
	var drv_w=pos+b*drv_loc
	block(drv_w,Vector3(4.6,.04,7.6),STUCCO,b)
	avoid_rects.append([drv_w.x,drv_w.z,4.8,4.8])
	# Front yard hedge, low white picket accent & curbside mailbox.
	block(pos+b*Vector3(-drv_side*2.4,.52,8.4),Vector3(7.8,1.04,.12),CREAM,b)
	var mb=pos+b*Vector3(drv_side*3.8,0,10.8)
	block(mb+U*.54,Vector3(.11,1.08,.11),CREAM,b)
	block(mb+U*1.12,Vector3(.22,.24,.46),RED if idx%2==0 else INK,b)
	if has_car:
		var ckey=["nevada aqua","nevada rose","nevada ivory"][idx%3]
		if H.cache.has(ckey):
			var parked=H.new().attach(self,ckey)
			parked.transform=Transform3D(Basis(U,yaw+PI),pos+b*Vector3(drv_side*7.0,.041,8.6))
			parked.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func surroundings():
	aerial(Vector3(-6,0,-35),19.)
	aerial(Vector3(49,0,-58),32.)
	aerial(Vector3(-84,0,12),35.)
	# 10 dynamic, main-map-inspired mid-century homes clustered organically around Main Ave & TWO neighbor cul-de-sacs!
	var pastels=["c9a882","8ab5ac","d4a589","a6b89e","d8c088","9cb3ba"]
	# [pos, yaw (local +Z faces road/cul-de-sac), style (0=split-level,1=L-ranch,2=butterfly), drv_side, has_car]
	var lots=[
		# Staggered & dynamically angled along Main North-South Avenue:
		[Vector3(-22.5,0,34.5),1.42,1,-1.,true],
		[Vector3(24.0,0,37.2),-1.36,0,1.,true],
		# West Neighbor Cul-de-Sac (-62, 49.6) — fanned radially like Main Nuketown!
		[Vector3(-51.5,0,30.2),-0.42,0,1.,true],
		[Vector3(-82.5,0,45.5),1.38,1,-1.,true],
		[Vector3(-63.5,0,71.2),PI-0.14,2,1.,false],
		# East Neighbor Cul-de-Sac (+62, 60.4) — fanned radially like Main Nuketown!
		[Vector3(52.0,0,38.8),0.36,0,-1.,true],
		[Vector3(83.2,0,58.5),-1.46,1,1.,false],
		[Vector3(57.0,0,81.5),PI+0.22,2,-1.,true],
		# Staggered along the curving South Trinity Drive:
		[Vector3(-26.0,0,74.0),PI-0.22,0,-1.,true],
		[Vector3(24.5,0,76.8),PI+0.18,2,1.,false]
	]
	var avoid_rects=[]
	for bi in lots.size():
		var lot=lots[bi]
		place_suburb_home(lot[0],lot[1],pastels[bi%pastels.size()],lot[2],lot[3],lot[4],bi,avoid_rects)
	# Utility poles & sagging power lines down Main Avenue (z=33.5) and curving Trinity Drive!
	for s in [-1,1]:
		var pp=Vector3(s*9.79,0,34.0)
		pipe(pp,pp+U*10.4,.136,WOOD)
		block(pp+U*4.85,Vector3(.191,9.7,.191),WOOD)
		for h in [8.52,9.91]:
			block(pp+U*h,Vector3(3.48,.128,.21),WOOD)
			for k in [-1,1]: pipe(pp+X*1.47*k+U*h,pp+X*1.47*k+U*(h+.33),.095,CREAM)
		pipe(pp+U*6.6,pp+U*7.31-X*s*2.47,.064,INK)
		block(pp+U*7.28-X*s*2.47,Vector3(.85,.22,.464),INK)
		block(pp+U*7.15-X*s*2.47,Vector3(.67,.084,.359),"!ffdb92")
		for dx in [-1.47,1.47]:
			var start_p=Vector3(9.79*s+dx,10.22,12.)
			var end_p=Vector3(9.79*s+dx,10.22,34.0)
			var prev_p=start_p
			for k in range(1,13):
				var next_p=start_p.lerp(end_p,float(k)/12.)-U*sin(PI*k/12.)*1.25
				pipe(prev_p,next_p,.022,INK)
				prev_p=next_p
		# Streetlamps following the curving Trinity Drive toward both neighbor cul-de-sacs.
		var curve_pts=[Vector3(s*11.0,0,47.5),Vector3(s*32.0,0,47.0+sin(s*32.0*0.032)*5.8),Vector3(s*50.0,0,47.0+sin(s*50.0*0.032)*5.8)]
		for ci in curve_pts.size():
			var bp=curve_pts[ci]
			pipe(bp,bp+U*9.6,.125,WOOD)
			block(bp+U*9.0,Vector3(.21,.128,2.6),WOOD)
			pipe(bp+U*6.4,bp+U*7.05+Z*2.2,.058,INK)
			block(bp+U*7.02+Z*2.2,Vector3(.46,.20,.82),INK)
			block(bp+U*6.90+Z*2.2,Vector3(.35,.08,.64),"!ffdb92")
			if ci>0:
				for dz in [-1.0,1.0]:
					var p0=curve_pts[ci-1]+Vector3(0,9.2,dz)
					var p1=bp+Vector3(0,9.2,dz)
					var prev_b=p0
					for k in range(1,11):
						var next_b=p0.lerp(p1,float(k)/10.)-U*sin(PI*k/10.)*1.10
						pipe(prev_b,next_b,.020,INK)
						prev_b=next_b
	# Southern Road Security Checkpoint neatly tucked just outside south fence (z=27.6..29.2).
	var booth=Vector3(-9.5,0,27.6)
	block(booth+U*.55,Vector3(2.4,1.1,2.4),CREAM)
	block(booth+U*1.65,Vector3(2.26,1.1,2.26),PANE)
	block(booth+U*1.65,Vector3(1.1,.7,.15),"!ffd58a")
	for cx in [-1.1,1.1]:
		for cz in [-1.1,1.1]:
			block(booth+Vector3(cx,1.65,cz),Vector3(.16,1.12,.16),CREAM)
	block(booth+U*2.42,Vector3(3.25,.28,3.25),ROOF)
	block(booth+U*2.28,Vector3(3.32,.14,3.32),CREAM)
	pipe(booth+U*2.56,booth+U*2.90,.13,"!ff3b22")
	# Striped drop-arm barrier & concrete jersey blocks across south road at z=28.8.
	block(Vector3(-6.2,.55,28.8),Vector3(.42,1.1,.42),INK)
	for j in 12:
		block(Vector3(-5.5+j*.85,.98,28.8),Vector3(.82,.14,.10),YELLOW if j%2==0 else INK)
	for jx in [-7.2,7.2]:
		block(Vector3(jx,.42,28.8),Vector3(1.8,.84,.68),STUCCO)
	if H.cache.has("nevada ivory"):
		var patrol=H.new().attach(self,"nevada ivory")
		patrol.transform=Transform3D(Basis(U,-.32),Vector3(2.8,0,32.2))
		patrol.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	avoid_rects.append([-9.5,27.6,3.5,3.5])
	# Iconic Nevada Test Site landmarks safely north of the playable fence & North service road (z=-46).
	# 1) Municipal Water Tower at (-18, 0, -64), height ~25m.
	var wt_pos=Vector3(-18,0,-64)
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
	# 2) Atomic Shot / Blast-Monitoring Gantry Tower at (16, 0, -68), height ~30m.
	var st_pos=Vector3(16,0,-68)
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
	# 3) Concrete Blast-Observation Bunker at (4, 0, -54) north of service road.
	var bk_pos=Vector3(4,0,-54)
	block(bk_pos+U*1.55,Vector3(10.5,3.1,6.2),STUCCO)
	block(bk_pos+U*3.22,Vector3(11.3,.32,7.0),ROOF)
	block(bk_pos+Vector3(0,2.25,3.12),Vector3(7.6,.48,.16),INK)
	block(bk_pos+Vector3(-3.8,1.15,3.14),Vector3(1.25,2.3,.12),WOOD)
	pipe(bk_pos+Vector3(2.8,3.38,-1.2),bk_pos+Vector3(2.8,4.6,-1.2),.22,INK)
	pipe(bk_pos+Vector3(2.8,4.6,-1.2),bk_pos+Vector3(2.8,4.85,-1.2),.34,CREAM)
	pipe(bk_pos+Vector3(-1.5,3.38,0),bk_pos+Vector3(-1.5,5.2,0),.09,INK)
	block(bk_pos+Vector3(-1.5,5.3,.25),Vector3(.9,.65,.22),CREAM,Basis(X,-.28))
	# 4) Desert Telemetry Radar Dishes & Test-Site Equipment Pads safely north of service road.
	for r_info in [[Vector3(-36,0,-54),0.35],[Vector3(36,0,-55),-0.42]]:
		var rp0=r_info[0]
		var rb=Basis(U,r_info[1])
		block(rp0+U*.15,Vector3(5.4,.30,5.4),STUCCO,rb)
		block(rp0+U*1.2,Vector3(3.0,2.1,2.4),"7f8783",rb)
		pipe(rp0+U*2.25,rp0+U*5.2,.16,INK)
		var dish=H.new()
		var dkey="radar dish"
		if not H.cache.has(dkey):
			dish.turned(Vector3.ZERO,H.FRONT,[[.42,1.65],[.22,1.35],[.06,.75],[.0,.18],[-.12,.22]],"dcd8cc",H.ENAMEL,22)
			dish.rod(Vector3.ZERO,Z*1.35,.05,"323a40",H.STEEL,8)
			dish.cyl(Z*1.38,.16,.18,"b03931",H.ENAMEL,H.FRONT,12)
		var dnode=dish.attach(self,dkey)
		dnode.transform=Transform3D(rb*Basis(X,-.42),rp0+U*5.5)
		dnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		avoid_rects.append([rp0.x,rp0.z,5.0,5.0])
	# Steel test-range barrels & wooden perimeter fence posts safely outside the North fence & road!
	for b_x in [-24.,-12.,22.,48.]:
		for k in 3:
			var bp=Vector3(b_x+k*.85,0,-40.5+(k%2)*.65)
			var bm=H.new()
			var bkey="range drum "+str(k%2)
			if not H.cache.has(bkey):
				var dc="c68f2c" if k%2==0 else "4a5c54"
				bm.cyl(U*.52,.32,1.04,dc,H.ENAMEL,H.VERTICAL,16,.02)
				for ry in [.24,.52,.80]: bm.ring(U*ry,.34,.31,.04,"2b3136",H.STEEL,H.VERTICAL,16)
			var bnode=bm.attach(self,bkey)
			bnode.position=bp
			bnode.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for fx in range(-80,84,8):
		if absf(fx)<12: continue
		var fp=Vector3(fx,0,-58.5)
		pipe(fp,fp+U*1.65,.09,WOOD)
		if fx<76 and not (fx>=-16 and fx<=8):
			pipe(fp+U*1.35,Vector3(fx+8,1.35,-58.5),.025,INK)
			pipe(fp+U*.75,Vector3(fx+8,.75,-58.5),.025,INK)
	var avoid_pts=[[-6,-35,64.],[49,-58,64.],[-84,12,64.],[-18,-64,64.],[16,-68,64.],[4,-54,64.]]
	# 3-Tier High-Resolution Mojave Mesas, Deep Eroded Valleys & Distant Nevada Mountain Panorama (cached).
	if desert_ridge==null:
		var ridges=FastNoiseLite.new()
		ridges.seed=141
		ridges.frequency=.014
		ridges.fractal_octaves=5
		ridges.fractal_gain=.52
		var crags=FastNoiseLite.new()
		crags.seed=887
		crags.frequency=.046
		crags.fractal_octaves=4
		var mesh=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var slices=384
		var steps=18
		var stride=steps+1
		# Tier 0: Foreground red-rock mesas & open canyon valleys (r=102..172m, broad flat-top mesas up to ~24m)
		# Tier 1: Mid-ground broad sculpted canyon ridges & valleys (r=182..276m, sweeping escarpments up to ~48m)
		# Tier 2: Broad majestic distant Nevada / Mojave horizon ranges (r=292..410m, wide ridgelines up to ~78m)
		var tier_r0=[102.,182.,292.]
		var tier_span=[70.,94.,118.]
		var tier_base_h=[6.,15.,26.]
		var tier_peak_h=[17.,34.,52.]
		var tier_peaks=[8,10,12]
		for tier in 3:
			var tbase=tier*(slices+1)*stride
			for k in slices+1:
				var n=k%slices
				var a=TAU*n/slices
				var dir=Vector3(sin(a),0,cos(a))
				var r_mid=tier_r0[tier]+tier_span[tier]*.55
				var sample_p=dir*r_mid
				# Broad, natural multi-shouldered Nevada mountain ridges & flat-top mesas separated by open valleys!
				var summit=0.0
				var p_count=tier_peaks[tier]
				for j in p_count:
					var ang=(j+.31*sin(j*11.7+tier*2.1))*TAU/p_count+tier*.41
					var off=wrapf(a-ang,-PI,PI)
					var slope=(1.55 if off<0. else 2.25)+.55*sin(j*4.3+tier)
					var w=maxf(0.,1.-absf(off)*slope)
					# Broad shouldered ridge curve (cubic smoothstep + slight flat mesa plateau) — zero pointy cones!
					w=w*w*(3.0-2.0*w)*(.64+.36*sin(j*29.3+tier*7.))
					if tier==0: w=minf(w*1.35,0.82)
					elif tier==1: w=minf(w*1.18,0.90)
					summit=maxf(summit,w)
				var macro=ridges.get_noise_2d(sample_p.x,sample_p.z)
				var jagged=crags.get_noise_2d(sample_p.x*1.6,sample_p.z*1.6)
				# Wide open canyon valleys carved between mountain massifs so distant ranges shine through!
				var valley_cut=smoothstep(-.28,.52,macro+summit*.65)
				var crest_h=lerpf(tier_base_h[tier]*.25,tier_base_h[tier],valley_cut)+tier_peak_h[tier]*summit+macro*(6.+tier*6.)+jagged*(2.6+tier*2.4)*summit
				crest_h=maxf(3.0,crest_h)
				for i in stride:
					var f=float(i)/float(steps)
					# Cross-section profile: gentle sandy talus apron -> stepped cliff escarpments -> rugged crest -> far backslope.
					var profile=0.0
					if f<0.78:
						var u=f/0.78
						var smooth_u=pow(u,1.25)
						# Subtle geological cliff terracing on foreground & mid-ground mesas.
						var terrace=sin(u*TAU*2.5)*0.032*(1.0-tier*0.32)*smoothstep(0.15,0.85,u)
						profile=clampf(smooth_u+terrace,0.0,1.0)
					else:
						var back_u=(f-0.78)/0.22
						profile=lerpf(1.0,0.42,back_u*back_u)
					var radial_warp=ridges.get_noise_2d(sample_p.x*.9+f*18.,sample_p.z*.9-f*14.)*(12.+tier*10.)
					var dist=tier_r0[tier]+tier_span[tier]*f+radial_warp*sin(PI*f)
					var wp=dir*dist
					var crag_n=crags.get_noise_2d(wp.x,wp.z)
					var ravine=absf(ridges.get_noise_2d(wp.x*2.1,wp.z*2.1))
					var alt=lerpf(-2.4,crest_h,profile)
					if f>0.06:
						alt+=crag_n*(2.8+tier*2.2)*sin(PI*minf(1.0,f/0.82))
						alt-=ravine*(3.2+tier*2.4)*smoothstep(0.12,0.75,f)*(1.0-0.55*summit)
					var elev_uv=clampf((alt+2.4)/maxf(12.0,crest_h+4.0),0.0,1.0)
					mesh.set_uv(Vector2(elev_uv,tier*.5))
					mesh.add_vertex(Vector3(wp.x,alt,wp.z))
					if k==slices or i==steps: continue
					var v0=tbase+k*stride+i
					var v1=tbase+(k+1)*stride+i
					for idx_v in [v0,v1,v0+1,v1,v1+1,v0+1]: mesh.add_index(idx_v)
		mesh.generate_normals()
		desert_ridge=mesh.commit()
	var ridge=MeshInstance3D.new()
	ridge.mesh=desert_ridge
	var m_mat=ShaderMaterial.new()
	m_mat.shader=preload("res://mesa.gdshader")
	m_mat.set_shader_parameter("strata",paint)
	m_mat.set_shader_parameter("tod",current_tod)
	mesa_mat=m_mat
	ridge.material_override=m_mat
	ridge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ridge)
	# Smooth parallel-transported organic loft along a 3D spine ordered from tip (index 0) to base (index last).
	var loft_curve=func(m:H,pts_r:Array,sides:int,col:String,kind:int,flute_n:int=0,flute_amp:float=0.0,root_flare:float=0.0):
		var n_pts=pts_r.size()
		if n_pts<2: return
		var rings=[]
		var right=Vector3.ZERO
		for i in n_pts:
			var pt:Vector3=pts_r[i][0]
			var rad:float=pts_r[i][1]
			var t_dir:Vector3
			if i==0: t_dir=(pts_r[0][0]-pts_r[1][0]).normalized()
			elif i==n_pts-1: t_dir=(pts_r[n_pts-2][0]-pts_r[n_pts-1][0]).normalized()
			else: t_dir=(pts_r[i-1][0]-pts_r[i+1][0]).normalized()
			if t_dir.length_squared()<1e-6: t_dir=U
			if i==0:
				var ref=Z if absf(t_dir.dot(Z))<.92 else X
				right=ref.cross(t_dir).normalized()
			else:
				var proj=right-t_dir*right.dot(t_dir)
				if proj.length_squared()<1e-6:
					var ref2=Z if absf(t_dir.dot(Z))<.92 else X
					right=ref2.cross(t_dir).normalized()
				else:
					right=proj.normalized()
			var fwd=t_dir.cross(right).normalized()
			var ring=PackedVector3Array()
			for k in sides:
				var a=TAU*k/sides
				var rk=rad
				if flute_n>0: rk*=1.0+flute_amp*cos(flute_n*a)
				if root_flare>0.0 and i>=n_pts-2:
					var f_w=1.0 if i==n_pts-1 else 0.45
					rk*=1.0+root_flare*f_w*(0.5+0.5*cos(5.0*a+0.7))
				ring.append(pt+(right*cos(a)+fwd*sin(a))*rk)
			rings.append(ring)
		m.ink(col,kind)
		m.smooth_loft(rings,true,true)
	# Cached suburban shade trees strictly in the green suburban yard belt (z in 18..76).
	var tkey="suburb tree"
	var tm=H.new()
	if not H.cache.has(tkey):
		# Gently curving tapered trunk with organic root buttress flare & bark texture.
		loft_curve.call(tm,[
			[Vector3(.08,3.45,-.05),.16],
			[Vector3(.11,2.65,-.06),.21],
			[Vector3(.07,1.80,-.03),.25],
			[Vector3(.02,.95,.01),.29],
			[Vector3(0,.28,0),.35],
			[Vector3(0,-.06,0),.44]
		],14,"684934",H.WOOD,7,0.038,0.28)
		for br in 4:
			var ang=br*TAU/4.+.32
			var d=Vector3(cos(ang),0,sin(ang))
			var base_y=2.35+br*.22
			var tip=d*1.58+U*(4.25+(br%2)*.42)
			loft_curve.call(tm,[
				[tip,.075],
				[d*1.12+U*(3.65+(br%2)*.24),.105],
				[d*.54+U*(2.95+br*.14),.135],
				[Vector3(.06,base_y,-.03),.155]
			],10,"684934",H.WOOD,5,0.03)
			Details.crown(tm,tip+U*.38,178+br*17)
		loft_curve.call(tm,[
			[Vector3(.12,5.35,-.08),.065],
			[Vector3(.13,4.42,-.07),.105],
			[Vector3(.08,3.30,-.05),.155]
		],10,"684934",H.WOOD,5,0.03)
		Details.crown(tm,Vector3(.10,5.55,-.06),796)
		tm.finish_mesh(tkey)
	var add_mm=func(mesh_key:String,xforms:Array,shadow:bool):
		if xforms.is_empty() or not H.cache.has(mesh_key) or H.cache[mesh_key]==null: return
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=H.cache[mesh_key]
		mm.instance_count=xforms.size()
		for i in xforms.size(): mm.set_instance_transform(i,xforms[i])
		var mmi=MultiMeshInstance3D.new()
		mmi.multimesh=mm
		mmi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
	# Independent of the cached ridge mesh and of fence geometry.
	scenery.seed=8154
	var tree_xforms_sh=[]
	var tree_xforms_nosh=[]
	for attempt in 95:
		if tree_xforms_sh.size()+tree_xforms_nosh.size()>=20: break
		var tp=Vector3(scenery.randf_range(-80.,80.),0,scenery.randf_range(20.,76.))
		if not outside_clear(Vector2(tp.x,tp.z),4.4,avoid_rects,avoid_pts): continue
		var sc=scenery.randf_range(.85,1.25)
		var xf=Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(sc,sc,sc)),tp)
		if tp.length()<60.: tree_xforms_sh.append(xf)
		else: tree_xforms_nosh.append(xf)
	add_mm.call(tkey,tree_xforms_sh,true)
	add_mm.call(tkey,tree_xforms_nosh,false)
	# Cached iconic multi-armed fluted Saguaro cacti with continuously curved organic arms & desert blooms!
	var skeys=["saguaro a","saguaro b"]
	for si in 2:
		var sm=H.new()
		if not H.cache.has(skeys[si]):
			var col="496d3b" if si==0 else "557944"
			var th=4.45 if si==0 else 3.80
			# Smooth 10-ribbed fluted trunk with rounded domed apex.
			loft_curve.call(sm,[
				[U*th,.02],
				[U*(th-.05),.16],
				[U*(th-.15),.27],
				[U*(th-.32),.33],
				[U*(th*.74),.35],
				[U*(th*.48),.36],
				[U*(th*.22),.34],
				[Vector3.ZERO,.37],
				[U*(-.08),.39]
			],20,col,H.PAINT,10,0.088)
			# Continuously curved fluted arms sweeping smoothly out & upward (zero 90° stick joints!).
			var arms=[[1.65,1.0,1.02,1.62],[2.38,-1.0,.92,1.32]] if si==0 else [[1.45,1.0,.90,1.42],[2.08,-1.0,.86,1.22],[1.85,0.22,.82,1.10]]
			for a in arms:
				var ay=a[0]
				var reach=a[2]
				var rise=a[3]
				var dir=Vector3(a[1],0,0.38 if absf(a[1])<.5 else 0.14).normalized()
				var tip_p=dir*reach+U*(ay+rise)
				loft_curve.call(sm,[
					[tip_p,.018],
					[tip_p-U*.04,.12],
					[tip_p-U*.12,.19],
					[tip_p-U*.26,.225],
					[dir*reach+U*(ay+rise*.56),.235],
					[dir*(reach*.98)+U*(ay+rise*.20),.23],
					[dir*(reach*.84)+U*(ay+.02),.225],
					[dir*(reach*.56)+U*(ay-.06),.21],
					[dir*(reach*.28)+U*(ay-.03),.185],
					[dir*.06+U*(ay+.02),.16]
				],14,col,H.PAINT,7,0.082)
				# Creamy white Saguaro crown flower wreath at arm apex.
				for fl in 6:
					var fb=Basis(U,fl*TAU/6.+ay)
					Details.leaf(sm,tip_p+U*.01,fb.z*.085+U*.065,fb.x*.038,fb.z*.11+U*.025,"f5ecd0")
				sm.smooth_ellipsoid(tip_p+U*.035,Vector3(.052,.038,.052),"e7b93c",H.ENAMEL,I,8,4)
			for fl in 7:
				var fb=Basis(U,fl*TAU/7.)
				Details.leaf(sm,U*(th+.01),fb.z*.095+U*.072,fb.x*.042,fb.z*.125+U*.03,"f5ecd0")
			sm.smooth_ellipsoid(U*(th+.038),Vector3(.062,.042,.062),"e7b93c",H.ENAMEL,I,8,4)
			sm.finish_mesh(skeys[si])
	var sag_xf=[[],[]]
	var placed_sag=0
	for attempt in 220:
		if placed_sag>=62: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(34.,92.)
		var sp=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if sp.z>18. and absf(sp.x)<82.: continue
		if not outside_clear(Vector2(sp.x,sp.z),3.8,avoid_rects,avoid_pts): continue
		var ssc=scenery.randf_range(.75,1.32)
		sag_xf[placed_sag%2].append(Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(ssc,ssc,ssc)),sp))
		placed_sag+=1
	for si in 2: add_mm.call(skeys[si],sag_xf[si],false)
	# Cached 10-fluted organic Barrel Cacti with sculpted multi-petal golden blossom crowns.
	var bckey="barrel cactus"
	var bcm=H.new()
	if not H.cache.has(bckey):
		for c_off in [[Vector3.ZERO,1.0],[Vector3(.78,0,.42),.65],[Vector3(-.62,0,.55),.52]]:
			var sc=c_off[1]
			var cp=c_off[0]
			loft_curve.call(bcm,[
				[cp+U*(.86*sc),.02*sc],
				[cp+U*(.89*sc),.18*sc],
				[cp+U*(.81*sc),.35*sc],
				[cp+U*(.64*sc),.46*sc],
				[cp+U*(.42*sc),.49*sc],
				[cp+U*(.20*sc),.45*sc],
				[cp+U*(.02*sc),.37*sc],
				[cp-U*(.05*sc),.30*sc]
			],20,"4b703c",H.PAINT,10,0.095)
			for fl in 8:
				var fb=Basis(U,fl*TAU/8.+sc*3.)
				Details.leaf(bcm,cp+U*(.88*sc),(fb.z*.12+U*.10)*sc,fb.x*.052*sc,(fb.z*.15+U*.04)*sc,"f4c538" if fl%2==0 else "e8a12b")
			bcm.smooth_ellipsoid(cp+U*(.91*sc),Vector3(.08*sc,.05*sc,.08*sc),"cf6226",H.ENAMEL,I,8,4)
		bcm.finish_mesh(bckey)
	var bc_xf=[]
	for attempt in 200:
		if bc_xf.size()>=65: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(32.,92.)
		var bp=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if bp.z>18. and absf(bp.x)<80.: continue
		if not outside_clear(Vector2(bp.x,bp.z),3.2,avoid_rects,avoid_pts): continue
		var bsc=scenery.randf_range(.75,1.35)
		bc_xf.append(Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(bsc,bsc,bsc)),bp))
	add_mm.call(bckey,bc_xf,false)
	# Cached rugged stratified Mojave sandstone outcrops across 360° desert perimeter.
	var rkeys=["desert rock a","desert rock b"]
	for ri in 2:
		var rm=H.new()
		if not H.cache.has(rkeys[ri]):
			var col="a97655" if ri==0 else "8e5e43"
			var alt_col="916245" if ri==0 else "ad7b59"
			var lobes=[[Vector3.ZERO,1.72,1.38,1.34,3.1],[Vector3(1.38,0,.78),1.08,.86,.94,1.4],[Vector3(-1.12,0,-.82),.88,.72,.76,4.7]] if ri==0 else [[Vector3.ZERO,1.88,1.22,1.46,2.2],[Vector3(-1.32,0,.72),1.04,.82,.96,5.1],[Vector3(1.08,0,-.74),.80,.62,.86,0.8]]
			for li in lobes.size():
				var lb=lobes[li]
				var lp:Vector3=lb[0]
				var rx:float=lb[1]
				var ry:float=lb[2]
				var rz:float=lb[3]
				var ph:float=lb[4]
				# Crisp flat-faceted desert sandstone strata slabs (no glossy pillowy domes!).
				var tiers=[[1.0,.34],[.82,.68],[.54,.92],[.24,1.02],[-.08,1.08]]
				var r_sides=9
				var prev_ring=null
				rm.ink(col if li%2==0 else alt_col,H.CLOTH)
				for ti in tiers.size():
					var yy=tiers[ti][0]*ry
					var horiz=tiers[ti][1]
					var ring=PackedVector3Array()
					for k in r_sides:
						var a=TAU*k/r_sides+ti*.14
						var n_rad=1.0+0.19*cos(3.0*a+ph)+0.13*sin(4.0*a-ph*1.4)+0.07*cos(5.0*a+ti*1.7)
						var y_jit=0.08*ry*sin(3.0*a+ph+ti) if ti>0 and ti<tiers.size()-1 else 0.0
						ring.append(lp+Vector3(cos(a)*rx*horiz*n_rad,yy+y_jit,-sin(a)*rz*horiz*n_rad))
					if prev_ring==null:
						rm.face(ring,U)
					else:
						rm.bridge(prev_ring,ring)
					prev_ring=ring
			rm.finish_mesh(rkeys[ri])
	var rock_xf=[[],[]]
	var placed_rocks=0
	for attempt in 160:
		if placed_rocks>=56: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(34.,92.)
		var rp=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if rp.z>18. and absf(rp.x)<82.: continue
		if not outside_clear(Vector2(rp.x,rp.z),4.0,avoid_rects,avoid_pts): continue
		var rsc=scenery.randf_range(.75,1.85)
		rock_xf[placed_rocks%2].append(Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(rsc,rsc*scenery.randf_range(.7,1.30),rsc)),rp))
		placed_rocks+=1
	for ri in 2: add_mm.call(rkeys[ri],rock_xf[ri],false)
	# Cached organic Mojave Agave rosettes & Creosote/Sagebrush shrubs (zero low-poly domes!).
	var sckeys=["desert scrub a","desert scrub b"]
	for sci in 2:
		var scm=H.new()
		if not H.cache.has(sckeys[sci]):
			var srng=RandomNumberGenerator.new()
			srng.seed=4410+sci*77
			if sci==0:
				# Sculpted blue-green Mojave Agave rosette (3 phyllotaxis tiers of arched sword-leaves).
				var agave_cols=["507960","618a6d","456a54","799e78","598066"]
				scm.smooth_ellipsoid(U*.08,Vector3(.22,.12,.22),"4a674d",H.PAINT,I,8,4)
				for ti in 3:
					var cnt=[10,8,6][ti]
					var spread=[.52,.36,.18][ti]
					var lift=[.24,.46,.68][ti]
					var w_b=[.082,.068,.054][ti]
					for bi in cnt:
						var a=bi*TAU/cnt+ti*1.12+srng.randf_range(-.12,.12)
						var fb=Basis(U,a)
						var sc=srng.randf_range(.88,1.15)
						Details.leaf(scm,U*.06+fb.z*.08,(fb.z*spread+U*lift)*sc,fb.x*w_b*sc,(fb.z*(spread*1.05)+U*(lift-.22))*sc,agave_cols[(bi+ti)%5])
			else:
				# Gnarled Creosote / Mojave Sagebrush shrub: woody desert twigs + fine multi-toned foliage clusters.
				var sage_cols=["677a4b","7c8c5b","54663d","8f9a66","6f804e","5d6f44"]
				for tw in 10:
					var fb=Basis(U,tw*2.399+srng.randf_range(-.18,.18))
					var mid=fb.z*srng.randf_range(.20,.42)+U*srng.randf_range(.22,.46)
					var tip=mid+fb.z*srng.randf_range(.18,.40)+U*srng.randf_range(.12,.38)
					scm.rod(U*.02,mid,.024,"6b563f",H.WOOD,4)
					scm.rod(mid,tip,.015,"786148",H.WOOD,4)
					for lf in 7:
						var lb=Basis(U,srng.randf()*TAU)
						var lp=mid.lerp(tip,srng.randf_range(.25,1.05))+lb.z*srng.randf_range(.02,.14)+U*srng.randf_range(-.08,.12)
						var lsc=srng.randf_range(.80,1.32)
						Details.leaf(scm,lp,(lb.z*.08+U*.09)*lsc,lb.x*.052*lsc,(lb.z*.10+U*srng.randf_range(-.05,.08))*lsc,sage_cols[srng.randi()%6])
					if tw%3==0:
						scm.smooth_ellipsoid(tip+U*.04,Vector3(.036,.032,.036),"e6c24a",H.ENAMEL,I,6,3)
			scm.finish_mesh(sckeys[sci])
	var scrub_xf=[[],[]]
	var placed_scrub=0
	for attempt in 260:
		if placed_scrub>=110: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(30.,94.)
		var sp=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if sp.z>18. and absf(sp.x)<82.: continue
		if not outside_clear(Vector2(sp.x,sp.z),3.2,avoid_rects,avoid_pts): continue
		var ssc=scenery.randf_range(.78,1.52)
		scrub_xf[placed_scrub%2].append(Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(ssc,ssc,ssc)),sp))
		placed_scrub+=1
	for sci in 2: add_mm.call(sckeys[sci],scrub_xf[sci],false)
	# Cached organic Mojave Joshua Trees (fibrous curved trunks + spiky dagger-leaf rosettes, GPU-instanced).
	var jkeys=["joshua a","joshua b"]
	for ji in 2:
		var jm=H.new()
		if not H.cache.has(jkeys[ji]):
			var jrng=RandomNumberGenerator.new()
			jrng.seed=9210+ji*131
			var jh=2.55 if ji==0 else 2.15
			# Curved shaggy bark trunk with subtle vertical fluting & flared root base.
			loft_curve.call(jm,[
				[Vector3(.09,jh,-.04),.145],
				[Vector3(.12,jh*.68,-.05),.17],
				[Vector3(.06,jh*.34,-.02),.19],
				[Vector3(0,.22,0),.22],
				[Vector3(0,-.06,0),.28]
			],10,"6e533a",H.WOOD,5,0.055,0.24)
			var j_arms=[[.92,.55,.88,1.25],[-.85,.62,.95,1.08],[.15,-.95,.78,.95]] if ji==0 else [[.88,.48,.82,1.12],[-.72,.78,.86,.98],[.35,-.88,.76,1.18],[-.55,-.72,.68,.84]]
			var j_green=["5c763f","6d884d","4b6434","7f9655","647e45"]
			var j_dry=["8c744b","7a633e"]
			for ai in j_arms.size():
				var a=j_arms[ai]
				var d=Vector3(a[0],0,a[1]).normalized()
				var reach=a[2]
				var rise=a[3]
				var f0=Vector3(.08,jh-.24,-.04)
				var mid=f0+d*(reach*.68)+U*(rise*.34)
				var tip=f0+d*reach+U*rise
				loft_curve.call(jm,[
					[tip,.082],
					[mid.lerp(tip,.55)+d*.06,.098],
					[mid,.112],
					[f0.lerp(mid,.42),.128],
					[f0,.138]
				],8,"6e533a",H.WOOD,4,0.05)
				# Dense spherical rosette of 22 tapered curved dagger-blades (drooping tan skirt + spiky olive-sage crown).
				jm.smooth_ellipsoid(tip,Vector3(.14,.14,.14),"4e6235",H.PAINT,I,8,4)
				for k in 22:
					var u_frac=float(k)/21.0
					var elev=lerpf(-0.52,1.32,u_frac)
					var az=k*2.3999+ai*1.7
					var horiz=cos(elev)
					var dir3=Vector3(cos(az)*horiz,sin(elev),sin(az)*horiz).normalized()
					var side3=dir3.cross(U)
					if side3.length_squared()<1e-4: side3=X
					else: side3=side3.normalized()
					var blen=jrng.randf_range(.38,.60)*(0.82 if u_frac<0.24 else 1.0)
					var col_b=j_dry[k%2] if u_frac<0.26 else j_green[k%5]
					Details.leaf(jm,tip+dir3*.06,dir3*(blen*.55),side3*.042,dir3*(blen*.52)-U*(.06 if u_frac<0.3 else -.02),col_b)
			jm.finish_mesh(jkeys[ji])
	var josh_xf=[[],[]]
	var placed_josh=0
	for j in 110:
		if placed_josh>=58: break
		var ang=scenery.randf_range(0.,TAU)
		var rad=scenery.randf_range(38.,92.)
		var p=Vector3(cos(ang)*rad,0,sin(ang)*rad)
		if p.z>18. and absf(p.x)<82.: continue
		if not outside_clear(Vector2(p.x,p.z),4.5,avoid_rects,avoid_pts): continue
		var jsc=scenery.randf_range(.78,1.38)
		josh_xf[placed_josh%2].append(Transform3D(Basis(U,scenery.randf_range(0.,TAU)).scaled(Vector3(jsc,jsc,jsc)),p))
		placed_josh+=1
	for ji in 2: add_mm.call(jkeys[ji],josh_xf[ji],false)

func entries():
	# Exit vectors point away from the border, into clear space.
	for s in [-1,1]:
		for a in [[58,0,-1,0],[44,14.7,-1,0],[36,-15.,-1,0,"path"],
				[31.,2.68,1,0,"floorboard"],[27.,-8.9,0,1,"service"],
				[25,14.8,-1,0],[19,-14.8,0,1,"path"],[13,5.75,0,-1],
				[49,1.2,-1,0,"path"],[43,-10,0,1],[33.,10.11,-1,0,"floorboard"]]:
			hatch(s,a)
	hatch(1,[54.2,-9.3,-1,0,"shelter"])
	for a in [[-4.35,19,0,-1,"manhole"],[4.32,9.,-1,0,"manhole"],[6.36,-13.,-1,0],
			[-8.75,-2.36,1,0,"manhole"],[-5.66,-21.,1,0,"service"]]:
		hatch(0,a)

func hatch(s,a):
	var p=at(s,a[0],a[1])
	p.y=ground(p)
	var dir=frame(s)*Vector3(a[2],0,a[3])*3.7
	var r_id=room(p)
	# Sectors include pavement, lawns and buildings. Match the actual footprint.
	var style=a[4] if a.size()>4 else "soil"
	arrivals.add_hatch(self,r_id,p+dir,-dir,atan2(dir.x,dir.z),style)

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

