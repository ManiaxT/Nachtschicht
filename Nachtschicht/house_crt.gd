extends RefCounted

const H = preload("res://workshop.gd")
const SCREEN = preload("res://house_crt.gdshader")
const GLYPHS = {
	"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],
	"D":[30,17,17,17,17,17,30],"E":[31,16,16,30,16,16,31],
	"G":[14,17,16,23,17,17,14],"I":[31,4,4,4,4,4,31],
	"L":[16,16,16,16,16,16,31],"N":[17,25,25,21,19,19,17],
	"O":[14,17,17,17,17,17,14],"P":[30,17,17,30,16,16,16],
	"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],
	"Y":[17,17,10,4,4,4,4],
}
static var materials = {}

static func material(mint):
	if materials.has(mint): return materials[mint]
	var text = "PLEASE STAND BY" if mint else "NO SIGNAL"
	var img = Image.create_empty(384,48,false,Image.FORMAT_R8)
	var left = (img.get_width()-(text.length()*6-1)*4)/2
	for i in text.length():
		if text[i]==" ": continue
		var rows = GLYPHS[text[i]]
		for y in 7:
			for x in 5:
				if rows[y] & (16>>x):
					img.fill_rect(Rect2i(left+(i*6+x)*4,7+y*5,4,5),Color.WHITE)
	img.generate_mipmaps()
	var mat = ShaderMaterial.new()
	mat.shader = SCREEN
	mat.set_shader_parameter("caption",ImageTexture.create_from_image(img))
	mat.set_shader_parameter("mint",mint)
	materials[mint] = mat
	return mat

static func install(parent,centre,mint):
	var mesh = H.new()
	var key = "House CRT glass"
	if not H.cache.has(key):
		# Rounded concentric rings give the screen a 52 mm convex crown.
		var rings = []
		for step in range(1,10):
			var t=step/9.
			var ring=mesh.corners(Vector3(0,0,.052*(1.-t*t)),.776*t,.411*t,.157*t,Basis.IDENTITY,5)
			rings.append(ring)
		mesh.smooth_loft(rings,true,false)
		# The loft's start cap normally faces backwards. On the CRT it is
		# the very front of the dome, with its normal continuous across the crown.
		mesh.verts[-1]=Vector3(0,0,.052)
		mesh.normals[-1]=Vector3.BACK
		for i in mesh.verts.size():
			var v=mesh.verts[i]
			mesh.tags[i]=Vector2(.5+v.x/1.552,.5-v.y/.822)
	var node=mesh.attach(parent,key)
	node.position=centre
	node.material_override=material(mint)
	node.visibility_range_end=35.
	node.visibility_range_end_margin=3.
