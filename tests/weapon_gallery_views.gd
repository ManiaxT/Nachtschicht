extends SceneTree
# Renders crisp 960x540 studio views of the 31 non-M4 weapons (or filtered styles)
# plus 6 representative first-person shots with Codex's skinned arms rig.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const Workshop=preload("res://workshop.gd")

const EGO_IDS=[0,5,11,17,23,26]
const HERO_IDS=[0,3,4,5,7,11,14,17,18,22,23,26,29]
const HERO_EGO_IDS=[0,17]
const CLASS_IDS={
	"pistols":[0,1,2,3,4],
	"smgs":[5,6,7,8,9,10],
	"shotguns":[11,12,13,14,15],
	"rifles":[17,18,19,20,21],
	"snipers":[22,23,24,25],
	"heavy":[26,27,28,29,30,31]
}

func _initialize():
	run.call_deferred()

func weapon_aabb(node):
	var first=true
	var box=AABB()
	for child in node.find_children("*","MeshInstance3D",true,false):
		if not child.is_visible_in_tree() or not child.mesh: continue
		var local=child.mesh.get_aabb()
		var xf=node.global_transform.affine_inverse()*child.global_transform
		var world_b=xf*local
		if first:
			box=world_b
			first=false
		else:
			box=box.merge(world_b)
	return box

func count_tris(node):
	var tris=0
	var meshes=0
	for child in node.find_children("*","MeshInstance3D",true,false):
		if not child.is_visible_in_tree() or not child.mesh: continue
		meshes+=1
		tris+=child.mesh.get_faces().size()/3
	return Vector2i(tris,meshes)

func run():
	var args=OS.get_cmdline_user_args()
	var folder=args[0]
	var filter=args[1] if args.size()>1 else "all"
	DirAccess.make_dir_recursive_absolute(folder)
	var high=not args.has("low")
	var audit=filter=="audit"
	var ids=[]
	var show_ego=false
	var ego_list=EGO_IDS
	if audit:
		for i in Rules.NAMES.size(): ids.append(i)
		show_ego=true
	elif filter=="all":
		for i in Rules.NAMES.size():
			if i!=16: ids.append(i)
		show_ego=true
	elif filter=="hero":
		ids=HERO_IDS
		show_ego=true
		ego_list=HERO_EGO_IDS
	elif filter=="ego":
		show_ego=true
	elif CLASS_IDS.has(filter):
		ids=CLASS_IDS[filter]
	else:
		for tok in filter.split(","):
			if tok.is_valid_int(): ids.append(int(tok))

	var frame=SubViewport.new()
	frame.size=Vector2i(960,540)
	frame.own_world_3d=true
	frame.use_taa=root.use_taa
	frame.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(frame)

	if Workshop.pattern==null:
		var noise=FastNoiseLite.new()
		noise.frequency=.0105
		noise.fractal_octaves=6
		noise.fractal_gain=.54
		var img=noise.get_seamless_image(1024,1024)
		img.generate_mipmaps()
		Workshop.pattern=ImageTexture.create_from_image(img)

	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("505f6c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("eef4ff")
	env.ambient_light_energy=.78

	for v in [Vector3(-1.2,.95,.55),Vector3(.55,.65,-.45)]:
		var light=DirectionalLight3D.new()
		frame.add_child(light)
		light.light_energy=1.55 if v.x<0 else 1.1
		light.look_at_from_position(v,Vector3.ZERO)

	var log=null
	if audit or filter=="all" or filter=="hero" or CLASS_IDS.has(filter):
		log=FileAccess.open(folder.path_join("tris.csv"),FileAccess.WRITE)
		log.store_line("id,style,name,triangles,meshes")

	var bench=null
	if audit:
		bench=FileAccess.open(folder.path_join("measurement.csv"),FileAccess.WRITE)
		bench.store_line("id,median_ms,vertices_bytes,indices_bytes,static_bytes")
	print("Renderer ",RenderingServer.get_current_rendering_method()," high=",high)
	for id in ids:
		var g=Rules.gun(id,{})
		var spec=Arsenal.spec(id)
		var model=Guns.model(frame,g,true,"605f49",high)
		var cam=Camera3D.new()
		cam.environment=env
		cam.near=.007
		frame.add_child(cam)
		cam.make_current()
		var box=weapon_aabb(model)
		var center=box.get_center()
		# Consistent 3/4 studio view looking from left-front-above so both receiver relief and silhouette read clearly.
		var dir=Vector3(-1.0,.24,.34).normalized()
		var span_h=maxf(box.size.y*1.28,0.14)
		var span_w=(box.size.z*0.97+box.size.x*0.35)*1.16
		var ortho=maxf(span_h,span_w*(9.0/16.0))
		cam.look_at_from_position(center+dir*2.0,center)
		cam.set_orthogonal(ortho,.007,8.0)
		if log:
			var stats=count_tris(model)
			log.store_csv_line([str(id),spec.style,g.name,str(stats.x),str(stats.y)])
			log.flush()
		cam.reset_physics_interpolation()
		model.reset_physics_interpolation()
		cam.force_update_transform()
		frame.use_taa=false
		frame.use_taa=root.use_taa
		await process_frame
		for _i in 2: RenderingServer.force_draw(false,1.0/60.0)
		if audit:
			var vb=0
			var ib=0
			for mesh in model.find_children("*","MeshInstance3D",true,false):
				if not mesh.is_visible_in_tree() or not mesh.mesh is ArrayMesh: continue
				var arr=mesh.mesh.surface_get_arrays(0)
				for k in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
					if arr[k]!=null: vb+=arr[k].to_byte_array().size()
				if arr[Mesh.ARRAY_INDEX]!=null: ib+=arr[Mesh.ARRAY_INDEX].to_byte_array().size()
			var ms=[]
			if id in EGO_IDS:
				# Fence every draw by reading back the same viewport, excluding PNG encoding.
				frame.get_texture().get_image()
				for trial in 5:
					var begin=Time.get_ticks_usec()
					RenderingServer.force_draw(false,1./60.)
					frame.get_texture().get_image()
					ms.append((Time.get_ticks_usec()-begin)*.001)
			ms.sort()
			bench.store_csv_line([str(id),str(ms[2]) if ms else "",str(vb),str(ib),str(OS.get_static_memory_usage())])
			bench.flush()
		var fname="%02d_%s.png"%[id,spec.style]
		if frame.get_texture().get_image().save_png(folder.path_join(fname))!=OK:
			printerr("Failed to save ",fname)
			quit(2)
			return
		model.free()
		cam.free()

	if show_ego:
		for id in ego_list:
			var g=Rules.gun(id,{})
			var spec=Arsenal.spec(id)
			var cam=Camera3D.new()
			cam.environment=env
			cam.near=.007
			cam.projection=Camera3D.PROJECTION_PERSPECTIVE
			cam.fov=75.0
			cam.transform=Transform3D.IDENTITY
			frame.add_child(cam)
			cam.make_current()
			var parts=Guns.model(frame,g,false,"605f49",high)
			var model=parts[0]
			model.position=Guns.hip_position(g)
			model.rotation=Vector3(.048,.254 if g.group==0 else .222,-.084)
			if g.group==0:
				preload("res://pistol_motion.gd").align_wrist(model)
				preload("res://pistol_motion.gd").align_wrist(model,true)
			else:
				var rig=preload("res://reload_rig.gd").new(model,g)
				rig.align_arms(model)
			cam.reset_physics_interpolation()
			model.reset_physics_interpolation()
			cam.force_update_transform()
			frame.use_taa=false
			frame.use_taa=root.use_taa
			await process_frame
			for _i in 2: RenderingServer.force_draw(false,1.0/60.0)
			var fname="ego_%02d_%s.png"%[id,spec.style]
			if frame.get_texture().get_image().save_png(folder.path_join(fname))!=OK:
				printerr("Failed to save ",fname)
				quit(2)
				return
			model.free()
			cam.free()

	if log: log.close()
	if bench: bench.close()
	print("Saved weapon gallery views for filter=",filter," -> ",folder)
	if not audit: RenderingServer.force_draw(true,1.0/60.0)
	quit()
