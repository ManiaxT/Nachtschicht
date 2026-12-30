extends SceneTree

const Options=preload("res://display_options.gd")
func _initialize():
	run.call_deferred()

func run():
	var opts=Options.new()
	var hd=Vector2i(1280,720)
	var full=Vector2i(1920,1080)
	if opts.scale_for(full)!=1.: quit(1); return
	opts.chromebook=true
	if not is_equal_approx(opts.scale_for(Vector2i(960,540)),.85): quit(1); return
	if opts.scale_for(full)!=.5 or opts.scale_for(hd)!=.75: quit(1); return
	if hd not in opts.available_sizes(Vector2i(1366,768)) or full in opts.available_sizes(hd): quit(1); return
	var cfg=ConfigFile.new()
	for pct in opts.PERCENTAGES:
		opts.percent=pct
		opts.preferred=hd
		opts.write_to(cfg)
		var loaded=ConfigFile.new()
		if loaded.parse(cfg.encode_to_text())!=OK: quit(1); return
		var saved=Options.new()
		saved.restore(loaded)
		if saved.preferred!=hd or saved.percent!=pct: quit(1); return
		if pct and not is_equal_approx(saved.scale_for(full),pct*.01): quit(1); return
	cfg.set_value("option","render_prozent",-1)
	cfg.set_value("option","fenstergroesse",Vector2i(-200,9999))
	opts.restore(cfg)
	if opts.percent!=0 or opts.preferred!=Vector2i.ZERO: quit(1); return
	opts.cycle(root,"render_scale",-1)
	if opts.percent!=100 or root.scaling_3d_scale!=1.: quit(1); return
	opts.cycle(root,"render_scale",1)
	if opts.percent!=0: quit(1); return
	print("PASS automatic and manual resolution, profile roundtrip, display limits and invalid settings")
	quit()
