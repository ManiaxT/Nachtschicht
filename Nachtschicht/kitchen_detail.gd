extends RefCounted

const H=preload("res://workshop.gd")
const Z=Vector3.BACK
const U=Vector3.UP
const X=Vector3.RIGHT

# Sweep one continuous tube. Cross sections face back along the path.
static func tube(m,path,r,n,tint,kind,side,caps=true):
	var rings=[]
	for i in path.size():
		var tangent=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
		var b=Basis(side,side.cross(tangent),-tangent)
		rings.append(m.circle(path[i],b,r,n))
	m.ink(tint,kind)
	m.smooth_loft(rings)
	if not caps: return
	m.face(rings[0],(path[0]-path[1]).normalized())
	rings[-1].reverse()
	m.face(rings[-1],(path[-1]-path[-2]).normalized())

static func pull(m,a,b,r,depth,n,tint,front=Z,kind=H.CHROME):
	var axis=(b-a).normalized()
	var path=[a]
	var bend=depth-r*.45
	for i in 3:
		var t=i*PI/4.
		path.append(a+axis*bend*(1.-cos(t))+front*(depth-bend+bend*sin(t)))
	for i in 3:
		var t=i*PI/4.
		path.append(b-axis*bend*(1.-sin(t))+front*(depth-bend+bend*cos(t)))
	path.append(b)
	tube(m,path,r,n,tint,kind,axis.cross(front),false)

# Merge corner normals only across gentle bends in the same finish.
# Weight by triangle area to keep broad planes flat alongside narrow bevels.
static func smooth(m):
	var groups={}
	for i in range(0,m.indices.size(),3):
		var a=m.verts[m.indices[i]]
		var b=m.verts[m.indices[i+1]]
		var c=m.verts[m.indices[i+2]]
		var area=(c-a).cross(b-a)
		for j in 3:
			var k=m.indices[i+j]
			var key=m.verts[k]
			if not groups.has(key): groups[key]=[]
			groups[key].append([k,area])
	var old=m.normals.duplicate()
	for group in groups.values():
		for face in group:
			var k=face[0]
			var total=Vector3.ZERO
			for other in group:
				var t=other[0]
				if m.tags[k].x==m.tags[t].x and old[k].dot(old[t])>.43:
					total+=other[1]
			if total.length_squared()>1e-14 and total.dot(old[k])>0.:
				m.normals[k]=total.normalized()

# Only the top dish exposes its centre. Retain all visible rim bands.
static func plate(m,p,tint,top,kind):
	m.ink(tint,kind)
	var a=m.circle(p+U*.014,H.VERTICAL,.117,20)
	var b=m.circle(p+U*.009,H.VERTICAL,.122,20)
	var c=m.circle(p-U*.009,H.VERTICAL,.122,20)
	var d=m.circle(p-U*.014,H.VERTICAL,.117,20)
	m.round_strip(a,b,H.VERTICAL)
	m.round_strip(b,c,H.VERTICAL)
	m.round_strip(c,d,H.VERTICAL)
	if top: m.face(a,U)

static func kettle_handle(m,base,tint,kind):
	var path=[]
	for j in 15:
		var t=j*PI/14.
		path.append(base-X*.15*cos(t)+U*(.185+.247*sin(t)))
	tube(m,path,.019,10,tint,kind,Z,false)

static func apply_aa(view,level,compact,owner):
	if not compact:
		view.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if level==2 else Viewport.SCREEN_SPACE_AA_DISABLED
		return
	var layer=owner.get_node_or_null("KitchenAA")
	if not layer and level==2:
		layer=CanvasLayer.new()
		layer.name="KitchenAA"
		layer.layer=-1
		owner.add_child(layer)
		var rect=ColorRect.new()
		rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.add_child(rect)
		rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rect.material=ShaderMaterial.new()
		rect.material.shader=preload("res://kitchen_aa.gdshader")
	if layer: layer.visible=level==2
