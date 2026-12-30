extends SceneTree
# Isolated rendering of the actual outfit controls, without the 3D menu backdrop.
class OperatorPanel:
	extends "res://hud.gd"
	var network
	func _process(_dt): pass
	func _draw():
		sync_viewport()
		buttons.clear()
		Party.wardrobe(self,network,theme_cache.town)

func _initialize():
	run.call_deferred()

func run():
	var panel=OperatorPanel.new()
	panel.game={"testing":true,"pad_index":-1}
	var wardrobe=preload("res://outfit_preview.gd").new()
	root.add_child(wardrobe)
	var avatar=preload("res://teammate.gd")
	panel.network={"outfit_from":"menu","g":panel.game,"preview":wardrobe,"Avatar":avatar}
	var noise=FastNoiseLite.new()
	noise.frequency=.0105
	noise.fractal_octaves=6
	var img=noise.get_seamless_image(512,512)
	img.generate_mipmaps()
	avatar.H.pattern=ImageTexture.create_from_image(img)
	var look=Vector3i(5,4,0)
	for part in 4:
		look=avatar.Style.change(look,part,[3,2,0,5][part],[5,14,11,4][part])
	wardrobe.setup(look,0,true)
	root.add_child(panel)
	for i in 4:
		await process_frame
		panel.queue_redraw()
		RenderingServer.force_draw(false,1./60.)
	for i in panel.buttons.size():
		var b=panel.buttons[i][0]
		for j in i:
			if b.intersects(panel.buttons[j][0]):
				printerr("Overlap ",panel.buttons[i][1]," ",panel.buttons[j][1])
				quit(1)
				return
	print("PASS ",panel.buttons.size()," menu hitboxes")
	var result=root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	panel.free()
	wardrobe.free()
	quit(result)
