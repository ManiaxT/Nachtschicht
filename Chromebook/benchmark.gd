extends SceneTree

# Fixed scene and fixed simulation step. --script activates the game's test profile.
class Sample:
	extends "res://chromebook.gd"
	var label=""
	func _input(_event): pass
	func sample(tag, seconds=4.0):
		print("BEGIN ",tag," ms=",Time.get_ticks_msec())
		for i in 6:
			step(1.0/60)
			await get_tree().process_frame
		var vp=get_viewport()
		var drawn=Engine.get_frames_drawn()
		var t=Time.get_ticks_usec()
		var last=t
		var times=[]
		# Compare the same camera path and wave ticks on fast and slow devices.
		var fixed=OS.get_cmdline_user_args().has("fixed")
		while (times.size()<int(seconds*60) if fixed else (Time.get_ticks_usec()-t<seconds*1e6 or times.size()<6)):
			step(1.0/60)
			await get_tree().process_frame
			var now=Time.get_ticks_usec()
			times.append((now-last)*.001)
			last=now
		print("RENDERED ",Engine.get_frames_drawn()-drawn," of ",times.size())
		times.sort()
		print("RESULT %s %s %.2f fps %.1f median %.1f p95 ms draws=%d objs=%d prim=%d enemies=%d at=%d"%[label,tag,1e6*times.size()/(last-t),times[times.size()/2],times[int(times.size()*.95)],Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),enemies.size(),Time.get_ticks_msec()])
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("/tmp/ns-"+label+"-"+tag+".png")
	func verify():
		var args=OS.get_cmdline_user_args()
		label=args[0]
		seed(9214)
		if args.has("uncapped"): Engine.max_fps=0
		if args.size()>1:
			location=int(args[1])
			menu()
		print("Nodes ",get_tree().get_node_count()," lights ",yard.find_children("*","Light3D",true,false).size()," meshes ",yard.find_children("*","MeshInstance3D",true,false).size()," batched ",yard.find_children("*","MultiMeshInstance3D",true,false).size())
		await sample("menu")
		editor_weapon=16
		open_editor()
		await sample("editor")
		close_editor()
		start(9214)
		# Regeneration clamps hp to max_hp. Avoid benchmarking the death screen.
		max_hp=10000
		hp=max_hp
		for i in 200: step(1.0/60)
		await sample("fight")
		if state!="fight":
			push_error("Benchmark left combat, discard results")
			get_tree().quit(1)
			return
		if args.has("diagnose"):
			for l in yard.find_children("*","Light3D",true,false):
				if not l is DirectionalLight3D: l.hide()
			await sample("no_lights",2)
			get_viewport().scaling_3d_scale=.45
			await sample("lowres",2)
			yard.hide()
			await sample("no_map",2)
		if fortress and args.has("arena"):
			start(9214)
			body.position=Vector3(0,5.02,-50)
			body.reset_physics_interpolation()
			last_room=yard.room(body.position)
			yard.repath(last_room)
			max_hp=10000
			hp=max_hp
			wave=9
			next_wave()
			for i in 300: step(1.0/60)
			await sample("arena")
			if state!="fight" or wave!=10 or not enemies.any(func(z): return z.boss):
				push_error("Discard arena sample, expected boss wave 10")
				get_tree().quit(1)
				return
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
