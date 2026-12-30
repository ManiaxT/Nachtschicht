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
	var args=OS.get_cmdline_user_args()
	var high=not args.has("low")
	var audit=args.has("audit")
	var names=FileAccess.open(folder.path_join("names.txt"),FileAccess.WRITE)
	for id in 37:
		if id==16 and not audit: continue
		var opts={"stock":4 if id>=32 else 0}
		if audit and id%32==3: opts.magazine=2
		var g=Rules.gun(id%32,opts)
		if audit and id not in [0,3,7,9,11,14,15,16,17,23,26,27,30,31,32,35]: continue
		if not audit and args.size()>1 and not args.has(str(id)): continue
		g.ammo=0
		var stand=Node3D.new()
		frame.add_child(stand)
		var parts=Guns.model(stand,g,false,"605f49",high)
		var model=parts[0]
		var rig=null
		var second=null
		if g.akimbo:
			var mirrored=Node3D.new()
			mirrored.scale.x=-1.
			stand.add_child(mirrored)
			second=Guns.model(mirrored,g,false,"605f49",high or args.has("legacy_left"))[0]
		elif not Guns.Pistol.supported(g): rig=preload("res://reload_rig.gd").new(model,g)
		var times=[0.,.20,.84]
		if g.style in ["pump","ksg","double_barrel","kar98","revolver"]: times=[0.,.39,.62]
		if g.style in ["pump","ksg"]: times=[0.,.39,.49]
		if g.akimbo: times=[0.,.10,.49]
		if audit and id==3: times=[.39,.59,.69]
		if audit and id in [7,9,16,17,26,27,30,31]: times=[.19,.56,.84]
		for index in times.size():
			var t=times[index]
			var loaded=t>=Rules.ReloadPlan.PROFILES[g.style][1]
			parts[4].set_feed(int(loaded),loaded)
			model.position=Guns.hip_position(g)
			model.rotation=Vector3(.048,.254 if g.group==0 else .222,-.084)
			if g.akimbo:
				for gun in [model,second]:
					gun.position=Vector3(.208,-.137,-.39)
					gun.rotation=Vector3(.046,.28,-.12)
					preload("res://reload_rig.gd").dual(gun,t,gun==second,g.style=="revolver",true,0.)
					Guns.Pistol.align_wrist(gun,true)
			elif rig:
				rig.view(model,t)
				rig.pose(t,true,3 if Rules.ReloadPlan.tube(g) else 1)
				rig.align_arms(model)
			else:
				Guns.Pistol.pose(model,parts[4],parts[2],t,true,0,0.)
				var lift=Guns.Pistol.lift(t)
				var prof=Rules.ReloadPlan.PROFILES[g.style]
				var sway=sin(PI*smoothstep(.18,.68,t))
				model.position+=Vector3(-.026+.014*sway,.13+.036*sway,-.048-.022*sway)*lift
				model.position+=Vector3(-.023,-.012,-.066)*preload("res://reload_rig.gd").window(t,.69,.8,.90,.96)
				model.rotation+=Vector3(.14+.053*sway,prof[3]+.085*sway,prof[2]-.064*sway)*lift
				Guns.Pistol.align_wrist(model)
				Guns.Pistol.align_wrist(model,true)
			stand.reset_physics_interpolation()
			if audit and frame.use_taa:
				frame.use_taa=false
				frame.use_taa=true
			await process_frame
			if audit and frame.use_taa:
				for _i in 2: RenderingServer.force_draw(false,1./60.)
			RenderingServer.force_draw(false,1./60.)
			if frame.get_texture().get_image().save_png(folder.path_join("%02d-%d.png"%[id,index]))!=OK:
				quit(2)
				return
		names.store_line("%d|%s|%s"%[id,g.name+(" · Akimbo" if g.akimbo else ""),str(times)])
		print("Saved ",id," ",g.name)
		stand.free()
	names.close()
	frame.free()
	quit()
