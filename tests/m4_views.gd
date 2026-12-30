extends SceneTree
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
func _initialize():
	run.call_deferred()
func run():
	var folder=OS.get_cmdline_user_args()[0]
	var frame=SubViewport.new()
	frame.size=Vector2i(1280,720)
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
	var log=FileAccess.open(folder.path_join("tris.csv"),FileAccess.WRITE)
	log.store_line("view,triangles,meshes")
	# Locked cameras in model space. Each pair uses the same framing on both builds.
	var views={
		"Profil":[Vector3(-1,.11,.08),Vector3(0,-.04,-.179),.59],
		"Gehaeuse":[Vector3(-1,.34,.51),Vector3(0,-.006,-.157),.235],
		"Vorderschaft":[Vector3(-1,.42,-.57),Vector3(0,.01,-.41),.188],
		"Schaft":[Vector3(-1,.31,.52),Vector3(0,-.039,.169),.203],
		"Aufsaetze":[Vector3(1,.27,-.55),Vector3(0,-.04,-.24),.671],
		"Tarnung":[Vector3(-1,.38,.45),Vector3(0,-.04,-.179),.596],
		"Ego":[], "Nachladen":[], "Visier":[]
	}
	for tag in views:
		var setup=views[tag]
		var cam=Camera3D.new()
		cam.environment=env
		cam.near=.007
		frame.add_child(cam)
		cam.make_current()
		var atts={}
		if tag=="Aufsaetze": atts={"optic":2,"underbarrel":2,"magazine":2,"muzzle":2,"stock":3}
		if tag=="Visier": atts={"optic":1}
		var g=Rules.gun(16,atts)
		if tag=="Tarnung": g.camo=4
		var model
		if setup.is_empty():
			cam.transform=Transform3D.IDENTITY
			cam.projection=Camera3D.PROJECTION_PERSPECTIVE
			cam.fov=75.
			var parts=Guns.model(frame,g)
			model=parts[0]
			model.position=Guns.hip_position(g)
			model.rotation=Vector3(.048,.222,.084)
			var rig=preload("res://reload_rig.gd").new(model,g)
			if tag=="Nachladen":
				rig.view(model,.31)
				rig.pose(.31,true,3)
			elif tag=="Visier":
				model.position=Vector3(0,-parts[5],-.289)
				model.rotation=Vector3.ZERO
				cam.fov=60.
			rig.align_arms(model)
		else:
			model=Guns.model(frame,g,true)
			cam.look_at_from_position(setup[1]+setup[0],setup[1])
			cam.set_orthogonal(setup[2],.007,8.)
			var count=0
			var pieces=0
			for node in model.find_children("*","MeshInstance3D",true,false):
				if not node.is_visible_in_tree() or not node.mesh: continue
				pieces+=1
				count+=node.mesh.get_faces().size()/3
			log.store_csv_line([tag,str(count),str(pieces)])
			log.flush()
		cam.reset_physics_interpolation()
		model.reset_physics_interpolation()
		cam.force_update_transform()
		frame.use_taa=false
		frame.use_taa=root.use_taa
		await process_frame
		for i in (6 if frame.use_taa else 2): RenderingServer.force_draw(false,1./60.)
		if frame.get_texture().get_image().save_png(folder.path_join(tag+".png"))!=OK:
			quit(2)
			return
		print("Saved ",tag)
		model.free()
		cam.free()
	log.close()
	RenderingServer.force_draw(true,1./60.)
	quit()
