extends SceneTree
# Run with --disable-render-loop --fixed-fps 60 --script ... -- /absolute/folder
const Views={
	"Kueche":[33.23,3.98,1.66,34.02,-1.15,1.47,50],
	"Kuehlschrank":[37.13,.186,1.24,37.455,-.449,.999,34],
	"Griffe":[31.35,.405,1.14,31.69,-.61,.795,45],
	"Armatur":[32.96,-.63,1.624,33.10,-1.437,1.344,41],
	"Kessel":[34.81,-.105,1.608,35.239,-1.036,1.413,35],
	"Geschirr":[32.792,-.075,2.644,32.33,-1.365,2.46,39],
}
const Builder=preload("res://interiors.gd")

func _initialize():
	run.call_deferred()

func run():
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	var folder=args[0]
	DirAccess.make_dir_recursive_absolute(folder)
	var compact=RenderingServer.get_current_rendering_method()=="gl_compatibility"
	var frame=SubViewport.new()
	frame.size=Vector2i(960,540)
	frame.own_world_3d=true
	frame.use_taa=root.use_taa
	frame.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(frame)
	var town=preload("res://town.gd").new()
	frame.add_child(town)
	town.build(9214)
	town.set_detail(not compact)
	town.apply_time_of_day(1)
	town.town_fx.set_process(false)
	town.town_fx.dust.hide()
	for plume in town.town_fx.smoke: plume.hide()
	for st in town.stations:
		if st.kind!="door": st.label.hide()
	var camera=Camera3D.new()
	frame.add_child(camera)
	camera.make_current()
	var kitchens={}
	for node in town.find_children("*","MeshInstance3D",true,false):
		if node.has_meta("kitchen_side"): kitchens[node.get_meta("kitchen_side")]=node
	if kitchens.size()!=2:
		quit(3)
		return
	var models={}
	var builder=Builder.new()
	for side in [-1,1]:
		models[side]=[]
		for level in 3: models[side].append(builder.kitchen_mesh(side,level))
	print("Profile ",RenderingServer.get_current_rendering_method()," TAA ",frame.use_taa," size ",frame.size)
	await process_frame
	var log_file=FileAccess.open(folder.path_join("times.csv"),FileAccess.WRITE)
	log_file.store_line("house,view,variant,triangles,frame_us,taa,screen_aa,edge_filter")
	var turn=0
	for s in [-1,1]:
		var house="Mint" if s<0 else "Sonne"
		for tag in Views:
			var shot=Views[tag]
			var eye=town.at(s,shot[0],shot[1],shot[2])
			var target=town.at(s,shot[3],shot[4],shot[5])
			for offset in 3:
				var level=(turn+offset)%3
				var variant=["A","B","C"][level]
				for side in kitchens: kitchens[side].mesh=models[side][level]
				Builder.Detail.apply_aa(frame,level,compact,town)
				camera.fov=shot[6]
				camera.look_at_from_position(eye,target)
				camera.reset_physics_interpolation()
				camera.force_update_transform()
				frame.use_taa=false
				frame.use_taa=root.use_taa
				await process_frame
				var name_tag=house+"-"+tag+"-"+variant
				print("Start ",name_tag)
				# Flush the warm-up including pipeline compilation and outstanding GPU work.
				RenderingServer.force_draw(false,1./60.)
				frame.get_texture().get_image()
				var start=Time.get_ticks_usec()
				RenderingServer.force_draw(false,1./60.)
				var image=frame.get_texture().get_image()
				var elapsed=Time.get_ticks_usec()-start
				if image.save_png(folder.path_join(name_tag+".png"))!=OK:
					quit(4)
					return
				var triangles=kitchens[s].mesh.surface_get_array_index_len(0)/3
				log_file.store_csv_line([house,tag,variant,str(triangles),str(elapsed),str(frame.use_taa),str(frame.screen_space_aa),str(int(compact and level==2))])
				log_file.flush()
				print("Saved ",name_tag," ",elapsed)
			turn+=1
	log_file.close()
	quit()
