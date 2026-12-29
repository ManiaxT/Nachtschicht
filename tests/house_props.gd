extends SceneTree
# Check the actual generated vertices in house-local metres, including rotated books
# and cushions. Record ranges first because curved cushions are lowered after boxing.
const H=preload("res://workshop.gd")
const EPS=.0001

class Measure:
	extends "res://workshop.gd"
	var upholstery=[]
	func box(p,size,c,kind=STEEL,r=.0,b=FRONT,bevel=.0,n=4):
		var first=verts.size()
		super.box(p,size,c,kind,r,b,bevel,n)
		# Exclude the 2 mm stitched diamond appliqués.
		if kind==CLOTH and size.y>.2 and size.z>.01:
			upholstery.append([first,verts.size()])

class Sample:
	extends "res://interiors.gd"
	var books=[]
	var feet=[]
	func book(centre,b,w,h,d,color,style):
		var first=m.verts.size()
		super.book(centre,b,w,h,d,color,style)
		books.append([first,m.verts.size()])
	func leg(top,splay):
		var first=m.verts.size()
		super.leg(top,splay)
		feet.append([first,m.verts.size()])

var failures=0
var house=""
func check(ok,label,where):
	if ok: return
	failures+=1
	if failures<=15: push_error("%s / %s at %s"%[house,label,where])

func bounds(m,interval):
	var box=AABB(m.verts[interval[0]],Vector3.ZERO)
	for i in range(interval[0],interval[1]):
		box=box.expand(m.verts[i])
	return box

func pieces(m,intervals,label):
	var boxes=[]
	for interval in intervals:
		var box=bounds(m,interval)
		for other in boxes:
			check(not box.grow(-EPS).intersects(other),label+" overlap with "+str(other.get_center()),box.get_center())
		boxes.append(box)
	return boxes

func library(sample):
	sample.bookcase()
	sample.divider()
	var books=pieces(sample.m,sample.books,"Book")
	check(books.size()>90,"Missing books",books.size())
	for box in books:
		var c=box.get_center()
		var base=.15+.49*floorf((box.position.y-.15+EPS)/.49)
		var bay=25.02+signf(c.x-25.02)*.649
		var cell=AABB(Vector3(bay-.615,base,-1.702),Vector3(1.23,.431,.432))
		if c.x>26.5:
			base=1.264
			cell=AABB(Vector3(26.86,base,-1.706),Vector3(.28,.452,.652))
		check(cell.grow(EPS).encloses(box),"Book outside shelf",box)
		var supported=absf(box.position.y-base)<EPS
		for other in books:
			if absf(other.end.y-box.position.y)<EPS and other.has_point(Vector3(c.x,other.get_center().y,c.z)):
				supported=true
		check(supported,"Unsupported book",box)
	print(house," books ",books.size())

func furniture(sample):
	sample.m=Measure.new()
	sample.seating()
	var cushions=pieces(sample.m,sample.m.upholstery,"Upholstery")
	check(cushions.size()==11,"Missing cushions",cushions.size())
	for box in cushions:
		var base=.428 if box.size.y<.3 or box.size.x>4. or box.size.x<.4 else .696
		check(absf(box.position.y-base)<EPS,"Cushion support",box)
	for interval in sample.m.upholstery:
		var low=Vector2.ONE
		var high=Vector2.ZERO
		for i in range(interval[0],interval[1]):
			var uv=Vector2(sample.m.colors[i].a,sample.m.tags[i].y-2.)
			low=low.min(uv)
			high=high.max(uv)
		check(low.is_zero_approx() and high.is_equal_approx(Vector2.ONE),"Incomplete cushion coordinates",interval)
	var sofa=bounds(sample.m,[0,sample.m.verts.size()])
	check(sofa.end.z<4.75 and absf(sofa.position.y-.039)<EPS,"Seating clearance",sofa)
	var first=sample.m.verts.size()
	sample.television()
	var tv=bounds(sample.m,[first,sample.m.verts.size()])
	check(tv.position.z>=-1.741 and tv.end.x<23.68,"TV clearance",tv)
	check(sample.feet.size()==8,"Missing legs",sample.feet.size())
	for interval in sample.feet:
		var leg=bounds(sample.m,interval)
		check(absf(leg.position.y-.039)<EPS,"Foot off floor",leg)

func interior_mesh(side):
	var arrays=H.cache["living room "+str(side)].surface_get_arrays(0)
	var vertices=arrays[Mesh.ARRAY_VERTEX]
	var normals=arrays[Mesh.ARRAY_NORMAL]
	var tags=arrays[Mesh.ARRAY_TEX_UV]
	var triangles=arrays[Mesh.ARRAY_INDEX].size()/3
	var previous=54068 if side<0 else 52940
	check(triangles<=previous*1.15,"Interior triangle budget",triangles)
	var handles=[0,0,0,0,0,0]
	var invalid=0
	for i in vertices.size():
		var p=vertices[i]
		if not p.is_finite() or not normals[i].is_finite() or normals[i].length_squared()<.9: invalid+=1
		if roundi(tags[i].x)!=H.BRASS: continue
		# Measure the generated pull vertices against both door planes.
		if absf(p.y-.46)<.08 and absf(absf(p.z+.57)-.20)<.02:
			var depth=absf(p.x-27.)-.18
			check(depth>=-EPS and depth<=.039+EPS,"Divider pull depth",p)
			handles[(2 if p.x>27. else 0)+(1 if p.z>-.57 else 0)]+=1
		if absf(p.y-3.942)<.12 and absf(absf(p.x-21.6)-.173)<.02:
			check(p.z>=6.155-EPS and p.z<=6.208+EPS,"Sideboard pull depth",p)
			handles[4 if p.x<21.6 else 5]+=1
	check(invalid==0,"Invalid furniture vertices or normals",invalid)
	check(handles.min()>0,"Missing brass pull",handles)
	print(house," interior triangles ",triangles," handle vertices ",handles)

func planting(key,window):
	var a=H.cache[key].surface_get_arrays(0)
	var verts=a[Mesh.ARRAY_VERTEX]
	var tags=a[Mesh.ARRAY_TEX_UV]
	var count=0
	for i in verts.size():
		var p=verts[i]
		var plant=roundi(tags[i].x)==H.CLOTH or p.y>.065
		if not plant: continue
		count+=1
		var limit=-.26 if window else -.389
		if window and p.y>=.259: limit+=.194
		if not window and p.y>=.1595: limit+=.194
		check(p.is_finite() and p.z>limit,key+" wall or sill",p)
	check(count>1000,key+" missing plants",count)

func _initialize():
	run.call_deferred()

func run():
	var town=preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)
	for s in [-1,1]:
		house="Mint" if s<0 else "Sonne"
		var sample=Sample.new()
		sample.mint=s<0
		sample.accent="18706b" if s<0 else "943e2a"
		sample.contrast="e5993a" if s<0 else "295267"
		interior_mesh(s)
		library(sample)
		furniture(sample)
		planting("entry garden "+str(s),false)
		planting("sill "+str(s),true)
	var glass=H.cache["House CRT glass"]
	var screen=glass.get_aabb()
	for normal in glass.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]:
		check(normal.z>.9,"Inverted glass normal",normal)
	check(absf(screen.position.z)<EPS and screen.end.z>.05 and screen.end.z<.053,"CRT curvature",screen)
	print("Furniture, books, glass and planting failures: ",failures)
	quit(1 if failures else 0)
