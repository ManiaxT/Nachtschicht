extends SceneTree
# Run after build_partner.py in Blender 4.5. Preserve vertex groups, normals and dye IDs.
func vector(v):
	return Vector3(v[0],v[1],v[2])

func _initialize():
	var path="res://../tmp/partner.json"
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	var mesh=ArrayMesh.new()
	mesh.set_meta("layout",data.layout)
	mesh.set_meta("source_hash",FileAccess.get_sha256(path))
	for level in ["low","high"]:
		var part=data[level]
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		var points=PackedVector3Array()
		var normals=PackedVector3Array()
		var tags=PackedVector2Array()
		var weights=PackedFloat32Array()
		var bones=PackedInt32Array()
		var colors=PackedColorArray()
		for v in part.vertices:
			points.append(vector(v[0]))
			normals.append(vector(v[1]))
			var entry=data.palette[int(v[2])]
			colors.append(Color(entry[1]))
			tags.append(Vector2(entry[2],v[2]))
			var sum=0.
			for i in 4:
				var pair=v[3][i] if i<v[3].size() else [0,0.]
				bones.append(int(pair[0]))
				weights.append(pair[1])
				sum+=pair[1]
			assert(absf(sum-1.)<.00001)
		arrays[Mesh.ARRAY_VERTEX]=points
		arrays[Mesh.ARRAY_NORMAL]=normals
		arrays[Mesh.ARRAY_TEX_UV]=tags
		arrays[Mesh.ARRAY_COLOR]=colors
		arrays[Mesh.ARRAY_BONES]=bones
		arrays[Mesh.ARRAY_WEIGHTS]=weights
		arrays[Mesh.ARRAY_INDEX]=PackedInt32Array(part.indices)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		print(level," ",part.indices.size()/3," tris")
	quit(ResourceSaver.save(mesh,"res://partner.res",ResourceSaver.FLAG_COMPRESS))
