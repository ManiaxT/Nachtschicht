extends RefCounted

# A single indexed mesh per rigid assembly. Rings go counter-clockwise
# viewed from +Z. UV stores the surface type and edge polish, in object space.
const FINISH=preload("res://finish.gdshader")
const STEEL=0
const RUBBER=1
const BRASS=2
const ENAMEL=3
const WOOD=4
const CHROME=5
const LIGHT=6
const SWITCH=7
const CLOTH=8
const PAINT=9
const GLASS=10
const DIAL=11
const SATIN=12
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const FRONT=Basis.IDENTITY
const SIDE=Basis(Vector3.UP,PI/2)
const VERTICAL=Basis(Vector3.RIGHT,-PI/2)
static var cache={}
static var finish
static var pattern
static var fonts={}
var verts=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()
var tags=PackedVector2Array()
var indices=PackedInt32Array()
var tint=Color.WHITE
var tag=Vector2.ZERO

func ink(c,kind,shine=0.):
	tint=Color(c)
	tag=Vector2(kind,shine)

func vertex(p,n):
	verts.append(p)
	normals.append(n)
	colors.append(tint)
	tags.append(tag)

func quad(a,b,c,d):
	var n=(c-a).cross(b-a).normalized()
	var i=verts.size()
	vertex(a,n)
	vertex(b,n)
	vertex(c,n)
	vertex(d,n)
	indices.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))

func bridge(a,b):
	for i in a.size():
		var j=(i+1)%a.size()
		quad(a[i],a[j],b[j],b[i])

func face(ring,dir):
	var i=verts.size()
	for p in ring: vertex(p,dir)
	for j in range(1,ring.size()-1):
		indices.append_array(PackedInt32Array([i,i+j+1,i+j]))

func corners(p,x,y,r,b,n):
	var ring=PackedVector3Array()
	if r<=.00001:
		for v in [Vector3(x,y,0),Vector3(-x,y,0),Vector3(-x,-y,0),Vector3(x,-y,0)]:
			ring.append(p+b*v)
	else:
		r=minf(minf(x,y)*.997,r)
		for j in 4:
			var u=(x-r)*(1 if j in [0,3] else -1)
			var v=(y-r)*(1 if j<2 else -1)
			for k in n+1:
				var a=(j+float(k)/n)*PI*.5
				ring.append(p+b*Vector3(u+r*cos(a),v+r*sin(a),0))
	return ring

func box(p,size,c,kind=STEEL,r=.0,b=FRONT,bevel=.0,n=4):
	ink(c,kind)
	var s=size*.5
	var e=minf(bevel,s[s.min_axis_index()]*.84)
	var f=corners(p+b.z*(s.z-e),s.x,s.y,r,b,n)
	var a=corners(p-b.z*(s.z-e),s.x,s.y,r,b,n)
	bridge(f,a)
	if e>.00001:
		var rr=maxf(r-e,.00005) if r>.00001 else 0.
		var u=corners(p+b.z*s.z,s.x-e,s.y-e,rr,b,n)
		var v=corners(p-b.z*s.z,s.x-e,s.y-e,rr,b,n)
		tag.y=.82
		bridge(u,f)
		bridge(a,v)
		f=u
		a=v
		tag.y=0.
	face(f,b.z)
	a.reverse()
	face(a,-b.z)

func circle(p,b,r,n):
	var points=PackedVector3Array()
	for i in n:
		var a=TAU*i/n
		points.append(p+(b.x*cos(a)+b.y*sin(a))*r)
	return points

func round_strip(first,last,b):
	# A revolved surface has a radial normal even when the profile tapers.
	# Share the vertices along each ring, preserving hard seams between rings.
	var d=first[0]-last[0]
	var slope=Vector2(d.dot(b.z),-d.dot(b.x)).normalized()
	var count=first.size()
	var offset=verts.size()
	for i in count:
		var theta=i*TAU/count
		var normal=b*Vector3(cos(theta)*slope.x,sin(theta)*slope.x,slope.y)
		vertex(first[i],normal)
		vertex(last[i],normal)
		var a=offset+i*2
		var c=offset+((i+1)%count)*2
		indices.append_array(PackedInt32Array([a,c,c+1,a,c+1,a+1]))

# Revolved profile, pairs of axial position and radius, ordered front to back.
func turned(p,b,rows,c,kind=STEEL,n=24,hollow=false):
	ink(c,kind)
	var prev
	var first
	for row in rows:
		var ring=circle(p+b.z*row[0],b,row[1],n)
		if prev!=null:
			tag.y=row[2] if row.size()>2 else 0.
			if n>=12: round_strip(prev,ring,b)
			else: bridge(prev,ring)
		else:
			first=ring
			if not hollow: face(ring,b.z)
		prev=ring
	tag.y=0.
	if hollow: round_strip(prev,first,b)
	else:
		prev.reverse()
		face(prev,-b.z)

func cyl(p,rad,length,c,kind=STEEL,b=FRONT,n=20,e=.0):
	var h=length*.5
	var k=minf(minf(rad*.45,h*.6),e)
	if k>0.:
		turned(p,b,[[h,rad-k],[h-k,rad,.86],[-h+k,rad],[-h,rad-k,.62]],c,kind,n)
	else: turned(p,b,[[h,rad],[-h,rad]],c,kind,n)

func rod(a,b,r,c,kind=STEEL,n=10):
	var d=b-a
	if d.length_squared()<.000000001: return
	cyl((a+b)*.5,r,d.length(),c,kind,Basis(Quaternion(Z,d.normalized())),n)

func ring(p,r,inside,length,c,kind=STEEL,b=FRONT,n=32):
	var h=length*.5
	var e=minf(h*.52,(r-inside)*.3)
	turned(p,b,[[h,r-e],[h-e,r,.85],[-h+e,r],[-h,r-e,.65],[-h,inside], [h-e,inside],[h,inside+e,.8]],c,kind,n,true)

func screw(p,r,b=FRONT,c="697175",finish_type=STEEL):
	cyl(p,r,r*.44,c,finish_type,b,12,r*.094)
	cyl(p+b.z*r*.23,r*.53,r*.055,"0d1218",SATIN if finish_type==SATIN else RUBBER,b,6)

func finish_mesh(key=""):
	if cache.has(key): return cache[key]
	if verts.is_empty(): return null
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=verts
	a[Mesh.ARRAY_NORMAL]=normals
	a[Mesh.ARRAY_COLOR]=colors
	a[Mesh.ARRAY_TEX_UV]=tags
	a[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	if not finish:
		finish=ShaderMaterial.new()
		finish.shader=FINISH
		finish.set_shader_parameter("wear",pattern)
	mesh.surface_set_material(0,finish)
	if key!="": cache[key]=mesh
	return mesh

func attach(parent,key="",nearby=false):
	var mesh=finish_mesh(key)
	if not mesh: return null
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if nearby:
		node.visibility_range_end=48.
		node.visibility_range_end_margin=3.
	parent.add_child(node)
	return node

static func lettering(parent,pos,word,c,pixel,font="DIN",rot=FRONT):
	if not fonts.has(font):
		var face_font=SystemFont.new()
		match font:
			"display": face_font.font_names=PackedStringArray(["Impact","Bahnschrift","Arial"])
			"script":
				face_font.font_names=PackedStringArray(["Georgia","Cambria","Times New Roman"])
				face_font.font_italic=true
			"mono": face_font.font_names=PackedStringArray(["Consolas","Courier New"])
			_: face_font.font_names=PackedStringArray(["Bahnschrift","Segoe UI","Arial"])
		face_font.font_weight=700
		fonts[font]=face_font
	var lbl=Label3D.new()
	lbl.font=fonts[font]
	lbl.font_size=84
	lbl.text=word
	lbl.pixel_size=pixel
	lbl.position=pos
	lbl.basis=rot
	lbl.double_sided=false
	lbl.modulate=Color(c)
	lbl.outline_size=0
	lbl.visibility_range_end=20.
	lbl.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(lbl)
	return lbl
