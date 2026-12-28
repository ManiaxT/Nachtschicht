extends Node3D
# Visuals only. No gameplay timers, network state or map RNG.
var smoke: Array[CPUParticles3D] = []
var lamps: Array[OmniLight3D] = []
var accents: Array[OmniLight3D] = []
var probes: Array[ReflectionProbe] = []
var dust: CPUParticles3D
var phase := 0.0
var high := false
var tod := -1
var sprite := QuadMesh.new()

func install(town):
	name = "TownAtmosphere"
	town.add_child(self)
	set_process(false)
	var radial := GradientTexture2D.new()
	radial.width = 32
	radial.height = 32
	radial.fill = GradientTexture2D.FILL_RADIAL
	radial.fill_from = Vector2(.5,.5)
	radial.fill_to = Vector2(1.,.5)
	radial.gradient = Gradient.new()
	radial.gradient.colors = PackedColorArray([Color.WHITE, Color(1.,1.,1.,0.)])
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.albedo_texture = radial
	sprite.material = mat
	accent(Vector3(0.,6.8,24.7),"ffcb69",6.4)
	for side in [-1,1]:
		accent(town.at(side,42.25,-4.55,1.04),"ff6828",1.9)
		var plume := emitter(town.at(side,42.25,-4.55,.84), Color(.79,.76,.72,.16))
		plume.amount = 6
		plume.lifetime = 2.8
		plume.direction = Vector3(.26,1.,.08)
		plume.gravity = Vector3(.08,.09,.015)
		plume.initial_velocity_min = .32
		plume.initial_velocity_max = .46
		plume.scale_amount_min = .26
		plume.scale_amount_max = .49
		plume.scale_amount_curve = Curve.new()
		plume.scale_amount_curve.add_point(Vector2(0.,.26))
		plume.scale_amount_curve.add_point(Vector2(1.,1.))
		smoke.append(plume)
		for z in [-12.,12.]:
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(side*7.32,6.99,z)
			lamp.light_color = Color("ffcd82")
			lamp.omni_range = 10.2
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = 20.
			lamp.distance_fade_length = 9.
			lamp.visible = false
			lamps.append(lamp)
			add_child(lamp)
	dust = emitter(Vector3(0.,1.75,2.),Color(1.,.84,.56,.47))
	dust.amount = 72
	dust.lifetime = 5.
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(9.,1.45,11.)
	dust.gravity = Vector3.ZERO
	dust.direction = Vector3(1.,.08,.12)
	dust.initial_velocity_min = .18
	dust.initial_velocity_max = .46
	dust.scale_amount_min = .014
	dust.scale_amount_max = .036
	dust.visibility_range_end = 31.

func accent(where: Vector3, color: String, radius: float):
	var light := OmniLight3D.new()
	light.position = where
	light.light_color = Color(color)
	light.omni_range = radius
	light.visible = false
	light.distance_fade_enabled = true
	light.distance_fade_begin = 32. if radius > 2. else 10.
	light.distance_fade_length = 6.
	add_child(light)
	accents.append(light)

func set_light_level(dusk: float, night: float):
	for lamp in lamps:
		lamp.light_energy = .85*dusk + 1.25*night
	for i in accents.size():
		var lamp := accents[i]
		lamp.visible = dusk > .05 and (high or i == 0)
		lamp.light_energy = (.5*dusk+.5*night)*(3.2 if i == 0 else .74)

func emitter(where: Vector3, color: Color) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.emitting = false
	particles.mesh = sprite
	particles.position = where
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.visibility_range_end = 21.
	particles.fixed_fps = 15
	particles.spread = 14.
	particles.color_ramp = Gradient.new()
	var clear := Color(color,0.)
	particles.color_ramp.colors = PackedColorArray([clear, clear])
	particles.color_ramp.add_point(.22, color)
	add_child(particles)
	return particles

func configure(detail: bool, mode: int):
	var town = get_parent()
	var advanced := detail and not bool(town.town_surfaces.compact) and RenderingServer.get_current_rendering_method() == "forward_plus"
	if high == advanced and tod == mode: return
	high = advanced
	tod = mode
	for plume in smoke:
		plume.amount = 14 if high else 6
		plume.emitting = true
	dust.emitting = high and tod != 2
	dust.visible = dust.emitting
	for lamp in lamps:
		lamp.visible = high and tod != 0
		lamp.light_energy = 2.1 if tod == 2 else .85
	set_light_level(float(tod>0),float(tod==2))
	set_process(high and tod == 2)
	# UPDATE_ONCE probes need a fresh capture after a lighting change.
	for probe in probes: probe.free()
	probes.clear()
	if not high: return
	add_probe(Transform3D(Basis.IDENTITY, Vector3(0.,3.2,0.)),Vector3(26.,8.,26.),false)
	for side in [-1,1]:
		add_probe(Transform3D(town.frame(side),town.at(side,28.,5.,3.3)),Vector3(20.,7.,14.),true)

func add_probe(pose: Transform3D, bounds: Vector3, indoor: bool):
	var probe := ReflectionProbe.new()
	probe.transform = pose
	probe.size = bounds
	probe.origin_offset = Vector3(0.,-1.6,0.) if indoor else Vector3(0.,.8,0.)
	probe.box_projection = indoor
	probe.interior = indoor
	probe.intensity = .55 if indoor else .36
	probe.max_distance = 25. if indoor else 44.
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probes.append(probe)
	add_child(probe)

func _process(delta):
	# A single ageing bulb dips gently, without strobing the whole street.
	phase = fmod(phase + delta, 30.)
	lamps[0].light_energy = 2.1 - .39 * pow(maxf(0.,sin(phase * TAU / 6.)),12.)
