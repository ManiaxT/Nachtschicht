extends SceneTree
# Deterministic 50 Hz remote snapshots. Capture each second tick at 25 Hz.
const Avatar=preload("res://teammate.gd")
const Rules=preload("res://rules.gd")
const H=preload("res://workshop.gd")
const CLIPS={"stride":75,"reload":66,"action":65}
func _initialize():
	run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	var folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var view=SubViewport.new()
	view.size=Vector2i(512,512)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var noise=FastNoiseLite.new()
	noise.frequency=.0105
	noise.fractal_octaves=6
	noise.fractal_gain=.54
	var img=noise.get_seamless_image(512,512)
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
	var floor_mesh=H.new()
	floor_mesh.box(Vector3(0,-.05,-6),Vector3(40,.10,60),"455561",H.RUBBER)
	for j in range(-40,19):
		floor_mesh.box(Vector3(0,.0001,j*.5),Vector3(18,.0001,.006),"5a6873",H.RUBBER)
	for j in range(-12,13):
		floor_mesh.box(Vector3(j*.5,.0002,-6),Vector3(.006,.0001,38),"5a6873",H.RUBBER)
	floor_mesh.attach(view,"studio partner")
	var shade=MeshInstance3D.new()
	var disc=PlaneMesh.new()
	disc.size=Vector2(.86,1.10)
	shade.mesh=disc
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="shader_type spatial;render_mode unshaded,blend_mix;void fragment(){ALBEDO=vec3(0.01);ALPHA=.49*(1.-smoothstep(.0,.50,length(UV-vec2(.5))));}"
	shade.material_override=mat
	view.add_child(shade)
	for label in CLIPS:
		var op=Avatar.new()
		view.add_child(op)
		op.build(1,"")
		op.badge.hide()
		op.equip(Rules.gun(16))
		var p={"out":false,"pos":Vector3.ZERO,"yaw":0.,"pitch":0.,"down":0.,"flags":1<<22,"vel":Vector3.ZERO}
		for tick in range(-30,CLIPS[label]*2):
			var t=tick*.02
			p.flags=1<<22
			var speed=0.
			match label:
				"stride":
					speed=(2.25+3.45*smoothstep(.86,1.35,t))*smoothstep(.0,.25,t)*(1.-smoothstep(2.38,2.77,t))
					if t>1.16 and t<2.58: p.flags|=1<<23
				"reload":
					var u=clampf((t-.18)/2.20,0.,1.)
					if u>0 and u<1.: p.flags=4+128+(roundi(255*u)<<8)+(1<<16)+(int(u>.7)<<22)
				"action":
					speed=4.8*smoothstep(.28,.65,t)*(1.-smoothstep(1.46,2.,t))
					if t>.75 and t<1.46: p.flags|=1
					if t>1.85: p.flags|=32
					if tick in [107,115]: op.fire()
					p.pitch=.12*smoothstep(1.89,2.27,t)
			p.vel=Vector3.FORWARD*speed
			p.pos+=p.vel*.02
			op.tick(p,.02)
			if tick<0 or tick%2: continue
			var j=tick/2
			if args.has("sample") and j not in [0,12,23,29,34,41,49,58,63]: continue
			var target=Vector3(0,.9,-.08)+op.position
			var delta=Vector3(-2.95,.49,-1.92)
			if label=="reload":
				target=op.position+Vector3(0,1.244,-.243)
				delta=Vector3(-1.90,.355,-1.15)
			elif label=="action": delta=Vector3(-2.84,.5,-2.16)
			shade.position=op.position+Vector3.UP*.003
			cam.look_at_from_position(target+delta,target)
			view.reset_physics_interpolation()
			cam.force_update_transform()
			await process_frame
			if j==0:
				# Warm up the software renderer’s skin buffers on the first frame.
				await process_frame
			RenderingServer.force_draw(false,1./50.)
			if view.get_texture().get_image().save_png(folder.path_join("%s-%03d.png"%[label,j]))!=OK:
				quit(2)
				return
		print("Saved ",label)
		op.free()
	view.free()
	quit()
