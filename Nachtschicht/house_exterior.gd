extends RefCounted

# Render-only details in either house frame. The wall panels in town.gd own
# all collision and navigation. X runs from street to yard, Z along the gable.
const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const Detail = preload("res://kitchen_detail.gd")
const IVORY = "eee3cb"
const LINER = "c9bc9e"
const SEAL = "253c3c"
const ZINC = "647875"
const HALF = 7.1495 # Outer face of the 299 mm long walls, relative to z=5.
const EAVE = 6.9
const SLOPE = .19
const RIDGE = EAVE + HALF*SLOPE
const EDGE = 8.04

var side: int
var accent: String
var trim: String

func _init(s: int):
	side = s
	accent = "195852" if s<0 else "803929"
	trim = "27756b" if s<0 else "ae542a"

func mount(town, m, key, pos, rotation=Basis.IDENTITY, variant_c=true):
	var node = m.attach(town,key)
	if variant_c:
		node.material_override = C.exterior_material()
	node.transform = Transform3D(town.frame(side)*rotation,town.frame(side)*pos)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return node

# Origin is the centre of the clear opening on the outer face, +Z outward.
# Horizontal rails span both jambs. Glass and glazing bars are omitted at exits.
func window(town, pos: Vector3, rot: Basis, width: float, height: float, depth=0.0):
	var key = "House window %s %s %s %s" % [accent,width,height,depth]
	var m = H.new()
	var a = width*.5
	var b = height*.5
	if depth == 0.0:
		town.block(town.frame(side)*(pos+rot.z*.011),Vector3(width,height,.022),town.PANE,town.frame(side)*rot)
	if not H.cache.has(key):
		for k in [-1,1]:
			# Narrow weather seal, painted casing and raised inside bead.
			m.box(Vector3(k*(a+.06),0,.009),Vector3(.12,height,.018),accent,C.LACQUER)
			m.box(Vector3(k*(a+.052),0,.052),Vector3(.104,height,.068),IVORY,C.LACQUER,0.,H.FRONT,.008)
			m.box(Vector3(k*(a+.017),0,.095),Vector3(.034,height,.018),LINER,C.LACQUER,0.,H.FRONT,.004)
			m.box(Vector3(0,k*(b+.06),.009),Vector3(width+.24,.12,.018),accent,C.LACQUER)
			m.box(Vector3(0,k*(b+.052),.056),Vector3(width+.208,.104,.076),IVORY,C.LACQUER,0.,H.FRONT,.008)
			if depth > 0.0:
				m.box(Vector3(k*(a-.011),0,-depth*.5),Vector3(.022,height-.044,depth),LINER,C.LACQUER)
				m.box(Vector3(0,k*(b-.011),-depth*.5),Vector3(width,.022,depth),IVORY,C.LACQUER)
			else:
				m.box(Vector3(k*(a-.016),0,.038),Vector3(.032,height,.032),SEAL,H.RUBBER)
				m.box(Vector3(0,k*(b-.016),.038),Vector3(width-.064,.032,.032),SEAL,H.RUBBER)
		# Folded head flashing, projecting sill and recessed drip line.
		m.box(Vector3(0,b+.134,.076),Vector3(width+.286,.028,.152),ZINC,H.STEEL,0.,H.FRONT,.005)
		m.box(Vector3(0,-b-.072,.144),Vector3(width+.31,.064,.10),IVORY,C.LACQUER,0.,H.FRONT,.009)
		m.box(Vector3(0,-b-.115,.144),Vector3(width+.21,.022,.074),accent,C.LACQUER)
		if depth == 0.0:
			var rail = height*.172
			m.box(Vector3(0,rail,.061),Vector3(width-.064,.054,.078),IVORY,C.LACQUER,0.,H.FRONT,.006)
			for k in [-1,1]:
				for span in [[-b+.032,rail-.027],[rail+.027,b-.032]]:
					m.box(Vector3(k*width*.225,(span[0]+span[1])*.5,.054),Vector3(.048,span[1]-span[0],.064),LINER,C.LACQUER,0.,H.FRONT,.005)
		Detail.smooth(m)
	mount(town,m,key,pos,rot)

func shutters(town):
	var key = "House louvres "+accent
	var m = H.new()
	if not H.cache.has(key):
		m.box(Vector3(0,0,.017),Vector3(.51,1.94,.034),accent,C.LACQUER)
		for k in [-1,1]:
			m.box(Vector3(k*.228,0,.061),Vector3(.054,1.94,.054),trim,C.LACQUER,0.,H.FRONT,.005)
			m.box(Vector3(0,k*.927,.061),Vector3(.402,.086,.054),trim,C.LACQUER,0.,H.FRONT,.005)
		for j in 14:
			m.box(Vector3(0,(j-6.5)*.124,.068),Vector3(.402,.098,.022),"78533e",C.VENEER,0.,Basis(Vector3.RIGHT,-.41),.004)
		Detail.smooth(m)
	for z in [-1.36,4.46,5.69,11.31]:
		mount(town,m,key,Vector3(17.84,5.16,z),Basis(Vector3.UP,-PI*.5))

# Sweep a convex Z/Y section between two vertical cuts. Both roof halves
# meet at the same vertical ridge plane instead of crossing rotated boxes.
func prism(m, x0, x1, section, tiles=null):
	var front = PackedVector3Array()
	var back = PackedVector3Array()
	for p in section:
		front.append(Vector3(x1,p.y,5.+p.x))
		back.append(Vector3(x0,p.y,5.+p.x))
	# Only the exposed top gets shingles. The lower face is the soffit.
	for i in section.size():
		var j = (i+1)%section.size()
		if section[i].x == 0. and section[j].x == 0.: continue # shared ridge
		var surface = tiles if tiles != null and i == 2 else m
		surface.quad(front[i],front[j],back[j],back[i])
	m.face(front,Vector3.RIGHT)
	back.reverse()
	m.face(back,Vector3.LEFT)

func slope_strip(m, x0, x1, reach, low, high, tiles=null):
	for k in [-1,1]:
		var a = minf(0.,k*reach)
		var b = maxf(0.,k*reach)
		var ya = RIDGE-absf(a)*SLOPE
		var yb = RIDGE-absf(b)*SLOPE
		prism(m,x0,x1,[Vector2(b,yb+low),Vector2(a,ya+low),Vector2(a,ya+high),Vector2(b,yb+high)],tiles)

func roof(town, wall):
	var gables = H.new()
	var tiles = H.new()
	var edge = H.new()
	if not H.cache.has("House roof edge "+accent):
		for x in [18.,38.]:
			prism(gables,x-.16,x+.16,[Vector2(HALF,EAVE),Vector2(-HALF,EAVE),Vector2(0,RIDGE)])
		edge.ink("c8bda7",C.LACQUER)
		slope_strip(edge,17.22,38.78,EDGE,0.,.17,tiles)
		edge.ink("384647",H.PAINT)
		slope_strip(edge,17.10,38.90,.17,.17,.207)
		# Thin verge moulding against the gable, following the pitch.
		for f in [-1,1]:
			var start = 28.+f*10.16
			edge.ink(LINER,C.LACQUER)
			slope_strip(edge,minf(start,start+.045*f),maxf(start,start+.045*f),HALF-.193,-.065,0.)
			var x = 28.+f*10.78
			var outside = x+f*.12
			var lo = minf(x,outside)
			var hi = maxf(x,outside)
			edge.ink(IVORY,C.LACQUER)
			slope_strip(edge,lo,hi,EDGE,-.13,.124)
			edge.ink(ZINC,H.STEEL)
			slope_strip(edge,lo,hi,EDGE,.124,.17)
			edge.ink(accent,C.LACQUER)
			slope_strip(edge,minf(outside,outside+f*.024),maxf(outside,outside+f*.024),EDGE,-.102,-.062)
		# Flashing protects the cut edges of the roof tiles above the gutters.
		var lip = RIDGE-EDGE*SLOPE
		for k in [-1,1]:
			edge.box(Vector3(28.,lip+.073,5.+k*(EDGE+.012)),Vector3(21.8,.146,.024),ZINC,H.STEEL)
			edge.box(Vector3(28.,lip-.082,5.+k*(EDGE-.065)),Vector3(21.56,.164,.13),IVORY,C.LACQUER)
			edge.box(Vector3(28.,lip-.097,5.+k*(EDGE+.077)),Vector3(21.80,.134,.154),ZINC,H.STEEL,.012,H.FRONT,.009,1)
			edge.box(Vector3(28.,lip-.046,5.+k*(EDGE+.169)),Vector3(21.8,.032,.03),LINER,C.LACQUER)
		Detail.smooth(edge)
	mount(town,gables,"House gables",Vector3.ZERO,Basis.IDENTITY,false).material_override = town.material(wall)
	mount(town,tiles,"House tiles",Vector3.ZERO,Basis.IDENTITY,false).material_override = town.material(town.ROOF)
	mount(town,edge,"House roof edge "+accent,Vector3.ZERO)

func corners(town):
	var m = H.new()
	var key = "House corner trim "+accent
	if not H.cache.has(key):
		for f in [-1,1]:
			var x = 28.+f*10.16
			for k in [-1,1]:
				var z = 5.+k*HALF
				# L-shaped return. Side leg meets the back of the end board.
				m.box(Vector3(x+f*.027,3.444,z-k*.0695),Vector3(.247,6.888,.054),IVORY,C.LACQUER,0.,H.SIDE,.005)
				m.box(Vector3(x-f*.094,3.444,z+k*.027),Vector3(.188,6.888,.054),IVORY,C.LACQUER,0.,H.FRONT,.005)
				m.box(Vector3(x+f*.059,3.44,z-k*.159),Vector3(.01,6.88,.018),LINER,C.LACQUER)
				# Offset the pipe past the belt course and connect it to the gutter.
				var foot = Vector3(x-f*.51,.25,z+k*.23)
				var elbow = Vector3(foot.x,6.22,foot.z)
				m.rod(foot,elbow,.048,ZINC,H.STEEL,10)
				m.rod(elbow,Vector3(foot.x,6.582,5.+k*(EDGE+.077)),.048,ZINC,H.STEEL,10)
				m.rod(foot,foot+Vector3(0,-.12,k*.22),.048,ZINC,H.STEEL,10)
				for h in [.69,3.88,6.04]:
					m.box(Vector3(foot.x,h,z+k*.091),Vector3(.068,.045,.182),ZINC,H.STEEL)
					m.rod(Vector3(foot.x,h-.023,foot.z),Vector3(foot.x,h+.023,foot.z),.056,LINER,C.LACQUER,10)
			# Main belt stops at the corner boards and above the porch canopy.
			var end_len = 2.*(HALF-.193)
			m.box(Vector3(x+f*.045,3.337,5.),Vector3(end_len,.166,.09),IVORY,C.LACQUER,0.,H.SIDE,.008)
			m.box(Vector3(x+f*.019,3.227,5.),Vector3(.038,.054,end_len),accent,C.LACQUER)
			m.box(Vector3(x+f*.061,3.435,5.),Vector3(.122,.03,end_len),ZINC,H.STEEL)
			m.box(Vector3(x+f*.021,1.6,5.),Vector3(.042,3.2,.086),LINER,C.LACQUER)
			# Narrow return around the open upper landing, outside the jump path.
			if f>0:
				m.box(Vector3(x+.034,4.765,8.0),Vector3(.068,2.63,.105),IVORY,C.LACQUER,0.,H.FRONT,.006)
				m.box(Vector3(x+.034,6.136,9.952),Vector3(.068,.112,4.009),IVORY,C.LACQUER,0.,H.FRONT,.006)
		for k in [-1,1]:
			var z = 5.+k*HALF
			m.box(Vector3(28.,3.337,z+k*.045),Vector3(19.944,.166,.09),IVORY,C.LACQUER,0.,H.FRONT,.008)
			m.box(Vector3(28.,3.227,z+k*.019),Vector3(19.944,.054,.038),accent,C.LACQUER)
			m.box(Vector3(28.,3.435,z+k*.061),Vector3(19.944,.03,.122),ZINC,H.STEEL)
		Detail.smooth(m)
	mount(town,m,key,Vector3.ZERO)

func install(town,wall):
	# Close the return at the open stair landing, behind the end of the side wall.
	town.part(side,38.,3.04,12.,.32,6.08,.299,wall)
	for f in [-1,1]:
		window(town,Vector3(28.+f*10.16,5.16,1.55),Basis(Vector3.UP,f*PI*.5),4.6,1.69)
	window(town,Vector3(17.84,5.125,8.5),Basis(Vector3.UP,-PI*.5),4.53,2.47,.32)
	# The weapon rack reaches z=7.57, including its brass fittings.
	window(town,Vector3(17.84,1.71,9.40),Basis(Vector3.UP,-PI*.5),2.86,1.62)
	for x in [22.,28.,34.]:
		window(town,Vector3(x,5.125,5.+HALF),Basis.IDENTITY,3.5,2.47,.299)
		window(town,Vector3(x,1.73,5.+HALF),Basis.IDENTITY,3.5,1.53)
		window(town,Vector3(x,5.25,5.-HALF),Basis(Vector3.UP,PI),3.5,1.53)
	shutters(town)
	corners(town)
	roof(town,wall)
	foundation(town)

# A low rendered foundation with a narrow metal drip cap. End strips stop at
# the door casings, built-in planters and landing. Long strips stop at the garage.
func foundation(town):
	var key = "House foundation"
	var m = H.new()
	if not H.cache.has(key):
		for f in [-1,1]:
			var x = 28.+f*10.16
			var ends = [[-1.9565,-.58]]
			if f<0:
				ends.append_array([[2.62,2.94],[4.68,4.957],[5.043,9.61],[11.35,11.9565]])
			else:
				ends.append_array([[2.62,4.957],[5.043,8.]])
			for span in ends:
				plinth(m,Vector3(x,0,(span[0]+span[1])*.5),Basis(Vector3.UP,f*PI*.5),span[1]-span[0])
		for span in [[18.028,21.845],[34.155,37.972]]:
			plinth(m,Vector3((span[0]+span[1])*.5,0,5.-HALF),Basis(Vector3.UP,PI),span[1]-span[0])
		plinth(m,Vector3(28.,0,5.+HALF),Basis.IDENTITY,19.944)
		Detail.smooth(m)
	mount(town,m,key,Vector3.ZERO)

func plinth(m,p,b,length):
	m.box(p+Vector3.UP*.135+b.z*.028,Vector3(length,.27,.056),"978c79",C.CONCRETE,0.,b,.005)
	m.box(p+Vector3.UP*.283+b.z*.024,Vector3(length,.026,.048),SEAL,H.RUBBER,0.,b)
	m.box(p+Vector3.UP*.317+b.z*.039,Vector3(length,.042,.078),LINER,C.LACQUER,0.,b,.007)
	var bays = int(floor(length / 2.45))
	for j in range(1, bays):
		var u = (float(j) / float(bays) - .5) * length
		m.box(p+b.x*u+Vector3.UP*.135+b.z*.057,Vector3(.012,.25,.006),SEAL,C.CONCRETE,0.,b)
