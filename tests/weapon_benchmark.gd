extends "weapon_gallery_views.gd"
# Pair the two meshes in the same scene. Alternate order to distribute load.
# The viewport readback synchronizes software rendering. No file IO is timed.
func run():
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
	var image=noise.get_seamless_image(1024,1024)
	image.generate_mipmaps()
	Workshop.pattern=ImageTexture.create_from_image(image)
	var cam=Camera3D.new()
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("eef4ff")
	frame.add_child(cam)
	cam.make_current()
	for p in [Vector3(-1.2,.95,.55),Vector3(.55,.65,-.45)]:
		var light=DirectionalLight3D.new()
		frame.add_child(light)
		light.look_at_from_position(p,Vector3.ZERO)
	var out=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	out.store_line("id,high_ms,low_ms")
	print(RenderingServer.get_current_rendering_method())
	for id in EGO_IDS:
		var g=Rules.gun(id,{})
		var models=[Guns.model(frame,g,true,"605f49",true),Guns.model(frame,g,true,"605f49",false)]
		var box=weapon_aabb(models[0])
		var target=box.get_center()
		cam.look_at_from_position(target+Vector3(-1.,.24,.34),target)
		cam.set_orthogonal(maxf(box.size.y*1.28,(box.size.z*.97+box.size.x*.35)*.6525),.007,8.)
		cam.reset_physics_interpolation()
		await process_frame
		var samples=[[],[]]
		for turn in 8:
			for step in 2:
				var which=(step+turn)%2
				models[0].visible=which==0
				models[1].visible=which==1
				var begin=Time.get_ticks_usec()
				RenderingServer.force_draw(false,1./60.)
				frame.get_texture().get_image()
				if turn>=2: samples[which].append((Time.get_ticks_usec()-begin)*.001)
		var values=[str(id)]
		for group in samples:
			group.sort()
			values.append(str((group[2]+group[3])*.5))
		out.store_csv_line(values)
		out.flush()
		for model in models: model.free()
	out.close()
	frame.free()
	quit()
