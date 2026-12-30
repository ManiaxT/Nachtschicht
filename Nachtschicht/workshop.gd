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
const FATIGUES=13
const GLOVE=14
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
# Per builder, so scene props, high-detail weapons and other clients never
# inherit a lower tessellation from an earlier build.
var compact_weapon=false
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

# Smooth-shaded organic loft across closed cross-section rings (same winding as bridge).
func smooth_loft(rings,close_start=false,close_end=false):
	var rows=rings.size()
	if rows<2: return
	var cols=rings[0].size()
	if cols<3: return
	var total=rows*cols
	var acc=PackedVector3Array()
	acc.resize(total)
	acc.fill(Vector3.ZERO)
	for r in rows-1:
		var a=rings[r]
		var b=rings[r+1]
		for i in cols:
			var j=(i+1)%cols
			var n=(b[j]-a[i]).cross(a[j]-a[i])
			acc[r*cols+i]+=n
			acc[r*cols+j]+=n
			acc[(r+1)*cols+j]+=n
			acc[(r+1)*cols+i]+=n
	var base=verts.size()
	for r in rows:
		var ring=rings[r]
		for i in cols:
			var n=acc[r*cols+i]
			n=n.normalized() if n.length_squared()>1e-12 else UP
			vertex(ring[i],n)
	for r in rows-1:
		var r0=base+r*cols
		var r1=base+(r+1)*cols
		for i in cols:
			var j=(i+1)%cols
			indices.append_array(PackedInt32Array([r0+i,r0+j,r1+j,r0+i,r1+j,r1+i]))
	if close_start:
		var c0=Vector3.ZERO
		for p in rings[0]: c0+=p
		c0/=float(cols)
		var dir0=(rings[0][1]-c0).cross(rings[0][0]-c0)
		var n0=dir0.normalized() if dir0.length_squared()>1e-12 else Z
		var ci=verts.size()
		vertex(c0,n0)
		for i in cols:
			var j=(i+1)%cols
			indices.append_array(PackedInt32Array([ci,base+j,base+i]))
	if close_end:
		var last_r=rings[rows-1]
		var c1=Vector3.ZERO
		for p in last_r: c1+=p
		c1/=float(cols)
		var dir1=(last_r[0]-c1).cross(last_r[1]-c1)
		var n1=dir1.normalized() if dir1.length_squared()>1e-12 else -Z
		var ci=verts.size()
		vertex(c1,n1)
		var rb=base+(rows-1)*cols
		for i in cols:
			var j=(i+1)%cols
			indices.append_array(PackedInt32Array([ci,rb+i,rb+j]))

# Smooth organic ellipsoid/dome for palms, thumb muscles, knuckle shells & padded joints.
func smooth_ellipsoid(p,radii,c,kind=STEEL,b=FRONT,n=18,stacks=10):
	ink(c,kind)
	var rings=[]
	for s in stacks+1:
		var th=lerpf(PI*.5,-PI*.5,float(s)/stacks)
		var rr=maxf(.002,cos(th))
		var zz=sin(th)*radii.z
		var ring=PackedVector3Array()
		for k in n:
			var a=TAU*k/n
			ring.append(p+b*Vector3(cos(a)*radii.x*rr,sin(a)*radii.y*rr,zz))
		rings.append(ring)
	smooth_loft(rings,true,true)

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

func box(p,size,c,kind=STEEL,r=.0,b=FRONT,bevel=.0,n=4,retain_corners=false):
	if compact_weapon and r>0. and not retain_corners:
		n=mini(n,1 if r<.004 else 2)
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
	# Keep the axis and extremal points of round fittings. Retain the same
	# axial rings and lips so moving joints and hollow bores still close.
	var smooth=n>=12
	if compact_weapon and smooth:
		var radius=0.
		for row in rows: radius=maxf(radius,row[1])
		# Large drums need their original curvature under the radial ribs.
		if radius<.042:
			n=mini(n,8 if radius<=.008 else (12 if radius<=.022 else 16))
	ink(c,kind)
	var prev
	var first
	for row in rows:
		var ring=circle(p+b.z*row[0],b,row[1],n)
		if prev!=null:
			tag.y=row[2] if row.size()>2 else 0.
			if smooth: round_strip(prev,ring,b)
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

# Extrude a 2D (z, y) side-profile silhouette symmetrically along X (-half_w .. +half_w).
func extrude_side(pts_in,half_w,c,kind=STEEL,bevel=.0):
	var pts=PackedVector2Array()
	for q in pts_in:
		var v=Vector2(q[0],q[1]) if typeof(q)!=TYPE_VECTOR2 else q
		if pts.is_empty() or pts[pts.size()-1].distance_squared_to(v)>.00000001:
			pts.append(v)
	if pts.size()>1 and pts[0].distance_squared_to(pts[pts.size()-1])<=.00000001:
		pts.remove_at(pts.size()-1)
	if pts.size()<3: return
	var area=0.
	for i in pts.size():
		var p0=pts[i]
		var p1=pts[(i+1)%pts.size()]
		area+=p0.x*p1.y-p1.x*p0.y
	if absf(area)<.00000001: return
	if area<0.: pts.reverse()
	var n=pts.size()
	var e=minf(bevel,half_w*.72)
	var p_in=pts
	var use_bevel=e>.0001
	if use_bevel:
		var inset=PackedVector2Array()
		for i in n:
			var prev_p=pts[(i-1+n)%n]
			var cur_p=pts[i]
			var next_p=pts[(i+1)%n]
			var e0=(cur_p-prev_p).normalized()
			var e1=(next_p-cur_p).normalized()
			var n0=Vector2(-e0.y,e0.x)
			var n1=Vector2(-e1.y,e1.x)
			var m_dir=n0+n1
			var scale=e
			if m_dir.length_squared()<.0001:
				m_dir=n0
			else:
				m_dir=m_dir.normalized()
				scale=e/maxf(.42,n0.dot(m_dir))
			var max_lim=minf(cur_p.distance_to(prev_p),cur_p.distance_to(next_p))*.38
			scale=minf(scale,minf(e*1.9,max_lim))
			inset.append(cur_p+m_dir*scale)
		var in_area=0.
		for i in n:
			var a=inset[i]
			var b=inset[(i+1)%n]
			in_area+=a.x*b.y-b.x*a.y
		var test_tris=Geometry2D.triangulate_polygon(inset)
		if in_area>.00000001 and test_tris.size()==(n-2)*3:
			p_in=inset
		else:
			use_bevel=false
			e=0.
	var tris=Geometry2D.triangulate_polygon(p_in)
	if tris.is_empty():
		use_bevel=false
		e=0.
		p_in=pts
		tris=Geometry2D.triangulate_polygon(pts)
	if tris.is_empty(): return
	ink(c,kind)
	var wall_x=half_w-e if use_bevel else half_w
	var base_r=verts.size()
	for q in p_in: vertex(Vector3(half_w,q.y,q.x),X)
	var base_l=verts.size()
	for q in p_in: vertex(Vector3(-half_w,q.y,q.x),-X)
	for k in range(0,tris.size(),3):
		var i0=tris[k]
		var i1=tris[k+1]
		var i2=tris[k+2]
		if (p_in[i1]-p_in[i0]).cross(p_in[i2]-p_in[i0])<0.:
			var tmp=i1
			i1=i2
			i2=tmp
		indices.append_array(PackedInt32Array([base_r+i0,base_r+i1,base_r+i2,base_l+i0,base_l+i2,base_l+i1]))
	for i in n:
		var j=(i+1)%n
		var r0=Vector3(wall_x,pts[i].y,pts[i].x)
		var r1=Vector3(wall_x,pts[j].y,pts[j].x)
		var l0=Vector3(-wall_x,pts[i].y,pts[i].x)
		var l1=Vector3(-wall_x,pts[j].y,pts[j].x)
		tag.y=0.
		quad(r0,l0,l1,r1)
		if use_bevel:
			var ri0=Vector3(half_w,p_in[i].y,p_in[i].x)
			var ri1=Vector3(half_w,p_in[j].y,p_in[j].x)
			var li0=Vector3(-half_w,p_in[i].y,p_in[i].x)
			var li1=Vector3(-half_w,p_in[j].y,p_in[j].x)
			tag.y=.84
			quad(ri0,r0,r1,ri1)
			quad(l0,li0,li1,l1)
	tag.y=0.

# Loft chamfered octagonal cross-sections ordered from +Z (back) to -Z (front).
# Row format: [z, w_bot, w_top, y_bot, y_top, c_bot, c_top]
func loft_oct(sections,c,kind=STEEL):
	if sections.size()<2: return
	ink(c,kind)
	var prev=null
	var first=null
	for row in sections:
		var z=row[0]
		var hb=row[1]*.5
		var ht=row[2]*.5
		var yb=row[3]
		var yt=row[4]
		var hh=maxf(.0005,(yt-yb)*.45)
		var cb=clampf(row[5],.0002,minf(hb*.86,hh))
		var ct=clampf(row[6],.0002,minf(ht*.86,hh))
		var ring=PackedVector3Array([
			Vector3(ht-ct,yt,z),
			Vector3(-ht+ct,yt,z),
			Vector3(-ht,yt-ct,z),
			Vector3(-hb,yb+cb,z),
			Vector3(-hb+cb,yb,z),
			Vector3(hb-cb,yb,z),
			Vector3(hb,yb+cb,z),
			Vector3(ht,yt-ct,z)
		])
		if prev!=null:
			for idx in 8:
				var nxt=(idx+1)%8
				tag.y=.80 if (idx==1 or idx==3 or idx==5 or idx==7) else 0.
				quad(prev[idx],prev[nxt],ring[nxt],ring[idx])
		else:
			first=ring
			tag.y=0.
			face(ring,Z)
		prev=ring
	tag.y=0.
	prev.reverse()
	face(prev,-Z)

func finish_mesh(key=""):
	if cache.has(key): return cache[key]
	if verts.is_empty():
		if key!="": cache[key]=null
		return null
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
