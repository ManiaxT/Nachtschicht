extends SceneTree
# Run from the Chromebook project with --script ../../tests/frost_v2_views.gd -- <output directory>
class Tour:
	extends "res://chromebook.gd"
	var folder
	func _input(_event): pass
	func snap(tag,eye,aim,fov=74):
		body.position=eye
		body.rotation=Vector3.ZERO
		cam.position=Vector3.ZERO
		cam.fov=fov
		cam.look_at(aim)
		body.reset_physics_interpolation()
		cam.reset_physics_interpolation()
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var result=get_viewport().get_texture().get_image().save_png(folder.path_join(tag+".png"))
		print("View ",tag," ",error_string(result))
	func verify():
		folder=OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(folder)
		show_fps=false
		location=3
		menu()
		for i in 12:
			step(1./60)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join("00-Menue.png"))
		start(9214)
		hud.hide()
		view_model.hide()
		for st in yard.stations:
			st.label.hide()
			if st.kind=="door": st.back.hide()
		await snap("01-Festung",Vector3(10,108,70),Vector3(0,1.0,4),58)
		await snap("02-Torhaus",Vector3(-.2,2.2,41.5),Vector3(0,5.2,26.8),67)
		await snap("28-Brueckenkopf",Vector3(0.0,3.8,44.2),Vector3(0.0,1.3,55.8),72)
		await snap("29-Schlucht-Pass",Vector3(-27.0,7.5,40.0),Vector3(2.0,-3.5,35.5),66)
		await snap("03-Burghof",Vector3(-3.4,2.3,17),Vector3(0,4.35,-7),62)
		await snap("04-Stallungen",Vector3(-12.4,1.8,12),Vector3(-22,2.25,6),67)
		await snap("05-Schmiede",Vector3(-18.9,1.72,.35),Vector3(-24.44,1.51,-3.3),67)
		await snap("06-Zeughaus",Vector3(-19,6.8,-18.68),Vector3(-21,7.36,-28),72)
		await snap("07-Bergfried",Vector3(1.7,6.9,-19.66),Vector3(0,10.22,-29),76)
		await snap("08-Kapelle",Vector3(21.33,1.9,-5.58),Vector3(21.3,2.56,4.58),65)
		await snap("09-Gruft",Vector3(15,-2.36,-11.14),Vector3(-5,-2.37,-10.78),72)
		await snap("10-Ostbastei",Vector3(37.8,7.3,2.6),Vector3(44,9.38,-5),73)
		await snap("11-Sternwarte",Vector3(15.45,7.36,-11.2),Vector3(23,9.82,-26),58)
		await snap("12-Wehrgang",Vector3(-11,7.25,23.41),Vector3(0,3.8,-6),73)
		await snap("15-Teleskop",Vector3(23.8,6.75,-21.95),Vector3(22.8,7.09,-26.44),72)
		await snap("16-Kreuzgang",Vector3(10.3,1.86,14.4),Vector3(18,2.14,8.3),67)
		await snap("18-Koenigssaal",Vector3(0,7.48,-38.3),Vector3(0,9.21,-60),67)
		await snap("19-Lindenhof",Vector3(19.2,7.37,-37.4),Vector3(26,7.24,-51),70)
		yard.power=true
		yard.refresh_machines([])
		await snap("30-Funkenschlag",Vector3(22.35,6.45,-60.75),Vector3(21.5,6.42,-63.95),56)
		yard.power=false
		yard.refresh_machines([])
		await snap("20-Kaserne",Vector3(-21.54,6.83,-35.33),Vector3(-23.74,6.73,-43),72)
		await snap("21-Signalhof",Vector3(-39.7,7.2,1.63),Vector3(-43,6.96,-13),65)
		await snap("22-Koenigsgraeber",Vector3(-2.39,-1.21,-6.44),Vector3(.32,-2.59,-.84),72)
		await snap("23-Nordfluegel",Vector3(45,34,-23),Vector3(0,7,-46),65)
		await snap("24-Arkaden",Vector3(32.9,6.97,-38.32),Vector3(29.5,7.26,-51),72)
		await snap("25-Westwall",Vector3(-32,7.1,14),Vector3(-34,7.04,-18),64)
		await snap("26-Thron",Vector3(4.75,6.8,-53),Vector3(0,9.11,-63),69)
		view_model.show()
		hud.show()
		test_map=true
		last_room=15
		await snap("13-Karte",Vector3(0,1.63,48),Vector3(0,1.63,26))
		last_room=13
		await snap("17-Katakomben-Karte",Vector3(11,-2.37,-11),Vector3(-7,-2.37,-11))
		last_room=yard.start_room()
		cam.rotation=Vector3.ZERO
		test_map=false
		body.position=yard.start_spawn()
		cam.position=Vector3.UP*1.63
		body.reset_physics_interpolation()
		for i in 260: step(1./60)
		for i in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join("14-Spiel.png"))
		# The boss is the first regular spawn of wave ten.
		start(9214)
		body.position=Vector3(0,5.02,-50)
		last_room=yard.room(body.position)
		yard.repath(last_room)
		wave=9
		next_wave()
		for i in 224: step(1./60)
		for foe in enemies:
			if not foe.boss: continue
			body.look_at(foe.node.position)
			body.rotation=Vector3(0,body.rotation.y,0)
			body.reset_physics_interpolation()
			for i in 6: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(folder.path_join("27-Bosswelle.png"))
			break
		get_tree().quit()
func _initialize(): root.add_child(Tour.new())
