extends RefCounted

# Render-only Variant C architectural exteriors for garages, firehouse and yard sheds.
# All collision bodies, gates and navigation paths remain owned by town.gd.
const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const Detail = preload("res://kitchen_detail.gd")
const Objects = preload("res://building_objects.gd")
const X = Vector3.RIGHT
const U = Vector3.UP
const Z = Vector3.BACK
const I = Basis.IDENTITY
const IVORY = "eee3cb"
const LINER = "c9bc9e"
const SEAL = "253c3c"
const ZINC = "647875"
const IRON = "2b353b"
const BRASS = "db9e4c"
const CONCRETE = "978c79"
const OXIDE = "8f3528"

static func add_object(m, origin: Vector3, rot: Basis, xyz: Array, faces: Array, tint: String, finish: int):
	m.ink(tint, finish)
	for i in range(0, faces.size(), 3):
		var pts = PackedVector3Array()
		for j in 3:
			var n = faces[i + j] * 3
			pts.append(origin + rot * Vector3(xyz[n], xyz[n + 1], xyz[n + 2]))
		var normal = (pts[2] - pts[0]).cross(pts[1] - pts[0]).normalized()
		for pt in pts:
			m.indices.append(m.verts.size())
			m.vertex(pt, normal)

static func mount(town, m, key: String, pos: Vector3, rot: Basis = I):
	var node = m.attach(town, key)
	node.material_override = C.exterior_material()
	node.transform = Transform3D(rot, pos)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return node

static func plinth(m, p: Vector3, b: Basis, length: float):
	if length <= .05:
		return
	m.box(p + U * .135 + b.z * .028, Vector3(length, .27, .056), CONCRETE, C.CONCRETE, 0., b, .005)
	m.box(p + U * .283 + b.z * .024, Vector3(length, .026, .048), SEAL, H.RUBBER, 0., b)
	m.box(p + U * .317 + b.z * .039, Vector3(length, .042, .078), LINER, C.LACQUER, 0., b, .007)
	var bays = int(floor(length / 2.45))
	for j in range(1, bays):
		var u = (float(j) / float(bays) - .5) * length
		m.box(p + b.x * u + U * .135 + b.z * .057, Vector3(.012, .25, .006), SEAL, C.CONCRETE, 0., b)

static func sconce(m, pos: Vector3, rot: Basis, hood_tint: String = IRON):
	# Wall escutcheon, bracket arm, Blender-sculpted coach hood and warm frosted globe.
	m.box(pos + rot * Vector3(0., .04, .016), Vector3(.13, .22, .032), hood_tint, C.LACQUER, .018, rot, .005)
	m.box(pos + rot * Vector3(0., .105, .085), Vector3(.036, .032, .14), IRON, H.STEEL, 0., rot, .004)
	add_object(m, pos, rot, Objects.SCONCE_HOOD_XYZ, Objects.SCONCE_HOOD_TRIS, hood_tint, H.ENAMEL)
	add_object(m, pos, rot, Objects.SCONCE_GLOBE_XYZ, Objects.SCONCE_GLOBE_TRIS, "ffd994", H.LIGHT)
	m.cyl(pos + rot * Vector3(0., -.132, .165), .024, .026, BRASS, H.BRASS, rot * H.VERTICAL, 10)

static func gooseneck(m, pos: Vector3, rot: Basis, shade_tint: String = "225849"):
	add_object(m, pos, rot, Objects.GOOSENECK_ARM_XYZ, Objects.GOOSENECK_ARM_TRIS, IRON, H.STEEL)
	add_object(m, pos, rot, Objects.GOOSENECK_SHADE_XYZ, Objects.GOOSENECK_SHADE_TRIS, shade_tint, H.ENAMEL)
	add_object(m, pos, rot, Objects.GOOSENECK_BULB_XYZ, Objects.GOOSENECK_BULB_TRIS, "ffe5a8", H.LIGHT)

static func corner_board(m, x: float, z: float, sx: float, sz: float, y0: float, y1: float):
	var h = y1 - y0
	var yc = (y0 + y1) * .5
	m.box(Vector3(x + sx * .027, yc, z - sz * .078), Vector3(.054, h, .195), IVORY, C.LACQUER, 0., I, .005)
	m.box(Vector3(x - sx * .078, yc, z + sz * .027), Vector3(.195, h, .054), IVORY, C.LACQUER, 0., I, .005)

static func downspout(m, foot: Vector3, eave_y: float, wall_dir: Vector3, gutter_off: Vector3):
	var elbow = Vector3(foot.x, eave_y - .34, foot.z)
	m.rod(foot, elbow, .044, ZINC, H.STEEL, 10)
	m.rod(elbow, Vector3(foot.x, eave_y, foot.z) + gutter_off, .044, ZINC, H.STEEL, 10)
	m.rod(foot, foot + Vector3(0., -.11, 0.) + wall_dir * .20, .044, ZINC, H.STEEL, 10)
	for h in [.68, eave_y * .52, eave_y - .46]:
		if h <= .45 or h >= eave_y - .36:
			continue
		var brace = Vector3(foot.x, h, foot.z) - wall_dir * .085
		var sz = Vector3(.17, .042, .062) if absf(wall_dir.x) > .5 else Vector3(.062, .042, .17)
		m.box(brace, sz, ZINC, H.STEEL)
		m.rod(Vector3(foot.x, h - .022, foot.z), Vector3(foot.x, h + .022, foot.z), .052, LINER, C.LACQUER, 10)

# Attached single-car garage in local house coordinates (x: 22..34, z: -12..-2, y: 0..3.62).
static func install_garage(town, side: int):
	var accent = "195852" if side < 0 else "803929"
	var key = "Garage exterior " + accent
	var m = H.new()
	if not H.cache.has(key):
		var x0 = 21.845
		var x1 = 34.155
		var z0 = -12.155
		var z1 = -2.155
		# L-shaped corner trim on outer front/rear corners + clean vertical house-junction trim.
		corner_board(m, x0, z0, -1., -1., .338, 3.555)
		corner_board(m, x1, z0, 1., -1., .338, 3.555)
		for cx in [x0, x1]:
			var sx = -1. if cx < 28. else 1.
			m.box(Vector3(cx + sx * .026, 1.769, z1 - .046), Vector3(.052, 2.862, .092), LINER, C.LACQUER, 0., I, .004)
		# Concrete plinth with rubber seal & drip cap (stops cleanly at shutter & rear door).
		plinth(m, Vector3(x0, 0., -10.72), Basis(U, -PI * .5), 2.86)
		plinth(m, Vector3(x0, 0., -3.43), Basis(U, -PI * .5), 2.55)
		plinth(m, Vector3(28., 0., z0), Basis(U, PI), 12.31)
		plinth(m, Vector3(x1, 0., -11.56), Basis(U, PI * .5), 1.18)
		plinth(m, Vector3(x1, 0., -5.29), Basis(U, PI * .5), 6.27)
		# Wraparound eave fascia, accent bead, zinc flashing & continuous soffit hiding raw roof edge.
		# Roof slab spans x=[21.38, 34.62], z=[-12.405, -1.595], y=[3.56, 3.80].
		var rx0 = 21.36
		var rx1 = 34.64
		var rz0 = -12.42
		var span_z = z1 - rz0
		var mid_z = (z1 + rz0) * .5
		var span_x = rx1 - rx0
		for fx in [[rx0, -1.], [rx1, 1.]]:
			var x = fx[0]
			var s = fx[1]
			m.box(Vector3(x + s * .036, 3.61, mid_z), Vector3(.072, .29, span_z + .04), IVORY, C.LACQUER, 0., I, .007)
			m.box(Vector3(x + s * .078, 3.525, mid_z), Vector3(.022, .054, span_z + .04), accent, C.LACQUER, 0., I, .003)
			m.box(Vector3(x + s * .044, 3.78, mid_z), Vector3(.092, .058, span_z + .06), ZINC, H.STEEL, 0., I, .004)
			# Soffit underside closing gap between fascia and siding wall.
			var soffit_x = (x + (x0 if s < 0. else x1)) * .5
			var soffit_w = absf(x - (x0 if s < 0. else x1)) + .04
			m.box(Vector3(soffit_x, 3.545, mid_z), Vector3(soffit_w, .036, span_z), LINER, C.LACQUER)
		# Outer side fascia, soffit, gutter and rear downspout.
		m.box(Vector3(28., 3.61, rz0 - .036), Vector3(span_x + .12, .29, .072), IVORY, C.LACQUER, 0., I, .007)
		m.box(Vector3(28., 3.525, rz0 - .078), Vector3(span_x + .12, .054, .022), accent, C.LACQUER, 0., I, .003)
		m.box(Vector3(28., 3.78, rz0 - .044), Vector3(span_x + .14, .058, .092), ZINC, H.STEEL, 0., I, .004)
		m.box(Vector3(28., 3.545, (rz0 + z0) * .5), Vector3(span_x, .036, absf(rz0 - z0) + .04), LINER, C.LACQUER)
		m.box(Vector3(28., 3.52, rz0 - .12), Vector3(span_x + .16, .11, .12), ZINC, H.STEEL, .01, I, .007, 1)
		m.box(Vector3(28., 3.56, rz0 - .19), Vector3(span_x + .16, .026, .024), LINER, C.LACQUER)
		downspout(m, Vector3(33.72, .24, z0 - .19), 3.49, -Z, Vector3(0., 0., -.19))
		# Front roller-shutter casing, weather-seal, steel threshold & head flashing (opening z=[-9.2, -4.8], y=0..2.94).
		for k in [-1, 1]:
			var jz = -7.0 + k * 2.25
			m.box(Vector3(22.0, 1.50, jz), Vector3(.40, 3.00, .14), IVORY, C.LACQUER, 0., I, .007)
			m.box(Vector3(21.795, 1.50, jz - k * .04), Vector3(.055, 3.00, .032), SEAL, H.RUBBER)
		m.box(Vector3(21.78, 2.97, -7.0), Vector3(.09, .12, 4.68), IVORY, C.LACQUER, 0., I, .007)
		m.box(Vector3(21.765, 3.045, -7.0), Vector3(.12, .030, 4.76), ZINC, H.STEEL, 0., I, .004)
		m.box(Vector3(22.0, .014, -7.0), Vector3(.36, .028, 4.44), ZINC, H.STEEL)
		# Rear backyard service door casing (x=34.0, z=-9.7, width=2.42, height=2.72).
		for k in [-1, 1]:
			m.box(Vector3(34.0, 1.38, -9.7 + k * 1.22), Vector3(.38, 2.76, .11), IVORY, C.LACQUER, 0., I, .006)
		m.box(Vector3(34.0, 2.78, -9.7), Vector3(.40, .13, 2.58), IVORY, C.LACQUER, 0., I, .006)
		m.box(Vector3(x1 + .055, 2.865, -9.7), Vector3(.11, .028, 2.66), ZINC, H.STEEL, 0., I, .004)
		m.box(Vector3(34.0, .014, -9.7), Vector3(.36, .028, 2.40), ZINC, H.STEEL)
		# Interior house-to-garage connecting doorway surround (x=29.0, z=-2.0, width=2.28, height=2.72).
		for k in [-1, 1]:
			m.box(Vector3(29.0 + k * 1.13, 1.37, -2.0), Vector3(.11, 2.74, .37), IVORY, C.LACQUER, 0., I, .006)
		m.box(Vector3(29.0, 2.76, -2.0), Vector3(2.38, .13, .38), IVORY, C.LACQUER, 0., I, .006)
		m.box(Vector3(29.0, .014, -2.0), Vector3(2.26, .028, .36), ZINC, H.STEEL)
		# Blender-sculpted 1950s exterior coach sconces flanking the garage shutter + rear service door.
		for gz in [-9.54, -4.46]:
			sconce(m, Vector3(x0, 2.48, gz), Basis(U, -PI * .5), IRON)
		sconce(m, Vector3(x1, 2.48, -8.12), Basis(U, PI * .5), IRON)
		Detail.smooth(m)
	mount(town, m, key, Vector3.ZERO, town.frame(side))

# Firehouse architectural exterior in world coordinates (x: -8.69..8.69, z: -25.89..-15.835, y: 0..4.58).
static func install_firehouse(town):
	var key = "Firehouse exterior"
	var m = H.new()
	if not H.cache.has(key):
		var xw = 8.69
		var zf = -15.835
		var zr = -25.89
		var rx = 9.39
		var rzf = -15.33
		var rzr = -26.67
		# 1) Full-height ivory L-shaped corner trim boards on all 4 corners.
		for sx in [-1., 1.]:
			corner_board(m, sx * xw, zf, sx, 1., .338, 4.49)
			corner_board(m, sx * xw, zr, sx, -1., .338, 4.49)
		# 2) Concrete foundation plinth + rubber seal + drip cap around sides, rear & front flanks.
		for sx in [-1., 1.]:
			plinth(m, Vector3(sx * xw, 0., -20.86), Basis(U, sx * PI * .5), 10.06)
			plinth(m, Vector3(sx * 8.42, 0., zf), I, .55)
		plinth(m, Vector3(0., 0., zr), Basis(U, PI), 17.38)
		# 3) Side-wall architectural rhythm: mid-height belt moulding, vertical pilasters & high clerestory steel windows.
		for sx in [-1., 1.]:
			var face = Basis(U, sx * PI * .5)
			m.box(Vector3(sx * (xw + .035), 3.16, -20.86), Vector3(.07, .12, 9.74), IVORY, C.LACQUER, 0., I, .006)
			m.box(Vector3(sx * (xw + .046), 3.235, -20.86), Vector3(.092, .026, 9.74), ZINC, H.STEEL, 0., I, .003)
			for pz in [-19.2, -22.52]:
				m.box(Vector3(sx * (xw + .028), 1.75, pz), Vector3(.056, 2.76, .16), IVORY, C.LACQUER, 0., I, .005)
				m.box(Vector3(sx * (xw + .028), 3.85, pz), Vector3(.056, 1.24, .16), IVORY, C.LACQUER, 0., I, .005)
			for wz in [-17.54, -20.86, -24.18]:
				var wp = Vector3(sx * xw, 3.80, wz)
				# Recessed steel-sash clerestory window (above interior lockers & alarm board).
				m.box(wp + face.z * .018, Vector3(2.14, .68, .036), "273b46", H.GLASS, 0., face)
				for k in [-1, 1]:
					m.box(wp + face.x * (k * 1.10) + face.z * .042, Vector3(.09, .78, .072), IVORY, C.LACQUER, 0., face, .006)
					m.box(wp + U * (k * .37) + face.z * .046, Vector3(2.29, .082, .080), IVORY, C.LACQUER, 0., face, .006)
				m.box(wp + U * .426 + face.z * .058, Vector3(2.36, .026, .108), ZINC, H.STEEL, 0., face, .004)
				m.box(wp - U * .424 + face.z * .076, Vector3(2.38, .050, .12), IVORY, C.LACQUER, 0., face, .006)
				for mi in [-.54, 0., .54]:
					m.box(wp + face.x * mi + face.z * .040, Vector3(.036, .68, .044), LINER, C.LACQUER, 0., face, .003)
				m.box(wp + face.z * .040, Vector3(2.14, .034, .044), LINER, C.LACQUER, 0., face, .003)
		# 4) Wraparound 4-sided cornice, fascia, soffit underside, raised front parapet, coping, gutters & downspouts.
		var w_roof = rx * 2.0
		var d_roof = rzf - rzr
		var mid_z = (rzf + rzr) * .5
		# Front cornice + raised central fire-station parapet + zinc coping.
		m.box(Vector3(0., 4.60, rzf + .04), Vector3(w_roof + .12, .32, .09), IVORY, C.LACQUER, 0., I, .008)
		m.box(Vector3(0., 4.50, rzf + .092), Vector3(w_roof + .12, .062, .024), OXIDE, C.LACQUER, 0., I, .004)
		m.box(Vector3(0., 4.78, rzf + .046), Vector3(w_roof + .16, .054, .11), ZINC, H.STEEL, 0., I, .004)
		m.box(Vector3(0., 4.81, -15.62), Vector3(17.52, .22, .56), IVORY, C.LACQUER, 0., I, .008)
		m.box(Vector3(0., 4.935, -15.62), Vector3(17.64, .042, .62), ZINC, H.STEEL, 0., I, .005)
		m.box(Vector3(0., 4.48, (rzf + zf) * .5), Vector3(w_roof, .04, absf(rzf - zf) + .06), LINER, C.LACQUER)
		# Rear fascia + soffit.
		m.box(Vector3(0., 4.60, rzr - .04), Vector3(w_roof + .12, .32, .09), IVORY, C.LACQUER, 0., I, .008)
		m.box(Vector3(0., 4.78, rzr - .046), Vector3(w_roof + .16, .054, .11), ZINC, H.STEEL, 0., I, .004)
		m.box(Vector3(0., 4.48, (rzr + zr) * .5), Vector3(w_roof, .04, absf(rzr - zr) + .06), LINER, C.LACQUER)
		# Left & right side fascia, soffit, gutters & corner downspouts.
		for sx in [-1., 1.]:
			m.box(Vector3(sx * (rx + .04), 4.60, mid_z), Vector3(.09, .32, d_roof + .12), IVORY, C.LACQUER, 0., I, .008)
			m.box(Vector3(sx * (rx + .092), 4.50, mid_z), Vector3(.024, .062, d_roof + .12), OXIDE, C.LACQUER, 0., I, .004)
			m.box(Vector3(sx * (rx + .046), 4.78, mid_z), Vector3(.11, .054, d_roof + .16), ZINC, H.STEEL, 0., I, .004)
			m.box(Vector3(sx * ((rx + xw) * .5), 4.48, mid_z), Vector3(absf(rx - xw) + .06, .04, d_roof), LINER, C.LACQUER)
			m.box(Vector3(sx * (rx + .14), 4.50, mid_z), Vector3(.13, .12, d_roof + .18), ZINC, H.STEEL, .01, I, .008, 1)
			m.box(Vector3(sx * (rx + .215), 4.545, mid_z), Vector3(.026, .028, d_roof + .18), LINER, C.LACQUER)
			for dz in [-16.18, -25.54]:
				downspout(m, Vector3(sx * (xw + .19), .24, dz), 4.48, Vector3(sx, 0., 0.), Vector3(sx * .65, 0., 0.))
		# 5) Front bay pilasters & central roller-shutter casing (replaces raw CREAM blocks in town.gd).
		for k in [-1, 1]:
			for j in [-1, 1]:
				var px = k * 5.35 + j * 2.81
				m.box(Vector3(px, .18, zf + .11), Vector3(.24, .36, .22), CONCRETE, C.CONCRETE, 0., I, .006)
				m.box(Vector3(px, 2.38, zf + .10), Vector3(.186, 4.04, .186), IVORY, C.LACQUER, 0., I, .008)
				m.box(Vector3(px, 4.41, zf + .115), Vector3(.23, .11, .22), LINER, C.LACQUER, 0., I, .006)
		# Central shutter bay jambs, header, zinc flashing & threshold (x=[-2.22, 2.22], y=0..3.04).
		for k in [-1, 1]:
			m.box(Vector3(k * 2.24, 1.52, zf + .06), Vector3(.12, 3.04, .16), IVORY, C.LACQUER, 0., I, .006)
			m.box(Vector3(k * 2.18, 1.52, zf + .095), Vector3(.032, 3.04, .05), SEAL, H.RUBBER)
		m.box(Vector3(0., 3.07, zf + .075), Vector3(4.64, .13, .18), IVORY, C.LACQUER, 0., I, .007)
		m.box(Vector3(0., 3.155, zf + .095), Vector3(4.74, .032, .22), ZINC, H.STEEL, 0., I, .004)
		m.box(Vector3(0., .014, -16.0), Vector3(4.42, .028, .36), ZINC, H.STEEL)
		# 6) Blender-sculpted 1950s firehouse hardware: twin gooseneck barn lamps over Engine 1 & 2
		#    (keeping the central roof rotary beacon unobstructed), brass gong bell & pilaster sconces.
		for gx in [-5.35, 5.35]:
			gooseneck(m, Vector3(gx, 4.66, rzf + .085), I, "1e5648")
		for k in [-1, 1]:
			sconce(m, Vector3(k * 2.54, 2.74, zf + .193), I, OXIDE)
		add_object(m, Vector3(-2.54, 3.48, zf + .193), I, Objects.BELL_MOUNT_XYZ, Objects.BELL_MOUNT_TRIS, IRON, H.STEEL)
		add_object(m, Vector3(-2.54, 3.48, zf + .193), I, Objects.BELL_DOME_XYZ, Objects.BELL_DOME_TRIS, BRASS, H.BRASS)
		add_object(m, Vector3(0., 4.956, -15.62), I, Objects.BEACON_BASE_XYZ, Objects.BEACON_BASE_TRIS, "ced7da", H.CHROME)
		add_object(m, Vector3(0., 4.956, -15.62), I, Objects.BEACON_DOME_XYZ, Objects.BEACON_DOME_TRIS, "ff3524", H.LIGHT)
		Detail.smooth(m)
	mount(town, m, key, Vector3.ZERO)

# Render-only trim for the garden shed and shelter in the local house frame.
static func install_shed(town, side: int):
	var accent = "195852" if side < 0 else "803929"
	var key = "Yard shed exterior " + accent
	var m = H.new()
	if not H.cache.has(key):
		var v = float(-side) * 9.3
		# Shed walls: x=[52.29, 58.125], z=[v-3.57, v+3.57], y=[0, 3.32]. Roof: x=[51.835, 58.665], z=[v-3.915, v+3.915], y=[3.30, 3.54].
		var x0 = 52.29
		var x1 = 58.125
		var z0 = v - 3.57
		var z1 = v + 3.57
		for cx in [[x0, -1.], [x1, 1.]]:
			for cz in [[z0, -1.], [z1, 1.]]:
				corner_board(m, cx[0], cz[0], cx[1], cz[1], .338, 3.31)
		plinth(m, Vector3(x1, 0., v), Basis(U, PI * .5), 7.14)
		for sz in [-1., 1.]:
			if side < 0 or sz > 0:
				plinth(m, Vector3(55.21, 0., v + sz * 3.57), Basis(U, 0. if sz > 0. else PI), 5.84)
			plinth(m, Vector3(x0, 0., v + sz * 2.82), Basis(U, -PI * .5), 1.50)
		# Wraparound roof fascia, zinc flashing & soffit underside.
		var rx0 = 51.82
		var rx1 = 58.68
		var rz0 = v - 3.93
		var rz1 = v + 3.93
		var rw = rx1 - rx0
		var rd = rz1 - rz0
		for fx in [[rx0, -1.], [rx1, 1.]]:
			m.box(Vector3(fx[0] + fx[1] * .036, 3.40, v), Vector3(.072, .26, rd + .08), IVORY, C.LACQUER, 0., I, .006)
			m.box(Vector3(fx[0] + fx[1] * .044, 3.55, v), Vector3(.092, .048, rd + .12), ZINC, H.STEEL, 0., I, .004)
		for fz in [[rz0, -1.], [rz1, 1.]]:
			m.box(Vector3(55.25, 3.40, fz[0] + fz[1] * .036), Vector3(rw + .08, .26, .072), IVORY, C.LACQUER, 0., I, .006)
			m.box(Vector3(55.25, 3.55, fz[0] + fz[1] * .044), Vector3(rw + .12, .048, .092), ZINC, H.STEEL, 0., I, .004)
		# Open bay header casing & threshold (opening z=[v-2.01, v+2.01]).
		for k in [-1, 1]:
			m.box(Vector3(x0 - .01, 1.65, v + k * 2.03), Vector3(.26, 3.30, .12), IVORY, C.LACQUER, 0., I, .006)
		m.box(Vector3(x0 - .02, 3.24, v), Vector3(.28, .12, 4.18), IVORY, C.LACQUER, 0., I, .006)
		Detail.smooth(m)
	mount(town, m, key, Vector3.ZERO, town.frame(side))
