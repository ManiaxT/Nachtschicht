extends RefCounted

# Per run. Only firearm rays see this layer, never players, pathfinding or LOS.
const HEAD_LAYER=1<<5
const COUNT=6
const ALL=(1<<COUNT)-1
var mask:=0
var heads: Array[StaticBody3D]=[]
var shapes={}

func add(parent,mesh,pose,female):
	var head=StaticBody3D.new()
	head.name="Puppenkopf%d"%(heads.size()+1)
	head.set_meta("omit_voxel_bake",true)
	head.transform=pose
	head.collision_layer=HEAD_LAYER
	head.collision_mask=0
	parent.add_child(head)
	head.add_child(mesh)
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Hat, hair and glasses share the removable head. Use the actual silhouette
	# so a shot through the waving hand or neck cannot trigger the switch.
	if not shapes.has(female):
		shapes[female]=mesh.mesh.create_trimesh_shape()
		shapes[female].backface_collision=true
	var hitbox=CollisionShape3D.new()
	hitbox.shape=shapes[female]
	head.add_child(hitbox)
	heads.append(head)

func intact(index:int) -> bool:
	return index>=0 and index<heads.size() and (mask & (1<<index))==0

func center(index):
	return heads[index].to_global(Vector3.UP*(1.66 if index%2 else 1.69))

func remove(index:int) -> bool:
	if not intact(index): return false
	mask|=1<<index
	heads[index].hide()
	heads[index].collision_layer=0
	return true

func hits() -> int:
	var total=0
	for i in COUNT: total+=(mask>>i)&1
	return total

func restore(bits:int):
	for i in heads.size():
		if bits & (1<<i): remove(i)
