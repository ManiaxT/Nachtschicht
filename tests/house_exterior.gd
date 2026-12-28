extends SceneTree
# Inspect actual visual batches (not the intentionally unchanged colliders).
class Sample:
	extends "res://town.gd"
	var panels = {}
	func bake():
		for s in [-1,1]:
			var inv = frame(s).inverse()
			var wall = MINT_FACADE if s<0 else SUN_FACADE
			panels[s] = {18:[],38:[],-2:[],12:[]}
			for code in [wall,BRICK,STUCCO]:
				for tr in batches[code]:
					var p: Vector3 = inv*tr.origin
					var size: Vector3 = tr.basis.get_scale()
					if is_equal_approx(size.x,.32) and (is_equal_approx(p.x,18.) or is_equal_approx(p.x,38.)):
						var span = Vector2(size.z,size.y)
						panels[s][roundi(p.x)].append(Rect2(Vector2(p.z,p.y)-span*.5,span))
					elif code == wall and is_equal_approx(size.z,.299):
						var span = Vector2(size.x,size.y)
						panels[s][roundi(p.z)].append(Rect2(Vector2(p.x,p.y)-span*.5,span))
		super.bake()

var failed := false
func check(ok: bool, label: String):
	if not ok:
		push_error(label)
		failed = true

# With openings included, the rectangles must tile the whole elevation once.
func elevation(panels, side: int, openings: Array):
	var end_wall := side == 18 or side == 38
	var bounds := Rect2(-2.1495,0,14.299,6.9) if end_wall else Rect2(18.16,0,19.68,6.9)
	var tiles: Array = panels[side] + openings
	var area := 0.
	for i in tiles.size():
		var panel: Rect2 = tiles[i]
		check(bounds.grow(.0001).encloses(panel), "Overhang %s: %s" % [side,panel])
		for j in i:
			check(not panel.grow(-.0001).intersects(tiles[j]), "Overlap %s: %s and %s" % [side,panel,tiles[j]])
		area += panel.get_area()
	check(absf(area-bounds.get_area()) < .0005, "Gap or excess at %s: %.6f m²" % [side,bounds.get_area()-area])

func _initialize():
	run.call_deferred()

func run():
	var town = Sample.new()
	root.add_child(town)
	town.build(9214)
	var door := Rect2(-.46,0,2.96,2.8)
	var cache: Dictionary = town.H.cache
	for s in [-1,1]:
		var panels = town.panels[s]
		var accent = "195852" if s<0 else "803929"
		var color = "13746e" if s<0 else "b84627"
		print("Checking ", "Mint" if s<0 else "Sonne")
		elevation(panels,18,[door,Rect2(6.235,3.89,4.53,2.47)])
		elevation(panels,38,[door,Rect2(8.,0,3.8505,6.08)])
		elevation(panels,-2,[Rect2(27.85,0,2.3,2.72)])
		elevation(panels,12,[Rect2(20.25,3.89,3.5,2.47),Rect2(26.25,3.89,3.5,2.47),Rect2(32.25,3.89,3.5,2.47)])
		var trim: AABB = cache["House corner trim "+accent].get_aabb()
		check(trim.position.x > 17.70 and trim.end.x < 38.30, "Belt or trim protrudes from gable wall")
		var wall = town.MINT_FACADE if s<0 else town.SUN_FACADE
		check(is_equal_approx(town.materials[wall].get_shader_parameter("course_m"),.23), "Fallback siding")
		# Coarse triangle bounds must stay out of the clear opening from both sides.
		var aisle = AABB(Vector3(-1.44,.062,-.48),Vector3(2.88,2.698,1.81))
		for f in [-1,1]:
			var entry = "House entry %s %s" % [color,f]
			clearance(cache[entry],aisle,entry)
		clearance(cache["House porch "+color],AABB(Vector3(-1.61,.062,-2.2),Vector3(3.22,2.698,3.15)),"Porch")
	var gables: PackedVector3Array = cache["House gables"].get_faces()
	var roof: PackedVector3Array = cache["House tiles"].get_faces()
	check(gables.size()==48 and roof.size()==12, "Gable or roof triangle count")
	for point in gables:
		var y := 6.9 + (7.1495-absf(point.z-5.))*.19
		check(is_equal_approx(point.y,y), "Gable pitch at "+str(point))
	for point in roof:
		var y := 6.9 + (7.1495-absf(point.z-5.))*.19 + .17
		check(is_equal_approx(point.y,y), "Roof pitch at "+str(point))
	print("8 elevations, 4 entries, porches, trim, gables and roof. Failed=",failed)
	quit(1 if failed else 0)

func clearance(mesh: ArrayMesh, aisle: AABB, label: String):
	var points := mesh.get_faces()
	for i in range(0,points.size(),3):
		var box := AABB(points[i],Vector3.ZERO).expand(points[i+1]).expand(points[i+2])
		if box.grow(.0001).intersects(aisle):
			check(false,label+" obstructed at "+str(box))
			return
