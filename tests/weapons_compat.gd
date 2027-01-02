extends SceneTree
# Exercise ALL 32 weapons across base, attachments, Akimbo, all 12 camos & both PaP skins.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const WeaponShell=preload("res://weapon_shell.gd")
const Workshop=preload("res://workshop.gd")

var failures=0
var checks=0
var max_tris=0
var max_tris_label=""

func check(ok,msg):
	checks+=1
	if ok: return
	failures+=1
	if failures<=20: printerr("FAIL: ",msg)

func _initialize():
	run.call_deferred()

func tri_count(node):
	var total=0
	for child in node.find_children("*","MeshInstance3D",true,false):
		if not child.is_visible_in_tree() or not child.mesh: continue
		total+=child.mesh.get_faces().size()/3
	return total

func run():
	var noise=FastNoiseLite.new()
	noise.frequency=.0105
	var img=noise.get_seamless_image(64,64)
	img.generate_mipmaps()
	Workshop.pattern=ImageTexture.create_from_image(img)

	for id in Rules.NAMES.size():
		var spec=Arsenal.spec(id)
		if id!=16:
			check(WeaponShell.has(spec.style),"missing WeaponShell for "+spec.style)
		var configs=[
			{},
			{"optic":1,"muzzle":1,"underbarrel":1,"magazine":1,"stock":1},
			{"optic":2,"muzzle":2,"underbarrel":2,"magazine":2,"stock":2},
			{"optic":3,"muzzle":3,"underbarrel":3,"magazine":3,"stock":3},
		]
		if id<5:
			configs.append({"optic":1,"muzzle":2,"underbarrel":1,"magazine":2,"stock":4})
		for cfg in configs:
			var g=Rules.gun(id,cfg)
			var base_sight=Guns.sight_height(g)
			var bounds=Guns.bounds_z(g)
			check(is_finite(base_sight) and base_sight>.02,"%s sight height %.4f"%[spec.style,base_sight])
			check(is_finite(bounds.x) and is_finite(bounds.y) and bounds.x<bounds.y,"%s bounds %s"%[spec.style,str(bounds)])
			var model=Guns.model(root,g,true)
			var tris=tri_count(model)
			if tris>max_tris:
				max_tris=tris
				max_tris_label="%s %s"%[spec.style,str(cfg)]
			check(tris>=500 and tris<=32000,"%s tris out of range: %d (%s)"%[spec.style,tris,str(cfg)])
			for child in model.find_children("*","MeshInstance3D",true,false):
				if child.mesh:
					var bb=child.mesh.get_aabb()
					check(bb.position.is_finite() and bb.size.is_finite(),"%s bad aabb"%spec.style)
			model.free()

		# Camos 0..11 + all PaP skins (Galaxy, Energierisse & Hochspannung) + Overclock dual-element
		for camo_id in range(0,12):
			var g=Rules.gun(id,{})
			g.camo=camo_id
			var model=Guns.model(root,g,true)
			check(model!=null,"%s camo %d failed"%[spec.style,camo_id])
			model.free()
		for pap in [1,2,3]:
			var g=Rules.gun(id,{"pap_skin":pap})
			g.level=3
			g.infusion=pap
			var model=Guns.model(root,g,true)
			check(model!=null,"%s pap %d failed"%[spec.style,pap])
			model.free()
		var oc_g=Rules.gun(id,{"pap_skin":3})
		oc_g.level=20
		oc_g.oc_level=10
		oc_g.infusion=1
		oc_g.infusion2=2
		var oc_model=Guns.model(root,oc_g,true)
		check(oc_model!=null,"%s overclock dual failed"%spec.style)
		oc_model.free()

	print("Weapons compat: %d checks, max tris %d (%s), failures %d"%[checks,max_tris,max_tris_label,failures])
	quit(1 if failures else 0)
