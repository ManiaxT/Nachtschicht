extends "res://town.gd"
# Interaktive Nuketown Asset-Testwelt / Inspektions-Galerie.
# Zeigt alle realen Nuketown-Assets (Vegetation, Wüstenfelsen, Boden/PBR,
# Straßenobjekte, Fahrzeuge, Garten-/Feuerwache-Props, Innenräume/Möbel,
# Spielobjekte/Stationen sowie Mannequins & Zombies) auf einem offenen
# Nevada-Ausstellungsgelände mit Live-Tageszeitwechsel, 1-m-Raster und
# Einzelplaketten (Name, Quelle, Dreiecke, Maße).

const Interiors = preload("res://interiors.gd")
const CRT = preload("res://house_crt.gd")
const Plants = preload("res://house_plants.gd")
const PowerUpsScript = preload("res://powerups.gd")
const ExfilScript = preload("res://exfil.gd")
const Actors = preload("res://actors.gd")
const ControlsScript = preload("res://controls.gd")
const BObj = preload("res://building_objects.gd")
const SObj = preload("res://street_objects.gd")

const FLOOR_MIN_X = -58.0
const FLOOR_MAX_X = 58.0
const FLOOR_MIN_Z = -42.0
const FLOOR_MAX_Z = 116.0

const TOD_MODES = [1, 2, 3, 0]
const TOD_LABELS = {
	1: "Mittag (Tag)",
	2: "Abend (Sonnenuntergang)",
	3: "Nacht (Entwurf 3)",
	0: "Morgen (Startlicht)",
}

var zones: Array = []
var catalog: Array = []
var grid_node: MeshInstance3D = null
var grid_visible: bool = true
var anim_paused: bool = false
var fly_mode: bool = false
var hud_visible: bool = true
var show_pause_bar: bool = false
var active_zone: int = 0
var tod_index: int = 0
var target_fov: float = 72.0
var yaw: float = 0.0
var pitch: float = -0.10
var eye_pos: Vector3 = Vector3(0.0, 1.68, -11.0)
var velocity_y: float = 0.0
var crouch_blend: float = 0.0

var showcase_zombies: Array = []
var showcase_powerups: Array = []
var showcase_boxes: Array = []
var showcase_powerups_mgr = null
var showcase_exfil = null
var _plaque_mat: StandardMaterial3D = null
var _pad_mat: StandardMaterial3D = null
var _frame_mat: StandardMaterial3D = null
var _header_mat: StandardMaterial3D = null


class _SilentAudio:
	func play_sfx(_name: String, _pitch: float = 1.0, _vol: float = 1.0):
		pass


class _ShowProxy:
	var yard
	var audio
	var fortress := false
	var town := true
	func _init(y):
		yard = y
		audio = _SilentAudio.new()


func room(_p):
	return 0


func ground(_p):
	return 0.0


func start_room():
	return 0


func start_spawn():
	if not zones.is_empty():
		return zones[0].spawn
	return Vector3(0.0, 0.0, -11.0)


func _ensure_town_cache():
	if H.cache.has("nuketown fire engine") and H.cache.has("fire hydrant") \
			and H.cache.has("nuketown sputnik") and H.cache.has("nevada water tower") \
			and H.cache.has("mannequin m c94f3d") and H.cache.has("mannequin f 2c8c83") \
			and H.cache.has("mannequin head m") and H.cache.has("mannequin head f") \
			and H.cache.has("patio set -1") and H.cache.has("patio set 1") \
			and H.cache.has("firehouse interior") and H.cache.has("radar dish") \
			and H.cache.has("range drum 0") and H.cache.has("range drum 1") \
			and H.cache.has("kitchen C -1 C") and H.cache.has("kitchen C 1 C") \
			and desert_ridge != null:
		return
	var donor = preload("res://town.gd").new()
	add_child(donor)
	donor.build(9214)
	remove_child(donor)
	donor.free()


func _init_materials():
	_plaque_mat = StandardMaterial3D.new()
	_plaque_mat.albedo_color = Color("131e24")
	_plaque_mat.roughness = 0.72
	_plaque_mat.metallic = 0.15

	_pad_mat = StandardMaterial3D.new()
	_pad_mat.albedo_color = Color("a29b8e")
	_pad_mat.roughness = 0.90
	_pad_mat.metallic = 0.0

	_frame_mat = StandardMaterial3D.new()
	_frame_mat.albedo_color = Color("2c3a42")
	_frame_mat.roughness = 0.54
	_frame_mat.metallic = 0.55

	_header_mat = StandardMaterial3D.new()
	_header_mat.albedo_color = Color("111c22")
	_header_mat.roughness = 0.65
	_header_mat.metallic = 0.25


func _mesh_tri_count(mesh: Mesh) -> int:
	if mesh == null:
		return 0
	var total := 0
	for si in mesh.get_surface_count():
		if mesh is ArrayMesh:
			var am: ArrayMesh = mesh
			var idx_len: int = am.surface_get_array_index_len(si)
			if idx_len > 0:
				total += idx_len / 3
			else:
				total += am.surface_get_array_len(si) / 3
		else:
			var arrs := mesh.surface_get_arrays(si)
			var idxs = arrs[Mesh.ARRAY_INDEX]
			if idxs != null and idxs.size() > 0:
				total += idxs.size() / 3
			else:
				var vs = arrs[Mesh.ARRAY_VERTEX]
				if vs != null:
					total += vs.size() / 3
	return total


func _fmt_tris(n: int) -> String:
	if n >= 1000:
		return "%.1fk Tri" % (float(n) / 1000.0)
	return "%d Tri" % n


func _add_box_mat(pos: Vector3, sz: Vector3, mat: Material, rot: Basis = I, solid := false, cast_sh := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	bm.material = mat
	mi.mesh = bm
	mi.transform = Transform3D(rot, pos)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if solid:
		var col := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = sz
		col.shape = sh
		col.transform = Transform3D(rot, pos)
		solid_body.add_child(col)
	return mi


func _add_pad(center: Vector3, width: float, depth: float, border_col: String = "3f555e"):
	var w := maxf(1.4, width)
	var d := maxf(1.4, depth)
	_add_box_mat(center + U * 0.012, Vector3(w, 0.024, d), _pad_mat, I, false, false)
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(border_col)
	trim.roughness = 0.72
	_add_box_mat(center + U * 0.016 + Z * (d * 0.5 + 0.03), Vector3(w + 0.12, 0.032, 0.06), trim)
	_add_box_mat(center + U * 0.016 - Z * (d * 0.5 + 0.03), Vector3(w + 0.12, 0.032, 0.06), trim)
	_add_box_mat(center + U * 0.016 - X * (w * 0.5 + 0.03), Vector3(0.06, 0.032, d), trim)
	_add_box_mat(center + U * 0.016 + X * (w * 0.5 + 0.03), Vector3(0.06, 0.032, d), trim)


func _add_plaque(pos: Vector3, title: String, subtitle: String, stats: String = "", zone_id: int = 0):
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	# Low-profile angled museum lectern facing +Z so ground-level exhibits stay 100% unobstructed.
	var stand := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(0.06, 0.24, 0.06)
	sm.material = _frame_mat
	stand.mesh = sm
	stand.position = Vector3(0.0, 0.12, 0.0)
	stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(stand)

	var tilt := Basis(X, -0.72)
	var board := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.38, 0.44, 0.036)
	bm.material = _plaque_mat
	board.mesh = bm
	board.transform = Transform3D(tilt, Vector3(0.0, 0.30, 0.03))
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(board)

	var face := Node3D.new()
	face.transform = Transform3D(tilt, Vector3(0.0, 0.30, 0.03))
	root.add_child(face)
	var t_lbl: Label3D = H.lettering(face, Vector3(0.0, 0.11, 0.022), title, "ffe4a8", 0.00130, "display")
	t_lbl.pixel_size = minf(0.00130, 1.24 / maxf(1.0, t_lbl.font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x))
	t_lbl.visibility_range_end = 28.0
	t_lbl.visibility_range_end_margin = 4.0
	if subtitle != "":
		var s_lbl: Label3D = H.lettering(face, Vector3(0.0, -0.02, 0.022), subtitle, "a8c9cf", 0.00090, "mono")
		s_lbl.pixel_size = minf(0.00090, 1.24 / maxf(1.0, s_lbl.font.get_string_size(subtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x))
		s_lbl.visibility_range_end = 22.0
		s_lbl.visibility_range_end_margin = 3.0
	if stats != "":
		var m_lbl: Label3D = H.lettering(face, Vector3(0.0, -0.13, 0.022), stats, "8ce5be", 0.00086, "mono")
		m_lbl.pixel_size = minf(0.00086, 1.24 / maxf(1.0, m_lbl.font.get_string_size(stats, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x))
		m_lbl.visibility_range_end = 20.0
		m_lbl.visibility_range_end_margin = 3.0

	catalog.append({
		"title": title,
		"subtitle": subtitle,
		"stats": stats,
		"pos": pos,
		"zone": zone_id,
	})


func _add_zone_header(zone_id: int, code: String, title: String, desc: String, banner_pos: Vector3, cam_pos: Vector3, look_at: Vector3, accent_hex: String = "e8a846"):
	# Place every zone signpost along the WEST edge of the promenade (x = -45.5, angled inward)
	# plus a flush floor accent divider across the aisle so central sightlines stay 100% open!
	var accent_mat := StandardMaterial3D.new()
	accent_mat.albedo_color = Color(accent_hex)
	accent_mat.roughness = 0.45
	accent_mat.metallic = 0.25
	accent_mat.emission_enabled = true
	accent_mat.emission = Color(accent_hex)
	accent_mat.emission_energy_multiplier = 0.25
	_add_box_mat(Vector3(0.0, 0.009, banner_pos.z), Vector3(84.0, 0.014, 0.14), accent_mat)

	var root := Node3D.new()
	root.position = Vector3(-45.5, 0.0, banner_pos.z)
	root.basis = Basis(U, 0.34)
	add_child(root)

	for sx in [-2.6, 2.6]:
		var post := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.14, 2.55, 0.14)
		pm.material = _frame_mat
		post.mesh = pm
		post.position = Vector3(sx, 1.275, 0.0)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(post)

	var sign_b := MeshInstance3D.new()
	var sbm := BoxMesh.new()
	sbm.size = Vector3(5.8, 1.06, 0.12)
	sbm.material = _header_mat
	sign_b.mesh = sbm
	sign_b.position = Vector3(0.0, 2.28, 0.0)
	sign_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(sign_b)

	var bar := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(5.84, 0.08, 0.14)
	bbm.material = accent_mat
	bar.mesh = bbm
	bar.position = Vector3(0.0, 2.83, 0.0)
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bar)

	for dir_s in [1.0, -1.0]:
		var rot := I if dir_s > 0.0 else Basis(U, PI)
		var f := Node3D.new()
		f.transform = Transform3D(rot, Vector3(0.0, 2.28, dir_s * 0.068))
		root.add_child(f)
		var head := "%s  ·  %s" % [code, title.to_upper()]
		var hl: Label3D = H.lettering(f, Vector3(0.0, 0.17, 0.0), head, "f6ebd4", 0.0028, "display")
		hl.pixel_size = minf(0.0028, 5.1 / maxf(1.0, hl.font.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x))
		var dl: Label3D = H.lettering(f, Vector3(0.0, -0.22, 0.0), desc, "a4c6ce", 0.00145, "mono")
		dl.pixel_size = minf(0.00145, 5.1 / maxf(1.0, dl.font.get_string_size(desc, HORIZONTAL_ALIGNMENT_LEFT, -1, 84).x))

	var look_dir := (look_at - cam_pos).normalized()
	var z_yaw := atan2(-look_dir.x, -look_dir.z)
	var z_pitch := asin(clampf(look_dir.y, -0.85, 0.85))
	zones.append({
		"id": zone_id,
		"code": code,
		"title": title,
		"desc": desc,
		"spawn": Vector3(cam_pos.x, 0.0, cam_pos.z),
		"cam_pos": cam_pos,
		"look_at": look_at,
		"yaw": z_yaw,
		"pitch": z_pitch,
		"accent": accent_hex,
	})


func _add_scale_post(pos: Vector3):
	# Crisp 1.80 m player-height gauge bar (bands every 0.5 m) for instant visual proportion check.
	var cols := ["d8c9a8", "26353d"]
	for i in 4:
		var y0 := i * 0.45
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(cols[i % 2])
		mat.roughness = 0.65
		_add_box_mat(pos + U * (y0 + 0.225), Vector3(0.11, 0.45, 0.11), mat, I, false, false)
	var cap := StandardMaterial3D.new()
	cap.albedo_color = Color("e8a846")
	cap.roughness = 0.45
	_add_box_mat(pos + U * 1.815, Vector3(0.28, 0.03, 0.14), cap, I, false, false)
	var lbl: Label3D = H.lettering(self, pos + U * 1.98 + Z * 0.08, "1,80 m", "ffe4a8", 0.0014, "mono")
	lbl.visibility_range_end = 22.0


func _place_cached_centered(pos: Vector3, key: String, title: String, subtitle: String,
		mat_override: Material, zone_id: int, rot_y: float = 0.0, scale_v: Vector3 = Vector3.ONE,
		pad_min: float = 2.0, plaque_z_extra: float = 0.9, cast_sh: bool = true, extra: Mesh = null) -> MeshInstance3D:
	if not H.cache.has(key) or H.cache[key] == null:
		push_warning("AssetWorld: missing cached mesh '%s'" % key)
		return null
	var mesh: Mesh = H.cache[key]
	var aabb: AABB = mesh.get_aabb()
	if extra: aabb=aabb.merge(extra.get_aabb())
	var center := aabb.get_center()
	var rot := Basis(U, rot_y)
	var scaled_offset := Vector3(-center.x * scale_v.x, -aabb.position.y * scale_v.y, -center.z * scale_v.z)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	if mat_override != null:
		node.material_override = mat_override
	node.transform = Transform3D(rot.scaled(scale_v), pos + rot * scaled_offset + U * 0.025)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

	var sz := aabb.size * scale_v
	var pad_w := maxf(pad_min, sz.x + 0.8)
	var pad_d := maxf(pad_min, sz.z + 0.8)
	if absf(sin(rot_y)) > 0.65:
		var tmp := pad_w
		pad_w = pad_d
		pad_d = tmp
	_add_pad(pos, pad_w, pad_d)
	var tris := _mesh_tri_count(mesh)
	if extra:
		var part=MeshInstance3D.new()
		part.mesh=extra
		part.cast_shadow=node.cast_shadow
		node.add_child(part)
		tris+=_mesh_tri_count(extra)
	var stats := "%s  ·  %.1f×%.1f×%.1f m" % [_fmt_tris(tris), sz.x, sz.y, sz.z]
	_add_plaque(pos + Z * (pad_d * 0.5 + plaque_z_extra), title, subtitle, stats, zone_id)
	return node


func _pbr_floor_mat(prefix: String, tint: Color, repeat_uv: float, rough_v: float = 0.90) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = rough_v
	mat.metallic = 0.0
	mat.uv1_scale = Vector3(repeat_uv, repeat_uv, repeat_uv)
	mat.uv1_triplanar = true
	if town_surfaces.enabled and prefix != "":
		var alb := town_surfaces.texture("res://town_pbr/%s_albedo.jpg" % prefix, false)
		var nrm := town_surfaces.texture("res://town_pbr/%s_normal.jpg" % prefix, true)
		if alb != null:
			mat.albedo_texture = alb
		if nrm != null:
			mat.normal_enabled = true
			mat.normal_texture = nrm
			mat.normal_scale = 0.45
	return mat


func _build_exhibition_ground():
	# Flat walkable Nevada exhibition plaza with real Mojave sand skirt & distant 3-tier desert_ridge!
	var plaza_w := FLOOR_MAX_X - FLOOR_MIN_X
	var plaza_d := FLOOR_MAX_Z - FLOOR_MIN_Z
	var plaza_c := Vector3((FLOOR_MIN_X + FLOOR_MAX_X) * 0.5, -0.10, (FLOOR_MIN_Z + FLOOR_MAX_Z) * 0.5)
	var deck_mat := _pbr_floor_mat("concrete", Color("808788"), 0.25, 0.91)
	_add_box_mat(plaza_c, Vector3(plaza_w, 0.20, plaza_d), deck_mat, I, true, false)

	# Wide Mojave desert sand plane kept safely below plaza underside (-0.18 m) to prevent grazing z-fighting.
	var sand_mat := _pbr_floor_mat("desert", Color("d2b185"), 0.16, 0.95)
	var sand_mi := MeshInstance3D.new()
	var sand_pm := PlaneMesh.new()
	sand_pm.size = Vector2(920.0, 920.0)
	sand_pm.material = sand_mat
	sand_mi.mesh = sand_pm
	sand_mi.position = Vector3(0.0, -0.18, 34.0)
	sand_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sand_mi)

	# Subtle curb border framing the plaza.
	var curb_mat := StandardMaterial3D.new()
	curb_mat.albedo_color = Color("8f8472")
	curb_mat.roughness = 0.82
	_add_box_mat(Vector3(plaza_c.x, 0.06, FLOOR_MIN_Z), Vector3(plaza_w + 0.5, 0.12, 0.35), curb_mat, I, true)
	_add_box_mat(Vector3(plaza_c.x, 0.06, FLOOR_MAX_Z), Vector3(plaza_w + 0.5, 0.12, 0.35), curb_mat, I, true)
	_add_box_mat(Vector3(FLOOR_MIN_X, 0.06, plaza_c.z), Vector3(0.35, 0.12, plaza_d + 0.5), curb_mat, I, true)
	_add_box_mat(Vector3(FLOOR_MAX_X, 0.06, plaza_c.z), Vector3(0.35, 0.12, plaza_d + 0.5), curb_mat, I, true)

	# Real 3-tier Mojave mountain ring around the horizon (identical lighting & reflections to Nuketown!).
	if desert_ridge != null:
		var ridge := MeshInstance3D.new()
		ridge.mesh = desert_ridge
		var m_mat := ShaderMaterial.new()
		m_mat.shader = preload("res://mesa.gdshader")
		m_mat.set_shader_parameter("strata", paint)
		m_mat.set_shader_parameter("sun_dir", Vector3(-0.56, 0.63, -0.65).normalized())
		mesa_mat = m_mat
		ridge.material_override = m_mat
		ridge.position = Vector3(0.0, 0.0, 34.0)
		ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ridge)

	# Toggleable 1 m / 5 m architectural scale grid on the exhibition floor.
	var im := ImmediateMesh.new()
	var gmat := StandardMaterial3D.new()
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gmat.vertex_color_use_as_albedo = true
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	im.surface_begin(Mesh.PRIMITIVE_LINES, gmat)
	var gy := 0.008
	var c_minor := Color(0.14, 0.19, 0.22, 0.30)
	var c_major := Color(0.92, 0.68, 0.24, 0.54)
	for xi in range(int(FLOOR_MIN_X) + 2, int(FLOOR_MAX_X) - 1, 1):
		var col := c_major if xi % 5 == 0 else c_minor
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(float(xi), gy, FLOOR_MIN_Z + 1.0))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(float(xi), gy, FLOOR_MAX_Z - 1.0))
	for zi in range(int(FLOOR_MIN_Z) + 2, int(FLOOR_MAX_Z) - 1, 1):
		var col := c_major if zi % 5 == 0 else c_minor
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(FLOOR_MIN_X + 1.0, gy, float(zi)))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(FLOOR_MAX_X - 1.0, gy, float(zi)))
	im.surface_end()
	grid_node = MeshInstance3D.new()
	grid_node.mesh = im
	grid_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grid_node.visible = grid_visible
	add_child(grid_node)


func _build_zone_1_vegetation():
	var zid := 0
	_add_zone_header(
		zid, "ZONE 1", "Vegetation (Außen & Garten)",
		"Bäume · Kakteen · Büsche · Hecken · Beete · Blumenkästen · Zimmerpflanze",
		Vector3(0.0, 0.0, -37.2),
		Vector3(0.0, 2.2, -13.5),
		Vector3(0.0, 1.8, -28.0),
		"6eb85c"
	)
	_add_scale_post(Vector3(-42.0, 0.0, -29.0))
	var ext: Material = KitchenFinish.exterior_material()

	# Row 1A (z = -31): All 8 Blender outdoor flora hero models.
	var flora_items := [
		["suburb tree", "SUBURB TREE", "Blender · flora_objects.gd", -34.0, 4.4],
		["saguaro a", "SAGUARO A", "Blender · flora_objects.gd", -24.0, 2.4],
		["saguaro b", "SAGUARO B", "Blender · flora_objects.gd", -15.5, 2.4],
		["barrel cactus", "KUGELKAKTUS", "Blender · flora_objects.gd", -7.5, 2.0],
		["joshua a", "JOSHUA-BAUM A", "Blender · flora_objects.gd", 1.5, 3.0],
		["joshua b", "JOSHUA-BAUM B", "Blender · flora_objects.gd", 11.5, 3.0],
		["desert scrub a", "KREOSOTBUSCH A", "Blender · flora_objects.gd", 22.0, 2.6],
		["desert scrub b", "KREOSOTBUSCH B", "Blender · flora_objects.gd", 32.0, 2.6],
	]
	for item in flora_items:
		FloraMesh.ensure(item[0])
		_place_cached_centered(Vector3(item[3], 0.0, -31.0), item[0], item[1], item[2], ext, zid, 0.0, Vector3.ONE, item[4], 0.95)

	# Row 1B (z = -21): Hedges, dry desert border, garden beds, window boxes & terracotta pot.
	# Hedge with its timber curb & inner core just like Nuketown.
	var hpos := Vector3(-28.0, 0.0, -21.0)
	_add_pad(hpos, 4.4, 2.4)
	block(hpos + U * 0.095, Vector3(3.68, 0.14, 1.28), WOOD)
	block(hpos + U * 0.745, Vector3(3.56, 1.16, 1.16), HEDGE)
	block(hpos + U * 1.365, Vector3(3.40, 0.20, 1.00), HEDGE)
	Details.hedge(self, hpos + U * 0.025, I, 3.6, 1.2)
	var htris := _mesh_tri_count(H.cache.get("privet 3.6/1.2"))
	_add_plaque(hpos + Z * 2.0, "BUCHSBAUM-HECKE", "Blender Sprigs · nevada_details.gd", "%s · 3.6×1.4×1.2 m" % _fmt_tris(htris), zid)

	# Dry border (yuccas, grass tufts, border cobblestones).
	var bkey := "aw_dry_border"
	if not H.cache.has(bkey):
		# Use real cached dry border from town.
		if H.cache.has("dry border 0 -1"):
			H.cache[bkey] = H.cache["dry border 0 -1"]
	_place_cached_centered(Vector3(-18.5, 0.0, -21.0), "dry border 0 -1", "TROCKENBEET (YUCCA)", "Blender · nevada_details.gd", ext, zid, 0.0, Vector3.ONE, 3.4, 0.85)
	_place_cached_centered(Vector3(-9.5, 0.0, -21.0), "entry garden -1", "EINGANGSBEET MINT", "Blender Blüten · house_plants.gd", ext, zid, 0.0, Vector3.ONE, 2.4, 0.85)
	_place_cached_centered(Vector3(-1.5, 0.0, -21.0), "entry garden 1", "EINGANGSBEET SONNE", "Blender Blüten · house_plants.gd", ext, zid, 0.0, Vector3.ONE, 2.4, 0.85)
	_place_cached_centered(Vector3(8.5, 0.0, -21.0), "sill -1", "BLUMENKASTEN MINT", "Blender · nevada_details.gd", ext, zid, 0.0, Vector3.ONE, 3.6, 0.85)
	_place_cached_centered(Vector3(19.0, 0.0, -21.0), "sill 1", "BLUMENKASTEN SONNE", "Blender · nevada_details.gd", ext, zid, 0.0, Vector3.ONE, 3.6, 0.85)

	# Standalone terracotta potted plant from house_plants.gd.
	var pkey := "aw_terracotta_pot"
	if not H.cache.has(pkey):
		var pm := H.new()
		Plants.pot(pm, Vector3.ZERO, "18706b")
		Detail.smooth(pm)
		pm.finish_mesh(pkey)
	_place_cached_centered(Vector3(28.5, 0.0, -21.0), pkey, "TERRAKOTTA-TOPF", "Blender · house_plants.gd", KitchenFinish.material(), zid, 0.0, Vector3.ONE, 1.8, 0.85)


func _build_zone_2_rocks_and_materials():
	var zid := 1
	_add_zone_header(
		zid, "ZONE 2", "Wüstenfelsen & Boden / PBR",
		"Mojave-Sandsteinfelsen (1× & 1,6×) · Boden- & Fassaden-Materialmuster",
		Vector3(0.0, 0.0, -11.5),
		Vector3(0.0, 2.2, 1.0),
		Vector3(0.0, 1.1, -6.2),
		"d9864e"
	)
	_add_scale_post(Vector3(-39.0, 0.0, -6.2))
	var ext: Material = KitchenFinish.exterior_material()

	var rock_specs := [
		["desert rock a", "WÜSTENFELSEN A (1×)", "Blender · terrain_objects.gd · C.ROCK", -31.0, Vector3.ONE],
		["desert rock b", "WÜSTENFELSEN B (1×)", "Blender · terrain_objects.gd · C.ROCK", -22.5, Vector3.ONE],
		["desert rock c", "WÜSTENFELSEN C (1×)", "Blender · terrain_objects.gd · C.ROCK", -14.0, Vector3.ONE],
		["desert rock a", "WÜSTENFELSEN A (1,6×)", "Großskala · Kanten-Prüfung", -4.5, Vector3.ONE * 1.6],
	]
	for rs in rock_specs:
		TerrainMesh.ensure(rs[0])
		_place_cached_centered(Vector3(rs[3], 0.0, -6.2), rs[0], rs[1], rs[2], ext, zid, 0.0, rs[4], 3.2, 0.9)

	# 4 Floor PBR material swatches (Asphalt, Concrete, Mojave Sand, Grass) + 4 upright Facade PBR swatches!
	var floor_swatches := [
		["asphalt", "545b5f", 0.30, 0.86, "PBR ASPHALT", "town_pbr · Straße", 7.0],
		["concrete", "c8c0b0", 0.42, 0.88, "PBR GEHWEG-BETON", "town_pbr · Gehweg/Einfahrt", 13.5],
		["desert", "d6b486", 0.28, 0.95, "PBR MOJAVE-SAND", "town_pbr · Wüste", 20.0],
		["", "5a7b39", 0.35, 0.93, "PBR GARTENRASEN", "suburb.gdshader · Garten", 26.5],
	]
	for fs in floor_swatches:
		var pos := Vector3(fs[6], 0.0, -6.2)
		var mat := _pbr_floor_mat(fs[0], Color(fs[1]), fs[2], fs[3])
		_add_box_mat(pos + U * 0.05, Vector3(4.6, 0.10, 4.6), mat, I, false, false)
		_add_plaque(pos + Z * 3.1, fs[4], fs[5], "4.6×4.6 m · Musterplatte", zid)

	# Upright architectural wall swatches behind the floor pads (z = -9.6).
	var wall_swatches := [
		[MINT, "SIDING MINT (23 cm)", 7.0],
		[YELLOW, "SIDING SONNE (23 cm)", 13.5],
		[BRICK, "ZIEGEL & FEUERWACHE", 20.0],
		[ROOF, "DACH / HOLZ / GLAS", 26.5],
	]
	for ws in wall_swatches:
		var pos := Vector3(ws[2], 0.0, -9.8)
		block(pos + U * 1.35, Vector3(3.6, 2.7, 0.24), ws[0])
		var wl: Label3D = H.lettering(self, pos + Vector3(0.0, 2.95, 0.14), ws[1], "f3e8d0", 0.0018, "mono")
		wl.visibility_range_end = 26.0


func _build_zone_3_street_and_architecture():
	var zid := 2
	_add_zone_header(
		zid, "ZONE 3", "Straßenobjekte & Architektur",
		"Laternen · Strommast · Ortsschild · Briefkästen · Tonne · Hydrant · Veranda · Leuchten",
		Vector3(0.0, 0.0, 3.0),
		Vector3(0.0, 2.5, 20.6),
		Vector3(0.0, 2.1, 11.0),
		"4eb8a8"
	)
	_add_scale_post(Vector3(-42.0, 0.0, 15.0))
	var ext: Material = KitchenFinish.exterior_material()

	# Row 3A (z = 7.5): Large street & architectural assemblies.
	# 1) Low-height close-up inspection streetlamp (mounted at y = 2.55 m in 3/4 profile!).
	var lp_low := Vector3(-34.0, 0.0, 7.5)
	_add_pad(lp_low, 3.2, 2.4)
	pipe(lp_low, lp_low + U * 3.15, 0.11, WOOD)
	Details.streetlamp(self, lp_low + U * 2.55, Basis(U, 0.65), true)
	var ltris := _mesh_tri_count(H.cache.get("cobra streetlamp"))
	_add_plaque(lp_low + Z * 2.1, "1950ER-LATERNE (NAH)", "Blender · street_objects.gd", "%s · kantig · H 2.6 m" % _fmt_tris(ltris), zid)

	# 2) Full-height utility pole with transformer, porcelain insulators & streetlamp!
	var pole_p := Vector3(-24.5, 0.0, 7.5)
	_add_pad(pole_p, 3.8, 3.4)
	pipe(pole_p, pole_p + U * 10.4, 0.136, WOOD)
	for h in [8.52, 9.91]:
		block(pole_p + U * h, Vector3(3.48, 0.128, 0.21), WOOD)
	Details.transformer(self, pole_p, I)
	Details.streetlamp(self, pole_p + U * 6.6, I, true)
	var ttris := _mesh_tri_count(H.cache.get("pole fittings")) + ltris
	_add_plaque(pole_p + Z * 2.5, "STROMMAST & TRAFO", "Blender Isolatoren + Laterne", "%s · H 10.4 m" % _fmt_tris(ttris), zid)

	# 3) Welcome-to-NUKETOWN Marquee + Sputnik (scaled 1.15× for clean walk-up inspection!).
	var mq_p := Vector3(-12.5, 0.0, 7.5)
	var mq_sc := 1.15
	var mq_pose := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * mq_sc), mq_p)
	_add_pad(mq_p, 6.8, 2.8)
	Details.marquee(self, mq_pose.origin, mq_pose.basis)
	signboard(mq_pose * Vector3(0.0, 3.59, 0.15), Z, "Welcome to", 1.82 * mq_sc, "ffdf99", "script")
	signboard(mq_pose * Vector3(0.0, 3.068, 0.15), Z, "NUKETOWN", 3.73 * mq_sc)
	signboard(mq_pose * Vector3(0.0, 2.421, 0.15), Z, "NEVADA  •  POP 00", 3.32 * mq_sc, "ffdb95", "mono")
	if H.cache.has("nuketown sputnik"):
		var sn: MeshInstance3D = H.new().attach(self, "nuketown sputnik")
		sn.material_override = ext
		sn.transform = mq_pose * Transform3D(I, Vector3(-1.87, 4.04, 0.201))
		sn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var mq_tris := _mesh_tri_count(H.cache.get("turnaround marquee")) + _mesh_tri_count(H.cache.get("nuketown sputnik"))
	_add_plaque(mq_p + Z * 2.3, "ORTSSCHILD & SPUTNIK", "Blender Birnen · nevada_details.gd", "%s · Skala 1,15×" % _fmt_tris(mq_tris), zid)

	# 4) Veranda porch (Mint) & Entrance door + doorbell + lamp (Mint).
	_place_cached_centered(Vector3(0.0, 0.0, 7.5), "House porch 13746e", "VERANDA-VORDACH", "nevada_details.gd · Variante C", ext, zid, 0.0, Vector3.ONE, 5.4, 1.0)
	_place_cached_centered(Vector3(10.0, 0.0, 7.5), "House entry 13746e -1", "EINGANGSTÜR & LAMPE", "nevada_details.gd · Variante C", ext, zid, 0.0, Vector3.ONE, 4.4, 1.0)

	# 5) Awning + Gable louver mounted on a clean showcase frame.
	var aw_p := Vector3(19.5, 0.0, 7.5)
	_add_pad(aw_p, 5.6, 2.2)
	block(aw_p + U * 1.9 - Z * 0.14, Vector3(5.4, 3.8, 0.24), MINT)
	Details.awning(self, aw_p + Vector3(0.0, 2.65, 0.02), I, "13746e")
	Details.gable(self, aw_p + Vector3(0.0, 3.25, 0.02), I, "13746e")
	var aw_tris := _mesh_tri_count(H.cache.get("canvas 13746e")) + _mesh_tri_count(H.cache.get("round attic 13746e"))
	_add_plaque(aw_p + Z * 2.0, "MARKISE & GIEBEL-LÜFTER", "nevada_details.gd · Variante C", "%s · 5.2×3.8 m" % _fmt_tris(aw_tris), zid)

	# 6) Radar Dish on pedestal.
	var rd_p := Vector3(29.5, 0.0, 7.5)
	_add_pad(rd_p, 4.0, 3.4)
	pipe(rd_p, rd_p + U * 2.35, 0.14, INK)
	if H.cache.has("radar dish"):
		var dn: MeshInstance3D = H.new().attach(self, "radar dish")
		dn.material_override = ext
		dn.transform = Transform3D(Basis(X, -0.32), rd_p + U * 2.55)
		dn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_add_plaque(rd_p + Z * 2.5, "RADARSCHÜSSEL", "town.gd · Testgelände", "%s · Ø 3.3 m" % _fmt_tris(_mesh_tri_count(H.cache.get("radar dish"))), zid)

	# Water Tower landmark visibly rising in the background behind Zone 1 (-36, 0, -56).
	if H.cache.has("nevada water tower"):
		var wt: MeshInstance3D = H.new().attach(self, "nevada water tower")
		wt.material_override = ext
		wt.position = Vector3(-36.0, 0.0, -56.0)
		wt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		signboard(Vector3(-36.0, 18.2, -52.1), Z, "SITE B", 4.2, "b03931")

	# Row 3B (z = 16.5): Small close-up street & building props at walking height!
	# Mailboxes 61 & 62
	var mb1 := Vector3(-35.0, 0.0, 16.5)
	_add_pad(mb1, 1.8, 1.8)
	Details.mailbox(self, mb1 + U * 0.025, I, "13746e", "61")
	_add_plaque(mb1 + Z * 1.65, "BRIEFKASTEN 61", "nevada_details.gd · kantig", "%s · Mint" % _fmt_tris(_mesh_tri_count(H.cache.get("letterbox 13746e"))), zid)

	var mb2 := Vector3(-28.5, 0.0, 16.5)
	_add_pad(mb2, 1.8, 1.8)
	Details.mailbox(self, mb2 + U * 0.025, I, "b84627", "62")
	_add_plaque(mb2 + Z * 1.65, "BRIEFKASTEN 62", "nevada_details.gd · kantig", "%s · Sonne" % _fmt_tris(_mesh_tri_count(H.cache.get("letterbox b84627"))), zid)

	# Galvanised Dustbin & Garden Hose Reel (on a short display wall).
	_place_cached_centered(Vector3(-21.5, 0.0, 16.5), "dustbin", "MÜLLTONNE (ZINK)", "nevada_details.gd · Variante C", ext, zid, 0.0, Vector3.ONE, 1.8, 0.75)

	var hr_p := Vector3(-14.5, 0.0, 16.5)
	_add_pad(hr_p, 2.2, 1.8)
	block(hr_p + U * 0.95 - Z * 0.14, Vector3(1.8, 1.9, 0.18), MINT)
	Details.utility(self, hr_p + U * 0.025, I, false)
	_add_plaque(hr_p + Z * 1.65, "SCHLAUCHROLLE", "nevada_details.gd · Variante C", "%s · Wandmontage" % _fmt_tris(_mesh_tri_count(H.cache.get("garden tap"))), zid)

	# Fire Hydrant.
	_place_cached_centered(Vector3(-7.5, 0.0, 16.5), "fire hydrant", "HYDRANT (1950ER)", "town.gd · Variante C", ext, zid, 0.0, Vector3.ONE, 1.8, 0.75)

	# Curb, Storm Grate & Manhole Cover sample.
	var pg_key := "aw_curb_grate_manhole"
	if not H.cache.has(pg_key):
		var pg := H.new()
		Details.curb(pg, Vector3(0.0, 0.06, -0.52), I, 2.6, false)
		pg.box(Vector3(-0.70, 0.014, 0.18), Vector3(0.648, 0.027, 1.258), "3a4347", H.STEEL, 0.009)
		for j in range(-6, 7):
			pg.box(Vector3(-0.70, 0.036, 0.18 + j * 0.091), Vector3(0.542, 0.033, 0.038), "6a7274", H.STEEL, 0.012)
		pg.box(Vector3(-0.70, 0.037, 0.18), Vector3(0.046, 0.036, 1.157), "899294", H.STEEL, 0.009)
		var mp := Vector3(0.65, 0.014, 0.18)
		pg.cyl(mp, 0.551, 0.027, "3a4347", H.STEEL, H.VERTICAL, 40)
		for radius in [0.528, 0.454, 0.249]:
			pg.ring(mp + U * 0.017, radius, radius - 0.023, 0.019, "6a7274", H.STEEL, H.VERTICAL, 40)
		for j in 24:
			var b := Basis(U, j * TAU / 24.0)
			pg.box(mp + b.z * 0.344 + U * 0.014, Vector3(0.038, 0.021, 0.147), "5b6466", H.STEEL, 0.009, b)
		pg.finish_mesh(pg_key)
	_place_cached_centered(Vector3(0.5, 0.0, 16.5), pg_key, "BORDSTEIN · GULLY · DECKEL", "nevada_details.gd · kantig", ext, zid, 0.0, Vector3.ONE, 3.0, 0.75)

	# Blender Architectural Hardware Demo Board: Coach Sconce, Gooseneck Lamp, Fire Bell & Rotating Beacon!
	var hw_p := Vector3(9.5, 0.0, 16.5)
	_add_pad(hw_p, 4.2, 1.8)
	block(hw_p + U * 1.25 - Z * 0.14, Vector3(3.8, 2.5, 0.20), FIRE_FACADE)
	var hw_key := "aw_blender_fixtures"
	if not H.cache.has(hw_key):
		var hm := H.new()
		BuildingExterior.sconce(hm, Vector3(-1.35, 1.65, 0.0), I)
		BuildingExterior.gooseneck(hm, Vector3(-0.35, 1.75, 0.0), I, "225849")
		BuildingExterior.add_object(hm, Vector3(0.55, 1.65, 0.02), I, BObj.BELL_MOUNT_XYZ, BObj.BELL_MOUNT_TRIS, "2b353b", H.STEEL)
		BuildingExterior.add_object(hm, Vector3(0.55, 1.65, 0.02), I, BObj.BELL_DOME_XYZ, BObj.BELL_DOME_TRIS, "b82d26", H.ENAMEL)
		BuildingExterior.add_object(hm, Vector3(1.35, 1.35, 0.14), I, BObj.BEACON_BASE_XYZ, BObj.BEACON_BASE_TRIS, "ced7da", H.CHROME)
		BuildingExterior.add_object(hm, Vector3(1.35, 1.35, 0.14), I, BObj.BEACON_DOME_XYZ, BObj.BEACON_DOME_TRIS, "ff2e22", H.LIGHT)
		hm.box(Vector3(1.35, 1.30, 0.12), Vector3(0.40, 0.08, 0.34), "2b353b", H.STEEL)
		Detail.smooth(hm)
		hm.finish_mesh(hw_key)
	var hwn: MeshInstance3D = H.new().attach(self, hw_key)
	hwn.material_override = ext
	hwn.position = hw_p + Vector3(0.0, 0.025, -0.02)
	hwn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_add_plaque(hw_p + Z * 1.65, "LEUCHTEN · GLOCKE · DREHLICHT", "Blender · building_objects.gd", "%s · 4 Bauteile" % _fmt_tris(_mesh_tri_count(H.cache[hw_key])), zid)

	# Test-range steel drums (yellow & olive) + Wooden yard fence sample.
	var dr_p := Vector3(18.0, 0.0, 16.5)
	_add_pad(dr_p, 2.4, 1.8)
	for di in 2:
		var dkey := "range drum " + str(di)
		if H.cache.has(dkey):
			var dn: MeshInstance3D = H.new().attach(self, dkey)
			dn.material_override = ext
			dn.position = dr_p + X * (float(di) * 0.86 - 0.43) + U * 0.025
			dn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_add_plaque(dr_p + Z * 1.65, "TESTGELÄNDE-FÄSSER", "town.gd · Variante C", "%s · 2 Varianten" % _fmt_tris(_mesh_tri_count(H.cache.get("range drum 0")) * 2), zid)

	var fn_p := Vector3(26.5, 0.0, 16.5)
	_add_pad(fn_p, 4.4, 1.8)
	fence(fn_p - X * 1.8, fn_p + X * 1.8, 2.1, WOOD, false)
	_add_plaque(fn_p + Z * 1.65, "HOLZZAUN-ELEMENT", "town.gd · PBR Timber", "3.6×2.1 m · Variante C", zid)


func _build_zone_4_vehicles():
	var zid := 3
	_add_zone_header(
		zid, "ZONE 4", "Fahrzeuge (1950er Fuhrpark)",
		"Schulbus · Umzugswagen · Feuerwehrauto · Limousinen Regent · Cabrio Comet",
		Vector3(0.0, 0.0, 22.0),
		Vector3(0.0, 3.0, 42.8),
		Vector3(0.0, 1.7, 32.0),
		"e6a938"
	)
	_add_scale_post(Vector3(-42.0, 0.0, 32.0))
	var ext: Material = KitchenFinish.exterior_material()

	var v_z := 32.0
	var vspecs := [
		["bus", -32.0, "SCHULBUS", "test_vehicles.gd · Variante C", 4.4, 12.6],
		["truck", -19.5, "UMZUGSWAGEN (WESTWARD)", "test_vehicles.gd · Variante C", 4.8, 15.6],
		["fire", -7.5, "FEUERWEHRAUTO (ENGINE 2)", "town.gd · Variante C", 3.6, 6.8],
		["aqua", 3.5, "LIMOUSINE AQUA (REGENT)", "test_vehicles.gd · Variante C", 3.4, 7.2],
		["rose", 14.0, "LIMOUSINE ROSE (REGENT)", "test_vehicles.gd · Variante C", 3.4, 7.2],
		["ivory", 24.5, "CABRIO IVORY (COMET)", "test_vehicles.gd · Variante C", 3.4, 7.2],
	]
	for vs in vspecs:
		var vp := Vector3(vs[1], 0.0, v_z)
		_add_pad(vp, vs[4], vs[5], "566870")
		var mkey := ""
		if vs[0] == "fire":
			mkey = "nuketown fire engine"
			if H.cache.has(mkey):
				var fn: MeshInstance3D = H.new().attach(self, mkey)
				fn.material_override = ext
				fn.position = vp + U * 0.025
				fn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			mkey = "nevada " + vs[0]
			Vehicles.place(self, vp + U * 0.025, 0.0, vs[0])
		var mesh: Mesh = H.cache.get(mkey)
		var sz := mesh.get_aabb().size if mesh else Vector3.ZERO
		var stats := "%s  ·  %.1f×%.1f×%.1f m" % [_fmt_tris(_mesh_tri_count(mesh)), sz.x, sz.y, sz.z]
		_add_plaque(vp + Z * (vs[5] * 0.5 + 1.0), vs[2], vs[3], stats, zid)


func _build_zone_5_garden_and_firehouse():
	var zid := 4
	_add_zone_header(
		zid, "ZONE 5", "Garten- & Feuerwache-Props",
		"Terrassen-Sets & Kugelgrills · Schaukel · Offene Feuerwache-Innenausstattung",
		Vector3(0.0, 0.0, 44.5),
		Vector3(0.0, 2.8, 60.8),
		Vector3(0.0, 1.5, 52.5),
		"d9593e"
	)
	_add_scale_post(Vector3(-42.0, 0.0, 52.5))

	# Patio Set Mint & Patio Set Sonne (exact town.gd cached sets!).
	_place_cached_centered(Vector3(-31.0, 0.0, 52.5), "patio set -1", "TERRASSEN-SET MINT", "Tisch, 4 Stühle, Schirm & Grill", null, zid, 0.0, Vector3.ONE, 4.6, 0.9)
	_place_cached_centered(Vector3(-22.0, 0.0, 52.5), "patio set 1", "TERRASSEN-SET SONNE", "Tisch, 4 Stühle, Schirm & Grill", null, zid, 0.0, Vector3.ONE, 4.6, 0.9)

	# Backyard A-frame Swing Set rebuilt cleanly at (-11.0, 0, 52.5).
	var sw_p := Vector3(-11.0, 0.0, 52.5)
	_add_pad(sw_p, 6.4, 5.0)
	block(sw_p + U * 0.036, Vector3(5.75, 0.032, 4.3), "e2c28e")
	for k in [-1, 1]:
		block(sw_p + Vector3(0.0, 0.11, k * 2.15), Vector3(5.92, 0.18, 0.18), WOOD)
		block(sw_p + Vector3(k * 2.88, 0.11, 0.0), Vector3(0.18, 0.18, 4.48), WOOD)
		var apex := sw_p + Vector3(k * 2.35, 3.04, 0.0)
		for j in [-1, 1]:
			pipe(apex, sw_p + Vector3(k * 2.35, 0.025, j * 1.48), 0.069, RED)
		block(sw_p + Vector3(k * 2.35, 2.94, 0.0), Vector3(0.24, 0.28, 0.24), CREAM)
		block(sw_p + Vector3(k * 2.35, 0.86, 0.0), Vector3(0.095, 0.082, 2.2), CREAM)
		for j in [-1, 1]:
			pipe(sw_p + Vector3(k * 1.03 + j * 0.48, 3.0, 0.0), sw_p + Vector3(k * 1.03 + j * 0.48, 0.74, -0.31 * k), 0.015, INK)
		block(sw_p + Vector3(k * 1.03, 0.71, -0.31 * k), Vector3(1.095, 0.12, 0.51), WOOD)
	block(sw_p + Vector3(0.0, 3.03, 0.0), Vector3(5.1, 0.139, 0.136), RED)
	_add_plaque(sw_p + Z * 3.4, "SCHAUKELGERÜST", "town.gd · Hinterhof", "5.9×3.1×4.5 m · Sandkasten", zid)

	# Open-air Firehouse Interior Props Showcase (full kit centered on open floor — no roof/walls!).
	var fh_p := Vector3(10.5, 0.0, 52.5)
	_place_cached_centered(fh_p, "firehouse interior", "FEUERWACHE-INNENAUSSTATTUNG (OFFEN)",
		"Spinde, Werkbank, Dispatch-Desk, Alarmtafel, Feuerlöscher, Äxte, SCBA, Stange",
		KitchenFinish.material(), zid, 0.0, Vector3.ONE, 17.6, 1.1, false)

	# Firehouse doors and hose racks.
	_place_cached_centered(Vector3(31.0, 0.0, 52.5), "station bays", "FEUERWACHE TORE & SCHLAUCHREGALE",
		"nevada_details.gd · Variante C", KitchenFinish.exterior_material(), zid, 0.0, Vector3.ONE, 16.4, 1.1, false)


func _build_interior_piece(key: String, side: int, method_name: String, smooth_it: bool = true) -> Mesh:
	if H.cache.has(key):
		return H.cache[key]
	var it := Interiors.new()
	it.mint = side < 0
	it.accent = "18706b" if it.mint else "943e2a"
	it.contrast = "e5993a" if it.mint else "295267"
	it.detail = 2
	it.call(method_name)
	if smooth_it:
		Detail.smooth(it.m)
	it.m.finish_mesh(key)
	return H.cache[key]


func _build_zone_6_interiors():
	var zid := 5
	_add_zone_header(
		zid, "ZONE 6", "Innenräume & Möbel (Variante C)",
		"Sofa & Beistelltisch · Röhren-TV (CRT) · Bücherregal · Raumteiler · Küche C · OG-HiFi",
		Vector3(0.0, 0.0, 62.5),
		Vector3(0.0, 2.3, 80.5),
		Vector3(0.0, 1.3, 71.0),
		"68b8c9"
	)
	_add_scale_post(Vector3(-42.0, 0.0, 71.0))
	var mat_c: Material = KitchenFinish.material()

	# Row 6A (z = 67.5): Living Room Furniture Pieces (freestanding at y = 0!).
	_build_interior_piece("aw_sofa_mint", -1, "seating")
	_place_cached_centered(Vector3(-33.0, 0.0, 67.5), "aw_sofa_mint", "SOFA & BEISTELLTISCH (MINT)", "interiors.gd · Variante C", mat_c, zid, PI, Vector3.ONE, 5.4, 0.9)

	_build_interior_piece("aw_sofa_sun", 1, "seating")
	_place_cached_centered(Vector3(-23.0, 0.0, 67.5), "aw_sofa_sun", "SOFA & BEISTELLTISCH (SONNE)", "interiors.gd · Variante C", mat_c, zid, PI, Vector3.ONE, 5.4, 0.9)

	# Television + Live CRT Test-Pattern Screen!
	var tv_mesh := _build_interior_piece("aw_tv_mint", -1, "television")
	var tv_pos := Vector3(-13.0, 0.0, 67.5)
	var tv_node := _place_cached_centered(tv_pos, "aw_tv_mint", "RÖHRENFERNSEHER (CRT)", "interiors.gd + house_crt.gd", mat_c, zid, 0.0, Vector3.ONE, 3.0, 0.9)
	if tv_node != null and tv_mesh != null:
		CRT.install(tv_node, Interiors.SCREEN_CENTRE, true)

	_build_interior_piece("aw_bookcase_mint", -1, "bookcase")
	_place_cached_centered(Vector3(-6.0, 0.0, 67.5), "aw_bookcase_mint", "BÜCHERREGAL & BÜCHER", "interiors.gd · Variante C", mat_c, zid, 0.0, Vector3.ONE, 3.2, 0.9)

	_build_interior_piece("aw_divider_mint", -1, "divider")
	_place_cached_centered(Vector3(1.5, 0.0, 67.5), "aw_divider_mint", "RAUMTEILER & VASEN", "interiors.gd · Variante C", mat_c, zid, PI * 0.5, Vector3.ONE, 3.2, 0.9)

	# Upstairs Hi-Fi Sideboard + Turntable + Speakers + Lamp + Pot (Mint & Sonne), generously spaced!
	_build_interior_piece("aw_upstairs_mint", -1, "upstairs")
	var up_m := _place_cached_centered(Vector3(15.0, 0.0, 67.5), "aw_upstairs_mint", "OG SIDEBOARD & PLATTENSPIELER", "interiors.gd (Mint) · Variante C", mat_c, zid, 0.0, Vector3.ONE, 4.6, 0.9)
	if up_m != null:
		for i in 3:
			Interiors.add_art(up_m, Vector3(21.6 + (i - 1) * 1.072, 5.821, 5.214), I, Vector2(0.94, 0.94), "vinyl_%d" % i)

	_build_interior_piece("aw_upstairs_sun", 1, "upstairs")
	_place_cached_centered(Vector3(31.5, 0.0, 67.5), "aw_upstairs_sun", "OG SIDEBOARD & RECEIVER", "interiors.gd (Sonne) · Variante C", mat_c, zid, 0.0, Vector3.ONE, 4.6, 0.9)

	# Row 6B (z = 75.5): Full Kitchen Variant C (Mint & Sonne) — 27k Tris each!
	_place_cached_centered(Vector3(-14.0, 0.0, 75.5), "kitchen C -1 C", "KÜCHE VARIANTE C (MINT)", "interiors.gd + Blender · komplett", mat_c, zid, 0.0, Vector3.ONE, 8.2, 0.95)
	_place_cached_centered(Vector3(10.0, 0.0, 75.5), "kitchen C 1 C", "KÜCHE VARIANTE C (SONNE)", "interiors.gd + Blender · komplett", mat_c, zid, 0.0, Vector3.ONE, 8.2, 0.95)


func _build_zone_7_gameplay_objects():
	var zid := 6
	_add_zone_header(
		zid, "ZONE 7", "Spielobjekte & Stationen",
		"Alle 7 Perk-Automaten · Schmiede (PaP) · Mystery Box · Waffenwand · Munition · Power-Ups · Exfil",
		Vector3(0.0, 0.0, 82.0),
		Vector3(0.0, 2.3, 98.8),
		Vector3(0.0, 1.3, 90.0),
		"63e0b8"
	)
	_add_scale_post(Vector3(-42.0, 0.0, 90.0))

	# Row 7A (z = 86.5): All 7 Perk Dispensers + Pack-a-Punch Forge (all powered & glowing!).
	for pid in 7:
		var dp := Vector3(-31.5 + pid * 7.2, 0.0, 86.5)
		_add_pad(dp, 2.4, 2.0, "34646c")
		station(dp + U * 0.025, "perk", pid, R.PRICES[pid], Z)
		var st = stations[-1]
		st.machine.refresh(true, false)
		var dtris := _mesh_tri_count(H.cache.get("dispenser" + str(pid)))
		_add_plaque(dp + Z * 1.9, R.PERKS[pid].to_upper(), "dispenser.gd · Perk %02d" % (pid + 1), "%s · %d P" % [_fmt_tris(dtris), R.PRICES[pid]], zid)

	# Pack-a-Punch Forge on the right end of Row 7A.
	var fp := Vector3(21.5, 0.0, 86.5)
	_add_pad(fp, 3.2, 2.4, "805828")
	station(fp + U * 0.025, "bench", 0, R.forge_price(0), Z)
	var fst = stations[-1]
	var dummy_gun := {"id": 16, "level": 3, "infusion": 2, "akimbo": false}
	fst.machine.refresh(true, dummy_gun, 2, ControlsScript.new())
	var ftris := _mesh_tri_count(H.cache.get("forge"))
	_add_plaque(fp + Z * 2.1, "RESONANZSCHMIEDE (PAP)", "forge.gd · Aktiv/Blitz", "%s · Stufe 04" % _fmt_tris(ftris), zid)

	# Row 7B (z = 94.5): Mystery Box (Closed & Open), Wallbuy, Ammo Supply, Power Switch, 4 Power-Ups, Exfil Radio!
	# Mystery Box Closed
	var mb_c_p := Vector3(-31.0, 0.0, 94.5)
	_add_pad(mb_c_p, 3.4, 2.0, "7a6230")
	# Reuse the inherited box so build() parents its lid, stage and lamp.
	var box_c = mystery
	mystery = null
	add_child(box_c)
	box_c.build(self, {"p": mb_c_p - Z * 1.52 + U * 0.025, "normal": Z})
	box_c.pose(0.0)
	box_c.set_beacon_visible(false)
	showcase_boxes.append({"box": box_c, "open": false})
	var mtris := _mesh_tri_count(H.cache.get("arc case")) + _mesh_tri_count(H.cache.get("arc lid"))
	_add_plaque(mb_c_p + Z * 1.9, "MYSTERY BOX (ZU)", "mystery.gd · geschlossen", "%s · 950 P" % _fmt_tris(mtris), zid)

	# Mystery Box Open with floating weapon + golden light rays!
	var mb_o_p := Vector3(-23.0, 0.0, 94.5)
	_add_pad(mb_o_p, 3.4, 2.0, "46b8c4")
	var box_o = preload("res://mystery.gd").new()
	add_child(box_o)
	box_o.build(self, {"p": mb_o_p - Z * 1.52 + U * 0.025, "normal": Z})
	box_o.pose(1.0)
	box_o.show_gun(16)
	box_o.set_beacon_visible(true)
	showcase_boxes.append({"box": box_o, "open": true})
	_add_plaque(mb_o_p + Z * 1.9, "MYSTERY BOX (OFFEN)", "mystery.gd · Lichtstrahl & Waffe", "%s · aktiv" % _fmt_tris(mtris), zid)

	# Wallbuy Rack mounted on a compact display wall.
	var wb_p := Vector3(-14.5, 0.0, 94.5)
	_add_pad(wb_p, 3.6, 1.8)
	block(wb_p + U * 1.45 - Z * 0.16, Vector3(3.4, 2.9, 0.24), MINT)
	Armory.mount(self, 0, {"p": wb_p - Z * 0.53 + U * 0.025, "normal": Z}, 16, 1400)
	_add_plaque(wb_p + Z * 1.8, "WAFFENWAND (NUKETOWN)", "armory.gd · Wandkauf", "%s · Kreide-Tafel" % _fmt_tris(_mesh_tri_count(H.cache.get("weapons plate town"))), zid)

	# Ammo Supply Crate.
	var am_p := Vector3(-7.0, 0.0, 94.5)
	_add_pad(am_p, 2.4, 1.8)
	Armory.supply(self, am_p + U * 0.025)
	_add_plaque(am_p + Z * 1.8, "MUNITIONSKISTE", "armory.gd · Supply", "1.6×1.1×1.0 m · 200 P", zid)

	# Power Switch Console.
	var pw_p := Vector3(-0.5, 0.0, 94.5)
	_add_pad(pw_p, 2.4, 1.8)
	station(pw_p + U * 0.025, "power", 0, 0, Z)
	_add_plaque(pw_p + Z * 1.8, "STROMSCHALTER", "yard.gd · Konsole", "1.6×1.7×0.7 m", zid)

	# All 4 Power-Up Drops (live models from powerups.gd!).
	var proxy := _ShowProxy.new(self)
	showcase_powerups_mgr = PowerUpsScript.new()
	for kind in 4:
		var pp := Vector3(6.5 + kind * 4.4, 0.0, 94.5)
		_add_pad(pp, 2.0, 2.0, PowerUpsScript.COLORS[kind])
		var drop: Dictionary = showcase_powerups_mgr.spawn_local(proxy, kind, kind, pp + U * 0.86)
		showcase_powerups.append(drop)
		_add_plaque(pp + Z * 1.85, PowerUpsScript.NAMES[kind], "powerups.gd · Drop %d/4" % (kind + 1), "Leucht-Pickup + Ring", zid)

	# Exfiltration Radio Beacon (live model from exfil.gd!).
	var ex_p := Vector3(26.5, 0.0, 94.5)
	_add_pad(ex_p, 2.2, 2.0, "5ae89e")
	showcase_exfil = ExfilScript.new()
	showcase_exfil.spot = ex_p + U * 0.025
	showcase_exfil._build_beacon(proxy)
	_add_plaque(ex_p + Z * 1.85, "EXFIL-FUNKGERÄT", "exfil.gd · Evakuierung", "0.5×1.9×0.4 m · Welle 15+", zid)


func _build_zone_8_characters_and_zombies():
	var zid := 7
	_add_zone_header(
		zid, "ZONE 8", "Figuren, Mannequins & Zombies",
		"1950er-Mannequins · 4× Infizierter · Läufer · Zünder · Rufer · Echogeber · Kletterer · Brecher · Lotsin · Taucher",
		Vector3(0.0, 0.0, 100.5),
		Vector3(0.0, 2.1, 113.5),
		Vector3(0.0, 1.2, 106.5),
		"e0635a"
	)
	_add_scale_post(Vector3(-42.0, 0.0, 106.5))

	# 1950s Male & Female Mannequins.
	var man_specs := [
		["mannequin m c94f3d", "MANNEQUIN MANN", "town.gd · 1950er Dad", -36.0, "mannequin head m"],
		["mannequin f 2c8c83", "MANNEQUIN FRAU", "town.gd · 1950er Mom", -31.2, "mannequin head f"],
	]
	for ms in man_specs:
		_place_cached_centered(Vector3(ms[3], 0.0, 106.5), ms[0], ms[1], ms[2], null, zid, 0.0, Vector3.ONE, 1.8, 0.85, true, H.cache[ms[4]])

	# All 12 Zombie archetypes / outfits cleanly aligned in parade formation!
	var zspecs := [
		["Infizierter", 0, "INFIZIERTER · FIELD", "actors.gd · Variante 1", -25.2],
		["Infizierter", 1, "INFIZIERTER · GUARD", "actors.gd · Feldhelm", -20.6],
		["Infizierter", 2, "INFIZIERTER · FITTER", "actors.gd · Mütze", -16.0],
		["Infizierter", 3, "INFIZIERTER · ORDERLY", "actors.gd · Variante 4", -11.4],
		["Läufer", 0, "LÄUFER", "actors.gd · Sprint-Typ", -6.4],
		["Zünder", 0, "ZÜNDER", "actors.gd · Explosiv", -1.4],
		["Rufer", 0, "RUFER", "actors.gd · Spezial", 3.6],
		["Echogeber", 0, "ECHOGEBER (BOSS)", "actors.gd · Boss (1,55×)", 8.6],
		["Kletterer", 0, "KLETTERER", "actors.gd · Gasmaske", 14.0],
		["Brecher", 0, "BRECHER", "actors.gd · Schwer (1,24×)", 19.2],
		["Lotsin", 0, "LOTSIN (BOSS)", "actors.gd · Boss (1,55×)", 25.2],
		["Taucher", 0, "TAUCHER (BOSS)", "actors.gd · Messinghelm (1,55×)", 31.8],
	]
	for zs in zspecs:
		var zp := Vector3(zs[4], 0.0, 106.5)
		var is_big: bool = zs[0] in ["Brecher", "Echogeber", "Lotsin", "Taucher"]
		_add_pad(zp, 2.4 if is_big else 1.8, 2.4 if is_big else 1.8, "6e3535" if is_big else "4a5256")
		var z: Dictionary = Actors.zombie(self, zs[0], zp + U * 0.025, 1.0, zs[1])
		# Actors face -Z by default; turn PI so every zombie faces +Z directly toward the viewer!
		z.node.rotation.y = PI
		Actors.animate(z, 0.016, 0.0)
		showcase_zombies.append(z)
		_add_plaque(zp + Z * (2.05 if is_big else 1.75), zs[2], zs[3], "Skala %.2f× · live" % z.scale, zid)


func build(value: int = 9214):
	map_seed = value
	rng.seed = value
	scenery.seed = 2325
	frames = {-1: Basis(U, PI - 0.33), 1: Basis(U, 0.257), 0: I}
	add_child(solid_body)
	_init_materials()
	_ensure_town_cache()
	atmosphere()
	sunlight()
	Detail.apply_aa(get_viewport(), 2, RenderingServer.get_current_rendering_method() == "gl_compatibility", self)

	zones.clear()
	catalog.clear()
	showcase_zombies.clear()
	showcase_powerups.clear()
	showcase_boxes.clear()

	_build_exhibition_ground()
	_build_zone_1_vegetation()
	_build_zone_2_rocks_and_materials()
	_build_zone_3_street_and_architecture()
	_build_zone_4_vehicles()
	_build_zone_5_garden_and_firehouse()
	_build_zone_6_interiors()
	_build_zone_7_gameplay_objects()
	_build_zone_8_characters_and_zombies()
	# Commit all batched Yard/Town geometry (utility poles, wall swatches, swing, ammo crate, power switch, fences)!
	bake()

	# Warm overhead showcase accent lamps along the avenue for clear Night (Entwurf 3) inspection!
	for lz in [-25.0, -6.0, 12.0, 32.0, 52.0, 71.0, 90.0, 106.0]:
		for lx in [-24.0, 0.0, 24.0]:
			light(Vector3(lx, 6.2, lz), "ffe2b4", 1.15, 22.0)

	# Default to crisp Midday daylight (index 0 in TOD_MODES -> mode 1).
	tod_index = 0
	apply_time_of_day(TOD_MODES[tod_index])
	set_detail(not town_surfaces.compact)
	teleport_zone(0)


func cycle_tod(step_dir: int = 1):
	tod_index = posmod(tod_index + step_dir, TOD_MODES.size())
	apply_time_of_day(TOD_MODES[tod_index])


func tod_label() -> String:
	return TOD_LABELS.get(TOD_MODES[tod_index], "Mittag")


func toggle_grid():
	grid_visible = not grid_visible
	if is_instance_valid(grid_node):
		grid_node.visible = grid_visible


func teleport_zone(idx: int):
	if zones.is_empty():
		return
	active_zone = posmod(idx, zones.size())
	var z = zones[active_zone]
	eye_pos = z.cam_pos
	if not fly_mode:
		eye_pos.y = 1.68
	yaw = z.yaw
	pitch = z.pitch
	velocity_y = 0.0
	target_fov = 72.0


func sync_camera(body_node: Node3D, cam_node: Camera3D):
	if not is_instance_valid(body_node) or not is_instance_valid(cam_node):
		return
	body_node.position = Vector3(eye_pos.x, eye_pos.y - 1.68, eye_pos.z)
	body_node.rotation = Vector3(0.0, yaw, 0.0)
	cam_node.position = Vector3(0.0, 1.68, 0.0)
	cam_node.rotation = Vector3(pitch, 0.0, 0.0)
	cam_node.fov = target_fov
	body_node.reset_physics_interpolation()
	cam_node.reset_physics_interpolation()


func nearest_exhibit() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 14.0
	var fwd := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)).normalized()
	for item in catalog:
		var delta: Vector3 = item.pos - eye_pos
		var d := delta.length()
		if d > 18.0:
			continue
		var align := fwd.dot(delta.normalized())
		var score := d * (1.35 - 0.55 * maxf(0.0, align))
		if score < best_d:
			best_d = score
			best = item
	return best


func tick_showcase(dt: float, body_node: Node3D, cam_node: Camera3D, look_sens: float = 0.0021):
	# Gentle live showcase animations (pausable via P).
	if not anim_paused:
		for z in showcase_zombies:
			Actors.animate(z, dt, 0.0)
		for drop in showcase_powerups:
			if is_instance_valid(drop.spin):
				drop.spin.rotate_y(dt * 1.4)
			if is_instance_valid(drop.node):
				drop.age += dt
				drop.node.position.y = drop.pos.y + sin(drop.age * 2.6) * 0.08
		for bentry in showcase_boxes:
			if bentry.open and is_instance_valid(bentry.box):
				bentry.box.tick_beacon(dt)

	if show_pause_bar:
		return

	# Smooth keyboard movement (Walk mode at authentic eye height OR Free-Fly mode via F).
	var move_2d := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_2d.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_2d.y -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_2d.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_2d.x -= 1.0
	if move_2d.length() > 1.0:
		move_2d = move_2d.normalized()

	var speed := 8.5
	if Input.is_key_pressed(KEY_SHIFT):
		speed = 21.0
	elif Input.is_key_pressed(KEY_ALT) or Input.is_key_pressed(KEY_CTRL):
		speed = 2.6

	var horiz_fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var horiz_right := Vector3(cos(yaw), 0.0, -sin(yaw))
	if fly_mode:
		var fly_fwd := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)).normalized()
		var move_3d := fly_fwd * move_2d.y + horiz_right * move_2d.x
		if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_E):
			move_3d.y += 1.0
		if Input.is_key_pressed(KEY_C) or Input.is_key_pressed(KEY_Q):
			move_3d.y -= 1.0
		if move_3d.length() > 1.0:
			move_3d = move_3d.normalized()
		eye_pos += move_3d * speed * dt
		eye_pos.y = clampf(eye_pos.y, 0.45, 42.0)
	else:
		eye_pos += (horiz_fwd * move_2d.y + horiz_right * move_2d.x) * speed * dt
		var crouching := Input.is_key_pressed(KEY_C) or Input.is_key_pressed(KEY_Q)
		crouch_blend = move_toward(crouch_blend, 1.0 if crouching else 0.0, dt * 8.0)
		var stand_h := lerpf(1.68, 0.96, crouch_blend)
		if Input.is_key_pressed(KEY_SPACE) and eye_pos.y <= stand_h + 0.02:
			velocity_y = 6.2
		velocity_y -= 18.0 * dt
		eye_pos.y += velocity_y * dt
		if eye_pos.y < stand_h:
			eye_pos.y = stand_h
			velocity_y = 0.0

	eye_pos.x = clampf(eye_pos.x, FLOOR_MIN_X - 8.0, FLOOR_MAX_X + 8.0)
	eye_pos.z = clampf(eye_pos.z, FLOOR_MIN_Z - 12.0, FLOOR_MAX_Z + 12.0)

	# Smooth right-click precision zoom.
	var desired_fov := clampf(target_fov * 0.48, 18.0, 42.0) if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) else target_fov
	if is_instance_valid(cam_node):
		cam_node.fov = lerpf(cam_node.fov, desired_fov, minf(1.0, dt * 12.0))
	if is_instance_valid(body_node) and is_instance_valid(cam_node):
		body_node.position = Vector3(eye_pos.x, eye_pos.y - 1.68, eye_pos.z)
		body_node.rotation = Vector3(0.0, yaw, 0.0)
		cam_node.position = Vector3(0.0, 1.68, 0.0)
		cam_node.rotation = Vector3(pitch, 0.0, 0.0)

	# Track nearest zone automatically as the user walks down the exhibition plaza.
	var closest_z := active_zone
	var best_zd := INF
	for i in zones.size():
		var zd := absf(eye_pos.z - zones[i].look_at.z)
		if zd < best_zd:
			best_zd = zd
			closest_z = i
	active_zone = closest_z


func handle_input(e: InputEvent, look_sens: float) -> String:
	if e is InputEventMouseMotion and not show_pause_bar:
		var z_mul := clampf(target_fov / 72.0, 0.25, 1.1)
		yaw -= e.relative.x * look_sens * z_mul
		pitch = clampf(pitch - e.relative.y * look_sens * z_mul, -1.42, 1.42)
		return "handled"
	if e is InputEventMouseButton and e.pressed:
		if not show_pause_bar:
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				target_fov = clampf(target_fov - 6.0, 20.0, 88.0)
				return "handled"
			if e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				target_fov = clampf(target_fov + 6.0, 20.0, 88.0)
				return "handled"
		return ""
	if not (e is InputEventKey and e.pressed and not e.echo):
		return ""
	match e.keycode:
		KEY_ESCAPE:
			show_pause_bar = not show_pause_bar
			return "toggle_pause"
		KEY_F:
			fly_mode = not fly_mode
			velocity_y = 0.0
			return "redraw"
		KEY_T, KEY_N:
			cycle_tod(1)
			return "redraw"
		KEY_G:
			toggle_grid()
			return "redraw"
		KEY_P:
			anim_paused = not anim_paused
			return "redraw"
		KEY_H:
			hud_visible = not hud_visible
			return "redraw"
		KEY_TAB:
			teleport_zone(active_zone + (-1 if e.shift_pressed else 1))
			return "teleport"
		KEY_PAGEDOWN:
			teleport_zone(active_zone + 1)
			return "teleport"
		KEY_PAGEUP:
			teleport_zone(active_zone - 1)
			return "teleport"
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8:
			teleport_zone(e.keycode - KEY_1)
			return "teleport"
		KEY_BACKSPACE:
			return "close"
	return ""
