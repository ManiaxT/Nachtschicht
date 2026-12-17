extends RefCounted
# Small faceted sections of a skinned character. Each joint has a single
# mesh shared by all characters of a given type.
static var cache={}
static var finish: StandardMaterial3D
var verts=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()

func face(a,b,c,col):
	var normal=(c-a).cross(b-a).normalized()
	if normal.length_squared()<0.5: return
	for p in [a,b,c]:
		verts.append(p)
		normals.append(normal)
		colors.append(col)

# Each row describes y, horizontal and depth radii, then optional depth/x offsets.
func shape(rows,code,origin=Vector3.ZERO,angle=Vector3.ZERO,sides=10):
	var color=Color(code).srgb_to_linear()
	var basis=Basis.from_euler(angle)
	var last=[]
	for r in rows:
		var ring=[]
		for j in sides:
			var a=TAU*j/sides
			var x=r[4] if r.size()>4 else 0
			var z=r[3] if r.size()>3 else 0
			ring.append(origin+basis*Vector3(x+sin(a)*r[1],r[0],z-cos(a)*r[2]))
		if not last.is_empty():
			for j in sides:
				var k=(j+1)%sides
				face(last[j],last[k],ring[k],color)
				face(last[j],ring[k],ring[j],color)
		else:
			for j in range(1,sides-1): face(ring[0],ring[j],ring[j+1],color)
		last=ring
	for j in range(1,sides-1): face(last[0],last[j+1],last[j],color)

func oval(p,sz,c,rot=Vector3.ZERO,sides=8):
	var rows=[]
	for u in [-1.0,-0.65,0,0.65,1.0]:
		var radius=sqrt(1-u*u)
		rows.append([u*sz.y,radius*sz.x,radius*sz.z])
	shape(rows,c,p,rot,sides)

func attach(parent,key):
	var n=MeshInstance3D.new()
	if not cache.has(key):
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=verts
		arrays[Mesh.ARRAY_NORMAL]=normals
		arrays[Mesh.ARRAY_COLOR]=colors
		var m=ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		if not finish:
			finish=StandardMaterial3D.new()
			finish.vertex_color_use_as_albedo=true
			finish.roughness=0.71
		m.surface_set_material(0,finish)
		cache[key]=m
	n.mesh=cache[key]
	parent.add_child(n)
	return n
