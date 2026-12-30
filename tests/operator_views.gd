extends SceneTree
# Deterministic 40 Hz remote snapshots. Capture each second tick at 20 Hz.
const Avatar=preload("res://teammate.gd")
const Rules=preload("res://rules.gd")
const H=preload("res://workshop.gd")
const CLIPS={"sprint":48,"up":36,"down":36,"cloth":20}
func _initialize():
	run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	var folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var view=SubViewport.new()
	view.size=Vector2i(448,448)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var noise=FastNoiseLite.new()
	noise.frequency=.0105
	noise.fractal_octaves=6
	noise.fractal_gain=.54
	var img=noise.get_seamless_image(448,448)
	img.generate_mipmaps()
	H.pattern=ImageTexture.create_from_image(img)
	var cam=Camera3D.new()
	view.add_child(cam)
	cam.fov=34.
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color("374856")
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("dfedff")
	cam.environment.ambient_light_energy=.68
	cam.make_current()
	for p in [Vector3(-1.,1.4,-.7),Vector3(.8,.65,.6)]:
		var lamp=DirectionalLight3D.new()
		view.add_child(lamp)
		lamp.light_energy=1.30 if p.x<0 else 1.09
		lamp.light_color=Color("ffe7cc") if p.x<0 else Color("c2dfff")
		lamp.look_at_from_position(p,Vector3.ZERO)
	# Isolated test flight with the same tread dimensions as town.gd.
	var stage=Node3D.new()
	view.add_child(stage)
	for i in 20:
		var y=(i+.5)*3.45/20.
		var step=MeshInstance3D.new()
		step.mesh=BoxMesh.new()
		step.mesh.size=Vector3(.30,y,2.1)
		step.position=Vector3(31.-(i+.5)*.30,y*.5,6.5)
		var paint=StandardMaterial3D.new()
		paint.albedo_color=Color("805941" if i%2 else "936c50")
		step.material_override=paint
		stage.add_child(step)
		var edge=MeshInstance3D.new()
		edge.mesh=BoxMesh.new()
		edge.mesh.size=Vector3(.334,.044,2.11)
		edge.position=step.position+Vector3.UP*(y*.5-.016)
		paint=StandardMaterial3D.new()
		paint.albedo_color=Color("daceb3")
		edge.material_override=paint
		stage.add_child(edge)
	var floor_node=MeshInstance3D.new()
	floor_node.mesh=PlaneMesh.new()
	floor_node.mesh.size=Vector2(50,60)
	var paint=StandardMaterial3D.new()
	paint.albedo_color=Color("556775")
	floor_node.material_override=paint
	view.add_child(floor_node)
	var helmets=args.has("helmets")
	if args.has("wardrobe") or helmets:
		var style=load("res://operator_style.gd")
		stage.hide()
		for i in 6:
			var model=Avatar.new()
			view.add_child(model)
			var look=Vector3i(i%3,[2,0,4,3,2,1][i],0)
			var dye=[11,2,14,4,6,8][i]
			for part in 4:
				look=style.change(look,part,i,dye)
			if helmets:
				look=style.change(Vector3i(i,0,0),0,[1,0,2,0,3,0][i],[0,2,10,3,10,15][i])
			model.build(1,"",look,not args.has("low"))
			model.equip(Rules.gun(0))
			model.badge.hide()
			model.tick({"out":false,"pos":Vector3.ZERO,"down":0.,"yaw":0.,"pitch":-.9,"flags":0},.02)
			cam.look_at_from_position(Vector3(-1.96,1.59,-2.52),Vector3(0,.881,0))
			if helmets:
				model.head.basis=model.chest.basis.inverse()
				model.pose_arms()
				var center=model.chest.transform*model.head.position
				cam.look_at_from_position(center+Vector3(-.418,.112,-.612),center-Vector3.UP*.009)
			await process_frame
			await process_frame
			RenderingServer.force_draw(false,1./40.)
			var file=folder.path_join("look-%d.png"%i)
			if view.get_texture().get_image().save_png(file)!=OK:
				quit(2)
				return
			model.free()
		view.free()
		quit()
		return
	var town=preload("res://town.gd").new()
	town.frames={-1:Basis.IDENTITY,1:Basis.IDENTITY,0:Basis.IDENTITY}
	for label in CLIPS:
		var stairs=label in ["up","down"]
		stage.visible=stairs
		floor_node.visible=not stairs
		var op=Avatar.new()
		view.add_child(op)
		op.build(1,"")
		if op.has_method("set_walk_surface"): op.set_walk_surface(town)
		op.badge.hide()
		op.equip(Rules.gun(16))
		var p={"out":false,"pos":Vector3.ZERO,"yaw":0.,"pitch":0.,"down":0.,"flags":1<<22}
		for tick in range(-24,CLIPS[label]*2):
			var t=tick*.025
			if stairs:
				var x=29.8-2.*t if label=="up" else 26.2+2.*t
				p.pos=Vector3(x,0,6.5)
				p.pos.y=town.ground(p.pos)
				p.yaw=PI*.5 if label=="up" else -PI*.5
			elif label=="sprint":
				p.flags=(1<<22)|((1<<23) if t>.14 and t<1.98 else 0)
				p.pos.z-=.025*(1.9+3.9*smoothstep(.04,.53,t))*(1.-smoothstep(1.95,2.35,t))
			else:
				p.yaw=.75*smoothstep(0.,1.,t)
				p.pitch=-.37
			op.tick(p,.025)
			if tick<0 or tick%2: continue
			var j=tick/2
			if args.has("sample") and j not in [0,6,12,17,23,29,34]: continue
			var target=op.position+Vector3(0,.87,-.12)
			var delta=Vector3(-3.03,.51,-1.84)
			if stairs:
				target=op.position+Vector3(0,.78,0)
				delta=Vector3(-.84,.50,3.54)
			if label=="cloth":
				target=op.position+Vector3(0,1.22,-.16)
				delta=Vector3(-1.48,.21,-1.57)
			cam.look_at_from_position(target+delta,target)
			view.reset_physics_interpolation()
			cam.force_update_transform()
			await process_frame
			if j==0: await process_frame
			RenderingServer.force_draw(false,1./40.)
			var shot=view.get_texture().get_image()
			if shot.save_png(folder.path_join("%s-%03d.png"%[label,j]))!=OK:
				quit(2)
				return
		print("Saved ",label)
		op.free()
	town.mystery.lid.free()
	town.mystery.stage.free()
	town.mystery.lamp.free()
	town.mystery.free()
	town.solid_body.free()
	town.edge_guard.free()
	town.free()
	view.free()
	quit()
