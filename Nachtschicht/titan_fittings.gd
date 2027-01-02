extends "res://titan_entry.gd"

# Shared fittings for the 1957 test complex. All coordinates in bunker metres.
const H = preload("res://workshop.gd")
const MINT = "5cae9e"
const MILK = "dcdac3"
const COPPER = "da7840"
const NICKEL = "c9d5cb"
const GRAPHITE = "19353c"
const JADE = "235954"

var glass=H.new()

func glazing(parent):
	if glass.verts.is_empty(): return
	var pane=StandardMaterial3D.new()
	pane.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.albedo_color=Color(.44,.84,.86,.152)
	pane.roughness=.14
	pane.metallic=.14
	pane.cull_mode=BaseMaterial3D.CULL_BACK
	glass.attach(parent).material_override=pane

func mount(parent,title=""):
	var part=attach(parent)
	if title!="": part.name=title
	verts.clear()
	normals.clear()
	colors.clear()
	tags.clear()
	indices.clear()

func vents(p,w,n,b=FRONT):
	for i in n:
		var at=p+b.y*(i-(n-1)*.5)*.069
		box(at,Vector3(w,.044,.026),DARK,RUBBER,.017,b,0.,2)
		box(at+b.y*.022+b.z*.012,Vector3(w,.014,.025),NICKEL,STEEL,0.,b)

func meter(p,r,b=FRONT):
	cyl(p,r,.077,DARK,STEEL,b,20,.009)
	cyl(p+b.z*.043,r*.855,.029,MILK,ENAMEL,b,20)
	for j in 9:
		var a=b*Basis(Z,(j-4)*.337)
		box(p+b.z*.065+a.y*r*.68,Vector3(r*.066,r*.176,.01),OXIDE if j<2 else GRAPHITE,PAINT,0.,a)
	var pivot=p+b.z*.073-b.y*r*.29
	var angle=.96*sin(p.x*3.84+p.z*2.7)
	rod(pivot,pivot+(b.y.rotated(b.z,angle)*.793+b.y*.12)*r,.011,OXIDE,PAINT,6)
	cyl(pivot,r*.147,.021,IRON,STEEL,b,10)

# Pendant, black cable and flared porcelain shade. p is the bulb centre.
func pendant(parent,p,col,light=BULB,energy=1.5,reach=4.8):
	rod(p+UP*.19,Vector3(p.x,4.14,p.z),.022,DARK,RUBBER,7)
	turned(p,VERTICAL,[[.38,.079],[.29,.103],[.238,.174],[.093,.326],[.043,.38],[.01,.38]],col,ENAMEL,20)
	cyl(p,.363,.026,MILK,ENAMEL,VERTICAL,20)
	smooth_ellipsoid(p-UP*.031,Vector3(.164,.127,.164),light,LIGHT,FRONT,12,6)
	if energy>0.: local_light(parent,p-UP*.219,light,energy,reach).light_specular=.13

func cabinet(p,w,h,d,col,b=FRONT):
	var face=p+UP*h*.5+b.z*d*.5
	box(p+UP*h*.5,Vector3(w,h,d),DARK,PAINT,.038,b)
	box(face,Vector3(w-.046,h-.064,.074),col,C.LACQUER,.038,b,.012,2)
	var handle=face+b.z*.112-b.x*(w*.5-.164)
	rod(handle-UP*.155,handle+UP*.155,.031,NICKEL,CHROME,8)
	for s in [-1,1]:
		rod(handle+UP*.136*s,handle+UP*.136*s-b.z*.084,.028,NICKEL,CHROME,8)
		cyl(face+b.x*(w*.5-.043)+UP*h*.32*s+b.z*.025,.031,.164,IRON,STEEL,VERTICAL,8)

func crate(p,w,d,h,b=FRONT):
	var c=p+UP*h*.5
	box(c,Vector3(w,h,d),"905933",WOOD,.018,b)
	for k in [-1,1]:
		var edge=c+b.z*k*d*.5
		for i in [-1,1]:
			box(edge+UP*i*(h*.5-.06),Vector3(w,.106,.066),"cb9051",WOOD,.009,b)
		box(edge,Vector3(.234,.119,.076),MILK,PAINT,0.,b)
		var band=c+b.x*k*w*.329
		box(band,Vector3(.069,h+.014,d+.087),IRON,STEEL,0.,b)
		box(band+UP*(h*.5+.022),Vector3(.119,.038,.118),NICKEL,STEEL,0.,b)

func beam(p,length,b=FRONT):
	box(p,Vector3(.129,.257,length),GRAPHITE,STEEL,0.,b)
	for s in [-1,1]:
		box(p+UP*s*.123,Vector3(.367,.05,length),IRON,STEEL,0.,b)

func cable(points,r,col,kind=RUBBER):
	for i in range(1,points.size()):
		rod(points[i-1],points[i],r,col,kind,8)
		if i<points.size()-1:
			smooth_ellipsoid(points[i],Vector3.ONE*r*1.04,col,kind,FRONT,8,4)

func bay_border(p,width,depth,col):
	for s in [-1,1]:
		for t in [-1,1]:
			var corner=p+Vector3(s*width*.5,.014,t*depth*.5)
			box(corner-X*s*.585,Vector3(1.25,.007,.08),col,PAINT)
			box(corner-Z*t*.505,Vector3(.08,.007,.94),col,PAINT)

# One surface per room keeps the local lights within the OpenGL light budget.
# The opening in the silo is cut in the visible mesh inside its solid guard.
static func deck(parent,rect,zone):
	var surface=H.new()
	surface.ink("ffffff",C.SEALED_CONCRETE)
	var center=rect.get_center()
	var origin=Vector3(center.x,-.003,center.y)
	var x=X*rect.size.x*.5
	var z=Z*rect.size.y*.5
	if zone==4:
		var outer=[]
		var inner=[]
		for j in 4:
			var start=[-x-z,x-z,x+z,-x+z][j]
			var end=[x-z,x+z,-x+z,-x-z][j]
			for i in 28:
				var radial=start.lerp(end,float(i)/28.)
				outer.append(origin+radial)
				inner.append(origin+radial.normalized()*5.097)
		for j in outer.size():
			surface.quad(outer[j-1],outer[j],inner[j],inner[j-1])
	else:
		surface.quad(origin-x-z,origin+x-z,origin+x+z,origin-x+z)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://titan_deck.gdshader")
	mat.set_shader_parameter("pattern",H.pattern)
	mat.set_shader_parameter("zone",zone)
	mat.set_shader_parameter("finish",C.profile(C.SEALED_CONCRETE))
	surface.attach(parent).material_override=mat
	return mat
