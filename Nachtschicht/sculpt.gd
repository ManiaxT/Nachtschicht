extends RefCounted
# Procedural organic & armored character mesh builder.
# Each joint/part compiles into one indexed ArrayMesh using infected.gdshader.
# UV.x stores the material ID (0..7); UV.y stores edge wear/polish (0..1).

const FLESH=0
const WOUND=1
const BONE=2
const CLOTH=3
const LEATHER=4
const METAL=5
const GLOW=6
const GLASS=7

static var cache={}
static var finish: ShaderMaterial

var verts=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()
var tags=PackedVector2Array()
var indices=PackedInt32Array()

func _vert(p:Vector3,n:Vector3,col:Color,uv:Vector2)->int:
	var i=verts.size()
	verts.append(p)
	normals.append(n)
	colors.append(col)
	tags.append(uv)
	return i

func face(a:Vector3,b:Vector3,c:Vector3,col:Color,mat:int=0,edge:float=0.0):
	var normal=(c-a).cross(b-a).normalized()
	if normal.length_squared()<0.5: return
	var uv=Vector2(float(mat),edge)
	var i=_vert(a,normal,col,uv)
	_vert(b,normal,col,uv)
	_vert(c,normal,col,uv)
	indices.append_array(PackedInt32Array([i,i+1,i+2]))

func _quad_flat(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color,mat:int,edge:float=0.0):
	var n=(c-a).cross(b-a).normalized()
	if n.length_squared()<0.25: return
	var uv=Vector2(float(mat),edge)
	var i=_vert(a,n,col,uv)
	_vert(b,n,col,uv)
	_vert(c,n,col,uv)
	_vert(d,n,col,uv)
	indices.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))

func _emit_loft(rings:Array,cap_b:Vector3,cap_t:Vector3,col:Color,mat:int,smooth:bool,edge:float,close_bot:bool=true,close_top:bool=true):
	var rcount=rings.size()
	if rcount<2: return
	var sides=rings[0].size()
	var uv=Vector2(float(mat),edge)
	if smooth:
		var base=verts.size()
		var nbuf=PackedVector3Array()
		nbuf.resize(rcount*sides)
		nbuf.fill(Vector3.ZERO)
		for ri in rcount:
			for j in sides:
				verts.append(rings[ri][j])
				normals.append(Vector3.UP)
				colors.append(col)
				tags.append(uv)
		for ri in range(rcount-1):
			var r0=ri*sides
			var r1=(ri+1)*sides
			for j in sides:
				var k=(j+1)%sides
				var i0=r0+j
				var i1=r0+k
				var i2=r1+k
				var i3=r1+j
				var p0=rings[ri][j]
				var p1=rings[ri][k]
				var p2=rings[ri+1][k]
				var p3=rings[ri+1][j]
				var fn0=(p2-p0).cross(p1-p0)
				var fn1=(p3-p0).cross(p2-p0)
				nbuf[i0]+=fn0+fn1
				nbuf[i1]+=fn0
				nbuf[i2]+=fn0+fn1
				nbuf[i3]+=fn1
				indices.append_array(PackedInt32Array([base+i0,base+i1,base+i2,base+i0,base+i2,base+i3]))
		for idx in nbuf.size():
			var nn=nbuf[idx]
			normals[base+idx]=nn.normalized() if nn.length_squared()>0.000000001 else Vector3.UP
	else:
		for ri in range(rcount-1):
			for j in sides:
				var k=(j+1)%sides
				_quad_flat(rings[ri][j],rings[ri][k],rings[ri+1][k],rings[ri+1][j],col,mat,edge)
	if close_bot:
		var first=rings[0]
		var cb=verts.size()
		for p in first: _vert(p,cap_b,col,uv)
		for j in range(1,sides-1):
			indices.append_array(PackedInt32Array([cb,cb+j,cb+j+1]))
	if close_top:
		var last=rings[rcount-1]
		var ct=verts.size()
		for p in last: _vert(p,cap_t,col,uv)
		for j in range(1,sides-1):
			indices.append_array(PackedInt32Array([ct,ct+j+1,ct+j]))

# Lofted elliptical cross-sections ordered bottom-to-top (increasing Y in local space).
# Row: [y, radius_x, radius_z, optional z_offset, optional x_offset]
func shape(rows:Array,code:String,origin:Vector3=Vector3.ZERO,angle:Vector3=Vector3.ZERO,sides:int=16,mat:int=0,smooth:bool=true,edge:float=0.0):
	if rows.size()<2: return
	var col=Color(code)
	var b=Basis.from_euler(angle)
	var rings=[]
	for r in rows:
		var ring=[]
		var ox=r[4] if r.size()>4 else 0.0
		var oz=r[3] if r.size()>3 else 0.0
		for j in sides:
			var a=TAU*j/sides
			ring.append(origin+b*Vector3(ox+sin(a)*r[1],r[0],oz-cos(a)*r[2]))
		rings.append(ring)
	var bot_r=rows[0]
	var top_r=rows[rows.size()-1]
	_emit_loft(rings,-b.y,b.y,col,mat,smooth,edge,maxf(bot_r[1],bot_r[2])>0.002,maxf(top_r[1],top_r[2])>0.002)

func oval(p:Vector3,sz:Vector3,c:String,rot:Vector3=Vector3.ZERO,sides:int=14,mat:int=0,smooth:bool=true,edge:float=0.0):
	var rows=[]
	for u in [-0.992,-0.82,-0.46,0.0,0.46,0.82,0.992]:
		var rad=sqrt(maxf(0.0001,1.0-u*u))
		rows.append([u*sz.y,rad*sz.x,rad*sz.z])
	shape(rows,c,p,rot,sides,mat,smooth,edge)

# Tapered straight or curved quadratic-Bezier tube (hoses, ribs, tendons, cables, antennas, claws).
func tube(a:Vector3,b:Vector3,r0:float,r1:float,c:String,sides:int=12,mat:int=0,smooth:bool=true,mid_sag:Vector3=Vector3.ZERO,edge:float=0.0):
	var d=b-a
	if d.length_squared()<0.0000001: return
	var col=Color(c)
	var steps=5 if mid_sag.length_squared()>0.0000001 else 1
	var ctrl=(a+b)*0.5+mid_sag
	var pts=[]
	for i in steps+1:
		var t=float(i)/steps
		var omt=1.0-t
		pts.append(a*(omt*omt)+ctrl*(2.0*omt*t)+b*(t*t))
	var rings=[]
	var t0=(pts[1]-pts[0]).normalized()
	var ref=Vector3.RIGHT if absf(t0.dot(Vector3.RIGHT))<0.9 else Vector3.BACK
	var right=t0.cross(ref).normalized()
	var fwd=right.cross(t0).normalized()
	var b_start=Basis(right,t0,fwd)
	var b_end=b_start
	for i in steps+1:
		var tang
		if i==0: tang=(pts[1]-pts[0]).normalized()
		elif i==steps: tang=(pts[steps]-pts[steps-1]).normalized()
		else: tang=(pts[i+1]-pts[i-1]).normalized()
		right=right-tang*right.dot(tang)
		if right.length_squared()<0.0001:
			var alt=Vector3.RIGHT if absf(tang.dot(Vector3.RIGHT))<0.9 else Vector3.BACK
			right=tang.cross(alt)
		right=right.normalized()
		fwd=right.cross(tang).normalized()
		var cur_b=Basis(right,tang,fwd)
		if i==steps: b_end=cur_b
		var rad=lerpf(r0,r1,float(i)/steps)
		var ring=[]
		for j in sides:
			var ang=TAU*j/sides
			ring.append(pts[i]+cur_b*Vector3(sin(ang)*rad,0.0,-cos(ang)*rad))
		rings.append(ring)
	_emit_loft(rings,-b_start.y,b_end.y,col,mat,smooth,edge,r0>0.0015,r1>0.0015)

func _oct_ring(p:Vector3,b:Basis,hx:float,hz:float,y:float,e:float)->Array:
	var c=clampf(e,0.0002,minf(hx,hz)*0.82)
	return [
		p+b*Vector3(hx-c,y,-hz),
		p+b*Vector3(hx,y,-hz+c),
		p+b*Vector3(hx,y,hz-c),
		p+b*Vector3(hx-c,y,hz),
		p+b*Vector3(-hx+c,y,hz),
		p+b*Vector3(-hx,y,hz-c),
		p+b*Vector3(-hx,y,-hz+c),
		p+b*Vector3(-hx+c,y,-hz)
	]

# Beveled armor plate / buckle / crate / strap block with UV.y edge highlights on chamfers.
func plate(p:Vector3,sz:Vector3,c:String,rot:Vector3=Vector3.ZERO,mat:int=5,bevel:float=0.005):
	var col=Color(c)
	var b=Basis.from_euler(rot)
	var s=sz*0.5
	var e=clampf(bevel,0.0004,minf(minf(s.x,s.y),s.z)*0.72)
	var r0=_oct_ring(p,b,s.x-e,s.z-e,-s.y,e*0.7)
	var r1=_oct_ring(p,b,s.x,s.z,-s.y+e,e)
	var r2=_oct_ring(p,b,s.x,s.z,s.y-e,e)
	var r3=_oct_ring(p,b,s.x-e,s.z-e,s.y,e*0.7)
	for j in 8:
		var k=(j+1)%8
		var side_edge=0.80 if (j%2==1) else 0.0
		_quad_flat(r0[j],r0[k],r1[k],r1[j],col,mat,0.80)
		_quad_flat(r1[j],r1[k],r2[k],r2[j],col,mat,side_edge)
		_quad_flat(r2[j],r2[k],r3[k],r3[j],col,mat,0.80)
	var uv=Vector2(float(mat),0.0)
	var cb=verts.size()
	for pt in r0: _vert(pt,-b.y,col,uv)
	for j in range(1,7):
		indices.append_array(PackedInt32Array([cb,cb+j,cb+j+1]))
	var ct=verts.size()
	for pt in r3: _vert(pt,b.y,col,uv)
	for j in range(1,7):
		indices.append_array(PackedInt32Array([ct,ct+j+1,ct+j]))

# Hollow beveled ring/collar/porthole rim/coil around local Y axis.
func ring(p:Vector3,r_out:float,r_in:float,h:float,c:String,rot:Vector3=Vector3.ZERO,sides:int=20,mat:int=5,edge:float=0.65):
	var ri=minf(r_in,r_out-0.001)
	if ri<=0.0005: return
	var col=Color(c)
	var b=Basis.from_euler(rot)
	var hh=h*0.5
	var e=minf((r_out-ri)*0.26,hh*0.42)
	var prof=[
		[-hh,r_out-e,edge],
		[-hh+e,r_out,edge],
		[hh-e,r_out,0.0],
		[hh,r_out-e,edge],
		[hh,ri+e,edge],
		[hh-e,ri,edge],
		[-hh+e,ri,0.0],
		[-hh,ri+e,edge]
	]
	var rings=[]
	for row in prof:
		var pts=[]
		for j in sides:
			var a=TAU*j/sides
			pts.append(p+b*Vector3(sin(a)*row[1],row[0],-cos(a)*row[1]))
		rings.append(pts)
	var nprof=prof.size()
	for pi in nprof:
		var pnext=(pi+1)%nprof
		var ed=prof[pnext][2]
		if pi==0 or pi==2 or pi==4 or pi==6:
			# Chamfer or rim flat strips
			for j in sides:
				var k=(j+1)%sides
				_quad_flat(rings[pi][j],rings[pi][k],rings[pnext][k],rings[pnext][j],col,mat,ed)
		elif pi==1 or pi==5:
			# Smooth radial outer (pi==1) or inner (pi==5) cylindrical face
			var sign_n=1.0 if pi==1 else -1.0
			var uv=Vector2(float(mat),0.0)
			var base=verts.size()
			for j in sides:
				var a=TAU*j/sides
				var rn=b*Vector3(sin(a)*sign_n,0.0,-cos(a)*sign_n)
				_vert(rings[pi][j],rn,col,uv)
				_vert(rings[pnext][j],rn,col,uv)
			for j in sides:
				var k=(j+1)%sides
				var i0=base+j*2
				var i1=base+k*2
				indices.append_array(PackedInt32Array([i0,i1,i1+1,i0,i1+1,i0+1]))
		else:
			# Flat top (pi==3) and bottom (pi==7) annular caps
			for j in sides:
				var k=(j+1)%sides
				_quad_flat(rings[pi][j],rings[pi][k],rings[pnext][k],rings[pnext][j],col,mat,0.0)

# Circle of small hemispherical rivets lying in local XZ plane of rot.
func rivets(p:Vector3,r:float,count:int,rv_r:float,c:String,rot:Vector3=Vector3.ZERO,mat:int=5):
	var b=Basis.from_euler(rot)
	for i in count:
		var a=TAU*i/count
		var pos=p+b*Vector3(sin(a)*r,0.0,-cos(a)*r)
		oval(pos,Vector3(rv_r,rv_r*0.72,rv_r),c,rot,8,mat,true,0.85)

func attach(parent:Node,key:String):
	var n=MeshInstance3D.new()
	if not cache.has(key):
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=verts
		arrays[Mesh.ARRAY_NORMAL]=normals
		arrays[Mesh.ARRAY_COLOR]=colors
		arrays[Mesh.ARRAY_TEX_UV]=tags
		arrays[Mesh.ARRAY_INDEX]=indices
		var m=ArrayMesh.new()
		if not verts.is_empty():
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			if not finish:
				finish=ShaderMaterial.new()
				finish.shader=preload("res://infected.gdshader")
			var pat=preload("res://workshop.gd").pattern
			if pat:
				finish.set_shader_parameter("wear",pat)
			m.surface_set_material(0,finish)
		cache[key]=m
	n.mesh=cache[key]
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n
