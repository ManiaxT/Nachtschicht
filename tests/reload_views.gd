extends SceneTree
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
func _initialize():
	run.call_deferred()
func run():
	var folder=OS.get_cmdline_user_args()[0]
	var frame=SubViewport.new()
	frame.size=Vector2i(640,360)
	frame.own_world_3d=true
	frame.use_taa=root.use_taa
	frame.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	var noise=FastNoiseLite.new()
	noise.frequency=.0105
	noise.fractal_octaves=6
	noise.fractal_gain=.54
	var img=noise.get_seamless_image(1024,1024)
	img.generate_mipmaps()
	preload("res://workshop.gd").pattern=ImageTexture.create_from_image(img)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("556471")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("eef4ff")
	env.ambient_light_energy=.75
	for v in [Vector3(-1,.9,.42),Vector3(.4,.6,-.4)]:
		var light=DirectionalLight3D.new()
		frame.add_child(light)
		light.light_energy=1.5 if v.x<0 else 1.15
		light.look_at_from_position(v,Vector3.ZERO)
	var cam=Camera3D.new()
	cam.environment=env
	cam.near=.007
	cam.fov=75.
	frame.add_child(cam)
	cam.make_current()
	for shot in [[16,0,true],[17,0,false],[5,2,true]]:
		var g=Rules.gun(shot[0],{"underbarrel":shot[1]})
		if OS.get_cmdline_user_args().size()>1 and g.style!=OS.get_cmdline_user_args()[1]: continue
		var empty=shot[2]
		g.ammo=0 if empty else 3
		var frames=roundi(Rules.ReloadPlan.duration(g,g.mag-g.ammo,1.)*25.)
		var parts=Guns.model(frame,g)
		var model=parts[0]
		var rig=preload("res://reload_rig.gd").new(model,g)
		for index in range(frames+1):
			var t=float(index)/frames
			var loaded=t>=rig.profile[1]
			parts[4].set_feed(int(loaded),loaded or not empty)
			model.position=Guns.hip_position(g)
			model.rotation=Vector3(.048,.222,-.084)
			rig.view(model,t)
			rig.pose(t,empty,1)
			rig.align_arms(model)
			if OS.get_cmdline_user_args().has("close"):
				cam.fov=36.
				var center=Vector3(0,-.083,-.18)
				cam.look_at_from_position(model.transform*(center+Vector3(-.54,-.068,.15)),model.transform*center,model.basis.y)
			elif OS.get_cmdline_user_args().has("thumb"):
				# Look across the rear edge of the magazine from the thumb side.
				cam.fov=31.
				var center=Vector3(0,-.119,-.208)
				cam.look_at_from_position(model.transform*(center+Vector3(.41,-.09,.21)),model.transform*center,model.basis.y)
			model.reset_physics_interpolation()
			await process_frame
			RenderingServer.force_draw(false,1./60.)
			var file=folder.path_join("%s-%03d.png"%[g.style,index])
			if frame.get_texture().get_image().save_png(file)!=OK:
				quit(2)
				return
		print("Saved ",g.name," ",frames+1)
		model.free()
	frame.free()
	quit()
