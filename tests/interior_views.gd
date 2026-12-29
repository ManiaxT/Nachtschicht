extends SceneTree
# Run with --disable-render-loop --fixed-fps 60 --script ... -- /absolute/folder
const Views={
	"Polster":[21.69,3.01,1.34,21.64,4.14,.984,40],
	"Wand":[20.42,3.06,1.73,20.79,4.86,1.6,43],
	"Sofa":[20.32,2.50,1.53,22.92,4.27,1.05,46],
	"Telefon":[20.28,3.54,1.14,19.966,4.1,.731,35],
	"Fernseher":[22.67,2.52,1.42,21.6,-.81,1.032,41],
	"Regal":[24.45,1.79,1.55,25.64,-1.37,1.35,55],
	"Obergeschoss":[22.47,9.43,5.15,21.6,5.72,4.75,43],
	"Anlage":[22.15,7.13,5.61,21.7,5.91,4.85,44],
}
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
	for side in [-1,1]:
		var house="Mint" if side<0 else "Sonne"
		for tag in Views:
			if args.size()>1 and not args.has(tag): continue
			var shot=Views[tag]
			camera.fov=shot[6]
			camera.look_at_from_position(town.at(side,shot[0],shot[1],shot[2]),town.at(side,shot[3],shot[4],shot[5]))
			camera.force_update_transform()
			frame.use_taa=false
			frame.use_taa=root.use_taa
			await process_frame
			for i in 2: RenderingServer.force_draw(false,1./60.)
			var file=house+"-"+tag+".png"
			if frame.get_texture().get_image().save_png(folder.path_join(file))!=OK:
				quit(4)
				return
			print("Saved ",file)
	RenderingServer.force_draw(true,1./60.)
	quit()
