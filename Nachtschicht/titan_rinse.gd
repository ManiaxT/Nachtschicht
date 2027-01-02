extends RefCounted

# Cosmetic only. Gate collision and player movement never depend on the cycle.
enum Phase { READY, RINSING, CLEAR }
const H=preload("res://workshop.gd")
const X_POS=83.94
const HEADS=9
const DURATION=1.35
const HOLD=1.9
const SIGNAL=["ffb536","71eafa","65ff9a"]
var phase:=Phase.READY
var elapsed:=0.
var jets: Array[CPUParticles3D]=[]
var indicator:=StandardMaterial3D.new()
var light: OmniLight3D

static func nozzle_z(i: int) -> float:
	return 17.+(i-(HEADS-1)*.5)*.775

static func sign_x(side: int) -> float:
	return 86.38 if side==1 else X_POS-1.44

func install(parent):
	var lenses=H.new()
	for side in [-1,1]:
		for s in [-1,1]:
			lenses.box(Vector3(sign_x(side)+side*.1,3.7,17.+s*2.878),Vector3(.866,.152,.05),"ffffff",H.LIGHT,.034,H.SIDE)
	for s in [-1,1]:
		lenses.box(Vector3(X_POS+1.462,2.4,17+s*3.741),Vector3(.32,.107,.04),"ffffff",H.LIGHT,.034,H.SIDE)
	indicator.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	lenses.attach(parent).material_override=indicator
	light=OmniLight3D.new()
	light.position=Vector3(X_POS,2.52,17.)
	light.omni_range=4.8
	light.distance_fade_enabled=true
	light.distance_fade_begin=16.
	parent.add_child(light)
	var points=PackedVector3Array()
	for i in HEADS: points.append(Vector3(0,0,nozzle_z(i)-17.))
	# Fixed nozzle positions, shared by the low-count GL and desktop effects.
	for mist in [false,true]:
		var stream=CPUParticles3D.new()
		stream.emitting=false
		stream.amount=64 if mist else 238
		stream.position=Vector3(X_POS,2.882,17)
		stream.emission_shape=CPUParticles3D.EMISSION_SHAPE_POINTS
		stream.emission_points=points
		stream.direction=Vector3.DOWN
		stream.spread=17. if mist else 11.
		stream.initial_velocity_min=2.65 if mist else 5.2
		stream.initial_velocity_max=3.12 if mist else 5.7
		stream.gravity=Vector3.DOWN*(2.5 if mist else 5.)
		stream.lifetime=.72 if mist else .45
		stream.preprocess=stream.lifetime
		stream.fixed_fps=30
		stream.local_coords=true
		stream.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stream.color_ramp=Gradient.new()
		var tint=Color("bef4ff")
		stream.color_ramp.colors=PackedColorArray([Color(tint,0.),Color(tint,0.)])
		stream.color_ramp.add_point(.25,Color(tint,.19 if mist else .66))
		stream.mesh=QuadMesh.new()
		stream.mesh.size=Vector2(.98,1.59) if mist else Vector2(.018,.2)
		var spray=StandardMaterial3D.new()
		spray.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		spray.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
		spray.billboard_keep_scale=true
		spray.vertex_color_use_as_albedo=true
		spray.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		var fade=GradientTexture2D.new()
		fade.gradient=Gradient.new()
		fade.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
		fade.fill=GradientTexture2D.FILL_RADIAL
		fade.fill_from=Vector2(.5,.5)
		fade.fill_to=Vector2(1.,.5)
		spray.albedo_texture=fade
		stream.mesh.material=spray
		parent.add_child(stream)
		jets.append(stream)
	reset()

func reset():
	_set_phase(Phase.READY)
	for stream in jets:
		stream.visible=false
		stream.restart()
		stream.emitting=false

func _set_phase(value: Phase):
	phase=value
	elapsed=0.
	indicator.albedo_color=Color(SIGNAL[phase])
	light.light_color=indicator.albedo_color
	light.light_energy=3.5 if phase==Phase.RINSING else 1.15
	for stream in jets:
		if phase==Phase.RINSING:
			stream.visible=true
			stream.restart()
		stream.emitting=phase==Phase.RINSING

func tick(pos: Vector3,dt: float):
	elapsed+=dt
	var in_lane=absf(pos.z-17.)<3.51 and absf(pos.x-X_POS)<2.06 and absf(pos.y)<2.5
	match phase:
		Phase.READY:
			if in_lane: _set_phase(Phase.RINSING)
		Phase.RINSING:
			if elapsed>=DURATION: _set_phase(Phase.CLEAR)
		Phase.CLEAR:
			if not in_lane and elapsed>=HOLD: _set_phase(Phase.READY)
