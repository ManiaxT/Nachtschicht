extends RefCounted

# Wave number already travels with the match and reconnect state.
# Interpolate locally in simulation time so solo pause also pauses sunset.
const DYNAMIC = 4
const BLEND_SECONDS = 6.0
const STOPS = [
	# direction, sun, energy, ambient, fill, fog, density, sky haze, glow, exposure
	[Vector3(.68,.35,-.65),"ffe3b9",1.70,"d1e4ff",.60,"f3d9b8",.0026,.04,.34,.92],
	[Vector3(-.56,.63,-.65),"ffdfb8",1.86,"ccd9e9",.56,"c7b097",.0035,.055,.38,.90],
	[Vector3(-.74,.51,-.52),"ffd29a",1.78,"dec3a1",.51,"dba571",.0062,.13,.41,.92],
	[Vector3(-.82,.22,-.52),"ff9a52",1.56,"b87b68",.44,"b37359",.004,.08,.48,.94],
	[Vector3(-.48,.55,-.68),"8ab8ff",.58,"355078",.22,"18263b",.0048,.10,.62,.88],
]
var dynamic := false
var wave := 0
var position := 1.0
var start := 1.0
var target := 1.0
var progress := 1.0
var pulse := 0.0
var sun: DirectionalLight3D

static func wave_position(number: int) -> float:
	if number < 10: return clampf((number-1)/8.,0.,1.)
	if number < 20: return 2. + (number-10)*.065
	return minf(4.,3.+(number-20)*.2)

func select(town, mode: int):
	dynamic = mode == DYNAMIC
	wave = 0
	progress = 1.
	pulse = 0.
	position = [1.,1.,3.,4.,0.][clampi(mode,0,DYNAMIC)]
	target = position
	if not sun:
		for node in town.get_children():
			if node is DirectionalLight3D:
				sun = node
				break
	apply(town)

func tick(town, number: int, boss: bool, dt: float):
	if not dynamic or number < 1: return
	if number == wave and progress >= 1. and pulse <= 0.: return
	if number != wave:
		# Enter a recovered run directly at its current light level.
		var adjacent := number == wave+1
		start = position
		target = wave_position(number)
		progress = 0. if adjacent and start != target else 1.
		pulse = 3. if boss and adjacent else 0.
		wave = number
	progress = minf(1.,progress+dt/BLEND_SECONDS)
	position = lerpf(start,target,smoothstep(0.,1.,progress))
	pulse = maxf(0.,pulse-dt)
	apply(town)

func apply(town):
	var a: Array = STOPS[floori(position)]
	var b: Array = STOPS[ceili(position)]
	var t := fmod(position,1.)
	var direction: Vector3 = a[0].slerp(b[0],t).normalized()
	var env: Environment = town.environment
	env.ambient_light_color = Color(a[3]).lerp(Color(b[3]),t)
	env.ambient_light_energy = lerpf(a[4],b[4],t)
	env.ambient_light_sky_contribution = lerpf(.78,.34,clampf(position-2.6,0.,1.))
	env.fog_density = lerpf(a[6],b[6],t)
	env.fog_light_color = Color(a[5]).lerp(Color(b[5]),t)
	env.fog_sky_affect = lerpf(a[7],b[7],t)
	env.glow_intensity = lerpf(a[8],b[8],t)
	env.tonemap_exposure = lerpf(a[9],b[9],t)
	env.volumetric_fog_density = .0018
	if sun:
		sun.basis = Basis.looking_at(-direction,Vector3.UP)
		# Compatibility clips bright painted trim and concrete in direct sun.
		# Fade the correction out toward night, keeping ambient fill unchanged.
		var direct := lerpf(.53,1.,smoothstep(2.,4.,position)) if town.town_surfaces.compact else 1.
		sun.light_energy = lerpf(a[2],b[2],t)*direct
		sun.light_color = Color(a[1]).lerp(Color(b[1]),t)
		if RenderingServer.get_current_rendering_method() == "forward_plus":
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			sun.directional_shadow_split_1 = .08
			sun.directional_shadow_split_2 = .22
			sun.directional_shadow_split_3 = .50
			sun.directional_shadow_blend_splits = true
			sun.directional_shadow_max_distance = 76. + 4.*maxf(0.,1.-absf(position-3.))
		else:
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun.directional_shadow_split_1 = .24
			sun.directional_shadow_max_distance = 58.
	var dusk := clampf(position-2.,0.,1.)
	var night := clampf(position-3.,0.,1.)
	preload("res://material_library.gd").set_exterior_night(night)
	# The landing fill is now closer to the furniture. Warm and dim it at dusk.
	if town.mint_gallery_light:
		var fade := smoothstep(1.6,3.8,position)
		town.mint_gallery_light.light_energy=lerpf(.56,.32,fade)
		town.mint_gallery_light.light_color=Color("fff1db").lerp(Color("ffe6c4"),fade)
	var sky: ShaderMaterial = env.sky.sky_material
	sky.set_shader_parameter("sun_dir",direction)
	sky.set_shader_parameter("dusk",dusk)
	sky.set_shader_parameter("night",night)
	sky.set_shader_parameter("dust",maxf(0.,1.-absf(position-2.)))
	sky.set_shader_parameter("horizon_glow",smoothstep(0.,2.6,pulse)*(1.-smoothstep(2.6,3.,pulse)))
	if town.mesa_mat:
		town.mesa_mat.set_shader_parameter("dusk",dusk)
		town.mesa_mat.set_shader_parameter("night",night)
		town.mesa_mat.set_shader_parameter("sun_dir",direction)
	town.current_tod = 2 if night >= .99 else (1 if dusk > .05 else 0)
	if town.town_fx:
		town.town_fx.configure(town.town_detail,town.current_tod)
		town.town_fx.set_light_level(dusk,night)
