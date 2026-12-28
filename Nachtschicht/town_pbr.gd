extends RefCounted

# Per town, shared across every paint colour. Keep other maps free of texture loads.
const SURFACE = preload("res://town_surface.gdshader")
# Physical repeat in metres, mean sRGB of the source, relief, colour variation.
const FINISHES = {
	"siding": [1.75, "4c3d32", .58, .48],
	"brick": [1.65, "856b55", .85, .82],
	"roof": [7.6, "575652", .88, .75],
	"plaster": [1.25, "8c8675", .44, .41],
	"oak": [1.6, "a27554", .58, .66],
	"timber": [1.8, "604b39", .78, .68],
	"steel": [.62, "3d321c", .66, .52],
}
const CHANNELS = ["albedo", "normal", "orm"]
var sets := {}
# Skip decoding on dedicated servers and gameplay tests. The PBR test opts in.
var enabled := DisplayServer.get_name() != "headless"
var compact: bool = ProjectSettings.get_setting("rendering/renderer/rendering_method", "") == "gl_compatibility"

func texture(path: String, normal: bool) -> Texture2D:
	# Exported builds use Godot's compressed imports. The Linux launcher also
	# works from a fresh checkout without a .godot/imported directory.
	if OS.has_feature("template"):
		return load(path) if ResourceLoader.exists(path) else null
	if not FileAccess.file_exists(path):
		return null
	if not compact and DisplayServer.get_name() != "headless":
		var settings := ConfigFile.new()
		if settings.load(path + ".import") == OK:
			var imported: String = settings.get_value("remap", "path.s3tc", "")
			if not imported.is_empty() and FileAccess.file_exists(imported):
				return load(path)
	var image := Image.new()
	if image.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	if compact:
		image.resize(512, 512, Image.INTERPOLATE_BILINEAR)
	image.generate_mipmaps(normal)
	return ImageTexture.create_from_image(image)

func bind_maps(mat: ShaderMaterial, key: String, prefix: String) -> bool:
	if not enabled: return false
	if not sets.has(key):
		var maps := {}
		for channel in CHANNELS:
			var path := "res://town_pbr/%s_%s.jpg" % [key, channel]
			var tex := texture(path, channel == "normal")
			if tex == null:
				push_warning("Missing town texture: " + path)
				maps.clear()
				break
			maps[channel] = tex
		sets[key] = maps
	if sets[key].is_empty():
		return false
	for channel in CHANNELS:
		mat.set_shader_parameter(prefix + channel, sets[key][channel])
	return true

func surface(key: String, tint: Color) -> ShaderMaterial:
	if not enabled: return null
	var mat := ShaderMaterial.new()
	mat.shader = SURFACE
	if not bind_maps(mat, key, "base_"):
		return null
	var config: Array = FINISHES[key]
	mat.set_shader_parameter("tint", tint)
	mat.set_shader_parameter("repeat_m", config[0])
	mat.set_shader_parameter("reference_color", Color(config[1]))
	mat.set_shader_parameter("relief", config[2])
	mat.set_shader_parameter("variation", config[3])
	mat.set_shader_parameter("vertical_boards", key == "timber")
	mat.set_shader_parameter("painted", key == "siding")
	mat.set_shader_parameter("varnished", key == "oak")
	mat.set_shader_parameter("steel", key == "steel")
	if key == "plaster":
		mat.set_shader_parameter("paving", bind_maps(mat, "concrete", "pave_"))
	return mat
