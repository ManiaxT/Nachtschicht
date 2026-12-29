extends SceneTree
var failed := false
func check(ok: bool, what: String):
	if not ok:
		push_error(what)
		failed = true

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://game.gd")
	check(game.tod_count(1)==5 and game.tod_count(0)==4 and game.tod_count(2)==4,"Map options")
	var town = preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)
	town.set_detail(true)
	town.apply_time_of_day(4)
	var clock = town.daylight
	var sky = town.environment.sky.sky_material
	check(clock.position==0.,"Morning")
	for shader in [sky.shader,town.mesa_mat.shader]:
		check(shader.get_shader_uniform_list().size()>=3,"Shader uniforms")
	for n in range(1,31):
		clock.tick(town,n,n%10==0,.4)
		check((sky.get_shader_parameter("horizon_glow")>0.)==(n%10==0),"Boss glow "+str(n))
		var paused = clock.position
		clock.tick(town,n,false,0.)
		check(clock.position==paused,"Pause")
		clock.tick(town,n,false,6.)
		if n==10: check(sky.get_shader_parameter("dust")==1.,"Dust")
		if n==20: check(town.current_tod==1 and town.town_fx.accents[0].visible,"Sunset")
		if n>=25: check(town.current_tod==2,"Night")
		check(sky.get_shader_parameter("horizon_glow")==0.,"Glow ended")
	town.apply_time_of_day(4)
	clock.tick(town,23,false,.016)
	check(is_equal_approx(clock.position,3.6),"Resume")
	town.apply_time_of_day(1)
	clock.tick(town,30,true,.5)
	check(not clock.dynamic and clock.position==1. and not town.town_fx.accents[0].visible,"Fixed day")
	var daylight_energy := 1.72 * (.53 if town.town_surfaces.compact else 1.)
	check(is_equal_approx(clock.sun.light_energy,daylight_energy),"Profile daylight correction")
	var fill=town.mint_gallery_light
	check(is_equal_approx(fill.light_energy,.56),"Mint daylight fill")
	var noon=fill.light_energy
	town.apply_time_of_day(2)
	check(fill.light_energy<noon and fill.light_energy>.32,"Mint dusk fill")
	town.apply_time_of_day(3)
	check(is_equal_approx(fill.light_energy,.32),"Mint night fill")
	check(is_equal_approx(clock.sun.light_energy,.58),"Unchanged night energy")
	print("Daylight 1–30, boss glow, pause, recovery and fixed modes: ",not failed)
	quit(1 if failed else 0)
