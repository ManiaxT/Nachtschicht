extends RefCounted

const R=preload("res://rules.gd")
# Outlines are drawn in the local XY plane of the rack, in centimetres.
const PROFILES=[
	[],
	[-74,6,-45,6,-40,12,16,12,20,7,48,7,48,4,65,4,65,-2,48,-2,48,-6,16,-6,19,-28,6,-28,3,-7,-13,-7,-22,-27,-34,-27,-28,-5,-47,-3,-69,-12,-74,-12],
	[-94,-2,-55,8,-36,7,-31,10,75,10,75,13,80,13,80,10,95,10,95,5,68,5,68,0,45,0,41,-5,-4,-5,-7,-1,-39,-1,-49,-8,-57,-5,-91,-20,-94,-20],
	[-91,8,-48,8,-42,13,12,13,15,9,65,9,65,6,91,6,91,1,65,1,65,-4,18,-4,27,-26,13,-30,3,-6,-16,-6,-26,-28,-39,-28,-31,-4,-48,-1,-87,-14,-91,-14],
	[-97,5,-58,7,-48,12,-30,12,-24,8,47,8,47,5,98,5,98,1,47,1,47,-2,12,-2,9,-14,-6,-14,-8,-2,-28,-3,-38,-21,-48,-21,-43,-4,-94,-13,-97,-13],
	[-93,8,-50,8,-43,14,9,14,16,9,66,9,66,5,97,5,97,0,65,0,65,-6,17,-6,17,-26,-14,-26,-14,-6,-24,-6,-31,-27,-43,-27,-36,-4,-54,-2,-89,-13,-93,-13],
	[-91,5,-52,5,-46,15,38,15,46,9,81,9,81,13,92,13,92,-7,81,-7,81,-4,42,-4,37,-10,11,-10,7,-22,-12,-22,-12,-7,-28,-7,-36,-27,-47,-27,-41,-4,-88,-14,-91,-14]
]
static var drawings={}

static func stroke(v,path,loop=false):
	var pts=[]
	for i in range(0,path.size(),2):
		pts.append(Vector3(path[i]*0.01,path[i+1]*0.01,0))
	if loop: pts.append(pts[0])
	for i in range(1,pts.size()):
		var d=pts[i]-pts[i-1]
		var along=d.normalized()*0.014
		var n=Vector3(along.y,-along.x,0)
		var a=pts[i-1]-along
		var b=pts[i]+along
		v.append_array(PackedVector3Array([a-n,a+n,b+n,a-n,b+n,b-n]))

static func drawing(group):
	if drawings.has(group): return drawings[group]
	var v=PackedVector3Array()
	stroke(v,PROFILES[group],true)
	if group==4:
		stroke(v,[-43,16,-43,27,-32,27,-25,24,4,24,13,28,21,28,21,15,13,15,4,19,-25,19,-32,16],true)
	elif group!=2:
		stroke(v,[-30,13,-30,21,-24,25,-12,25,-8,21,-8,13])
	stroke(v,[-34,2,-27,6,-10,6,-10,2,-34,2])
	for i in 5:
		var x=12+5*i
		stroke(v,[x,-2,x+2,5])
	var mesh=ArrayMesh.new()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=v
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.albedo_color=Color("d4fff2")
	mesh.surface_set_material(0,mat)
	drawings[group]=mesh
	return mesh

static func label(y,parent,pos,txt,color,size):
	var lbl=y.text3(parent,pos,txt,color,size)
	lbl.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	lbl.double_sided=false
	lbl.outline_size=3
	return lbl

static func mount(y,room,side,id,cost):
	var p=y.center(room)+Vector3(4.79*side,0,-6.49*side)
	var rack=Node3D.new()
	y.add_child(rack)
	rack.position=p+Vector3.UP*1.72
	if side<0: rack.rotation.y=PI
	var group=R.gun(id).group
	y.box(rack,Vector3.ZERO,Vector3(2.62,1.32,0.12),"44565b")
	y.box(rack,Vector3(0,0,0.066),Vector3(2.54,1.24,0.023),"101b23")
	for k in [-1,1]:
		y.box(rack,Vector3(1.235*k,0,0.09),Vector3(0.018,0.92,0.02),"!5ccfc0")
		for t in [-1,1]:
			y.box(rack,Vector3(k*1.22,t*0.56,0.092),Vector3(0.045,0.045,0.022),"82919a")
	y.box(rack,Vector3(0,0.63,0.08),Vector3(1.35,0.022,0.035),"!69eff0")
	var mesh=MeshInstance3D.new()
	mesh.mesh=drawing(group)
	mesh.position=Vector3(0,0.03,0.092)
	rack.add_child(mesh)
	label(y,rack,Vector3(0,-0.43,0.095),R.CLASS_NAMES[group].to_upper(),"80e6d3",0.0032)
	var lbl=label(y,rack,Vector3(0,0.46,0.095),R.NAMES[id].to_upper()+"  /  "+str(cost)+" P","fae3aa",0.0041)
	y.stations.append({"p":p,"kind":"gun","room":room,"id":id,"price":cost,"label":lbl})

static func supply(y,p):
	y.box(y,p+Vector3.UP*0.45,Vector3(1.52,0.9,0.93),"3e5040",true)
	y.box(y,p+Vector3.UP*0.93,Vector3(1.62,0.16,1.02),"64704c")
	y.box(y,p+Vector3.UP*0.83,Vector3(1.61,0.041,1.01),"!e8a747")
	for s in [-1,1]:
		y.box(y,p+Vector3(0.54*s,0.55,0),Vector3(0.14,0.97,1.06),"202c2e")
		for f in [-1,1]:
			y.box(y,p+Vector3(0.54*s,0.73,0.54*f),Vector3(0.105,0.2,0.05),"bca675")
			for j in [-1,0,1]:
				y.box(y,p+Vector3(j*0.135,0.46,0.476*f),Vector3(0.08,0.24,0.025),"!e2ad55")
				y.box(y,p+Vector3(j*0.135,0.62,0.476*f),Vector3(0.045,0.07,0.025),"!e2ad55")
	var lbl=y.text3(y,p+Vector3.UP*1.38,"MUNITION","ffd077",0.0058)
	y.stations.append({"p":p,"kind":"ammo","id":0,"price":200,"label":lbl})
