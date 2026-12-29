extends SceneTree
func _initialize():
	var builder=preload("res://interiors.gd").new()
	var failed=false
	for side in [-1,1]:
		var last=0
		for level in 3:
			var mesh=builder.kitchen_mesh(side,level)
			var arrays=mesh.surface_get_arrays(0)
			var count=arrays[Mesh.ARRAY_INDEX].size()/3
			var bad=0
			for n in arrays[Mesh.ARRAY_NORMAL]:
				if not n.is_finite() or n.length()<.95: bad+=1
			print("House ",side," ",["A","B","C"][level]," triangles ",count," invalid normals ",bad)
			if bad or count<=last or count>23764*1.15: failed=true
			last=count
	quit(1 if failed else 0)
