extends RefCounted

# TITAN V3. Local coordinates in metres from the NW corner, +Z south.
const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const ENTRY_WALL = "titan_plaster"
const ENTRY_STEEL = "titan_steel"
const BUNKER_LAYER = 1 << 8
const Entry = preload("res://titan_entry.gd")
const ORIGIN = Vector3(-40,-4.5,-70)
const EXTENT = Rect2(-44,-74,103,54)
const TOP = -28.5
const BOTTOM = -40.5
const LEFT = 48.
const RIGHT = 52.3
const HEIGHT = 4.12
const WALL = "859293"
const STEEL = "334651"
const GOLD = "edaf43"
const IVORY = "eee1c5"
const ZONES = [
	[Rect2(58.5,11.6,27.5,10.8),"01  Ostschleuse · Dekontamination","355b70"],
	[Rect2(58.5,0,27.5,11.6),"02  Prüflabor","327d72"],
	[Rect2(31,0,27.5,17),"03  Generatorhalle","355c69"],
	[Rect2(0,0,31,34),"04  Raketensilo","844633"],
	[Rect2(31,17,27.5,17),"05  Quartiere und Kantine","916440"],
	[Rect2(58.5,22.4,27.5,11.6),"06  Waffenkammer","544e6e"]
]
const BUNKER_HATCHES = [
	[Vector3(78.5,0.0,4.0), Vector3(0.0,0.0,2.2)],
	[Vector3(53.5,0.0,13.5), Vector3(-2.0,0.0,-1.6)],
	[Vector3(25.5,0.0,12.2), Vector3(-2.0,0.0,1.4)],
	[Vector3(9.5,0.0,29.8), Vector3(1.8,0.0,-2.0)],
	[Vector3(54.8,0.0,30.2), Vector3(-2.0,0.0,-1.6)]
]
var active := false
var surface: MeshInstance3D
var surface_shape: CollisionShape3D
var gate: StaticBody3D
var gate_shape: CollisionShape3D
var gate_light: MeshInstance3D
const UNLATCH=.62
const OPEN_TIME=2.45
var elapsed:=0.
var leaves: Array[Node3D]=[]
var stops: Array[CollisionShape3D]=[]
var wheel: MeshInstance3D
var lock_label: Label3D
var rinse
var gate_cells: Array
var original_mesh: Mesh
var original_floor: Shape3D
var open_mesh: ArrayMesh
var open_floor: ConcavePolygonShape3D
var root: Node3D
var body: StaticBody3D
var blocked: Array = []
var shell = H.new()
var prop = H.new()
var footprints: Array = []
var fuses_found_mask := 0
var fuses_installed := 0
var high_voltage := false
var stations: Array = []
var fuse_pickups: Array = []
var power_ctl
var lab_ctl
var armory_ctl
var silo_ctl
var bunker_hatches: Array = []

func contains(p: Vector3) -> bool:
	return (p.z < -35.8 and p.x >= -40.3 and p.x < 46.3 and p.z >= -70.3) or (
		p.x >= 45.9 and p.x <= 53.5 and p.z <= -25.3 and p.z >= -56.8)

func level(p: Vector3) -> float:
	return ORIGIN.y * clampf(inverse_lerp(TOP,BOTTOM,p.z),0.,1.) if p.x > 46. else ORIGIN.y

func area_name(p: Vector3) -> String:
	for zone in ZONES:
		if zone[0].has_point(Vector2(p.x-ORIGIN.x,p.z-ORIGIN.z)):
			return zone[1]
	return "TITAN • Abgang Ost"

func entrance(t):
	# The steel spawn hatch in the middle of the existing shelter stays in place.
	# Keep shelter batches separate from the weathered outdoor steel.
	t.materials[ENTRY_WALL]=C.material(C.PLASTER,Color(WALL))
	t.materials[ENTRY_STEEL]=C.material(H.STEEL,Color(STEEL))
	var b: Basis = t.frame(1)
	for x in [52.84,57.66]:
		t.part(1,x,1.66,-12.76,.94,3.32,.22,t.STUCCO,true)
	t.part(1,55.25,3.08,-12.76,3.88,.48,.28,ENTRY_STEEL,true)
	t.solid_body.get_child(-1).set_meta("nav_skip",true)
	gate_light=Entry.new().shelter(t)
	gate = StaticBody3D.new()
	gate.set_meta("omit_voxel_bake",true)
	t.add_child(gate)
	gate.transform=Transform3D(b,t.at(1,55.25,-12.76))
	gate_shape=door_collider(Vector3(3.9,2.84,.18))
	gate_shape.position=Vector3(0,1.42,0)
	for side in [-1,1]:
		var pivot=Node3D.new()
		pivot.position=Vector3(1.86*side,0,.02)
		gate.add_child(pivot)
		leaves.append(pivot)
		Entry.new().blast_leaf(pivot,side)
		if side<0:
			wheel=Entry.new().locking_wheel(pivot)
		else:
			lock_label=Entry.legend(pivot,Vector3(.93,1.187,.27)-pivot.position,"VERRIEGELT",1.135)
		var stop=door_collider(Vector3(1.94,2.84,.49))
		stop.disabled=true
		stops.append(stop)
	# Straight, covered passage where the slanted shelter meets the desert.
	for x in [LEFT-.13, RIGHT+.13]:
		var begin: float=(-12.76-b.z.x*x)/b.z.z
		t.block(Vector3(x,1.35,(begin-37.)*.5),Vector3(.28,3.7,begin+37.3),ENTRY_WALL,Basis.IDENTITY,true)
	t.block(Vector3(50.15,3.2,-31.5),Vector3(4.85,.28,11.0),ENTRY_STEEL,Basis.IDENTITY,true)
	t.block(Vector3(50.15,.016,-27.1),Vector3(4.3,.032,2.8),ENTRY_STEEL)
	t.block(Vector3(50.15,.036,-28.43),Vector3(4.3,.008,.13),GOLD)
	for x in [48.3,52.]:
		t.block(Vector3(x,1.3,-29.3),Vector3(.1,2.6,.1),ENTRY_STEEL)
		t.block(Vector3(x,1.4,-29.3),Vector3(.12,.29,.12),GOLD)
	t.block(Vector3(50.15,1.35,-36.95),Vector3(4.85,3.7,.22),ENTRY_WALL)

func door_collider(size):
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	c.set_meta("nav_skip",true)
	c.set_meta("finish_code",STEEL)
	gate.add_child(c)
	return c

func permitted(t):
	return t.power and t.targets.mask==t.targets.ALL

func pose_gate(t):
	var release=smoothstep(.02,UNLATCH,elapsed)
	var swing=smoothstep(UNLATCH,OPEN_TIME,elapsed)
	wheel.rotation.z=-release*PI*1.25
	for i in 2:
		leaves[i].rotation.y=(1-2*i)*swing*deg_to_rad(87.)
	var waiting=not t.power and t.targets.mask==t.targets.ALL
	lock_label.text="KEIN STROM" if waiting else ("ENTRIEGELT" if release>=1. else "VERRIEGELT")
	gate_light.material_override.albedo_color=Color("69ffb3") if active else Color("ffb536" if waiting or elapsed>0. else "ff4028")

# One condition for either order, independent of wave changes and sandbox mode.
func advance_gate(t,dt):
	if active: return
	if not permitted(t):
		if elapsed>0.:
			elapsed=0.
			root.hide()
			surface.mesh=original_mesh
			pose_gate(t)
		return
	if not root: prepare(t)
	if elapsed==0.:
		# Reveal the ramp behind the moving leaves. Keep the physics surface
		# and the pathfinding barrier intact until both leaves reach their stops.
		surface.mesh=open_mesh
		root.show()
	elapsed=minf(OPEN_TIME,elapsed+dt)
	pose_gate(t)
	if elapsed>=OPEN_TIME: set_open(t,true)

func sync_gate(t):
	var lanes=t.lanes
	for i in 2:
		stops[i].disabled=not active
	if active:
		for cell in gate_cells: lanes.grid.set_point_solid(cell,false)
		gate_cells.clear()
		# Once deployed, the steel leaves guard the sides of the passage.
		for i in 2:
			var leaf=leaves[i]
			var center=Vector3((2*i-1)*.97,1.42,.155)
			stops[i].transform=Transform3D(leaf.basis,leaf.transform*(center-leaf.position))
			blocked.append_array(lanes.paint(stops[i].global_transform,stops[i].shape.size,false,true))
	else:
		gate_cells=lanes.paint(gate.transform*gate_shape.transform,gate_shape.shape.size,false,true)
	lanes.version+=1
	gate_shape.disabled=active
	pose_gate(t)

func prepare(t):
	if not root:
		root=Node3D.new()
		root.name="TITAN"
		root.set_meta("omit_voxel_bake",true)
		t.add_child(root)
		root.position=ORIGIN
		build_floor()
		body=StaticBody3D.new()
		body.collision_layer=0
		root.add_child(body)
		build()
		shell.attach(root).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		prop.attach(root)
		interior_materials()
		sync_machines()
		# The underground geometry has its own lights. Do not rely on outdoor
		# shadow cascades to keep sunlight off the enamel at every view angle.
		if t.daylight.sun:
			t.daylight.sun.light_cull_mask &= ~BUNKER_LAYER
		shell=null
		prop=null

func set_open(t,enabled: bool):
	if active==enabled or (enabled and not permitted(t)): return
	if enabled and elapsed<OPEN_TIME: return
	elapsed=OPEN_TIME if enabled else 0.
	body.collision_layer=1 if enabled else 0
	if enabled:
		for c in body.get_children():
			if c.has_meta("nav_skip"): continue
			var cylinder=c.shape is CylinderShape3D
			var size=Vector3(c.shape.radius*2,c.shape.height,c.shape.radius*2) if cylinder else c.shape.size
			blocked.append_array(t.lanes.paint(c.global_transform,size,cylinder,true))
	else:
		for cell in blocked: t.lanes.grid.set_point_solid(cell,false)
		blocked.clear()
	active=enabled
	sync_gate(t)
	_sync_bunker_hatches(t,enabled)
	root.visible=enabled
	if not enabled: rinse.reset()
	surface.mesh=open_mesh if enabled else original_mesh
	surface_shape.shape=open_floor if enabled else original_floor

func _sync_bunker_hatches(t, enabled: bool):
	if enabled:
		if not bunker_hatches.is_empty(): return
		var finish=C.material()
		for spec in BUNKER_HATCHES:
			var pos=ORIGIN+spec[0]
			var out_v: Vector3=spec[1]
			var before=t.arrivals.hatches.size()
			t.arrivals.add_hatch(t,15,pos+out_v,-out_v,atan2(out_v.x,out_v.z),"service")
			if t.arrivals.hatches.size()>before:
				var h=t.arrivals.hatches.back()
				h["bunker"]=true
				h.root.set_meta("omit_voxel_bake",true)
				for mi in h.root.find_children("*","MeshInstance3D",true,false):
					mi.layers=BUNKER_LAYER
					if mi.mesh and mi.get_active_material(0)==H.finish:
						mi.material_override=finish
				bunker_hatches.append(h)
	else:
		for h in bunker_hatches:
			if h.alarm!=null:
				t.arrivals.close(h)
			t.arrivals.hatches.erase(h)
			if is_instance_valid(h.root):
				h.root.queue_free()
		bunker_hatches.clear()

func interior_materials():
	# Include the nested display weapons. Keep cached meshes, glass, tile joints
	# and the animated instruments intact. Only the local instances change.
	var finish=C.material()
	for node in root.find_children("*","Node3D",true,false):
		if node is Light3D:
			node.light_cull_mask=BUNKER_LAYER
		elif node is MeshInstance3D:
			node.layers=BUNKER_LAYER
			if node.mesh and node.get_active_material(0)==H.finish:
				node.material_override=finish

# The regular map uses an infinite analytical plane. For the open gate replace it
# with a flat triangle surface with a real hole, a ramp and the lower floor.
func quad(faces: Array, x0, z0, x1, z1, y0=0., y1=0.):
	var a=Vector3(x0,y0,z0)
	var b=Vector3(x1,y0,z0)
	var c=Vector3(x1,y1,z1)
	var d=Vector3(x0,y1,z1)
	faces.append_array([a,b,c,a,c,d])

# Keep each triangle small. Large spans cause swept capsules to dip on contact.
func tiles(faces: Array, x0, z0, x1, z1, y=0.):
	var w=ceili((x1-x0)/4.)
	var d=ceili((z1-z0)/4.)
	for i in w:
		var x=lerpf(x0,x1,float(i)/w)
		var xx=lerpf(x0,x1,float(i+1)/w)
		for j in d:
			quad(faces,x,lerpf(z0,z1,float(j)/d),xx,lerpf(z0,z1,float(j+1)/d),y,y)

func build_floor():
	original_mesh=surface.mesh
	original_floor=surface_shape.shape
	var faces=[]
	quad(faces,-217.5,TOP,217.5,217.5)
	quad(faces,-217.5,-217.5,217.5,BOTTOM)
	quad(faces,-217.5,BOTTOM,LEFT,TOP)
	quad(faces,RIGHT,BOTTOM,217.5,TOP)
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in faces:
		st.set_normal(Vector3.UP)
		st.set_tangent(Plane(1,0,0,1))
		st.add_vertex(p)
	open_mesh=st.commit()
	open_mesh.surface_set_material(0,original_mesh.material)
	faces.clear()
	tiles(faces,-68.,TOP,68.,29.)
	tiles(faces,-68.,-34.,LEFT,TOP)
	tiles(faces,RIGHT,-34.,68.,TOP)
	quad(faces,LEFT,BOTTOM,RIGHT,TOP,ORIGIN.y,0.)
	tiles(faces,-41.,-71.,54.,BOTTOM,ORIGIN.y)
	tiles(faces,-41.,BOTTOM,LEFT,-35.,ORIGIN.y)
	open_floor=ConcavePolygonShape3D.new()
	open_floor.set_faces(PackedVector3Array(faces))

func solid(p: Vector3,size: Vector3,overhead=false):
	var c=CollisionShape3D.new()
	c.shape=BoxShape3D.new()
	c.shape.size=size
	c.position=p
	body.add_child(c)
	if overhead:
		c.set_meta("nav_skip",true)
	else:
		footprints.append(Rect2(p.x-size.x*.5,p.z-size.z*.5,size.x,size.z))

func wall(x,z,w,d,color=STEEL):
	var p=Vector3(x,HEIGHT*.5,z)
	var size=Vector3(w,HEIGHT,d)
	solid(p,size)
	shell.box(p,size,WALL,C.PLASTER)
	shell.box(Vector3(x,.79,z),Vector3(w+.014,1.58,d+.014),color,H.PAINT)
	shell.box(Vector3(x,1.59,z),Vector3(w+.023,.072,d+.023),IVORY,H.ENAMEL)
	shell.box(Vector3(x,.13,z),Vector3(w+.038,.26,d+.038),STEEL,H.STEEL)

func sign_at(p: Vector3,dir: Vector3,word: String,width: float):
	var label=H.lettering(root,p,word,IVORY,.003,"display",Basis(Vector3.UP,atan2(dir.x,dir.z)))
	label.pixel_size=width/maxf(1.,label.font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,84).x)

func portal(x,z,along_z,color):
	var axis=Vector3.BACK if along_z else Vector3.RIGHT
	var normal=Vector3.RIGHT if along_z else Vector3.BACK
	var mid=Vector3(x,3.72,z)
	var beam=axis*7.18+normal*.57+Vector3.UP*.8
	shell.box(mid,beam,color,H.PAINT)
	solid(mid,beam,true)
	for s in [-1.,1.]:
		var foot=Vector3(x,0,z)+axis*s*3.59
		shell.box(foot+Vector3.UP*1.66,axis*.19+normal*.54+Vector3.UP*3.32,STEEL)
		shell.box(foot+Vector3.UP*1.35,axis*.207+normal*.56+Vector3.UP*.39,GOLD,H.ENAMEL)
		shell.box(foot+Vector3.UP*3.04,axis*.207+normal*.56+Vector3.UP*.105,"8ce8ce",H.LIGHT)
	shell.box(Vector3(x,.013,z),axis*7.+normal*.18+Vector3.UP*.016,GOLD,H.PAINT)

func lamp(x,z,col="ffd697"):
	var p=Vector3(x,HEIGHT-.13,z)
	shell.box(p,Vector3(2.64,.2,.52),STEEL)
	shell.box(p-Vector3.UP*.12,Vector3(2.41,.054,.33),col,H.LIGHT)
	var l=OmniLight3D.new()
	l.position=p-Vector3.UP*.7
	l.light_color=Color(col)
	l.light_energy=3.6
	l.omni_range=11.
	l.light_specular=.28
	# The silo ring and the laboratory bench already illuminate the working areas.
	if x<31 or (x>=59 and z<23):
		l.light_energy=2.45
		l.light_specular=.15
	# In the mess and armory the pendants now provide the task lighting.
	if z>=25 and x>=31 and x<86:
		l.light_energy=1.95
		l.light_specular=.085
	l.distance_fade_enabled=true
	l.distance_fade_begin=27.
	l.distance_fade_length=8.
	root.add_child(l)

func build():
	# NW (-40,-70), SE (46,-36). Only the east airlock is open to the approach.
	for i in ZONES.size():
		var zone=ZONES[i]
		var r: Rect2=zone[0]
		var at=r.get_center()
		if i>=2:
			var deck=preload("res://titan_fittings.gd").deck(root,r,i+1)
			if i+1==4:
				var desk=preload("res://titan_silo.gd").DESK
				deck.set_shader_parameter("launch_desk",Vector2(desk.x,desk.z))
		else:
			shell.box(Vector3(at.x,-.083,at.y),Vector3(r.size.x,.16,r.size.y),"505961",C.SEALED_CONCRETE)
		for s in [-1,1]:
			shell.box(Vector3(at.x,.001,at.y+s*(r.size.y*.5-.72)),Vector3(r.size.x-1.42,.008,.1),zone[2],H.PAINT)
	shell.box(Vector3(43,4.23,17),Vector3(86.5,.22,34.5),"303d45",C.PLASTER)
	solid(Vector3(43,4.23,17),Vector3(86.5,.22,34.5),true)
	for z in [0.,34.]: wall(43,z,86.5,.5)
	wall(0,17,.5,34.,"844633")
	for z in [6.75,27.25]: wall(86,z,.5,13.5)
	for x in [31.,58.5]:
		for span in [[0.,4.25],[11.25,22.75],[29.75,34.]]:
			wall(x,(span[0]+span[1])*.5,.46,span[1]-span[0])
		portal(x,7.75,true,"30635e")
		portal(x,26.25,true,"894f38")
	# Continuous wall, including the two former shortcuts behind the kitchen.
	wall(44.75,17,27.5,.52,"805437")
	for z in [11.6,22.4]:
		for span in [[58.5,61.5],[68.5,75.],[82.,86.]]:
			wall((span[0]+span[1])*.5,z,span[1]-span[0],.46,"395866")
		for x in [65.,78.5]:
			portal(x,z,false,"305267")
	portal(86,17,true,"395866")
	for pos in [[6,7],[24,7],[6,26],[24,26],[37,8],[51,8],[37,25],[51,25],[64,6],[79,6],[65,28],[79,28]]:
		lamp(pos[0],pos[1],"b7edff" if pos[0]>59 and pos[1]<23 else "ffda9d")
	approach()
	furniture()

func approach():
	# A 12 m descent with a level turn at the bottom, facing west into zone 01.
	var pitch=Basis(Vector3.RIGHT,-atan2(4.5,12.))
	var plane=Vector3(90.15,2.25,35.5)
	shell.box(plane-pitch.y*.085,Vector3(4.3,.16,12.82),STEEL,C.SEALED_CONCRETE,0.,pitch)
	for i in 30:
		var step=plane+pitch.z*((i-14.5)*12.81/30.)
		shell.box(step,Vector3(4.3,.012,.055),"859797",H.ENAMEL,0.,pitch)
	for k in [-1,1]:
		var edge=plane+Vector3.RIGHT*k*1.78
		shell.box(edge+pitch.y*.008,Vector3(.09,.015,12.8),GOLD,H.ENAMEL,0.,pitch)
	wall(89.2,13.3,6.65,.4)
	wall(87.,20.7,2.4,.4)
	wall(92.5,27.4,.4,28.6)
	wall(87.8,31.1,.4,20.8)
	shell.box(Vector3(89.25,-.08,17),Vector3(6.5,.16,7.),"505961",C.SEALED_CONCRETE)
	shell.box(Vector3(90.15,-.08,25.),Vector3(4.4,.16,9.),"505961",C.SEALED_CONCRETE)
	shell.box(Vector3(89.2,4.23,23.2),Vector3(6.6,.22,20.2),STEEL)
	# Keep jumping players below the terrain and away from the back of the facade.
	solid(Vector3(89.2,4.23,23.2),Vector3(6.6,.22,20.2),true)
	for z in [17,25,32]: lamp(90,z)
	Entry.new().descent(root,pitch,plane)

func furniture():
	lab_ctl=preload("res://titan_lab.gd").new().build(self)
	power_ctl=preload("res://titan_power.gd").new().build(self)
	silo_ctl=preload("res://titan_silo.gd").new().build(self)
	preload("res://titan_quarters.gd").new().build(self)
	armory_ctl=preload("res://titan_armory.gd").new().build(self)
	rinse=preload("res://titan_washroom.gd").new().build(self)
	stations=[
		{"kind":"bunker_gen","p":ORIGIN+Vector3(44.75,0,10.45),"normal":Vector3.BACK,"span":1.4,"span_axis":Vector3.RIGHT,"height":1.4,"price":0,"id":0},
		{"kind":"overclock","p":ORIGIN+Vector3(71.75,0,6.69),"normal":Vector3.FORWARD,"span":1.8,"span_axis":Vector3.RIGHT,"height":1.4,"price":0,"id":0},
		{"kind":"armor","p":ORIGIN+Vector3(78.55,0,31.95),"normal":Vector3.FORWARD,"span":1.1,"span_axis":Vector3.RIGHT,"height":1.5,"price":0,"id":0},
		{"kind":"rarity","p":ORIGIN+Vector3(71.75,0,26.45),"normal":Vector3.ZERO,"span":2.1,"span_axis":Vector3.RIGHT,"height":1.2,"price":0,"id":0},
		{"kind":"rocket_launch","p":ORIGIN+Vector3(15.5,0,5.55),"normal":Vector3.BACK,"span":1.8,"span_axis":Vector3.RIGHT,"height":1.35,"price":0,"id":0}
	]

func install_fuses(t):
	var spots=[
		t.at(-1,44.4,-4.55,1.008),
		t.at(1,20.435,5.68,5.317),
		Vector3(-7.62,0.885,-22.45)
	]
	var brass_mat=StandardMaterial3D.new()
	brass_mat.albedo_color=Color("d99f45")
	brass_mat.metallic=0.82
	brass_mat.roughness=0.28
	var glass_mat=StandardMaterial3D.new()
	glass_mat.albedo_color=Color(1.0,.94,.76,.42)
	glass_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness=0.14
	var core_mat=StandardMaterial3D.new()
	core_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	core_mat.albedo_color=Color("ffc848")
	fuse_pickups.clear()
	for i in spots.size():
		var holder=Node3D.new()
		holder.name="Sicherung%d"%(i+1)
		holder.set_meta("omit_voxel_bake",true)
		holder.position=spots[i]
		holder.rotation.y=0.35+i*0.65
		var tube=MeshInstance3D.new()
		var tm=CylinderMesh.new()
		tm.top_radius=.055; tm.bottom_radius=.055; tm.height=.36; tm.radial_segments=12
		tube.mesh=tm; tube.material_override=glass_mat; tube.rotation.z=PI*.5
		tube.position.y=.06
		tube.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(tube)
		var core=MeshInstance3D.new()
		var cm=CylinderMesh.new()
		cm.top_radius=.024; cm.bottom_radius=.024; cm.height=.26; cm.radial_segments=8
		core.mesh=cm; core.material_override=core_mat; core.rotation.z=PI*.5
		core.position.y=.06
		core.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(core)
		for s in [-1,1]:
			var cap=MeshInstance3D.new()
			var cap_m=CylinderMesh.new()
			cap_m.top_radius=.062; cap_m.bottom_radius=.062; cap_m.height=.075; cap_m.radial_segments=12
			cap.mesh=cap_m; cap.material_override=brass_mat; cap.rotation.z=PI*.5
			cap.position=Vector3(s*.18,.06,0)
			cap.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(cap)
		var lamp=OmniLight3D.new()
		lamp.position=Vector3(0,.24,0)
		lamp.light_color=Color("ffc848")
		lamp.light_energy=1.25
		lamp.omni_range=2.8
		lamp.distance_fade_enabled=true
		lamp.distance_fade_begin=12.
		lamp.distance_fade_length=4.
		holder.add_child(lamp)
		t.add_child(holder)
		fuse_pickups.append({"kind":"fuse","id":i,"p":spots[i],"normal":Vector3.ZERO,"height":.16,"price":0,"node":holder,"taken":false})

func fuses_found_count() -> int:
	var n=0
	for i in 3: n+=(fuses_found_mask>>i)&1
	return n

func fuses_carried() -> int:
	return maxi(0,fuses_found_count()-fuses_installed)

func interactive_stations() -> Array:
	var list: Array=[]
	for fp in fuse_pickups:
		if not fp.taken: list.append(fp)
	if active:
		list.append_array(stations)
	return list

func pickup_fuse(index:int) -> bool:
	if index<0 or index>=fuse_pickups.size(): return false
	if (fuses_found_mask & (1<<index))!=0: return false
	fuses_found_mask|=1<<index
	fuse_pickups[index].taken=true
	if is_instance_valid(fuse_pickups[index].node):
		fuse_pickups[index].node.visible=false
	return true

func install_fuses_at_generator() -> Dictionary:
	var carry=fuses_carried()
	if carry<=0: return {"added":0,"installed":fuses_installed,"hv":high_voltage}
	fuses_installed=mini(3,fuses_installed+carry)
	var turned_on=not high_voltage and fuses_installed>=3
	if fuses_installed>=3: high_voltage=true
	sync_machines()
	return {"added":carry,"installed":fuses_installed,"hv":high_voltage,"turned_on":turned_on}

func apply_generator_state(found_mask:int,installed:int,hv:bool):
	fuses_found_mask=found_mask&7
	for i in fuse_pickups.size():
		var gone=(fuses_found_mask & (1<<i))!=0
		fuse_pickups[i].taken=gone
		if is_instance_valid(fuse_pickups[i].node):
			fuse_pickups[i].node.visible=not gone
	fuses_installed=clampi(installed,0,3)
	high_voltage=hv
	sync_machines()

func sync_machines(armor_tier:=0,armor:=0.,nuke_active:=false,nuke_progress:=0.):
	if power_ctl: power_ctl.apply_state(fuses_installed,high_voltage)
	if lab_ctl: lab_ctl.apply_state(high_voltage)
	if silo_ctl: silo_ctl.apply_state(high_voltage,nuke_active,nuke_progress)
	if armory_ctl:
		var max_a=float(preload("res://rules.gd").ARMOR_MAX[clampi(armor_tier,0,3)])
		armory_ctl.apply_armor_state(armor_tier,armor,max_a)

func tick_machines(dt:float, nuke_active:=false, nuke_progress:=0.):
	if power_ctl: power_ctl.tick(dt,high_voltage)
	if lab_ctl: lab_ctl.tick(dt,high_voltage)
	if silo_ctl: silo_ctl.tick(dt,high_voltage,nuke_active,nuke_progress)
	if armory_ctl: armory_ctl.tick(dt)
	var t_sec=Time.get_ticks_msec()*0.001
	for fp in fuse_pickups:
		if not fp.taken and is_instance_valid(fp.node):
			fp.node.position.y=fp.p.y+sin(t_sec*2.6+fp.id*1.7)*0.025
			fp.node.rotation.y+=dt*0.75

func draw_plan(hud):
	var origin=Vector2(ORIGIN.x,ORIGIN.z)
	for zone in ZONES:
		var r: Rect2=zone[0]
		hud.draw_rect(Rect2(hud.projected(origin+r.position),r.size*hud.map_scale),Color(zone[2]))
	hud.draw_rect(Rect2(hud.projected(origin+Vector2(86,13.5)),Vector2(6.3,7.)*hud.map_scale),Color("355b70"))
	hud.draw_rect(Rect2(hud.projected(origin+Vector2(88,20.5)),Vector2(4.3,23.5)*hud.map_scale),Color("355b70"))
	for r in footprints:
		hud.draw_rect(Rect2(hud.projected(origin+r.position),r.size*hud.map_scale),Color("14232c"))
	hud.draw_circle(hud.projected(origin+Vector2(15.5,17)),5.45*hud.map_scale,Color("1a2734"))
	var markers=[
		[Vector2(44.75,8.0),Color("69ffb3") if high_voltage else Color("ffcb52"),"G"],
		[Vector2(71.75,7.65),Color("32e9ff") if high_voltage else Color("7fa8a8"),"O"],
		[Vector2(78.55,32.5),Color("48b8ff"),"R"],
		[Vector2(71.75,26.45),Color("ff9f56"),"W"],
		[Vector2(15.5,4.75),Color("ff5e46"),"S"]
	]
	for m in markers:
		var mp=hud.projected(origin+m[0])
		hud.draw_circle(mp,8.,Color("091318"))
		hud.draw_circle(mp,6.2,m[1])
		hud.txt(mp.x,mp.y+4,m[2],10,Color("091318"),hud.mono,.5)
	for zone in ZONES:
		var p=hud.projected(origin+zone[0].get_center())
		hud.txt(p.x,p.y+5,zone[1].left(2),15,Color.WHITE,hud.mono,.5)
