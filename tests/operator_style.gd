extends SceneTree

class Sample:
	extends "res://game.gd"
	const UI=preload("res://coop_ui.gd")
	const Style=preload("res://operator_style.gd")

	func verify():
		for bad in [-1,6,Style.CUSTOM-1,Style.CUSTOM|96,Style.CUSTOM|(99<<21),Style.CUSTOM*2]:
			if Style.valid(bad): return fail("bad outfit "+str(bad))
		var look=Vector3i(2,4,0)
		for part in 4:
			for pattern in 6:
				for shade in 16:
					var v=Style.change(look,part,pattern,shade)
					if not Style.valid(v.z) or Style.pattern(v,part)!=pattern or Style.shade(v,part)!=shade:
						return fail("style roundtrip")
					for j in 4:
						if j!=part and Style.pair(v,j)!=Style.pair(look,j): return fail("other part")
					look=v
		print("PASS 384 independent colour and pattern choices")
		coop.lobby()
		UI.action(coop,"outfit")
		for action in ["pick/1/4","pick/0/5","part/0","pattern/3","dye/5","part/1","pattern/2","dye/14","pattern/3","dye/8","pattern/2","part/2","pattern/0","dye/11","part/3","pattern/5","dye/4","part/1"]:
			UI.action(coop,action)
		var selected=coop.preview.look
		if selected.x!=5: return fail("helmet selection")
		for i in 4:
			if Style.shade(selected,i)!=[5,14,11,4][i] or Style.pattern(selected,i)!=[3,2,0,5][i]:
				return fail("layer "+str(i))
		var render=DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().size()>0
		if render:
			# Only the preview needs a 3D world in this isolated menu capture.
			get_viewport().disable_3d=true
			for j in 3:
				await get_tree().process_frame
				RenderingServer.force_draw(false,1./60.)
			if get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])!=OK:
				return fail("menu capture")
		UI.action(coop,"save")
		var cfg=ConfigFile.new()
		coop.write_outfit(cfg)
		var load_back=ConfigFile.new()
		if load_back.parse(cfg.encode_to_text())!=OK: return fail("profile")
		coop.outfit=Vector3i.ZERO
		coop.dye_memory=Style.memory()
		coop.restore_outfit(load_back)
		if coop.outfit!=selected: return fail("restore")
		UI.action(coop,"outfit")
		UI.action(coop,"pattern/3")
		if Style.shade(coop.preview.look,1)!=8: return fail("colour memory")
		UI.action(coop,"reset")
		UI.action(coop,"cancel")
		if coop.outfit!=selected: return fail("discard changes")
		print("PASS apply, restore, pattern history, reset and cancel")
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
