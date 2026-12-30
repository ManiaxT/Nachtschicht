extends SceneTree
# After build_m4_arms.py run godot --headless --path Nachtschicht --script ../tools/import_m4_arms.gd
# Bake the Blender bind mesh, shader tags, skin and sampled rotations together.
func point(v):
	return Vector3(v[0],v[1],v[2])

func _initialize():
	for lod in ["low","high"]:
		var data=JSON.parse_string(FileAccess.get_file_as_string("res://../tmp/fp_"+lod+".json"))
		var mesh=ArrayMesh.new()
		for side in 2:
			var arm=data.arms[side]
			var arrays=[]
			arrays.resize(Mesh.ARRAY_MAX)
			var pos=PackedVector3Array()
			var normal=PackedVector3Array()
			var tags=PackedVector2Array()
			var tint=PackedColorArray()
			var ids=PackedInt32Array()
			var weights=PackedFloat32Array()
			for vertex in arm.vertices:
				pos.append(point(vertex[0]))
				normal.append(point(vertex[1]))
				var entry=data.palette[int(vertex[2])]
				tint.append(Color(entry[1]))
				tags.append(Vector2(entry[2],0))
				var total=0.
				for i in 4:
					var item=vertex[3][i] if i<vertex[3].size() else [0,0.]
					ids.append(int(item[0]))
					weights.append(item[1])
					total+=item[1]
				assert(absf(total-1.)<.00001)
			arrays[Mesh.ARRAY_VERTEX]=pos
			arrays[Mesh.ARRAY_NORMAL]=normal
			arrays[Mesh.ARRAY_COLOR]=tint
			arrays[Mesh.ARRAY_TEX_UV]=tags
			arrays[Mesh.ARRAY_BONES]=ids
			arrays[Mesh.ARRAY_WEIGHTS]=weights
			arrays[Mesh.ARRAY_INDEX]=PackedInt32Array(arm.indices)
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			var poses={}
			for label in data.poses:
				var rotations=[]
				for q in data.poses[label][side]:
					rotations.append(Quaternion(q[0],q[1],q[2],q[3]).normalized())
				poses[label]=rotations
			mesh.set_meta("poses"+str(side),poses)
			mesh.set_meta("layout"+str(side),arm.layout)
		var path="res://m4_arms_"+lod+".res"
		if ResourceSaver.save(mesh,path,ResourceSaver.FLAG_COMPRESS)!=OK:
			quit(1)
			return
		print("Saved ",path)
	quit()
