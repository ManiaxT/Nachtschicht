extends RefCounted

# Unified loader for Blender 4.5 weapon exterior shells (deflate+base64 packed).
# Joins directly into existing Workshop batches preserving material IDs (UV.x)
# and per-assembly vertex AO (COLOR.a) with zero extra nodes or draw calls.
const Classes = {
	"pistols": preload("res://weapon_shells_pistols.gd"),
	"smgs": preload("res://weapon_shells_smgs.gd"),
	"shotguns": preload("res://weapon_shells_shotguns.gd"),
	"rifles": preload("res://weapon_shells_rifles.gd"),
	"snipers": preload("res://weapon_shells_snipers.gd"),
	"heavy": preload("res://weapon_shells_heavy.gd"),
}

static var index: Dictionary = {}
static var decoded: Dictionary = {}

static func _ensure_index():
	if not index.is_empty():
		return
	for cls_name in Classes:
		var mod = Classes[cls_name]
		if mod == null:
			continue
		for style in mod.SHELLS:
			index[style] = mod.SHELLS[style]

static func has(style: String) -> bool:
	_ensure_index()
	return index.has(style)

static func _decode_assembly(style: String, part_name: String) -> Array:
	var key = style + "/" + part_name
	if decoded.has(key):
		return decoded[key]
	_ensure_index()
	if not index.has(style):
		return []
	var table: Dictionary = index[style]
	if not table.has(part_name):
		return []
	var entry: Array = table[part_name]
	var raw_len: int = int(entry[0])
	var chunks: Array = entry[1]
	var raw: PackedByteArray = Marshalls.base64_to_raw("".join(chunks)).decompress(raw_len, FileAccess.COMPRESSION_DEFLATE)
	if raw.size() != raw_len:
		push_error("Corrupt weapon shell %s (%d != %d)" % [key, raw.size(), raw_len])
		return []

	var off: int = 0
	var p_count: int = raw.decode_u16(off)
	off += 2
	var pieces: Array = []
	pieces.resize(p_count)
	for pi in p_count:
		var r: int = raw[off]
		var g: int = raw[off + 1]
		var b: int = raw[off + 2]
		var kind: int = raw[off + 3]
		var v_count: int = raw.decode_u16(off + 4)
		var i_count: int = raw.decode_u32(off + 6)
		off += 10
		var col: Color = Color(r / 255.0, g / 255.0, b / 255.0, 1.0)
		var pos: PackedVector3Array = PackedVector3Array()
		var nrm: PackedVector3Array = PackedVector3Array()
		var ao: PackedFloat32Array = PackedFloat32Array()
		pos.resize(v_count)
		nrm.resize(v_count)
		ao.resize(v_count)
		for vi in v_count:
			var px: int = raw.decode_s32(off)
			var py: int = raw.decode_s32(off + 4)
			var pz: int = raw.decode_s32(off + 8)
			var nx: int = raw.decode_s16(off + 12)
			var ny: int = raw.decode_s16(off + 14)
			var nz: int = raw.decode_s16(off + 16)
			var va: int = raw[off + 18]
			off += 19
			pos[vi] = Vector3(px, py, pz) * 0.00001
			nrm[vi] = Vector3(nx, ny, nz).normalized()
			ao[vi] = va / 255.0
		var idxs: PackedInt32Array = PackedInt32Array()
		idxs.resize(i_count)
		for ii in i_count:
			idxs[ii] = raw.decode_u16(off)
			off += 2
		pieces[pi] = [col, float(kind), pos, nrm, ao, idxs]
	decoded[key] = pieces
	return pieces

static func append(m, style: String, part_name: String) -> bool:
	var pieces: Array = _decode_assembly(style, part_name)
	if pieces.is_empty():
		return false
	for piece in pieces:
		var col: Color = piece[0]
		var kind: float = piece[1]
		var pos: PackedVector3Array = piece[2]
		var nrm: PackedVector3Array = piece[3]
		var ao: PackedFloat32Array = piece[4]
		var idxs: PackedInt32Array = piece[5]
		var first: int = m.verts.size()
		m.tag = Vector2(kind, 0.0)
		for i in pos.size():
			m.tint = Color(col.r, col.g, col.b, ao[i])
			m.vertex(pos[i], nrm[i])
		for idx in idxs:
			m.indices.append(first + idx)
	return true

# Reserve UV.y in [4, 5] for upgraded Blender weapon shells & clean material finish.
static func finish(m):
	for i in m.tags.size():
		m.tags[i].y += 4.0
