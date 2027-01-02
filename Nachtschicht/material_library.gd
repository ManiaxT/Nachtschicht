extends RefCounted

# IDs 0..14 stay compatible with workshop.gd's baked UV tags.
const H=preload("res://workshop.gd")
const FINISH=preload("res://material_c.gdshader")
enum { LACQUER=15, CERAMIC, TILE, PAPER, BAKELITE, LAMINATE, FRUIT, FLOOR_TILE,
	VENEER, PLASTER, CONCRETE, BRICK, ASPHALT, LEAF, SOIL, ROCK, SEALED_CONCRETE }
# Roughness, metallic, remaining artificial colour noise, specular.
const PROFILES=[
	[.34,.83,.05,.52], # brushed steel
	[.78,.0,.10,.26], # rubber
	[.29,.82,.02,.55], # brass
	[.235,.04,0.,.50], # enamel
	[.50,0.,.20,.36], # timber
	[.16,.94,0.,.58], # chrome
	[.24,.0,0.,.4], [.4,.0,0.,.4], # bulb, switch
	[.84,.0,.05,.23], # fabric
	[.64,.0,.05,.28], # matte paint
	[.115,.0,0.,.64], # glass
	[.48,.0,0.,.3], [.6,.0,.05,.3], [.8,.0,.10,.2], [.7,.0,.15,.25],
	[.365,.015,.02,.45], # painted cabinets
	[.195,.0,0.,.48], # glazed crockery
	[.265,.0,.02,.46], # wall tile
	[.85,0.,0.,.18], # paper
	[.28,0.,0.,.46], # Bakelite
	[.395,0.,.10,.4], # laminate
	[.51,0.,.20,.36], # fruit
	[.415,0.,.05,.39], # floor tile
	[.32,0.,.10,.44], [.84,0.,.05,.23], [.81,0.,.35,.24],
	[.79,0.,.45,.24], [.86,0.,.55,.18], [.54,0.,.10,.32], [.91,0.,.60,.14],
	[.87,0.,.55,.18], # stratified Mojave sandstone rock (45% calm grain)
	[.68,0.,.20,.31] # sealed industrial floor, fine relief under the coating
]
static var palette: ImageTexture
static var shared: ShaderMaterial
static var exterior: ShaderMaterial

static func profile(kind: int) -> Vector4:
	var row=PROFILES[kind]
	return Vector4(row[0],row[1],row[2],row[3])

static func material(kind=-1,tint=Color.WHITE):
	if not shared:
		var image=Image.create_empty(PROFILES.size(),1,false,Image.FORMAT_RGBA8)
		for i in PROFILES.size():
			var v=PROFILES[i]
			image.set_pixel(i,0,Color(v[0],v[1],v[2],v[3]))
		palette=ImageTexture.create_from_image(image)
		shared=ShaderMaterial.new()
		shared.shader=FINISH
		shared.set_shader_parameter("profiles",palette)
		shared.set_shader_parameter("pattern",H.pattern)
		shared.set_shader_parameter("switch_power",0.)
	if kind<0: return shared
	var mat=shared.duplicate()
	mat.set_shader_parameter("fixed_kind",kind)
	mat.set_shader_parameter("tint",tint)
	return mat

static func exterior_material():
	if not exterior:
		exterior=material().duplicate()
		exterior.set_shader_parameter("ambient_fill",.78)
	return exterior

static func set_exterior_night(night: float):
	if exterior:
		exterior.set_shader_parameter("ambient_fill",lerpf(.78,.11,clampf(night,0.,1.)))
