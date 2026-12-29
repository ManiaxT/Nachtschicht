extends SceneTree

const O=preload("res://house_objects.gd")
const EPS=.0001

# Measure rendered vertices, including bevels, rather than gameplay obstacles.
class Probe:
	extends "res://workshop.gd"
	var zones={}
	func record(label,start):
		var bounds=AABB(verts[start],Vector3.ZERO)
		for index in range(start,verts.size()): bounds=bounds.expand(verts[index])
		zones[label]=bounds
	func box(p,size,c,kind=STEEL,r=.0,b=FRONT,bevel=.0,n=4):
		var start=verts.size()
		super.box(p,size,c,kind,r,b,bevel,n)
		if is_equal_approx(size.x,1.357): record("fridge",start)
		if is_equal_approx(size.x,1.30): record("hob",start)
		if is_equal_approx(size.x,.52) and is_equal_approx(size.y,.032): record("board",start)
		if is_equal_approx(size.x,.541): record("left" if p.x<21.6 else "right",start)
		if is_equal_approx(size.x,1.44): record("turntable",start)
		if is_equal_approx(size.x,1.65): record("radio1" if p.y<5. else "radio2",start)
	func turned(p,b,rows,c,kind=STEEL,n=24,hollow=false):
		var start=verts.size()
		super.turned(p,b,rows,c,kind,n,hollow)
		if is_equal_approx(p.x,33.856) and is_equal_approx(p.y,1.148) and rows[-1][0]==0.: record("blender",start)

var errors=0
func check(ok,label):
	if not ok:
		errors+=1
		push_error(str(label))

func asset(room,xyz,faces):
	var mesh=room.m
	var first=mesh.indices.size()
	room.object_mesh(Vector3.ZERO,xyz,faces,"ffffff",0)
	var volume=0.
	var valid=true
	for i in range(first,mesh.indices.size(),3):
		var a=mesh.verts[mesh.indices[i]]
		var b=mesh.verts[mesh.indices[i+1]]
		var c=mesh.verts[mesh.indices[i+2]]
		volume+=a.dot(c.cross(b))/6.
		valid=valid and (c-a).cross(b-a).normalized().dot(mesh.normals[mesh.indices[i]])>.999
	check(valid and volume>EPS,"Imported face winding or normals")
	return faces.size()/3

func _initialize():
	var room=preload("res://interiors.gd").new()
	var tris=asset(room,O.POT_XYZ,O.POT_TRIS)+asset(room,O.SPOUT_XYZ,O.SPOUT_TRIS)+asset(room,O.HANDLE_XYZ,O.HANDLE_TRIS)+asset(room,O.LAMP_XYZ,O.LAMP_TRIS)
	check(tris<=600,"Blender budget")
	for variant in 6:
		var mint=variant%2==0
		room.detail=variant/2
		room.m=Probe.new()
		room.mint=mint
		room.accent="18706b" if mint else "943e2a"
		room.contrast="e5993a" if mint else "295267"
		room.kitchen()
		var kitchen=room.m.indices.size()/3
		room.upstairs()
		var z=room.m.zones
		for key in ["board","hob","blender"]:
			var box=z[key]
			check(absf(box.position.y-1.148)<EPS and box.position.x>33.54 and box.end.x<=36.20 and box.end.z<=-.58 and box.position.z>=-1.90,key+" support")
		for key in ["left","right"]:
			check(absf(z[key].position.y-4.535)<EPS,key+" speaker")
		if mint:
			check(absf(z.turntable.position.y-4.555)<EPS,"Turntable feet")
		else:
			check(absf(z.radio1.position.y-4.559)<EPS and absf(z.radio2.position.y-z.radio1.end.y-.024)<EPS,"Receiver feet")
		for key in z:
			for other in z:
				if key<other: check(not z[key].grow(-EPS).intersects(z[other]),key+" / "+other)
		print("Mint" if mint else "Sonne"," triangles kitchen=",kitchen," upper=",room.m.indices.size()/3-kitchen)
	print("Blender triangles=",tris," errors=",errors)
	quit(1 if errors else 0)
