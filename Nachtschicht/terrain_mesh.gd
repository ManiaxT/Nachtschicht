extends RefCounted
# Decodes Blender 4.5 stratified Mojave sandstone outcrops from terrain_objects.gd
# into cached ArrayMeshes compatible with material_library.gd (exterior_material / Variant C).

const H = preload("res://workshop.gd")
const TO = preload("res://terrain_objects.gd")


static func _decode(chunks: Array, expected_bytes: int) -> PackedByteArray:
	var raw := Marshalls.base64_to_raw("".join(chunks))
	return raw.decompress(expected_bytes, FileAccess.COMPRESSION_DEFLATE)


static func _spec(key: String) -> Array:
	match key:
		"desert rock a":
			return [TO.DESERT_ROCK_A_TRIS, TO.DESERT_ROCK_A_POS, TO.DESERT_ROCK_A_NRM, TO.DESERT_ROCK_A_COL, TO.DESERT_ROCK_A_UV]
		"desert rock b":
			return [TO.DESERT_ROCK_B_TRIS, TO.DESERT_ROCK_B_POS, TO.DESERT_ROCK_B_NRM, TO.DESERT_ROCK_B_COL, TO.DESERT_ROCK_B_UV]
		_:
			return [TO.DESERT_ROCK_C_TRIS, TO.DESERT_ROCK_C_POS, TO.DESERT_ROCK_C_NRM, TO.DESERT_ROCK_C_COL, TO.DESERT_ROCK_C_UV]


static func ensure(key: String) -> ArrayMesh:
	if H.cache.has(key) and H.cache[key] != null:
		return H.cache[key]
	var spec: Array = _spec(key)
	var tris: int = int(spec[0])
	var vcount: int = tris * 3
	var pos_b := _decode(spec[1], vcount * 12)
	var nrm_b := _decode(spec[2], vcount * 12)
	var col_b := _decode(spec[3], vcount * 4)
	var uv_b := _decode(spec[4], vcount * 8)

	var verts := pos_b.to_vector3_array()
	var norms := nrm_b.to_vector3_array()
	var uvs := uv_b.to_vector2_array()
	var cols := PackedColorArray()
	cols.resize(vcount)
	for i in vcount:
		var o := i * 4
		cols[i] = Color(col_b[o] / 255.0, col_b[o + 1] / 255.0, col_b[o + 2] / 255.0, 1.0)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	H.cache[key] = mesh
	return mesh
