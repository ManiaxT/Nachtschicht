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

const Rig=preload("res://reload_rig.gd")
const Pistol=preload("res://pistol_motion.gd")

# Sample all attachment IDs, including dual pistols, with the mechanism
# displaced. Test the weapon surfaces separately from the glove mesh.
func animate(model,g,t):
	var clip=model.get_node("Magazine")
	var slide=model.get_node("Slide")
	Guns.firing_hand(model,g,false)
	if g.akimbo:
		Rig.dual(model,t,false,g.style=="revolver",true,0.,true)
	else:
		var parent=model.get_node("Action") if g.style in ["pump","ksg","double_barrel"] else model
		var point=Guns.support_hand(parent,g,Guns.mounts.get(g.id,Vector3.ZERO),g.atts.underbarrel,false)
		if Pistol.supported(g): Pistol.pose(model,clip,slide,t,true,g.atts.magazine,0.,true)
		else: Rig.new(model,g,point).pose(t,true,3)
		parent.get_node("SupportHand").hide()
	model.get_node("TriggerHand").hide()

func _initialize():
	call_deferred("run")

func run():
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0]):
		push_error("Run tests/weapon_surfaces.py with a Godot executable.")
		quit(1)
		return
	var motion=args.has("motion")
	for preset in (6 if motion else PRESETS.size()):
		for id in 32:
			var opts=PRESETS[preset].duplicate() if preset<5 else {"stock":4}
			if motion: opts.ammo=preset
			var g=Rules.gun(id,opts)
			var model=Guns.model(root,g,true,"605f49",not args.has("low"))
			if motion: animate(model,g,[.24,.39,.53,.64,.84,.89][preset])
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
