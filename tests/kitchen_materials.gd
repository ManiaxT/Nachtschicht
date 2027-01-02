extends SceneTree

const C=preload("res://material_library.gd")
const H=preload("res://workshop.gd")
var failures=0

func check(ok,label):
	if not ok:
		push_error(label)
		failures+=1

func _initialize():
	run.call_deferred()

func run():
	var town=preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)
	var mat=C.material()
	check(mat.get_shader_parameter("pattern")==H.pattern and H.pattern!=null,"Missing material pattern")
	check(C.PROFILES.size()==C.SEALED_CONCRETE+1,"Profile count")
	for row in C.PROFILES:
		for value in row: check(value>=0 and value<=1,"Profile outside 0..1")
	for kind in [H.CHROME,H.ENAMEL,H.GLASS,C.CERAMIC,C.PAPER]:
		check(C.PROFILES[kind][2]==0,"Unexpected colour grain "+str(kind))
	var args=OS.get_cmdline_user_args()
	var suffix="" if args.has("--kitchen-a") else (" B" if args.has("--kitchen-b") else " C")
	if suffix==" C":
		if RenderingServer.get_current_rendering_method()=="gl_compatibility":
			check(town.has_node("KitchenAA") and town.get_node("KitchenAA").visible,"Missing edge filter")
		else:
			check(root.screen_space_aa==Viewport.SCREEN_SPACE_AA_FXAA,"Missing FXAA")
	for s in [-1,1]:
		var kitchen=H.cache["kitchen C "+str(s)+suffix]
		var living=H.cache["living room "+str(s)]
		var ids={}
		for uv in kitchen.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
			ids[roundi(uv.x)]=true
		for id in ids: check(id>=0 and id<C.PROFILES.size(),"Unknown profile "+str(id))
		for id in [H.STEEL,H.CHROME,H.ENAMEL,H.GLASS,H.WOOD,H.CLOTH,C.LACQUER,C.CERAMIC,C.TILE,C.PAPER,C.BAKELITE,C.FRUIT]:
			check(ids.has(id),"Unused kitchen profile "+str(id))
		var found=0
		for node in town.get_children():
			if node is MeshInstance3D and node.mesh==living:
				check(node.material_override==mat,"Missing shared interior finish")
				for child in node.get_children():
					if child is MeshInstance3D and child.mesh==kitchen and child.material_override==mat:
						found+=1
		check(found==1,"Expected one kitchen batch "+str(s))
		print("House ",s," kitchen surface types ",ids.size())
	for code in ["efe5cd","407574","374457","kitchen_laminate"]:
		var panel=town.material(code)
		check(panel.shader==C.FINISH and panel.get_shader_parameter("fixed_kind")== (C.LAMINATE if code=="kitchen_laminate" else C.FLOOR_TILE),code)
	check(town.material(town.CREAM).shader!=C.FINISH,"Cream override outside kitchen")
	print("Kitchen material failures ",failures)
	quit(1 if failures else 0)
