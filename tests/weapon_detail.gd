extends SceneTree
# Render-independent audit of geometry budgets, moving parts, grips and cache separation.
const Guns=preload("res://firearms.gd")
const Rules=preload("res://rules.gd")
const Rig=preload("res://reload_rig.gd")
var failures=0

func check(ok,msg):
	if ok: return
	failures+=1
	if failures<=10: printerr("FAIL ",msg)

func _initialize():
	run.call_deferred()

func measure(g,high):
	var model=Guns.model(root,g,true,"605f49",high)
	var triangles=0
	var meshes=0
	var bounds={}
	for m in model.find_children("*","MeshInstance3D",true,false):
		if not m.mesh is ArrayMesh: continue
		var b=m.mesh.get_aabb()
		var key=str(model.get_path_to(m.get_parent()))+"/"+str(m.get_index())
		bounds[key]=b
		if m.mesh.has_meta("floor_grip"): bounds[key+" grip"]=m.mesh.get_meta("floor_grip")
		if m.is_visible_in_tree():
			triangles+=m.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
			meshes+=1
	model.free()
	return [triangles,meshes,bounds]

func run():
	var loaders=[]
	for slot in [0,2,1,2]:
		var g=Rules.gun(3,{"magazine":slot})
		var model=Guns.model(root,g)[0]
		var rig=Rig.new(model,g)
		rig.pose(.65,true,1)
		check(rig.prop.visible,"loader invisible")
		loaders.append(rig.prop.mesh)
		model.free()
	check(loaders[0]==loaders[2] and loaders[1]==loaders[3] and loaders[0]!=loaders[1],"loader variants")
	check(loaders[1].get_faces().size()>loaders[0].get_faces().size(),"8-round geometry")
	var total=[0,0]
	for id in 32:
		for opts in [{},{"magazine":2,"underbarrel":2,"optic":2,"muzzle":2,"stock":2}]:
			var g=Rules.gun(id,opts)
			var a=measure(g,id%2==0)
			var b=measure(g,id%2!=0)
			var high=a if id%2==0 else b
			var low=b if id%2==0 else a
			check(measure(g,false)[0]==low[0] and measure(g,true)[0]==high[0],g.name+" cache")
			check(low[0]<high[0] and high[1]==low[1],g.name+" detail "+str([high[0],low[0]]))
			check(high[2].size()==low[2].size(),g.name+" part count")
			for key in high[2]:
				var val=high[2][key]
				if not low[2].has(key):
					check(false,g.name+" missing "+key)
					continue
				var other=low[2][key]
				if val is AABB:
					check(val.position.distance_to(other.position)<.001 and val.end.distance_to(other.end)<.001,g.name+" bounds "+key)
				else: check(val.is_equal_approx(other),g.name+" grip")
			if opts.is_empty():
				total[0]+=high[0]
				total[1]+=low[0]
	print("32 weapons, 64 builds, triangles high / low ",total,", failures ",failures)
	quit(1 if failures else 0)
