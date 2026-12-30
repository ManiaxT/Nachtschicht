extends SceneTree

class Sample:
	extends "res://game.gd"
	const UI=preload("res://coop_ui.gd")

	func verify():
		var render=DisplayServer.get_name()!="headless"
		var saved=ConfigFile.new()
		for value in [null,"unknown",Vector3i(6,0,0),Vector3i(0,-1,0),Vector3i(0,0,5)]:
			if value!=null: saved.set_value("profil","outfit",value)
			coop.restore_outfit(saved)
			if coop.outfit!=Vector3i.ZERO: return fail("invalid outfit")
		coop.lobby()
		coop.input_fields[0].text="Test"
		UI.action(coop,"outfit")
		if not coop.preview or coop.input_fields[0].visible: return fail("open")
		if render: await screenshot("outfit_field",7)
		UI.action(coop,"pick/0/1")
		UI.action(coop,"pick/1/1")
		UI.action(coop,"pick/2/4")
		if render: await screenshot("outfit_winter",5)
		UI.action(coop,"zoom")
		if render: await screenshot("outfit_recon",5)
		UI.action(coop,"pick/0/2")
		UI.action(coop,"pick/1/2")
		UI.action(coop,"pick/2/3")
		if render: await screenshot("outfit_urban",5)
		UI.action(coop,"rotate")
		if render: await screenshot("outfit_back",5)
		UI.action(coop,"save")
		if not coop.input_fields[0].visible or coop.input_fields[0].text!="Test": return fail("fields")
		if coop.outfit!=Vector3i(2,2,3) or coop.preview: return fail("apply")
		coop.write_outfit(saved)
		var copy=ConfigFile.new()
		if copy.parse(saved.encode_to_text())!=OK: return fail("config")
		coop.outfit=Vector3i.ZERO
		coop.restore_outfit(copy)
		if coop.outfit!=Vector3i(2,2,3): return fail("save")
		UI.action(coop,"outfit")
		UI.action(coop,"reset")
		if coop.preview.look!=Vector3i.ZERO: return fail("reset")
		UI.action(coop,"cancel")
		if coop.outfit!=Vector3i(2,2,3): return fail("cancel")
		print("PASS outfit preview, apply, reset, cancel, profile and invalid values")
		coop.leave()
		start(654)
		var fabric=coop.Avatar.Style.dye(coop.outfit,1)
		var pattern=coop.Avatar.Style.pattern(coop.outfit,1)
		if blade.sleeve.mesh!=Actor.Guns.H.cache["knife sleeve/"+fabric+"/"+str(pattern)]: return fail("knife fabric")
		var hand=held.find_child("TriggerHand",true,false)
		var arrays=hand.get_node("Joints/Glove").mesh.surface_get_arrays(0)
		var found=false
		for i in arrays[Mesh.ARRAY_TEX_UV].size():
			if arrays[Mesh.ARRAY_TEX_UV][i].x==coop.Avatar.Style.MATERIAL+pattern:
				found=true
				if arrays[Mesh.ARRAY_COLOR][i].to_html(false)!=fabric: return fail("sleeve fabric")
		if not found: return fail("sleeve pattern")
		print("PASS first-person sleeves")
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
