extends RefCounted
# Decodes pre-baked Blender 4.5 Variant C outdoor flora hero meshes into Workshop.cache
# and stamps compact botanical components (hedge sprigs, yucca blades, border cobblestones).

const H = preload("res://workshop.gd")
const C = preload("res://material_library.gd")
const FO = preload("res://flora_objects.gd")
const P = preload("res://house_plants.gd")

static func ensure(key: String) -> ArrayMesh:
	if H.cache.has(key) and H.cache[key] != null:
		return H.cache[key]
	if not FO.HERO_MESHES.has(key):
		push_error("Missing Blender hero flora mesh: " + key)
		return null
	var entry: Array = FO.HERO_MESHES[key]
	var raw_len: int = int(entry[0])
	var b64: String = "".join(entry[1])
	var raw: PackedByteArray = Marshalls.base64_to_raw(b64).decompress(raw_len, FileAccess.COMPRESSION_DEFLATE)
	if raw.size() != raw_len:
		push_error("Corrupt flora mesh buffer for %s (%d != %d)" % [key, raw.size(), raw_len])
		return null

	var v_count: int = raw.decode_u32(0)
	var i_count: int = raw.decode_u32(4)
	var pos_off: int = 8
	var norm_off: int = pos_off + v_count * 12
	var col_off: int = norm_off + v_count * 12
	var uv_off: int = col_off + v_count * 4
	var idx_off: int = uv_off + v_count * 2

	var pos_f: PackedFloat32Array = raw.slice(pos_off, norm_off).to_float32_array()
	var norm_f: PackedFloat32Array = raw.slice(norm_off, col_off).to_float32_array()
	var idx_i: PackedInt32Array = raw.slice(idx_off, idx_off + i_count * 4).to_int32_array()

	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	verts.resize(v_count)
	normals.resize(v_count)
	colors.resize(v_count)
	uvs.resize(v_count)

	for i in v_count:
		var k := i * 3
		verts[i] = Vector3(pos_f[k], pos_f[k + 1], pos_f[k + 2])
		normals[i] = Vector3(norm_f[k], norm_f[k + 1], norm_f[k + 2])
		var ck := col_off + i * 4
		colors[i] = Color(raw[ck] / 255.0, raw[ck + 1] / 255.0, raw[ck + 2] / 255.0, 1.0)
		var uk := uv_off + i * 2
		uvs[i] = Vector2(float(raw[uk]), raw[uk + 1] / 255.0)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx_i

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	H.cache[key] = mesh
	return mesh

static func hedge_sprig(m, origin: Vector3, rot: Basis, scale_v: Vector3, tint):
	P.add_mesh(m, origin, rot, scale_v, FO.HEDGE_SPRIG_XYZ, FO.HEDGE_SPRIG_TRIS, tint, C.LEAF)

static func yucca_blade(m, origin: Vector3, rot: Basis, scale_v: Vector3, tint):
	P.add_mesh(m, origin, rot, scale_v, FO.YUCCA_BLADE_XYZ, FO.YUCCA_BLADE_TRIS, tint, C.LEAF)

static func border_rock(m, origin: Vector3, rot: Basis, scale_v: Vector3, alt: bool, tint):
	if alt:
		P.add_mesh(m, origin, rot, scale_v, FO.BORDER_ROCK_B_XYZ, FO.BORDER_ROCK_B_TRIS, tint, C.CONCRETE)
	else:
		P.add_mesh(m, origin, rot, scale_v, FO.BORDER_ROCK_A_XYZ, FO.BORDER_ROCK_A_TRIS, tint, C.CONCRETE)
