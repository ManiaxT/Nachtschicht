extends "res://frost.gd"

# North = -Z. The keep, court and crypt share the same horizontal footprint.
const ZONES=["Zeughaus","Bergfried","Oberer Hof","Sternwarte","Westwall","Schmiede","Kapelle","Ostbastei","Stallungen","Burghof","Kreuzgang","Wehrgang","Katakomben","Gruft","Torhaus","Zugbrücke"]
const SPOTS=[
	Vector3(-21,5,-25),Vector3(0,5,-31),Vector3(-3,5,-22),Vector3(23,5,-23.5),
	Vector3(-29,5,0),Vector3(-21,0,-3),Vector3(21,0,0),Vector3(34,5,-4),
	Vector3(-21,0,9),Vector3(0,0,11),Vector3(13,0,9),Vector3(0,5,24),
	Vector3(-8,-4,-11),Vector3(12,-4,-11),Vector3(0,0,22.4),Vector3(0,0,48)]
# Both [14,15] (Burgtor) and [9,2] (Bergfried-Fallgitter) start closed and must be bought open.
const LINKS=[[9,8],[8,5],[5,0],[0,2],[2,1],[1,3],[2,3],[3,7],[7,11],[11,4],[4,0],[11,8],[11,10],[9,10],[10,6],[6,7],[6,13],[13,12],[12,5],[13,2],[9,14],[0,1]]
# The game tracks 16 sectors. Smaller locations share their parent sector.
const OUTLINE=Rect2(-50,-65,100,126)
const ARENA=Rect2(-16,-64,32,28)
const PATHS=preload("res://fort_paths.gd")
const TERRAIN_SHADER=preload("res://alpine_terrain.gdshader")
const COPPER="447773"
const SLATE="344254"
var surfaces=[]
var gable_tool: SurfaceTool
var sign_font: Font

func court_origin(): return Vector2(0.0,6.0)
func start_room(): return 15
func start_spawn(): return Vector3(0.0,0.06,48.0)
func menu_camera(): return {"pos":Vector3(-0.4,2.15,55.8),"rot":Vector3(2.8,5.7,0.0)}
func center(i): return SPOTS[i]
func covered(i): return i in [0,1,3,5,6,8,12,13,14]
func ceiling(i): return center(i).y+4.4
func place(p):
	if p.y<-.7 and p.z> -8 and absf(p.x)<11: return "Königsgräber"
	if p.y<3.0 and p.z>=45.0: return "Brückenkopf"
	if p.y>3:
		if ARENA.has_point(Vector2(p.x,p.z)): return "Königssaal"
		if p.z< -35 and p.x>16: return "Lindenhof"
		if p.z< -33 and p.x< -16: return "Kaserne"
		if p.x< -36: return "Signalhof"
	return ZONES[room(p)]

func room(p):
	if p.y<-.7 and p.z<14.0:
		return 12 if p.x<0 else 13
	if p.z>=22:
		if p.y>3: return 11
		return 15 if p.z>=26.85 else 14
	if p.z<=-18:
		if p.z< -35 and absf(p.x)<=16: return 1
		if p.x< -12: return 0
		if p.x>12: return 3
		return 1 if p.z< -27 else 2
	if absf(p.x)>=26: return 4 if p.x<0 else 7
	if p.z< -8 and absf(p.x)<=19: return 2
	if p.x< -11: return 5 if p.z<3 else 8
	if p.x>11: return 6 if p.z<5 else 10
	return 9

func ground(p):
	var best=INF
	var y=p.y
	for s in surfaces:
		if s.rect.has_point(Vector2(p.x,p.z)):
			var h=lerpf(s.a,s.b,(p.z-s.rect.position.y)/s.rect.size.y)
			if absf(p.y-h)<best:
				best=absf(p.y-h)
				y=h
	return y

func walk_surface(loc,next):
	var q=lanes.slide(loc,next)
	q.y=ground(q)
	return q

func build(value):
	winter=true
	night=true
	map_seed=value
	rng.seed=value
	decor_rng.seed=9214
	name="FrostwachtV2"
	lanes=PATHS.new()
	add_child(solid_body)
	atmosphere()
	var polar=ShaderMaterial.new()
	polar.shader=POLAR
	polar.set_shader_parameter("wisps",paint)
	environment.sky.sky_material=polar
	environment.ambient_light_color=Color("acc8f8")
	environment.ambient_light_energy=0.36
	environment.tonemap_exposure=0.92
	environment.fog_density=.0056
	environment.fog_light_color=Color("4b668a")
	environment.volumetric_fog_density=.0038
	environment.volumetric_fog_anisotropy=.53
	environment.glow_intensity=.48
	environment.glow_bloom=.032
	for node in get_children():
		if node is DirectionalLight3D:
			node.basis=Basis.looking_at(Vector3(.72,-.67,1.).normalized(),U)
			node.light_energy=1.36
			node.light_color=Color("a3c8ff")
	var loaded_font:Font=null
	if FileAccess.file_exists("res://fonts/BarlowCondensed-ExtraBold.ttf"):
		var ff=FontFile.new()
		if ff.load_dynamic_font("res://fonts/BarlowCondensed-ExtraBold.ttf")==OK:
			loaded_font=ff
	elif ResourceLoader.exists("res://fonts/BarlowCondensed-ExtraBold.ttf"):
		var res=load("res://fonts/BarlowCondensed-ExtraBold.ttf")
		if res is Font:
			loaded_font=res
	if loaded_font!=null:
		sign_font=loaded_font
	else:
		var sf=SystemFont.new()
		sf.font_names=["DejaVu Sans"]
		sf.font_weight=800
		sign_font=sf
	for i in 16: linked[i]=[]
	for e in LINKS:
		linked[e[0]].append(e[1])
		linked[e[1]].append(e[0])
	_foundations()
	_undercroft()
	_ring()
	_keep()
	_great_hall()
	_north_wings()
	_west()
	_east()
	_court()
	_bridge_outpost()
	_equipment()
	_scenery()
	_commit_gables()
	_spires()
	alpine.finish(self)
	cloth_and_fire(flags,STANDARD,"silk",true,true)
	cloth_and_fire(pennons,preload("res://pennon.gdshader"),"silk",true,false)
	cloth_and_fire(flames,FIRE,"smoke",false,false)
	_batch_stone()
	bake()
	lanes.build(self)
	repath(start_room())
	if RenderingServer.get_current_rendering_method()=="gl_compatibility":
		_limit_details.call_deferred()

func _limit_details():
	# Run after the Chromebook launcher has combined each hatch's fittings.
	# Nearby doors, moving leaves and spawn warnings remain fully visible.
	for hatch in arrivals.hatches:
		for piece in hatch.root.find_children("*","GeometryInstance3D",true,false):
			piece.visibility_range_end=35.
			piece.visibility_range_end_margin=3.

func _block(x,y,z,w,h,d,c=STONE,solid=true):
	box(self,Vector3(x,y+h*.5,z),Vector3(w,h,d),c,solid)

func _solid_box(pos,sz,code=STONE):
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=sz
	col.position=pos
	col.set_meta("finish_code",code)
	solid_body.add_child(col)

func _icicle_row(a,b,count,scale_h=1.0):
	for i in count:
		var t=(i+.5)/float(count)
		var p=a.lerp(b,t)
		var h=decor_rng.randf_range(.22,.56)*scale_h
		var r=decor_rng.randf_range(.028,.058)
		cone(p,r,-h,ICE,false)

# Visible steps sit on a single smooth collider so slides and hordes cannot snag.
func _deck(x1,x2,z1,z2,a,b,code=PAVE):
	var rect=Rect2i(x1,z1,x2-x1,z2-z1)
	surfaces.append({"rect":Rect2(rect),"a":float(a),"b":float(b)})
	lanes.add_deck(rect,a,b)
	var length_z=float(z2-z1)
	var delta=float(b-a)
	var basis=Basis(X,-atan2(delta,length_z))
	var mid=Vector3((x1+x2)*.5,(a+b)*.5,(z1+z2)*.5)
	var size=Vector3(x2-x1,.32,Vector2(delta,length_z).length())
	angled(mid-basis.y*.16,size,code,basis,true)
	solid_body.get_child(-1).set_meta("deck",true)
	if a==b: return
	var steps=ceili(absf(delta)*5)
	for i in steps:
		var t=(i+.5)/steps
		_block(mid.x,lerpf(a,b,t)-.17,lerpf(z1,z2,t),x2-x1,.26,length_z/steps+.006,TRIM if i%5==0 else PAVE,false)
	# Terminate sloped rails neatly into the newel posts instead of poking through them.
	var rail_len=maxf(.6,size.z-.42)
	for x in [x1,x2]:
		var edge=Vector3(x,mid.y,mid.z)
		angled(edge+U*.37,Vector3(.30,1.16,rail_len),SHALE,basis,true)
		angled(edge+U*1.01,Vector3(.38,.11,rail_len),ICE,basis)
		for p in [Vector3(x,a,z1),Vector3(x,b,z2)]:
			_block(x,p.y,p.z,.53,1.24,.53,TRIM,false)
			beacon(p+U*1.24)

func _foundations():
	# Courtyard with two sunken stairwells, flanked by stairs to the south wall.
	_deck(-12,12,-8,0,0,0)
	_deck(-26,26,0,12,0,0)
	_deck(-20,20,12,22,0,0)
	for s in [-1,1]:
		_deck(21*s-5,21*s+5,-8,0,0,0)
		_deck(14*s-2,14*s+2,-8,0,-4,0,TILE)
		_deck(22*s-2,22*s+2,12,22,0,5)
		_deck(25*s-1,25*s+1,12,22,0,0)
		_deck(21*s-2,21*s+2,-18,-8,5,0)
		_deck(29*s-3,29*s+3,-18,22,5,5)
		_block(s*26,-7,7,.55,12.95,30)
		_block(s*26,-7,-13,.55,12.95,10)
		_block(24.6*s,-4,22,1.7,9,1)
		_block(17*s,-.2,22,5.8,5,.65)
		_block(9*s,-.2,22,10.3,5,.65)
		# Trim z=-8 retaining walls cleanly between stair newel posts (±4, ±19, ±23).
		_block(11.5*s,-.15,-8,14.44,5.15,.65)
		_block(24.5*s,-.15,-8,2.44,5.15,.65)
		for x in [11.5,24.5]:
			var w=15 if x<20 else 3
			_deck(roundi(s*x-w*.5),roundi(s*x+w*.5),-18,-8,5,5)
			_block(s*x,5,-8,w,1.16,.5,STONE)
			_block(s*x,6.16,-8,w,.13,.6,ICE,false)
			for k in range(1,w,2):
				_block(s*x-w*.5+k,6.29,-8,.9,.56,.58,TRIM,false)
				_block(s*x-w*.5+k,6.85,-8,.94,.13,.62,ICE,false)
		_crate(13*s,5,-12,1.48)
		_crate(14.6*s,5,-12,1.08)
		rotunda(Vector3(9*s,5,-10),1.0,1.18,SHALE)
		pipe(Vector3(9*s,6.18,-10),Vector3(9*s,6.26,-10),1.08,TRIM)
		pine(Vector3(9*s,6.18,-10),5.4)
		# Offset upper balcony safety rails outside stair handrails & terminate clear of newel posts.
		for x in [4.42,18.58,23.42]:
			_block(x*s,5,-13,.30,.86,9.2,SHALE)
			_block(x*s,5.86,-13,.38,.09,9.2,ICE,false)
		for x in [4.20,18.80,23.20]:
			_block(s*x,0,-13,.23,5,9.6)
	_deck(-4,4,-18,-8,5,0)
	_deck(-32,32,22,27,5,5)
	for s in [-1,1]:
		_deck(34*s-2,34*s+2,-36,27,5,5)
	_deck(-36,36,-65,-64,5,5)
	_deck(-36,-16,-64,-36,5,5)
	_deck(-16,16,-64,-36,5,5,TILE)
	_deck(16,36,-64,-36,5,5)
	_deck(-50,-36,-24,6,5,5)
	_deck(36,50,-14,6,5,5)
	_deck(-10,10,-8,9,-4,-4,TILE)
	# Gatehouse passage (z=22..27), widened arched drawbridge (z=27..45) & fortified south pass outpost (z=45..61).
	_deck(-4,4,22,27,0,0)
	_deck(-5,5,27,45,0,0)
	_deck(-14,14,45,61,0,0)
	_deck(-32,32,-36,-32,5,5)
	_deck(-32,5,-32,-18,5,5)
	_deck(9,32,-32,-18,5,5)
	_deck(5,9,-32,-18,5,-4,TILE)
	_deck(-16,16,-14,-8,-4,-4,TILE)
	_deck(5,9,-18,-14,-4,-4,TILE)
	# Walls along drop-offs, also below the top of the secret stair.
	_deck(5,9,-23,-19,5,5,TIMBER)
	for x in [5,9]:
		_block(x,-4,-25,.32,8.85,14,SHALE)
		_block(x,4.85,-27.5,.32,1.15,8.6,SHALE)
		_block(x,4.85,-18.5,.32,1.15,1,SHALE)
	for z in [-23,-19]:
		_block(7,5,z,3.6,1.05,.24,TIMBER)
		_block(7,6.05,z,3.7,.09,.28,ICE,false)
		for bx in [5.15,8.85]:
			_block(bx,5,z,.32,1.22,.32,TIMBER,false)
	_block(7,4.6,-18,4,1.4,.36,TRIM)
	# Gatehouse side walls (z=22..27); widened bridge & outpost parapets are built in _bridge_outpost().
	for s in [-1,1]:
		_block(s*4,-6,24.5,.55,7.15,5.2)

func _sign(p,normal,word,width=3.0):
	var panel=Label3D.new()
	panel.text=word
	panel.double_sided=false
	panel.font=sign_font
	panel.font_size=64
	panel.modulate=Color("ffe099")
	panel.outline_size=10
	panel.outline_modulate=Color("0c1118")
	panel.pixel_size=width/maxf(1,sign_font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x)
	panel.position=p
	panel.rotation.y=atan2(normal.x,normal.z)
	panel.visibility_range_end=18 if word in ["SCHMIEDE","KAPELLE","STALLUNGEN"] else 48
	add_child(panel)

func _portal(p,normal,r=2.1,h=2.65,snow_cap=true,add_torches=true):
	var side=Vector3(normal.z,0,-normal.x)
	arch(p+U*h,normal,side,r,.53,.85,snow_cap)
	for s in [-1,1]:
		var foot=p+side*r*s
		_block(foot.x,foot.y,foot.z,.65,h,.65,TRIM)
		for a in [0,h-.3]: _block(foot.x,foot.y+a,foot.z,.85,.31,.85,SHALE,false)
		if add_torches: torch(foot+U*1.98+normal*.36,normal)

func _undercroft():
	_block(0,-.55,-11,32,.48,6,SHALE)
	_block(7,-.55,-16,4,.48,4,SHALE)
	_block(-5.5,-4,-14,21,4,.38)
	_block(12.5,-4,-14,7,4,.38)
	_block(0,-4,-8,9,4,.38)
	for side in [-1,1]: _block(10.5*side,-4,-8,3,4,.38)
	_tombs()
	for x in [5,9]: _block(x,-4,-16,.26,4,4)
	for s in [-1,1]:
		_block(16*s,-4,-11,.38,4,6)
		for x in [12,16]: _block(x*s,-4,-4,.32,4,8)
		_portal(Vector3(s*14,0,.2),Z,2.1,2.38,true,true)
		_icicle_row(Vector3(s*14-1.5,4.15,.65),Vector3(s*14+1.5,4.15,.65),5,.75)
	# Vaulted transverse arches sized strictly beneath the y=-0.55 ceiling with carved keystones.
	for x in [-11,-5,1,10]:
		for z in [-13.5,-8.5]:
			_block(x,-4,z,.7,3.45,.78,TRIM)
			_block(x,-4,z,.88,.24,.94,SHALE,false)
			_block(x,-1.0,z,.86,.22,.92,SHALE,false)
			torch(Vector3(x,-2.14,z+(.45 if z< -11 else -.45)),Z if z< -11 else -Z)
		for j in 11:
			var a=(j+.5)*PI/11.0
			angled(Vector3(x,-2.52+1.62*sin(a),-11+2.42*cos(a)),Vector3(.58,.24,.72),TRIM,Basis(X,PI/2-a))
		_block(x,-.86,-11,.66,.31,.48,SHALE,false)
	# Iron ossuary alcoves along the north corridor wall.
	for x in [-11,-3,2]:
		_block(x,-3.1,-13.76,2.1,1.65,.12,SHALE,false)
		for bar in range(-3,4):
			pipe(Vector3(x+bar*.28,-3.05,-13.68),Vector3(x+bar*.28,-1.50,-13.68),.026,IRON)
		for h in [-2.6,-1.95]:
			pipe(Vector3(x-.95,h,-13.68),Vector3(x+.95,h,-13.68),.028,IRON)
	for x in [-3,2]:
		_block(x,-4,-8.94,2.5,.75,1.17,SHALE)
		_block(x,-3.25,-8.94,2.66,.14,1.3,TRIM,false)
		_block(x,-3.10,-8.94,1.15,.038,.14,BRASS,false)
		_block(x+.32,-3.09,-8.94,.16,.056,.77,BRASS,false)
	for x in [-14,0,14]: light(Vector3(x,-1.6,-11),"ffad68",3.9,8)
	for z in [-17,-22,-28]: torch(Vector3(5.3,-1.8+maxf(0,-z-18)*.64,z),X)

func _tombs():
	# A second route under the well. Two arches lead back into the old corridor.
	_block(0,-.55,.5,20,.22,17,SHALE)
	_block(0,-4,9,20,3.54,.48)
	# Vaulted stone ceiling ribs cleanly aligned with the crypt bays (zero pillar intersection!).
	for z in [-6.5,-1.0,4.5,7.8]:
		_block(0,-.84,z,19.4,.29,.44,TRIM,false)
	_block(0,-.82,.5,.46,.27,16.6,TRIM,false)
	for s in [-1,1]:
		_block(10*s,-4,.5,.5,3.54,17)
		for z in [-4,3,7]:
			_block(9.4*s,-4,z,.94,3.45,.86,TRIM)
			_block(9.4*s,-4,z,1.12,.22,1.04,SHALE,false)
			torch(Vector3(8.92*s,-2.14,z),-X*s)
		for z in [-4,2]:
			_block(4*s,-4,z,1.08,3.45,4)
			for k in [0,1]:
				_block(4*s,-4+2.92*k,z,1.38,.46,4.24,TRIM,false)
			for h in [-3.34,-2.4,-1.46]:
				for d in [-1.25,0,1.25]:
					_block(4.58*s,h,z+d,.21,.65,.95,IRON,false)
					_block(4.7*s,h+.28,z+d,.08,.08,.5,BRASS,false)
		_block(6.7*s,-1.13,-8,4.5,.58,.56,TRIM,false)
		torch(Vector3(s*2.3,-2.16,8.68),-Z)
		# Wrought-iron floor candle stands placed strictly OUTSIDE the sarcophagus plinth (x=±1.68).
		for z in [-3.0,1.1]:
			var tray=Vector3(s*1.68,-4.0,z)
			pipe(tray,tray+U*.07,.24,IRON)
			pipe(tray+U*.07,tray+U*.11,.27,BRASS)
			for k in 3:
				var off=Vector3(s*(k-1)*.06,0,(k-1)*.13)
				var ch=[.34,.52,.41][k]
				pipe(tray+off+U*.09,tray+off+U*(.09+ch),.052,"f2e1be")
				fire(tray+off+U*(.08+ch),.14,.26)
	# Royal Sarcophagus with stepped plinth, brass corner fittings and non-coplanar carved bronze sword cross.
	_block(0,-4,-1,2.4,.31,5.25,SHALE)
	_block(0,-3.69,-1,1.89,1.08,4.49,TRIM)
	_block(0,-2.61,-1,2.08,.14,4.72,BRASS,false)
	_block(0,-2.47,-1,1.97,.24,4.62,SHALE,false)
	for s in [-1,1]:
		for dz in [-1.8,0.0,1.8]:
			_block(s*.98,-3.18,-1+dz,.09,.18,.18,BRASS,false)
	_block(0,-2.23,-1,.20,.055,3.26,BRASS,false)
	_block(0,-2.22,-1.92,1.24,.078,.22,BRASS,false)
	_block(0,-2.18,-1.92,.16,.055,.16,"!f0b65c",false)
	# Framed subterranean reliquary rose niche cleanly fitted between floor and ceiling.
	for s in [-1,1]:
		_block(s*1.45,-4,8.68,.38,3.45,.38,TRIM,false)
	_block(0,-4,8.52,2.8,.62,.44,SHALE,false)
	_block(0,-3.38,8.52,2.95,.10,.52,TRIM,false)
	rose(Vector3(0,-2.22,8.62),-Z,-X,1.04)
	light(Vector3(0,-1.35,-1),"65b6ff",5.4,6.5)
	light(Vector3(0,-2.2,-1),"ffaa52",2.8,5.5)

func _brazier(p):
	rotunda(p,1.04,.38,TRIM)
	pipe(p+U*.38,p+U*1.05,.63,IRON)
	pipe(p+U*1.05,p+U*1.19,.82,BRASS)
	pipe(p+U*1.19,p+U*1.24,.76,"!ff5012")
	for j in 8:
		var ray=X.rotated(U,j*TAU/8.)
		pipe(p+ray*.64+U*.72,p+ray*.88+U*1.51,.045,IRON)
		if j%2==0: fire(p+ray*.32+U*1.2,.72,1.11)
	fire(p+U*1.2,1.26,2.07)
	light(p+U*2.15,"ff8037",6.25,9)

func _side_yards():
	# Watch platforms opening out of the expanded wall walks.
	for s in [-1,1]:
		var north=-24 if s<0 else -14
		# Place corner watchtowers cleanly at the true outer corners (z=5.8 clears the AX50 wall-buy at z=2!).
		for z in [north+0.4,5.8]:
			var q=Vector3(49.7*s,-7,z)
			rotunda(q,1.72,14.4,STONE)
			pipe(q+U*14.4,q+U*14.62,1.98,ICE)
			beacon(q+U*14.62)
		for z in [north+5,1]:
			_block(36*s,5,z,.9,2.9,.9,TRIM)
			beacon(Vector3(36*s,7.9,z))
		# Mount both outdoor wall-buy weapons on framed timber backboards with protective snow-capped hoods.
		var wz=-12 if s<0 else 2
		_block(s*49.68,5.92,wz,.36,2.16,3.55,TIMBER,false)
		for dz in [-1.72,1.72]:
			_block(s*49.55,5.0,wz+dz,.34,3.25,.32,TIMBER,false)
		angled(Vector3(s*49.38,8.22,wz),Vector3(1.18,.16,3.85),SLATE,Basis(Z,s*.32))
		angled(Vector3(s*49.36,8.33,wz),Vector3(1.14,.09,3.80),ICE,Basis(Z,s*.32))
		_crate(39*s,5,-6,1.44)
		_crate(39*s,5,-7.52,1.25)
	_brazier(Vector3(-43,5,-7))
	# Stacked split timber firewood next to the signal brazier.
	for row in 3:
		for k in 4-row:
			var fx=-45.4+k*.22+row*.11
			pipe(Vector3(fx,5.12+row*.18,-7.5),Vector3(fx,5.12+row*.18,-6.3),.095,TIMBER)
	for z in [-20,-2]:
		_crate(-46,5,z,1.55)
		_crate(-44.4,5,z,1.32)
	for x in [-47,-39]:
		for z in [-22,-17]:
			_block(x,5,z,.51,4,.51,TIMBER)
			# Point knee-braces INWARD inside the canopy bays so nothing pokes out past the front fascia.
			var dz=.64 if z==-22 else -.64
			var rot=.72 if z==-22 else -.72
			angled(Vector3(x,8.38,z+dz),Vector3(.23,.24,1.6),TIMBER,Basis(X,rot))
	_block(-43,8.34,-17,8.46,.86,.54,TIMBER,false)
	_gable(-43,9,-19.7,9.76,6.32)
	for x in [-45,-41]: _crate(x,5,-21,1.65)
	# Ostbastei military radio mast with diagonal guy-struts and armored field-radio housing.
	rotunda(Vector3(44,5,-5),1.02,1.16,SHALE)
	pipe(Vector3(44,6.16,-5),Vector3(44,6.28,-5),1.12,TRIM)
	pipe(Vector3(44,6,-5),Vector3(44,14.5,-5),.14,IRON)
	for j in 4:
		var dir=X.rotated(U,j*PI*.5+PI*.25)
		pipe(Vector3(44,6.15,-5)+dir*.88,Vector3(44,10.2,-5)+dir*.12,.04,IRON)
	for k in range(10,14):
		var span=1.35-(k-10)*.18
		pipe(Vector3(44-span,k,-5),Vector3(44+span,k,-5),.055,IRON)
		pipe(Vector3(44,k,-5-span*.7),Vector3(44,k,-5+span*.7),.045,IRON)
	globe(Vector3(44,14.5,-5),.27,"!ff1911")
	light(Vector3(44,14.1,-5),"ff3821",3.4,6.5)
	# Armored field-radio unit tucked against mast base (visual detail inside plinth margin).
	_block(44.0,6.16,-5.62,.76,.72,.38,IRON,false)
	_block(44.0,6.56,-5.82,.52,.22,.04,"!56e0c8",false)
	_crate(46,5,-11,1.49)

func _great_hall():
	# Central nave, two colonnades and four flanking doors for boss waves.
	_block(0,5,-64,32,12,.87)
	_block(0,16.9,-50,32,.48,28,SHALE,false)
	_gable(0,17.1,-50,33,28.5)
	# Copper ridge beam cleanly seated atop the gable crest, stone chimneys and external buttress ribs.
	_block(0,25.72,-50,.76,.58,29.52,COPPER,false)
	for x in [-1,1]:
		for z in [-60,-53,-46,-39]:
			_block(x*16.69,10.43,z,.91,6.75,1.22,TRIM,false)
			_block(x*16.69,16.79,z,1.18,.37,1.58,ICE,false)
			# Place copper roof ribs cleanly ABOVE the snow layer along the 0.48 pitch.
			angled(Vector3(8.5*x,21.82,z),Vector3(17.6,.34,.58),COPPER,Basis(Z,-x*.48))
		for z in [-58,-42]:
			_block(9*x,21.0,z,1.64,3.8,1.85,SHALE,false)
			_block(9*x,24.78,z,2.1,.44,2.31,TRIM,false)
			_block(9*x,25.22,z,2.19,.16,2.42,ICE,false)
			_block(9*x,25.39,z,1.3,.05,1.48,IRON,false)
	for s in [-1,1]:
		_block(s*10.8,5,-36,10.4,12,.85)
	_block(0,14.94,-36,12,2.1,1,TRIM,false)
	for s in [-1,1]:
		for segment in [[-62,4],[-50,10],[-38,4]]:
			_block(16*s,5,segment[0],.93,12,segment[1])
		# Raise upper side-portal lintel cleanly above arch crest (y=10.65) and keep indoor arches snow-free.
		for z in [-57.5,-42.5]:
			_portal(Vector3(16*s,5,z),X*s,2.44,2.86,false,true)
			_block(16*s,10.65,z,.93,6.35,5.15)
		for z in [-60,-53,-46,-39]:
			var col=Vector3(s*7,5,z)
			rotunda(col,.75,12,STONE)
			for h in [0,.45,8.4,9.1,11.4]:
				pipe(col+U*h,col+U*(h+.39),.96,TRIM)
			pipe(col+U*.85,col+U*.94,.83,BRASS)
			pennant(col+U*8.46+Z*.91,Z)
			if z in [-53,-46]: torch(col+U*2.7-X*s*.75,-X*s)
			# Properly angled ceiling knee-brace anchored cleanly below the tie beam (no ceiling poke-through).
			angled(col+U*10.02-X*s*1.58,Vector3(3.9,.38,.44),TIMBER,Basis(Z,-s*.72))
		for z in [-50,-38,-62]:
			lancet(Vector3(s*15.46,7.62,z),-s*X,2.63,z==-50)
			lancet(Vector3(s*16.54,8.5,z),s*X,2.28,true)
		for x in [9.4,13.4]:
			lancet(Vector3(s*x,7.79,-63.5),Z,2.9,true)
			lancet(Vector3(s*x,8.27,-35.54),Z,2.6,false)
		# Carved stone benches with crimson velvet cushions along both side aisles.
		for z in [-53,-46]:
			_block(11.9*s,5,z,3.43,.70,1.2,SHALE)
			_block(11.9*s,5.70,z,3.7,.16,1.45,TRIM,false)
			_block(11.9*s,5.86,z,3.3,.07,1.08,RED,false)
		for z in [-59,-40]: _brazier(Vector3(4.19*s,5,z))
		# Flanking royal banners beside the throne on the north wall.
		pennant(Vector3(s*4.5,11.9,-63.38),Z)
		# Solid corner turrets (no overlapping duplicate rotunda).
		turret(Vector3(15.7*s,4.95,-35.92),1.88,14.34,true)
	# Split crimson carpet runners cleanly around the central royal sunburst medallion (zero overlap / z-fighting!).
	for seg in [[-40.25,8.3],[-58.15,5.9]]:
		_block(0,5.002,seg[0],3.82,.034,seg[1],RED,false)
		for s in [-1,1]:
			_block(s*1.86,5.002,seg[0],.11,.042,seg[1],BRASS,false)
	for z in [-60,-53,-46,-39]:
		_block(0,16.38,z,31,.45,.48,TIMBER,false)
	# Recessed dark-slate & brass royal sunburst medallion with crisp vertical layering (zero z-fighting!).
	pipe(Vector3(0,5.002,-50),Vector3(0,5.036,-50),5.18,SHALE)
	pipe(Vector3(0,5.037,-50),Vector3(0,5.054,-50),.94,BRASS)
	pipe(Vector3(0,5.055,-50),Vector3(0,5.064,-50),.58,RED)
	for j in 24:
		var b=Basis(U,j*TAU/24.)
		# Outer 24-segment beveled brass bezel ring.
		angled(Vector3(0,5.026,-50)+b.z*5.22,Vector3(1.42,.048,.16),BRASS,b)
		# Inner brass ring at r=2.05.
		angled(Vector3(0,5.043,-50)+b.z*2.05,Vector3(.56,.014,.09),BRASS,b)
		# Sunburst rays strictly above the 5.036 slate disc.
		var ray_len=2.68 if j%2 else 1.48
		angled(Vector3(0,5.046,-50)+b.z*(2.22+ray_len*.5),Vector3(.13,.014,ray_len),BRASS,b)
		# Suspended wrought-iron ring chandelier with burning candles.
		var q=Vector3(0,12.84,-50)+b.z*3.29
		angled(q,Vector3(.89,.22,.23),IRON,b)
		if j%3==0:
			pipe(q,Vector3(0,16.85,-50),.044,BRASS)
			beacon(q+U*.11)
		elif j%3==1:
			pipe(q+U*.11,q+U*.38,.055,"f3e0b8")
			fire(q+U*.37,.24,.36)
	pipe(Vector3(0,13.1,-50),Vector3(0,16.92,-50),.085,IRON)
	pipe(Vector3(0,12.95,-50),Vector3(0,13.32,-50),.32,BRASS)
	light(Vector3(0,11.7,-50),"ffbf65",7.4,15)
	# Elevated North Rose Window clearing the throne finials by >60 cm.
	rose(Vector3(0,13.55,-63.42),Z,X,2.62)
	# Royal two-step stone dais & carved gilded throne.
	_block(0,5,-61.95,4.9,.26,3.4,SHALE)
	_block(0,5.24,-61.95,4.96,.04,3.46,BRASS,false)
	_block(0,5.26,-62.10,3.9,.26,2.8,TRIM)
	_block(0,5.50,-62.10,3.96,.04,2.86,BRASS,false)
	for s in [-1,1]:
		var post=Vector3(s*1.50,5.52,-62.66)
		pipe(post,post+U*3.82,.16,BRASS)
		cone(post+U*3.82,.26,.78,BRASS)
		angled(Vector3(s*.75,9.20,-62.72),Vector3(1.82,.18,.21),BRASS,Basis(Z,-s*.48))
		_block(1.38*s,5.52,-61.78,.42,1.22,1.88,BRASS)
		pipe(Vector3(s*1.38,6.78,-62.68),Vector3(s*1.38,6.78,-60.86),.12,BRASS)
		globe(Vector3(s*1.38,6.88,-60.86),.16,"!ffa743")
	for j in range(-3,4):
		_block(j*.35,8.05,-62.52,.15,.52-.10*abs(j),.12,BRASS,false)
	_block(0,5.52,-61.96,2.6,.68,2.06,TIMBER)
	_block(0,6.20,-61.94,2.3,.14,1.82,RED,false)
	_block(0,6.18,-62.92,2.98,2.92,.40,BRASS)
	_block(0,6.20,-62.68,2.64,2.68,.18,RED,false)
	_sign(Vector3(0,10.81,-36.26),-Z,"STROM",2.51)

func _north_wings():
	# Armory -> barracks -> open passage behind the hall.
	_block(-23,5.003,-41,12,.04,18,TIMBER,false)
	# Break iron floor strips cleanly around the spawn hatch at (-23, 5, -38).
	for k in range(-49,-32,2):
		if k in [-39,-37]:
			_block(-27.0,5.044,k,3.9,.01,.065,IRON,false)
			_block(-19.0,5.044,k,3.9,.01,.065,IRON,false)
		else:
			_block(-23,5.044,k,11.98,.01,.065,IRON,false)
	_block(-23,9.92,-41,13,.38,18,TIMBER,false)
	_gable(-23,10.26,-41,14.1,18.3)
	for x in [-29,-17]:
		for z in [-34,-42,-49]:
			if x==-17 and z==-42: continue # Door to the great hall.
			_block(x,5,z,.58,5.15,3.3)
			torch(Vector3(x,7.88,z+1.67),Z)
		_block(x,9.35,-41,.67,.95,18)
	# Seal the 1m doorway threshold cleanly between Kaserne (x=-17) and Königssaal (x=-16).
	_block(-16.5,5.004,-42.5,1.2,.04,4.8,TIMBER,false)
	_block(-16.5,9.35,-42.5,1.2,.95,5.2,TRIM,false)
	for x in [-27,-19]: _block(x,5,-50,4,5.2,.63)
	_block(-23,9.2,-50,5,1,.65)
	for z in [-35,-41.8,-48]:
		# Keep ceiling tie beams strictly beneath the y=9.92 deck (no overlap!).
		_block(-23,9.50,z,12,.38,.42,TIMBER,false)
		# Pairs of two-storey bunks against the piers with footlockers tucked beneath.
		for x in [-27.4,-18.68]:
			if x> -20 and z==-41.8: continue
			for d in [-1.23,1.23]:
				for w in [-.63,.63]: _block(x+w,5,z+d,.14,2.54,.14,TIMBER)
			for h in [5.42,6.65]:
				_block(x,h,z,1.44,.15,2.55,TIMBER)
				_block(x,h+.16,z,1.29,.17,2.39,"45637a",false)
				_block(x,h+.33,z-.82,1.21,.2,.55,ICE,false)
			# Iron-bound footlocker tucked under lower bunk frame.
			_block(x,5.04,z+.78,.92,.34,.62,TIMBER,false)
			_block(x,5.20,z+.78,.95,.05,.64,IRON,false)
	# Detailed legged tactical war-table keeping exact solid collision footprint for fort_paths.
	_solid_box(Vector3(-23,5.5,-41.8),Vector3(2.09,1.0,3.55),TIMBER)
	for sx in [-.86,.86]:
		for sz in [-1.52,1.52]:
			_block(-23+sx,5.04,-41.8+sz,.20,.84,.20,TIMBER,false)
		_block(-23+sx,5.24,-41.8,.12,.10,3.04,TIMBER,false)
	_block(-23,5.84,-41.8,2.14,.16,3.58,TIMBER,false)
	_block(-23,6.00,-41.8,2.24,.05,3.70,BRASS,false)
	_block(-23,6.055,-41.8,1.88,.025,2.98,"d1b785",false)
	# Map weight stones & brass compass on war table.
	for sx in [-.78,.78]:
		for sz in [-1.32,1.32]:
			pipe(Vector3(-23+sx,6.08,-41.8+sz),Vector3(-23+sx,6.13,-41.8+sz),.065,IRON)
	beacon(Vector3(-23,6.08,-42.8))
	# Hanging rafter lanterns over the Kaserne hall.
	for lz in [-38.5,-45.0]:
		pipe(Vector3(-23,8.38,lz),Vector3(-23,9.52,lz),.032,IRON)
		beacon(Vector3(-23,7.78,lz))
	light(Vector3(-23,7.75,-41.8),"ffbe72",5.2,8.5)
	_brazier(Vector3(-23,5,-58))
	# Lindenhof lantern court: clean entrance colonnade clearing the SE turret, supported covered arcade & frozen fountain.
	for x in [18.6,23.0,28.0,33.0]:
		_block(x,5,-34,.90,4.68,.90)
		beacon(Vector3(x,9.68,-34))
	_block(25.8,9.10,-34,15.6,.70,.72,TRIM,false)
	for z in [-60,-54,-48,-42,-36]:
		_block(31,5,z,.86,4.66,.86)
		_block(31,5,z,1.22,.36,1.22,TRIM,false)
		# West-facing heraldic banners cleanly clear of arcade arches.
		pennant(Vector3(30.48,8.96,z),-X)
		# Outer stone support piers resting on the east battlement wall (grounds the arcade roof structurally!).
		_block(35.65,6.15,z,.76,3.51,.76,STONE,false)
		_block(35.65,9.32,z,.92,.34,.92,TRIM,false)
		# Overhead timber cross-beam tying inner arcade pier to outer wall pier.
		_block(33.3,9.30,z,4.5,.34,.34,TIMBER,false)
		if z!=-36:
			# Inner cloister torches on east face of piers (zero overlap with arches or banners!).
			torch(Vector3(31.46,7.25,z),X)
			arch(Vector3(31,7.18,z+3),-X,Z,2.48,.38,.58,false)
	_block(33.35,9.66,-48,5.7,.36,25.2,TRIM,false)
	_block(33.35,10.02,-48,5.9,.14,25.3,ICE,false)
	_icicle_row(Vector3(30.45,9.64,-59.5),Vector3(30.45,9.64,-36.5),14,.85)
	# Well-proportioned courtyard pines staying strictly clear of x=21 walk lane AND x=30.48 banners!
	for p_tree in [Vector3(26.8,5,-60.5),Vector3(26.6,5,-38.8)]:
		rotunda(p_tree,.92,1.02,SHALE)
		pipe(p_tree+U*1.02,p_tree+U*1.10,1.0,TRIM)
		pine(p_tree+U*1.02,6.1)
	var pool=Vector3(24,5,-50)
	island(pool,2.66,0)
	# Carved stone garden benches overlooking the frozen fountain (outside x=21 walk lane).
	for bz in [-56.2,-43.8]:
		_block(24,5,bz,2.6,.56,.82,SHALE,false)
		_block(24,5.56,bz,2.85,.14,.96,TRIM,false)

func _battlement(p,along,length_m,base_y,skip_spans=[]):
	var shape=along.abs()*length_m+along.cross(U).abs()*.74
	box(self,p+U*((6.15+base_y)*.5),shape+U*(6.15-base_y),STONE,true)
	box(self,p+U*6.19,shape+Vector3(.1,.12,.1),ICE)
	for j in int(length_m/2):
		var off=j*2-length_m*.5+1
		var skip=false
		for span in skip_spans:
			if off>=span[0] and off<=span[1]:
				skip=true
				break
		if skip: continue
		var q=p+along*off
		_block(q.x,6.18,q.z,1.02,.86,1.02,TRIM,false)
		_block(q.x,7.04,q.z,1.08,.14,1.08,ICE,false)
	guard_edge(p,Basis(U,0 if along==X else PI/2),length_m,.68,8.5)

func _ring():
	_battlement(Vector3(0,0,-65),X,72,-8)
	_side_yards()
	for s in [-1,1]:
		var north=-24 if s<0 else -14
		_battlement(Vector3(36*s,0,(-65+north)*.5),Z,65+north,-7)
		_battlement(Vector3(36*s,0,16.5),Z,21,-7)
		# Omit stone merlons behind the timber wall-buy backboards so nothing clips through!
		var mid_z=(north+6)*.5
		var skips=[[-14.2-mid_z,-9.8-mid_z]] if s<0 else [[-0.2-mid_z,4.2-mid_z]]
		_battlement(Vector3(50*s,0,mid_z),Z,6-north,-7,skips)
		for edge in [north,6]: _battlement(Vector3(43*s,0,edge),X,14,-7)
		_battlement(Vector3(s*20,0,27),X,32,-7)
		_block(s*26,5,-11,.9,1,14,TRIM)
		_block(s*26,5,10,.94,1,24,TRIM)
		_block(s*26,5,-2,.94,1,6,TRIM)
		for z in range(-29,25,9):
			if z<north or z>6: torch(Vector3(35.52*s,6.6,z),-X*s)
			# Only place inner courtyard parapet posts along the actual courtyard curtain (z >= -18),
			# preventing stray stone stumps inside Zeughaus (-26,-29) and Sternwarte (26,-29)!
			if z>=-18:
				_block(s*26,5,z,.95,1.58,.95,TRIM,false)
		for x in [9,17,25]:
			_block(s*x,5,26.67,.88,2,.75,TRIM,false)
			pennant(Vector3(s*x,5.3,27.56),Z)
		# Solid outer corner turrets (no overlapping duplicate rotunda).
		for z in [-64,25]:
			var p=Vector3(s*36.6,-7,z)
			turret(p,2.1,16,true)
		# Exterior semicircular wall bastions positioned cleanly outboard of x=±36 parapet (zero slicing!).
		for z in [-34,8,18]:
			rotunda(Vector3(s*38.1,-8,z),1.85,14.2,SHALE)
			pipe(Vector3(s*38.1,6.2,z),Vector3(s*38.1,6.36,z),1.98,TRIM)
			beacon(Vector3(s*38.1,6.36,z))
		# Twin watchtowers spaced cleanly outside the gatehouse portal piers (x=±6.1, r=2.25).
		var tower=Vector3(s*6.1,-8,27.4)
		rotunda(tower,2.25,18,STONE)
		for h in [8,12.9,17.7]:
			pipe(tower+U*h,tower+U*(h+.33),2.46,TRIM)
		# Stone machicolation brackets supporting the overhanging timber guardhouse cab.
		for j in 8:
			var a=j*TAU/8.
			var dir=Vector3(cos(a),0,sin(a))
			angled(tower+U*17.5+dir*2.25,Vector3(.38,.62,.48),SHALE,Basis(U,-a))
		_block(6.1*s,10,27.4,4.52,2.1,4.4,TIMBER,false)
		for j in [-1,0,1]:
			for d in [-1,1]:
				_block(6.1*s+j*1.14,10.48,27.4+d*2.21,.88,1.05,.08,"!ffb951",false)
		cone(tower+U*20.1,3.7,2.72,SLATE)
		cone(tower+U*20.55,3.22,2.28,ICE)
		pipe(tower+U*22.6,tower+U*24.1,.085,IRON)
		globe(tower+U*24.1,.23,"!ff2d17")
		for z in [22,26.84]:
			torch(Vector3(3.61*s,2.47,z),-Z if z==22 else Z)
		for j in range(1,8):
			_block(3.48*s,0,21.95+j*.59,.15,3.38,.13,TIMBER,false)
		_block(s*3.48,.65,24.3,.24,.14,4.44,IRON)
		_block(s*3.48,2.6,24.3,.24,.14,4.44,IRON,false)
		for x in [8,15.9]:
			_block(x*s,5,22,7.9,1.05,.62,TRIM)
			_block(x*s,6.05,22,7.9,.13,.69,ICE,false)
	_block(0,5,22,8,1,.6,TRIM)
	_block(0,5,27,8,1.18,.7,TRIM)
	for z in [22,26.8]:
		_portal(Vector3(0,0,z),Z,3.35,2.14,z==26.8,false)
		_block(0,4.38,z,7,.54,.88,SHALE,false)
	# Hanging archway lantern inside the gatehouse passage (outer buyable portcullis sits at z=26.85).
	pipe(Vector3(0,3.95,24.4),Vector3(0,4.95,24.4),.036,IRON)
	beacon(Vector3(0,3.35,24.4))
	# Riveted iron & stone SEKTOR 12 header cleanly seated above the y=6.18 parapet with bracketed warning lamps.
	_block(0,6.18,27.22,5.3,1.18,.42,SHALE,false)
	_block(0,6.14,27.24,5.42,.10,.48,IRON,false)
	_block(0,7.32,27.24,5.42,.10,.48,IRON,false)
	_sign(Vector3(0,6.78,27.46),Z,"SEKTOR  12",3.48)
	_sign(Vector3(6.1,3.04,29.75),Z,"12",1.94)
	for x in [-2.32,2.32]:
		pipe(Vector3(x,6.78,27.22),Vector3(x,6.78,27.54),.075,IRON)
		globe(Vector3(x,6.78,27.58),.20,"!ff2b19")
		light(Vector3(x,6.78,28.35),"ff3114",4.2,4.8)
	for z in range(23,27,2): _block(0,.004,z,7.2,.035,.15,TIMBER,false)
	for x in [-36,36]:
		for z in [-32,15]:
			_block(x,6,z,.82,1.68,.82,TRIM,false)
			pipe(Vector3(x,7,z),Vector3(x,12,z),.064,IRON)
			globe(Vector3(x,12,z),.16,"!ff3524")
			pennons.append(Transform3D(Basis.IDENTITY,Vector3(x,11.76,z)))

# Batch all triangular gable-end timber walls into one single mesh (zero protruding steps, 1 draw call).
func _gable_triangle(cx,by,cz,w,h,thick):
	if gable_tool==null:
		gable_tool=SurfaceTool.new()
		gable_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw=w*.5
	var ht=thick*.5
	var fl=Vector3(cx-hw,by,cz+ht)
	var fr=Vector3(cx+hw,by,cz+ht)
	var ft=Vector3(cx,by+h,cz+ht)
	var bl=Vector3(cx-hw,by,cz-ht)
	var br=Vector3(cx+hw,by,cz-ht)
	var bt=Vector3(cx,by+h,cz-ht)
	gable_tool.set_normal(Z)
	for v in [fl,ft,fr]: gable_tool.add_vertex(v)
	gable_tool.set_normal(-Z)
	for v in [br,bt,bl]: gable_tool.add_vertex(v)
	gable_tool.set_normal(-U)
	for v in [fl,br,bl,fl,fr,br]: gable_tool.add_vertex(v)

func _commit_gables():
	if gable_tool==null: return
	var mesh=gable_tool.commit()
	mesh.surface_set_material(0,material(TIMBER))
	var inst=MeshInstance3D.new()
	inst.mesh=mesh
	add_child(inst)
	gable_tool=null

func _gable(x,y,z,w,d):
	for s in [-1,1]:
		var b=Basis(Z,-s*.48)
		var q=Vector3(x+s*w*.25,y+w*.13,z)
		var size=Vector3(w*.58,.24,d+.85)
		angled(q,size,SLATE,b)
		angled(q+b.y*.175,size-Vector3(.12,.11,.10),ICE,b)
		for e in [-1,1]:
			angled(q+Z*(d*.5+.43)*e,Vector3(w*.59,.30,.22),TIMBER,b)
	# Clean triangular gable-end timber walls tucked strictly inside the roof slope (zero stripes poking out!).
	var peak_h=maxf(.3,w*.256-.14)
	for e in [-1,1]:
		_gable_triangle(x,y-.04,z+e*(d*.5-.06),w*.98,peak_h,.36)
	# Interior central ridge purlin strictly below roof crest.
	_block(x,y+peak_h-.36,z,.38,.36,d-.12,TIMBER,false)

func _keep():
	# Inner gate and an open upper arena between the two wings.
	_portal(Vector3(0,5,-18.48),Z,3.55,2.85,true,true)
	_block(0,11.78,-18.49,9.6,2.05,1.2,STONE,false)
	_block(0,13.83,-18.49,10.1,.22,1.5,ICE,false)
	for j in range(-2,3): _block(j*2.0,14.02,-18.49,1,.96,1.2,TRIM,false)
	for s in [-1,1]:
		var q=Vector3(s*5.45,4.84,-18.16)
		turret(q,1.48,9.86,true)
		pennant(q+Z*1.66+U*6.9,Z)
		_block(s*5.72,0,-7.53,2.8,6.2,1.39,SHALE)
		_block(s*5.72,6.2,-7.53,3.17,.23,1.65,ICE,false)
		pennant(Vector3(s*5.72,5.82,-6.69),Z)
		torch(Vector3(s*5.72,2.48,-6.72),Z)
		_block(5.2*s,5,-32,1,9.5,8,STONE)
		# Keep side piers cleanly below the y=10.20 spandrel wall (zero overlap!).
		_block(3.86*s,5,-28,2.2,5.15,.95,STONE)
		_block(10.27*s,5,-25,1.86,1.05,3,TRIM)
		_block(s*3.25,5,-24,2.1,.86,1.53,SHALE)
		_block(s*3.25,5.86,-24,2.24,.12,1.66,TRIM,false)
		lancet(Vector3(s*3.76,9.3,-27.46),Z,1.47,true)
		for z in [-28,-23,-19]:
			_block(12.38*s,5,z,1.24,2.15,1.24,STONE)
			beacon(Vector3(12.38*s,7.15,z))
	for side in [-1,1]:
		_block(side*4,5,-35.6,3.55,5.15,1,STONE)
	_block(0,10.20,-35.6,11.4,4.80,1,STONE)
	_portal(Vector3(0,5,-35.47),Z,2.40,2.52,false,true)
	_block(0,10.20,-28,10.0,4.80,1,STONE)
	_portal(Vector3(0,5,-28),Z,2.40,2.52,false,true)
	_gable(0,15,-32,13.1,9)
	rose(Vector3(0,12.91,-27.34),Z,X,1.64)
	# Centered red runner with brass trim, leaving the east vestibule stone clear for the spawn hatch.
	_block(0,5.002,-32,3.15,.034,7.4,RED,false)
	for s in [-1,1]: _block(s*1.58,5.002,-32,.09,.042,7.4,BRASS,false)
	# Industrial power conduit pipes rising from the Strom switch on the west vestibule wall.
	for dz in [-.22,.22]:
		pipe(Vector3(-4.62,6.4,-32+dz),Vector3(-4.62,10.2,-32+dz),.045,IRON)
	_block(-4.58,8.5,-32,.26,.65,.88,IRON,false)
	globe(Vector3(-4.42,8.7,-32),.09,"!ff9b42")
	_sign(Vector3(-4.65,7.53,-32),X,"STROM",2.45)
	_gate()

func _gate():
	var node=StaticBody3D.new()
	add_child(node)
	node.position=Vector3(0,0,-7.68)
	for j in range(-10,11):
		box(node,Vector3(j*.369,1.84,0),Vector3(.14,3.68,.17),IRON)
	for h in [.38,1.89,3.45]:
		box(node,U*h,Vector3(8,.21,.23),BRASS)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(8,3.74,.34)
	col.position=U*1.86
	node.add_child(col)
	var lbl=text3(node,U*2.12+Z*.21,"FALLGITTER   /   1.200","ffcd79",.005)
	var back=text3(node,U*2.12-Z*.21,lbl.text,"ffcd79",.005)
	var st={"p":node.position,"kind":"door","id":0,"price":1200,"pair":[9,2],"node":node,"label":lbl,"back":back,"shutter":true}
	stations.append(st)
	gates[Vector2i(9,2)]=st

func lift_grilles(origin):
	var key=Vector2i(9,2)
	if gates.has(key): unlock(gates[key])
	repath(origin)

func _west():
	# Stable bays and half-timbered lean-to. Leave a straight lane at x=-21.
	for z in [3,6,9,12]:
		_block(-18,0,z,.33,3.8,.33,TIMBER)
		_block(-24,0,z,.33,3.8,.33,TIMBER)
		# Fit stall partitions cleanly between west wall (-25.72) and inner posts (-24.16).
		_block(-24.94,0,z,1.54,1.35,.18,TIMBER)
		for j in 5: _block(-24.94,1.35+j*.21,z,1.54,.10,.12,TIMBER,false)
		# Keep knee-braces strictly INSIDE the roof bays (zero overhang into thin air!).
		if z<12: angled(Vector3(-18,3.14,z+.52),Vector3(.19,.2,1.45),TIMBER,Basis(X,.78))
		if z>3: angled(Vector3(-18,3.14,z-.52),Vector3(.19,.2,1.45),TIMBER,Basis(X,-.78))
	_block(-18,3.61,7.5,.4,.43,9.6,TIMBER,false)
	# Separated cleanly from Schmiede roof at z=2.3 (zero roof collision!).
	_gable(-21.8,4.0,7.75,8.4,9.4)
	_icicle_row(Vector3(-17.55,3.88,3.3),Vector3(-17.55,3.88,12.2),10,.75)
	for z in [4.5,7.5,10.5]:
		_block(-25,0,z,1.28,.82,1.60,"ba873f")
		for o in [-.44,.44]: _block(-25,.02,z+o,1.32,.80,.06,TIMBER,false)
		# Hang lanterns on wrought-iron chains from the eaves fascia (zero floating lanterns!).
		pipe(Vector3(-18,3.48,z),Vector3(-18,3.72,z),.026,IRON)
		beacon(Vector3(-18,2.92,z))
		light(Vector3(-20,2.78,z),"ffc278",2.5,5)
	# Stone water trough tucked neatly along the west stall wall.
	_block(-25.1,0,1.9,.95,.58,1.55,SHALE,false)
	_block(-25.1,.52,1.9,.76,.08,1.34,"366e85",false)

	# Smithy with a working forge, stone flue collar, anvil stump and quenching barrel.
	_block(-24.6,0,-6,2.28,8.4,1.83,SHALE)
	_block(-24.6,8.18,-6,2.69,.42,2.21,TRIM,false)
	_block(-24.6,8.60,-6,2.74,.14,2.26,ICE,false)
	# Tapered hearth smoke hood above the glowing coals.
	_block(-24.4,2.35,-4.72,2.68,.55,1.56,SHALE,false)
	_block(-24.4,2.90,-4.95,2.42,1.35,1.20,SHALE,false)
	_block(-24.4,0,-4.72,2.62,.75,1.43,IRON)
	_block(-24.4,.75,-4.72,2.43,.14,1.24,"!ff4915",false)
	for j in range(-2,3): fire(Vector3(-24.4+j*.4,.79,-4.72),1.01,1.76-.23*abs(j))
	light(Vector3(-24.34,1.74,-4),"ff641d",6.6,7.5)
	# Forged blacksmith anvil on an oak stump & iron-banded water quenching barrel tucked beside hearth.
	pipe(Vector3(-24.45,0,-3.25),Vector3(-24.45,.52,-3.25),.30,TIMBER)
	_block(-24.45,.52,-3.25,.56,.18,.34,IRON,false)
	_block(-24.45,.70,-3.25,.82,.16,.38,IRON,false)
	pipe(Vector3(-24.06,.78,-3.25),Vector3(-23.72,.78,-3.25),.085,IRON)
	pipe(Vector3(-23.72,.78,-3.25),Vector3(-23.56,.78,-3.25),.045,IRON)
	pipe(Vector3(-25.15,0,-2.60),Vector3(-25.15,.68,-2.60),.28,TIMBER)
	pipe(Vector3(-25.15,.64,-2.60),Vector3(-25.15,.69,-2.60),.24,"366e85")
	pipe(Vector3(-25.15,.22,-2.60),Vector3(-25.15,.27,-2.60),.295,IRON)
	pipe(Vector3(-25.15,.52,-2.60),Vector3(-25.15,.57,-2.60),.295,IRON)
	# Clean roof aligned inside the west stone wall (x=-25.7) and clear of Stallungen roof.
	_gable(-21.4,4.18,-2.6,8.4,8.4)
	_icicle_row(Vector3(-17.15,4.06,-6.5),Vector3(-17.15,4.06,1.3),8,.75)
	# Only mount the 3 free timber posts (skip (-25.5,-6.4) which used to be buried inside the chimney!).
	for pt in [Vector3(-17.5,0,-6.4),Vector3(-17.5,0,1.35),Vector3(-25.4,0,1.35)]:
		_block(pt.x,0,pt.z,.46,4.22,.46,TIMBER)
		torch(Vector3(pt.x,2.25,pt.z+.26),Z)
	_block(-17.5,3.42,-2.5,.4,.74,8.2,TIMBER,false)

	# Armory (Zeughaus) above the smithy with exposed timber rafters & wall racks.
	for x in [-25.5,-16.5]: _block(x,5,-32,4,5.5,.65)
	_block(-21,9.3,-32,5,.9,.65)
	# End stone side walls cleanly at z=-21.85 so they never overlap the front timber posts at z=-21.5.
	_block(-27,5,-27,.68,5.5,10.2)
	_block(-15,5,-29,.63,5.5,6)
	_block(-15,5,-22.7,.63,5.5,1.6)
	# Exposed heavy timber ceiling tie-beams & rafters (replaces the flat unshaded blue slab!).
	for rz in [-30.5,-28.0,-25.5,-23.0]:
		_block(-21,9.65,rz,11.8,.36,.38,TIMBER,false)
		_block(-21,10.01,rz,.34,2.8,.34,TIMBER,false)
	_gable(-21,10.32,-26.5,13.4,11.6)
	# Wall-mounted iron weapon/shield racks on the Zeughaus west wall.
	for rz in [-28.5,-25.5]:
		_block(-26.58,6.2,rz,.16,1.6,1.9,TIMBER,false)
		for h in [6.55,7.35]: pipe(Vector3(-26.46,h,rz-.78),Vector3(-26.46,h,rz+.78),.032,IRON)
	# Front timber posts: bracketed lanterns + higher banners so banner tips stay well clear of lantern caps!
	for x in [-26.6,-23.8,-18.2,-15.4]:
		_block(x,5,-21.5,.51,5.21,.56,TIMBER)
		pennant(Vector3(x,10.12,-21.13),Z)
		pipe(Vector3(x,6.52,-21.5),Vector3(x,6.52,-21.02),.04,IRON)
		beacon(Vector3(x,6.52,-21.02))
	_block(-21,9.02,-21.43,12.37,1.32,.58,TIMBER,false)
	for x in [-24,-18]: torch(Vector3(x,8.35,-31.63),Z)
	for x in [-25,-17]: _crate(x,5,-24,1.4)

func _east():
	# Chapel with a vaulted nave, dual-sided stained glass, raised rose window and arched cloister.
	_block(17,0,-2.36,.54,6.5,8.35)
	# Seal SE corner tightly to east wall (x=26).
	_block(21.35,0,5,9.3,6.45,.65)
	_block(21.35,4.3,-6.7,9.2,2.22,.62)
	_block(21.35,3.88,5.12,9.3,.32,.72,TRIM,false)
	# Carved chapel altar with crimson altar cloth, gilded cross & flanking candelabra.
	_block(21.3,0,3.93,3.25,1.1,1.1,TRIM)
	_block(21.3,1.1,3.93,3.53,.17,1.24,RED,false)
	_block(21.3,1.27,4.28,.12,.92,.08,BRASS,false)
	_block(21.3,1.82,4.28,.56,.11,.10,BRASS,false)
	for s in [-1,1]:
		pipe(Vector3(21.3+s*1.92,0,3.95),Vector3(21.3+s*1.92,1.65,3.95),.065,BRASS)
		pipe(Vector3(21.3+s*1.92,1.65,3.95),Vector3(21.3+s*1.92,1.98,3.95),.045,"f3e0b8")
		fire(Vector3(21.3+s*1.92,1.97,3.95),.16,.28)
	for x in [18.8,23.8]:
		_block(x,0,-1.34,.51,6.32,.51,TRIM)
		for z in [0.33,1.68]:
			_block(x,0,z,1.88,.5,.5,TIMBER)
			_block(x,.46,z-.18,1.88,.62,.15,TIMBER,false)
			for side_p in [-.90,.90]:
				_block(x+side_p,0,z,.10,.76,.56,TIMBER,false)
		lancet(Vector3(x,1.42,4.64),-Z,1.46,true)
		torch(Vector3(x,2.01,-1.65),-Z)
	_portal(Vector3(21.4,0,-6.78),-Z,2.32,2.53,true,true)
	# Elevated south rose window clearing the Kreuzgang roof (y=3.55..4.03) cleanly from every courtyard angle!
	rose(Vector3(21.31,5.28,4.64),-Z,-X,1.02)
	rose(Vector3(21.31,5.32,5.36),Z,X,1.04)
	# Shortened red chapel runner staying cleanly off the spawn hatch at (21, 0, -3).
	_block(21.3,.010,.95,2.14,.028,4.9,RED,false)
	for s in [-1,1]: _block(21.3+s*1.07,.010,.95,.07,.034,4.9,BRASS,false)
	# Vaulted interior chapel timber tie-beams.
	for bz in [-5.2,-1.34,2.6]:
		_block(21.35,6.12,bz,8.8,.32,.36,TIMBER,false)
	# Narrowed Kapelle roof clearing the x=26 east fortress wall cleanly.
	_gable(21.35,6.46,-.9,9.3,12.4)
	# Dual-sided glowing Gothic stained-glass lancets on BOTH west & east interior chapel walls!
	for z in [-4.6,-1.43,1.84]:
		lancet(Vector3(16.70,1.8,z),-X,1.64,true)
		lancet(Vector3(17.30,1.8,z),X,1.64,true)
		lancet(Vector3(25.68,1.55,z),-X,1.60,true)
	for j in range(-3,4):
		var q=Vector3(21.3+j*.39,1.27,3.82)
		pipe(q,q+U*.34,.048,"f3e0b8")
		fire(q+U*.33,.14,.24)
	light(Vector3(21.3,2.85,2.85),"ffaa46",5.4,8)
	# Kreuzgang covered cloister: piers flush beneath y=3.55 roof + Gothic cloister arches!
	_block(21.35,3.55,8.42,9.25,.38,6.51,TILE,false)
	_block(21.35,3.93,8.42,9.35,.10,6.60,ICE,false)
	for x in [17,21.5,25.6]:
		_block(x,0,11.49,.60,3.55,.60,TRIM)
		_block(x,0,5.59,.52,3.55,.53,TRIM)
		if x<25:
			torch(Vector3(x,2.23,11.86),Z)
		else:
			# Mount east pier torch inward (-X) so it stays clear of the Ostbastei staircase lantern!
			torch(Vector3(x-.36,2.23,11.49),-X)
	# Cloister stone arches spanning between the front Kreuzgang piers.
	arch(Vector3(19.25,1.82,11.49),Z,X,1.72,.32,.52,false)
	arch(Vector3(23.55,1.82,11.49),Z,X,1.62,.32,.52,false)

	# Copper observatory (Sternwarte) with indoor star-chart stone floor, detailed telescope & rotating orrery.
	var base=Vector3(23,5,-26)
	# Indoor flagstone floor & brass meridian ring (no outdoor snow inside the domed observatory!).
	pipe(base+U*.002,base+U*.032,4.92,TILE)
	for j in 24:
		var b=Basis(U,j*TAU/24.)
		angled(base+U*.034+b.z*3.6,Vector3(.98,.012,.09),BRASS,b)
	for i in 16:
		var b=Basis(U,TAU*i/16)
		if i not in [0,12]:
			angled(base+b.z*5+U*2.08,Vector3(2.02,4.16,.52),STONE,b,true)
			if i%2: lancet(base+b.z*5.31+U*.83,b.z,1.26,true)
		angled(base+b.z*5+U*4.29,Vector3(2.12,.33,.79),BRASS,b)
		for j in 8:
			var a=j*PI/16.
			var a2=(j+1)*PI/16.
			var p=base+U*4.43
			if i!=15: pipe(p+b.z*cos(a)*5.35+U*sin(a)*5.35,p+b.z*cos(a2)*5.35+U*sin(a2)*5.35,.069,BRASS)
	for j in 18:
		var a=j*PI/36.
		pipe(base+U*(4.42+sin(a)*5.2),base+U*(4.42+sin(a+PI/36.)*5.2),cos(a)*5.2,COPPER)
	# Detailed stepped stone & brass equatorial telescope assembly.
	rotunda(base,.82,.42,SHALE)
	pipe(base+U*.42,base+U*.54,.88,BRASS)
	pipe(base+U*.54,base+U*1.58,.44,IRON)
	pipe(base+U*1.58,base+U*1.74,.52,BRASS)
	# Brass equatorial fork & elevation wheel.
	var axis=Vector3(.8,.61,-.3).normalized()
	var side_ax=axis.cross(U).normalized()
	var pivot=base+U*2.05
	for fs in [-1,1]:
		pipe(base+U*1.65+side_ax*fs*.32,pivot+side_ax*fs*.38,.06,BRASS)
	pipe(pivot-side_ax*.42,pivot+side_ax*.42,.08,IRON)
	pipe(pivot-axis*1.45,pivot+axis*2.75,.26,BRASS)
	pipe(pivot-axis*1.85,pivot-axis*1.42,.11,IRON)
	globe(pivot+axis*2.74,.23,"!6ce5ff")
	for d in [-1.15,.25,1.65,2.45]: pipe(pivot+axis*d,pivot+axis*(d+.16),.33,IRON)
	# Parallel finder scope mounted above main optical tube.
	var find_off=axis.cross(side_ax).normalized()*.38
	pipe(pivot+find_off-axis*.75,pivot+find_off+axis*1.15,.065,BRASS)
	# Rotating brass celestial orrery rings suspended high under the observatory dome (rotates with Power!).
	var hub=base+U*6.45
	for n in 2:
		var sys=Node3D.new()
		sys.position=hub
		add_child(sys)
		orbit.append(sys)
		var ring_m=MeshInstance3D.new()
		var torus=TorusMesh.new()
		torus.inner_radius=1.55+n*.48
		torus.outer_radius=1.63+n*.48
		torus.rings=24
		torus.ring_segments=8
		torus.material=material(BRASS)
		ring_m.mesh=torus
		ring_m.rotation=Vector3(.55+.45*n,n*1.1,.28)
		sys.add_child(ring_m)
	globe(hub,.34,"!ffc878")
	# Warm interior brass wall lanterns inside Sternwarte.
	for ang in [PI*.35,PI*.85,-PI*.35]:
		var wp=base+Vector3(sin(ang),0,cos(ang))*4.55+U*2.45
		beacon(wp)
	light(base+Vector3(-1,3.2,1),"67ddef",4.4,8.2)
	light(base+Vector3(1,2.6,-1),"ffb965",2.8,6.5)
	for j in [0,1]:
		var q=base+Vector3(6,0,-4*j)
		pipe(q,q+U*(11+j*3),.115,IRON)
		for k in range(8,12): pipe(q+U*k-X*.96,q+U*k+X*.96,.05,IRON)
		globe(q+U*(11+j*3),.21,"!ff3723")

func _crate(x,y,z,w):
	_block(x,y,z,w,w,w,TIMBER)
	for a in [-.4,.4]:
		_block(x+a*w,y,z,w*.092,w*1.027,w*1.045,IRON,false)
		_block(x,y+(.5+a)*w,z,w*1.036,.068,w*1.036,"916546",false)

func _court():
	# Central courtyard well with pitched snow-dusted timber roof, winch crank and icicles.
	var well=Vector3(0,0,6)
	rotunda(well,1.84,.85,STONE)
	pipe(well+U*.82,well+U*1.03,1.98,TRIM)
	pipe(well+U*1.03,well+U*1.06,1.58,"296781")
	for s in [-1,1]:
		_block(s*1.56,0,6,.22,3.55,.27,TIMBER,false)
		beacon(Vector3(s*1.56,3.55,6))
	pipe(well+U*3.12-X*1.72,well+U*3.12+X*1.72,.13,TIMBER)
	pipe(well+U*3.12+X*1.72,well+U*3.12+X*2.02,.05,IRON)
	pipe(well+U*3.12+X*2.02,well+U*2.76+X*2.02,.045,IRON)
	pipe(well+U*1.36,well+U*3.14,.033,BRASS)
	pipe(well+U*1.12,well+U*1.5,.24,IRON)
	# Miniature shingled well canopy gable roof sitting cleanly atop posts with open sightline to Bergfried.
	for s in [-1,1]:
		var wb=Basis(X,s*.55)
		angled(well+U*4.12+Z*s*.62,Vector3(3.75,.14,1.58),SLATE,wb)
		angled(well+U*4.20+Z*s*.62,Vector3(3.68,.08,1.50),ICE,wb)
	pipe(well+U*4.51-X*1.86,well+U*4.51+X*1.86,.08,TIMBER)
	_icicle_row(well+Vector3(-1.6,3.68,1.25),well+Vector3(1.6,3.68,1.25),6,.62)
	_icicle_row(well+Vector3(-1.6,3.68,-1.25),well+Vector3(1.6,3.68,-1.25),6,.62)
	light(well+U*1.68,"64d9ff",2.8,5.8)

	# Detailed medieval supply wagons with lifted undercarriage, spoked wheels & cargo (same solid collision!).
	for p in [Vector3(-8,0,3),Vector3(9,0,14)]:
		_solid_box(p+U*.65,Vector3(2.47,1.30,3.85),TIMBER)
		# Wagon floor deck raised off the ground onto axles.
		_block(p.x,.56,p.z,2.38,.18,3.78,TIMBER,false)
		for s in [-1,1]:
			# Slatted timber side rails & corner posts.
			for j in 3:
				_block(p.x+s*1.16,.76+j*.22,p.z,.10,.14,3.78,TIMBER,false)
			for sz in [-1.82,-.62,.62,1.82]:
				_block(p.x+s*1.16,.56,p.z+sz,.14,.90,.14,IRON,false)
			# Front & rear headboards.
			_block(p.x,.74,p.z+s*1.82,2.38,.66,.12,TIMBER,false)
			# Wooden pulling shafts.
			pipe(p+X*s*.73+Z*1.86+U*.68,p+X*s*.73+Z*3.72+U*.42,.054,TIMBER)
			# Spoked iron-rimmed wheels & axles.
			for d in [-1,1]:
				var hub=p+Vector3(s*1.28,.66,d*1.24)
				if s>0: pipe(p+Vector3(-1.26,.66,d*1.24),p+Vector3(1.26,.66,d*1.24),.07,IRON)
				pipe(hub-X*.08,hub+X*.08,.68,IRON)
				pipe(hub-X*.10,hub+X*.10,.56,TIMBER)
				pipe(hub-X*.13,hub+X*.13,.16,BRASS)
				for sp in 4:
					var sd=Vector3(0,cos(sp*PI*.25),sin(sp*PI*.25))
					pipe(hub-sd*.54,hub+sd*.54,.035,IRON)
		# Cargo barrel & crate riding inside the wagon bed.
		pipe(p+Vector3(-.42,.74,-.75),p+Vector3(-.42,1.62,-.75),.42,TIMBER)
		pipe(p+Vector3(-.42,.98,-.75),p+Vector3(-.42,1.04,-.75),.44,IRON)
		pipe(p+Vector3(-.42,1.38,-.75),p+Vector3(-.42,1.44,-.75),.44,IRON)
		_block(p.x+.38,.74,.55,1.02,.78,1.18,TIMBER,false)
		_block(p.x+.38,1.12,.55,1.06,.07,1.22,IRON,false)
		_crate(p.x+2,0,p.z-1,1.13)
		_crate(p.x+2,0,p.z+.22,1.06)

	for x in [-9,9]:
		pine(Vector3(x,0,-6.29),6.87)
		rotunda(Vector3(x,0,-6.29),.72,.82,SHALE)
		# Proper courtyard lamp-posts with stone pedestals, iron cross-arms & hanging lanterns.
		_block(x,0,20,.78,.68,.78,TRIM,false)
		_block(x,.68,20,.42,3.45,.42,TIMBER)
		_block(x,3.82,20,.52,.18,.52,IRON,false)
		pipe(Vector3(x,3.88,20),Vector3(x,3.88,19.15),.05,IRON)
		beacon(Vector3(x,3.26,19.22))
		torch(Vector3(x,2.52,19.68),-Z)
	_crate(-12,0,15,1.62)
	_crate(-10.31,0,15,1.15)
	_crate(8,0,1,1.43)
	_crate(-12,0,16.75,1.39)

func _outer_gate():
	# Heavy buyable iron-and-oak fortress entrance gate sitting directly inside the SEKTOR 12 archway.
	var node=StaticBody3D.new()
	add_child(node)
	node.position=Vector3(0,0,26.85)
	for j in range(-9,10):
		box(node,Vector3(j*.37,1.92,0),Vector3(.13,3.84,.16),IRON)
	for h in [.42,1.92,3.42]:
		box(node,U*h,Vector3(7.1,.24,.24),BRASS)
	for s in [-1,1]:
		box(node,Vector3(s*1.75,1.02,0),Vector3(3.3,1.52,.20),TIMBER)
		box(node,Vector3(s*3.42,1.92,0),Vector3(.24,3.84,.26),IRON)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=Vector3(7.4,3.84,.36)
	col.position=U*1.92
	node.add_child(col)
	var lbl=text3(node,U*2.25+Z*.24,"BURGTOR   /   750","ffcd79",.0054)
	var back=text3(node,U*2.25-Z*.24,lbl.text,"ffcd79",.0054)
	var st={"p":node.position,"kind":"door","id":0,"price":750,"pair":[15,14],"node":node,"label":lbl,"back":back,"shutter":true}
	stations.append(st)
	gates[Vector2i(15,14)]=st

func _bridge_truck(p):
	# Abandoned snow-dusted military supply truck on the SE outpost apron (usable tactical kiting cover).
	_solid_box(p+U*1.35,Vector3(2.95,2.70,6.10),IRON)
	# Chassis frame & axles.
	_block(p.x,.58,p.z,2.35,.26,5.85,IRON,false)
	# Six heavy winter tires with rims along both sides.
	for sz in [-2.05,.65,2.05]:
		pipe(p+Vector3(-1.38,.56,sz),p+Vector3(1.38,.56,sz),.12,IRON)
		for s in [-1,1]:
			var hub=p+Vector3(s*1.34,.56,sz)
			pipe(hub-X*.20,hub+X*.20,.56,"161c22")
			pipe(hub-X*.22,hub+X*.22,.28,SHALE)
			pipe(hub-X*.24,hub+X*.24,.10,BRASS)
	# Front hood, radiator grille, bumper & faintly glowing warm headlights facing north toward the bridge.
	_block(p.x,.82,p.z-2.32,2.16,.98,1.38,"35453c",false)
	_block(p.x,1.80,p.z-2.32,2.10,.11,1.34,ICE,false)
	_block(p.x,.68,p.z-3.05,2.58,.28,.22,IRON,false)
	_block(p.x,.92,p.z-3.02,1.42,.72,.08,IRON,false)
	for s in [-1,1]:
		globe(p+Vector3(s*.88,1.16,-3.03),.14,"!ffd07a")
	light(p+Vector3(0,1.25,-3.65),"ffbe68",2.4,6.5)
	# Armored cab with frosted windshield & snow-topped roof.
	_block(p.x,.84,p.z-1.08,2.44,1.76,1.35,"35453c",false)
	_block(p.x,1.76,p.z-1.76,2.12,.68,.06,"6ea2b8",false)
	for s in [-1,1]:
		_block(p.x+s*1.23,1.76,p.z-1.08,.06,.66,.92,"6ea2b8",false)
	_block(p.x,2.60,p.z-1.08,2.48,.13,1.38,ICE,false)
	# Rear timber cargo bed & canvas-ribbed military canopy topped with snow.
	_block(p.x,.84,p.z+1.30,2.62,.76,3.42,TIMBER,false)
	for s in [-1,1]:
		for rz in [-.2,1.3,2.8]:
			pipe(p+Vector3(s*1.26,1.58,rz),p+Vector3(s*1.26,2.65,rz),.04,IRON)
	_block(p.x,1.60,p.z+1.30,2.56,1.15,3.34,"3e4b42",false)
	_block(p.x,2.75,p.z+1.30,2.58,.15,3.36,ICE,false)

func _bridge_outpost():
	# Buyable main fortress gate inside the SEKTOR 12 archway.
	_outer_gate()
	# Massive stone bridge piers & twin stone arches spanning the deep gorge (z=27..45).
	for pz in [27.6,36.0,44.4]:
		_block(0,-22.0,pz,10.6,22.0,1.8,STONE,false)
		for s in [-1,1]:
			_block(s*5.3,-22.0,pz,1.2,22.0,2.4,TRIM,false)
	for az in [31.8,40.2]:
		for s in [-1,1]:
			for j in 11:
				var a=(j+.5)*PI/11.0
				angled(Vector3(s*4.78,-4.55+4.05*sin(a),az+4.05*cos(a)),Vector3(1.18,.62,.92),TRIM if j%2==0 else STONE,Basis(X,PI/2-a))
		_block(0,-0.55,az,8.4,.42,8.4,SHALE,false)
	# Widened drawbridge parapets (x=±5.0, z=27..45), transition cheeks, balcony piers, lanterns & banners.
	for s in [-1,1]:
		_block(s*4.55,0,27.15,1.2,1.22,.65,STONE)
		_block(s*4.55,1.22,27.15,1.28,.12,.72,ICE,false)
		_block(s*5.0,-2.0,36.0,.58,3.15,18.2,STONE)
		_block(s*5.0,1.15,36.0,.68,.13,18.2,ICE,false)
		guard_edge(Vector3(s*5.0,0,36.0),Basis(U,PI/2),18.4,.68,6.5)
		_icicle_row(Vector3(s*5.34,1.12,28.0),Vector3(s*5.34,1.12,44.0),10,1.15)
		for z in [30.0,36.0,42.0,44.8]:
			_block(s*5.05,0,z,.92,1.56,.92,TRIM)
			beacon(Vector3(s*5.05,1.56,z))
			if z in [36.0,42.0]:
				torch(Vector3(s*4.52,1.45,z),-X*s)
				pennant(Vector3(s*5.56,1.15,z),X*s)
	for z in range(28,45,2): _block(0,.004,z,9.2,.035,.16,TIMBER,false)
	# Checkpoint barrier gate at the bridge entrance (z=45.2, raised nearly vertical along West post so sightlines stay clear).
	for s in [-1,1]:
		_block(s*4.68,0,45.2,.44,1.28,.44,IRON)
	var arm_b=Basis(Z,1.44)
	var arm_dir=arm_b.x
	var arm_base=Vector3(-4.68,1.18,45.2)
	for seg in [[0.55,1.10,RED],[1.65,1.10,"dce6f2"],[2.75,1.10,RED]]:
		angled(arm_base+arm_dir*seg[0],Vector3(seg[1],.14,.14),seg[2],arm_b)
	globe(Vector3(-4.68,1.42,45.2),.13,"!ff3220")
	# Fortified south pass outpost apron (x=-14..+14, z=45..61) with stone retaining base & battlements.
	_block(0,-10.0,53.0,28.8,9.85,16.8,SHALE,false)
	for s in [-1,1]:
		# North canyon edge battlements flanking the bridge mouth (z=45).
		_block(s*9.5,-2.0,45.0,9.2,3.15,.65,STONE)
		_block(s*9.5,1.15,45.0,9.3,.13,.75,ICE,false)
		guard_edge(Vector3(s*9.5,0,45.0),Basis.IDENTITY,9.4,.70,6.5)
		for k in range(0,4):
			var mx=s*(6.2+k*2.3)
			_block(mx,1.18,45.0,.95,.68,.70,TRIM,false)
			_block(mx,1.86,45.0,1.02,.12,.76,ICE,false)
		# West & East perimeter walls (x=±14, z=45..61), omitting merlons behind the Kar98k wall-buy on West!
		_block(s*14.0,-2.0,53.0,.68,3.20,16.4,STONE)
		_block(s*14.0,1.20,53.0,.78,.13,16.4,ICE,false)
		guard_edge(Vector3(s*14.0,0,53.0),Basis(U,PI/2),16.4,.72,6.5)
		for z in range(46,61,2):
			if s<0 and z>=47 and z<=51: continue
			_block(s*14.0,1.22,z,.76,.70,.96,TRIM,false)
			_block(s*14.0,1.92,z,.82,.12,1.02,ICE,false)
		# Corner stone bastion posts with beacons.
		for cz in [45.0,61.0]:
			_block(s*14.0,-2.0,cz,1.35,4.15,1.35,TRIM)
			beacon(Vector3(s*14.0,2.15,cz))
	# Framed timber wall-buy shelter for the starting Kar98k on the West outpost wall (x=-13.55, z=49.0).
	_block(-13.68,.92,49.0,.36,2.16,3.55,TIMBER,false)
	for dz in [-1.72,1.72]:
		_block(-13.55,0,49.0+dz,.34,3.25,.32,TIMBER,false)
	angled(Vector3(-13.38,3.22,49.0),Vector3(1.18,.16,3.85),SLATE,Basis(Z,-.32))
	angled(Vector3(-13.36,3.33,49.0),Vector3(1.14,.09,3.80),ICE,Basis(Z,-.32))
	# Guardhouse "PASSWACHE" in the SW corner (x=-13.4..-8.8, z=53.0..58.0) with warm glowing windows & gable roof.
	_block(-11.1,0,55.5,4.6,3.6,5.0,STONE)
	_block(-11.1,3.55,55.5,4.9,.22,5.3,TRIM,false)
	_gable(-11.1,3.78,55.5,5.3,5.2)
	_block(-12.6,3.6,57.0,.95,2.4,.95,SHALE,false)
	_block(-12.6,6.0,57.0,1.15,.16,1.15,ICE,false)
	# Warm lit guardhouse windows & timber doorframe (cleanly separated on the north facade, zero overlap).
	_block(-8.76,1.25,55.5,.14,1.15,1.85,"!ffbe64",false)
	_block(-8.72,1.25,55.5,.16,.10,1.94,IRON,false)
	_block(-8.72,1.80,55.5,.16,.10,1.94,IRON,false)
	_block(-12.15,1.22,52.96,1.26,1.08,.14,"!ffbe64",false)
	_block(-12.15,1.22,52.92,1.34,.09,.14,IRON,false)
	_block(-12.15,1.74,52.92,1.34,.09,.14,IRON,false)
	_block(-10.15,0,52.94,1.22,2.24,.16,TIMBER,false)
	_block(-10.15,2.24,52.94,1.40,.14,.22,TRIM,false)
	torch(Vector3(-8.68,2.35,53.5),X)
	light(Vector3(-7.6,2.2,55.5),"ffaa55",3.6,8.0)
	pipe(Vector3(-12.8,3.6,53.6),Vector3(-12.8,8.8,53.6),.075,IRON)
	globe(Vector3(-12.8,8.8,53.6),.14,"!ff3124")
	# Iconic burning oil barrel & stacked supply crates on the East bridge-mouth apron (frames right foreground in menu!).
	var drum=Vector3(5.6,0,46.2)
	rotunda(drum,.44,1.08,IRON)
	pipe(drum+U*.32,drum+U*.38,.465,BRASS)
	pipe(drum+U*.74,drum+U*.80,.465,BRASS)
	pipe(drum+U*1.04,drum+U*1.10,.40,"!ff4e14")
	fire(drum+U*1.06,.92,1.68)
	light(drum+U*1.9,"ff782e",5.8,10.5)
	_crate(6.95,0,46.15,1.18)
	_crate(6.95,1.18,46.15,.82)
	_crate(8.15,0,46.10,1.02)
	# Stacked supply crates on NW & SE corners (strictly clear of East hatch at (10.5, 48.0) and West hatch at (-9.5, 49.0)).
	_crate(-8.2,0,46.3,1.08)
	_crate(-9.4,0,46.3,.88)
	_crate(12.2,0,46.4,1.24)
	_crate(12.2,0,59.4,1.35)
	# Abandoned military supply truck on the SE outpost apron (usable tactical cover).
	_bridge_truck(Vector3(8.4,0,53.8))
	# Southern mountain-pass avalanche & anti-tank barricade closing z=61 naturally while showing the pass road beyond.
	_block(0,-2.0,61.0,28.2,3.05,.72,STONE)
	_block(0,1.05,61.0,28.4,.16,.82,ICE,false)
	guard_edge(Vector3(0,0,61.0),Basis.IDENTITY,28.6,.95,6.5)
	# Steel Czech-hedgehog anti-tank barriers along the pass mouth.
	for hx in [-4.4,0.0,4.4]:
		var hp=Vector3(hx,.78,60.15)
		for ang in [Vector3(.75,.45,0),Vector3(-.75,.45,.6),Vector3(.15,-.75,.85)]:
			angled(hp,Vector3(.18,1.72,.18),IRON,Basis.from_euler(ang))
	# Natural jagged granite rockslide boulders & fallen winter pine trunks cleanly behind the z=61 parapet.
	for rb in [
		[Vector3(-9.8,0.8,63.9),Vector3(4.2,3.8,3.4),Vector3(.24,.48,-.20)],
		[Vector3(-6.2,0.5,63.6),Vector3(3.6,3.1,3.2),Vector3(-.18,.62,.26)],
		[Vector3(-3.0,0.2,64.2),Vector3(3.5,2.6,3.0),Vector3(.28,-.41,.18)],
		[Vector3(0.8,0.4,63.9),Vector3(4.0,3.0,3.4),Vector3(-.22,-.55,-.18)],
		[Vector3(4.6,0.3,64.1),Vector3(3.4,2.7,3.0),Vector3(.19,.38,-.26)],
		[Vector3(8.2,0.7,63.7),Vector3(4.4,3.6,3.5),Vector3(-.24,-.46,.22)],
		[Vector3(-12.6,0.9,63.5),Vector3(3.6,3.9,3.2),Vector3(.21,-.32,.24)],
		[Vector3(12.2,0.6,63.8),Vector3(3.7,3.4,3.2),Vector3(-.17,.51,-.20)]]:
		var b=Basis.from_euler(rb[2])
		angled(rb[0],rb[1],"384452",b)
		angled(rb[0]+U*(rb[1].y*.36),Vector3(rb[1].x*.84,.28,rb[1].z*.84),"dce8f7",Basis(U,rb[2].y)*Basis(X,.12))
	# Fallen snow-dusted pine trunks wedged into the rockslide.
	pipe(Vector3(-8.5,1.5,63.3),Vector3(-1.8,2.6,64.5),.26,TIMBER)
	pipe(Vector3(9.4,2.1,63.4),Vector3(2.8,1.2,64.2),.24,TIMBER)
	for s in [-1,1]:
		torch(Vector3(s*5.5,2.2,60.55),-Z)

func _equipment():
	# Stable IDs and purchase positions across different wave seeds (including Kar98k on the starting bridge outpost).
	for row in [
		[Vector3(-18,0,21.64),-Z,5,750],[Vector3(-6,0,21.64),-Z,11,1000],
		[Vector3(-17,5,-31.6),Z,16,1500],[Vector3(25.65,0,8.5),-X,8,1050],
		[Vector3(49.58,5,2),-X,22,1950],[Vector3(-49.58,5,-12),X,26,2200],
		[Vector3(-8,-4,-13.75),Z,29,2450],[Vector3(17.31,0,-4.47),X,13,1350],
		[Vector3(-13.55,0,49.0),X,23,600]]:
		Armory.mount(self,room(row[0]),{"p":row[0],"normal":row[1]},row[2],row[3])
	var perks=[
		[Vector3(-15,0,20.87),-Z],[Vector3(11,0,20.89),-Z],
		[Vector3(-25.8,5,-30.6),Z],[Vector3(18,0,6.38),Z],
		[Vector3(-14,-4,-12.86),Z],[Vector3(34.56,5,-17),-X],
		[Vector3(21.5,5,-64.05),Z]]
	for i in perks.size(): station(perks[i][0],"perk",i,R.PRICES[i],perks[i][1])
	station(Vector3(-3.94,5,-32),"power",0,0,X)
	station(Vector3(-24.77,0,-1.62),"bench",0,R.forge_price(0),X)
	Armory.supply(self,Vector3(-16,5,-28))
	Armory.supply(self,Vector3(6,0,20.63))
	add_child(mystery)
	mystery.build(self,{"p":Vector3(0,-4,-13.84),"normal":Z})
	for p in [
		Vector3(-6,0,8),Vector3(6,0,6),Vector3(-5,0,18),Vector3(14,0,17),
		Vector3(6,0,-4),Vector3(-18,0,15),Vector3(21,0,-3),Vector3(-21,0,-4),
		Vector3(-21,5,-27),Vector3(15,5,-26),Vector3(0,5,-25),Vector3(-29,5,3),
		Vector3(29,5,9),Vector3(12,5,24),Vector3(-12,5,24),
		Vector3(0,0,31.5),Vector3(0,0,40.5),Vector3(-9.5,0,49.0),Vector3(10.5,0,48.0),Vector3(-1.5,0,58.2),
		Vector3(13,-4,-11),Vector3(-5,-4,-11),Vector3(2.4,5,-31.5),
		Vector3(-42,5,-15),Vector3(-40,5,1),Vector3(42,5,-9),Vector3(44,5,2),
		Vector3(-23,5,-38),Vector3(-29,5,-57),Vector3(23,5,-40),Vector3(31,5,-57),
		Vector3(-11,5,-59),Vector3(11,5,-59),Vector3(-11,5,-42),Vector3(11,5,-42),
		Vector3(6,-4,5),Vector3(-6,-4,5)]:
		var step_out=Z*1.35 if p.z<0 else -Z*1.35
		if p.y<0 or p.z==24 or (absf(p.x-2.4)<.2 and absf(p.z+31.5)<.2): step_out=-X*1.35
		elif absf(p.z-31.5)<.2: step_out=Z*1.35
		elif absf(p.x+9.5)<.2 and absf(p.z-49.0)<.2: step_out=X*1.35
		elif absf(p.x-10.5)<.2 and absf(p.z-48.0)<.2: step_out=-X*1.35
		arrivals.add_hatch(self,room(p),p+step_out,-step_out)
		arrivals.hatches[-1].exit=p+step_out

# Continuous alpine topography: rock massif under the castle, 18.5m gorge under the drawbridge,
# winding mountain pass road south of the outpost, and smooth transition into the outer mountain panorama.
func _terrain_y(x,z):
	var r=Vector2(x-14.0,z-21.0).length()
	var undul=sin(x*.041+z*.028)*4.2+cos(x*.023-z*.049)*3.8+sin(x*.091-z*.073)*1.5
	# Gently swell foothills around r=90..150, then tuck smoothly below alpine.mountains() at r>162 (zero seam!).
	var foothill=smoothstep(82.0,142.0,r)*(1.0-smoothstep(154.0,192.0,r))*14.5
	var rim_tuck=smoothstep(155.0,198.0,r)
	var h=lerpf(-13.2+undul+foothill,-18.5,rim_tuck)

	# Raised rocky mountain spur beneath the main fortress footprint (welded cleanly against outer cliff skirt).
	var d_keep=maxf(absf(x)-36.8,maxf(-65.5-z,z-26.8))
	if d_keep<28.0:
		var spur=lerpf(2.2,-12.5,smoothstep(0.0,28.0,maxf(0.0,d_keep)))+sin(x*.17+z*.13)*0.9
		h=maxf(h,spur)
	# Rock shoulders supporting the West (Signalhof) and East (Ostbastei) side bastions.
	var d_west=maxf(absf(x+43.0)-7.6,maxf(-24.5-z,z-6.5))
	var d_east=maxf(absf(x-43.0)-7.6,maxf(-14.5-z,z-6.5))
	var d_side=minf(d_west,d_east)
	if d_side<22.0:
		h=maxf(h,lerpf(3.0,-12.5,smoothstep(0.0,22.0,maxf(0.0,d_side))))

	# Mountain pass ridge south of the canyon supporting the bridge outpost & flanking snowy slopes.
	if z>41.0:
		var pass_t=smoothstep(41.0,49.5,z)*(1.0-rim_tuck)
		var road_x=18.0*sin(maxf(0.0,z-60.0)*.032)
		var road_y=lerpf(-0.6,-14.5,clampf((z-61.0)/115.0,0.0,1.0))
		var from_road=absf(x-road_x)
		var flank_h=road_y+smoothstep(10.0,48.0,from_road)*17.5+sin(x*.062+z*.051)*2.0
		var road_blend=1.0-smoothstep(4.5,13.5,from_road)
		var south_h=lerpf(flank_h,road_y,road_blend)
		h=lerpf(h,maxf(h,south_h),pass_t)

	# Deep dramatic V-shaped mountain gorge cutting East-West directly under the drawbridge (z ≈ 36).
	var gorge_z=36.0+9.0*sin(x*.022)
	var gorge_w=8.2+smoothstep(16.0,65.0,absf(x))*4.0
	var gorge_t=exp(-pow((z-gorge_z)/gorge_w,2.0))
	var bed_y=-18.4+sin(x*.05)*0.55
	h=lerpf(h,minf(h,bed_y),clampf(gorge_t*1.12,0.0,1.0))

	# Smooth interior clearance masks (using smoothstep margins so ZERO jagged polygon spikes poke near walls!).
	var keep_in=1.0-smoothstep(-2.5,3.5,maxf(absf(x)-35.2,maxf(-64.2-z,z-25.8)))
	h=lerpf(h,minf(h,-9.2),keep_in)
	var side_w=1.0-smoothstep(-2.0,2.5,maxf(absf(x+42.4)-7.0,maxf(-23.6-z,z-5.6)))
	var side_e=1.0-smoothstep(-2.0,2.5,maxf(absf(x-42.4)-7.0,maxf(-13.6-z,z-5.6)))
	h=lerpf(h,minf(h,3.6),maxf(side_w,side_e))
	var out_in=1.0-smoothstep(-2.5,4.2,maxf(absf(x)-15.0,maxf(44.2-z,z-61.8)))
	h=lerpf(h,minf(h,-1.8),out_in)
	var br_in=1.0-smoothstep(-2.0,4.0,maxf(absf(x)-6.8,maxf(26.0-z,z-45.5)))
	h=lerpf(h,minf(h,-4.2),br_in)
	return h

func _alpine_terrain():
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Non-uniform 52x52 mesh: ~2.7m detail around bridge, gorge & outpost, wide quads at outer rim (42% fewer tris!).
	var steps=52
	var stride=steps+1
	for iz in stride:
		var uz=float(iz)/steps*2.0-1.0
		var z=signf(uz)*(absf(uz)*76.0+uz*uz*132.0)+8.0
		for ix in stride:
			var ux=float(ix)/steps*2.0-1.0
			var x=signf(ux)*(absf(ux)*74.0+ux*ux*134.0)
			tool.set_uv(Vector2(float(ix)/steps,float(iz)/steps))
			tool.add_vertex(Vector3(x,_terrain_y(x,z),z))
	for iz in steps:
		for ix in steps:
			var a=iz*stride+ix
			var b=a+1
			var c=a+stride
			var d=c+1
			tool.add_index(a); tool.add_index(b); tool.add_index(c)
			tool.add_index(b); tool.add_index(d); tool.add_index(c)
	tool.generate_normals()
	var mesh=tool.commit()
	var mat=ShaderMaterial.new()
	mat.shader=TERRAIN_SHADER
	mat.set_shader_parameter("patina",paint)
	mat.set_shader_parameter("cracks",cracks)
	mesh.surface_set_material(0,mat)
	var draw=MeshInstance3D.new()
	draw.mesh=mesh
	draw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(draw)

func _outpost_cabin(p):
	# Small lit mountain watch cabin on a distant slope for world depth.
	_block(p.x,p.y-2.5,p.z,6.8,6.0,5.6,STONE,false)
	_gable(p.x,p.y+3.5,p.z,7.4,6.0)
	_block(p.x-2.0,p.y+3.5,p.z-1.2,1.1,3.2,1.1,SHALE,false)
	for s in [-1,1]:
		_block(p.x+s*1.5,p.y+1.2,p.z-2.84,1.1,1.0,.08,"!ffba58",false)
		_block(p.x-3.44,p.y+1.2,p.z+s*1.2,.08,1.0,1.1,"!ffba58",false)

func _scenery():
	# Continuous 3D alpine terrain + castle rock foundations so the fortress grows naturally out of the mountain!
	_alpine_terrain()
	_block(0,-22,-19,71,16,92,SHALE,false)
	for s in [-1,1]:
		_block(43*s,-19,-4,14,23.91,20,SHALE,false)
		if s<0: _block(-43,-19,-19,14,23.91,10,SHALE,false)
		# Steep cliff outcrops & snow ledges hugging the castle perimeter walls.
		for j in 19:
			for north in [true,false]:
				var q=Vector3(j*4-36,-19,46*s-19) if north else Vector3(36*s,-19,j*5-65)
				if north and absf(q.x)<8: continue
				if not north and q.z>=(-24 if s<0 else -14) and q.z<=6: q.x=s*50
				var h=decor_rng.randf_range(14.1,18.9)
				pipe(q,q+U*h,decor_rng.randf_range(2.4,4.2),SHALE)
				pipe(q+U*h,q+U*(h+.33),2.76,ICE)
				var rock=Basis(U,decor_rng.randf_range(-.7,.7))*Basis(X,decor_rng.randf_range(-.32,.32))
				angled(q+U*6,Vector3(7,17,6),SHALE,rock)
				angled(q+U*6+rock.y*8.52,Vector3(7,.22,6),ICE,rock)

	# Power & telegraph pole line climbing the southern mountain pass road, across the gorge into the fortress!
	var pole_tops=[]
	for pz in [144.0,124.0,104.0,84.0,67.0]:
		var px=18.0*sin(maxf(0.0,pz-60.0)*.032)-6.8
		var py=_terrain_y(px,pz)
		var base=Vector3(px,py-.6,pz)
		var top=base+U*8.4
		pipe(base,top,.16,TIMBER)
		pipe(top-U*.45-X*1.35,top-U*.45+X*1.35,.08,TIMBER)
		pole_tops.append(top-U*.45)
	# Outpost perimeter relay poles outside the west wall (clear of PASSWACHE & Kar98k shelter) spanning across the gorge.
	for rpz in [59.5,46.5]:
		var rpy=minf(-2.5,_terrain_y(-15.1,rpz)-1.0)
		var p_out=Vector3(-15.1,rpy,rpz)
		var p_top=Vector3(-15.1,8.0,rpz)
		pipe(p_out,p_top,.15,TIMBER)
		pipe(p_top-U*.45-X*1.1,p_top-U*.45+X*1.1,.07,TIMBER)
		pole_tops.append(p_top-U*.45)
	pole_tops.append(Vector3(-12.0,9.4,27.0))
	for i in pole_tops.size()-1:
		var a=pole_tops[i]
		var b=pole_tops[i+1]
		var mid=(a+b)*.5-U*1.15
		for off in [-.95,.95]:
			pipe(a+X*off,mid+X*off,.028,IRON)
			pipe(mid+X*off,b+X*off,.028,IRON)

	# Surrounding watchtowers & lit alpine outpost cabin on nearby ridges so the world feels inhabited & cohesive.
	var wt_w=Vector3(-46.0,_terrain_y(-46.0,58.0)-1.8,58.0)
	turret(wt_w,2.2,13.5,false)
	var cab_e=Vector3(44.0,_terrain_y(44.0,66.0),66.0)
	_outpost_cabin(cab_e)
	for ridge_t in [Vector3(-68.0,0,-40.0),Vector3(68.0,0,-34.0),Vector3(-56.0,0,102.0)]:
		var ty=_terrain_y(ridge_t.x,ridge_t.z)-2.0
		turret(Vector3(ridge_t.x,ty,ridge_t.z),2.15,12.5,false)

	# Grounded alpine pine forest planted cleanly on exact _terrain_y(x,z) across ridges, gorge flanks & pass slopes!
	for i in 96:
		var ang=i*2.39996
		var rad=decor_rng.randf_range(46.0,148.0)
		var tx=cos(ang)*rad
		var tz=sin(ang)*rad+8.0
		# Keep playable fortress, bridge canyon vista, outpost, stream center & winding pass road clear of trees!
		if absf(tx)<43.0 and tz>-70.0 and tz<30.0: continue
		if absf(tx)<54.0 and tz>-27.0 and tz<9.0: continue
		if absf(tx)<27.0 and tz>24.0 and tz<65.0: continue
		var road_x=18.0*sin(maxf(0.0,tz-60.0)*.032)
		if tz>60.0 and absf(tx-road_x)<10.5: continue
		var gorge_z=36.0+9.0*sin(tx*.022)
		if absf(tz-gorge_z)<7.5: continue
		var ty=_terrain_y(tx,tz)
		pine(Vector3(tx,ty-.6,tz),decor_rng.randf_range(12.5,23.5))

	# Snowfall emitters across all major outdoor courtyards including drawbridge & bridge outpost.
	for sp in [Vector3(0,3,-19),Vector3(0,3,4),Vector3(0,3,22),Vector3(0,3,48),Vector3(24,8,-49),Vector3(-42,8,-8),Vector3(42,8,-4)]:
		snow(sp)

func draw_plan(hud,here):
	var lower=here in [12,13]
	for layer in [not lower,lower]:
		for s in surfaces:
			var below=minf(s.a,s.b)<0 and (lower or s.a==s.b)
			if below!=layer: continue
			var rect=Rect2(hud.projected(s.rect.position),s.rect.size*hud.map_scale)
			var mid_p=Vector3(s.rect.get_center().x,s.a,s.rect.get_center().y)
			var unlocked_zone=room(mid_p) in opened
			var col=Color("2e516e") if s.a==5 else Color("20374b")
			if not unlocked_zone and layer==lower: col=col.darkened(0.42)
			if below: col=Color("654635")
			if layer!=lower: col=Color("111c27")
			if s.a!=s.b and layer==lower: col=Color("ab7634") if unlocked_zone else Color("634824")
			hud.draw_rect(rect,col)
			hud.draw_rect(rect,Color("51667a"),false,1.)
			# Draw subtle directional chevron on active stairs showing which end climbs UP.
			if s.a!=s.b and layer==lower:
				var c=rect.get_center()
				var dy=-1.0 if s.a>s.b else 1.0
				var chev=PackedVector2Array([c+Vector2(-4.0,dy*2.5),c+Vector2(0.0,-dy*3.0),c+Vector2(4.0,dy*2.5)])
				hud.draw_polyline(chev,Color("fff0c8"),1.6,true)
	# Mark the new halls and passages while retaining the sector directory.
	var areas=[[ARENA,"Königssaal"],[Rect2(-29,-50,12,18),"Kaserne"],
		[Rect2(17,-63,18,29),"Lindenhof"],[Rect2(-50,-24,14,30),"Signalhof"],
		[Rect2(-14,45,28,16),"Brückenkopf"]]
	if lower: areas=[[Rect2(-10,-8,20,17),"Königsgräber"]]
	for entry in areas:
		var r=entry[0]
		var box=Rect2(hud.projected(r.position),r.size*hud.map_scale)
		hud.draw_rect(box,Color("7892a6"),false,1.3)
		var center_pt=box.get_center()
		hud.txt(center_pt.x,center_pt.y+4,entry[1],11,Color("ffdc91"),hud.mono,.5)
	if not lower:
		for side in [-1,1]:
			for z in [-57.5,-42.5]:
				var door=hud.projected(Vector2(side*16,z))
				hud.draw_line(door-Vector2(0,7),door+Vector2(0,7),Color("b1e2dd"),3.)
	# Draw key tactical station markers (Strom, Schmiede, Mystery Box) on matching floor.
	for st in stations:
		if st.kind not in ["power","bench","mystery"]: continue
		var st_low=st.p.y<-.7
		if st_low!=lower: continue
		var sp=hud.projected(Vector2(st.p.x,st.p.z))
		var scol=Color("ffd058") if st.kind=="power" else (Color("ff8642") if st.kind=="bench" else Color("68e4ff"))
		hud.draw_circle(sp,5.0,Color("081522"))
		hud.draw_circle(sp,3.2,scol)
	# Anti-overlap shift for sector number badges whenever the player marker sits nearby.
	var actor=hud.projected(Vector2(hud.game.body.position.x,hud.game.body.position.z))
	for i in SPOTS.size():
		if (i in [12,13])!=lower: continue
		var p=hud.projected(Vector2(SPOTS[i].x,SPOTS[i].z))
		var delta=actor-p
		if delta.length()<22.0:
			var push=Vector2(0,19.0 if delta.y<0 else -19.0)
			if absf(delta.x)>absf(delta.y): push=Vector2(19.0 if delta.x<0 else -19.0,0)
			p+=push
		hud.draw_circle(p,11,Color("081522"))
		hud.txt(p.x,p.y+4,"%02d"%(i+1),12,Color("ffcc67") if i==here else Color.WHITE,hud.mono,.5)
	if lower: return
	for st in gates.values(): hud.draw_circle(hud.projected(Vector2(st.p.x,st.p.z)),5,Color("cf6550"))

func _spires():
	for group_pair in [[cones,true],[cones_noshadow,false]]:
		var table=group_pair[0]
		var shadows=group_pair[1]
		for code in table:
			var tip=CylinderMesh.new()
			tip.top_radius=0
			tip.bottom_radius=1
			tip.height=1
			tip.radial_segments=18
			tip.rings=0
			tip.material=material(code)
			_instances(tip,table[code],shadows)
		table.clear()

func _instances(mesh,transforms,cast_shadow=true):
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=mesh
	batch.instance_count=transforms.size()
	for i in transforms.size(): batch.set_instance_transform(i,transforms[i])
	var draw=MultiMeshInstance3D.new()
	draw.multimesh=batch
	if not cast_shadow: draw.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(draw)

# Keep the nearest torches within the per-object light limit in Compatibility without exploding draw calls.
func _batch_stone():
	for code in [STONE,TRIM,TIMBER,TILE,SHALE,PAVE]:
		if not batches.has(code): continue
		var mesh=BoxMesh.new()
		mesh.material=material(code)
		var groups={}
		for xf in batches[code]:
			var key=Vector3i((xf.origin/Vector3(24,12,24)).floor())
			if not groups.has(key): groups[key]=[]
			groups[key].append(xf)
		for list in groups.values(): _instances(mesh,list)
		batches.erase(code)
