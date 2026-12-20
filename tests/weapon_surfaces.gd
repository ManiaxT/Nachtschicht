extends SceneTree
# Export visible triangles in model space for weapon_surfaces.py. No profile is loaded.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const PRESETS=[
	{},
	{"optic":2,"underbarrel":2,"muzzle":2,"stock":2,"magazine":2},
	{"optic":4,"underbarrel":1,"muzzle":3,"stock":3,"magazine":3},
	{"optic":1,"underbarrel":3,"muzzle":1,"stock":1,"magazine":1},
	{"optic":3,"muzzle":4,"underbarrel":4},
]

func _initialize():
	call_deferred("run")

func run():
	var args=OS.get_cmdline_user_args()
	if args.size()!=1 or not DirAccess.dir_exists_absolute(args[0]):
		push_error("Run tests/weapon_surfaces.py with a Godot executable.")
		quit(1)
		return
	for preset in PRESETS.size():
		for id in 32:
			var model=Guns.model(root,Rules.gun(id,PRESETS[preset]),true)
			var path=args[0].path_join("%02d_%d.bin"%[id,preset])
			var f=FileAccess.open(path,FileAccess.WRITE)
			if not f:
				push_error(path)
				quit(1)
				return
			for mesh in model.find_children("*","MeshInstance3D",true,false):
				if not mesh.is_visible_in_tree() or not mesh.mesh is ArrayMesh: continue
				for surface in mesh.mesh.get_surface_count():
					var a=mesh.mesh.surface_get_arrays(surface)
					var verts=mesh.global_transform*a[Mesh.ARRAY_VERTEX]
					var indices=a[Mesh.ARRAY_INDEX]
					if not indices: continue
					f.store_32(verts.size())
					f.store_32(indices.size())
					f.store_buffer(verts.to_byte_array())
					f.store_buffer(indices.to_byte_array())
			f.close()
			model.free()
	quit()
