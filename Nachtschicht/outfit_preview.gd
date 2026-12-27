extends SubViewport

const Avatar=preload("res://teammate.gd")
const Rules=preload("res://rules.gd")
const AREA=Rect2(660,95,540,540)
var look=Vector3i.ZERO
var slot=0
var yaw=PI-.43
var zoom=0.
var dragging=false
var model
var camera=Camera3D.new()

func setup(value,team_slot):
	look=value
	slot=team_slot
	size=Vector2i(AREA.size*1.5)
	own_world_3d=true
	transparent_bg=true
	physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	msaa_3d=Viewport.MSAA_2X
	add_child(camera)
	camera.fov=27.
	camera.environment=Environment.new()
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("cad9eb")
	camera.environment.ambient_light_energy=.75
	for light in [[Vector3(-1.3,2.4,1.8),"ffe6c4",3.3],[Vector3(1.3,1.9,-1.2),"76dfff",5.2],[Vector3(1.,.6,1.3),"c4dcff",1.3]]:
		var lamp=OmniLight3D.new()
		add_child(lamp)
		lamp.position=light[0]
		lamp.light_color=Color(light[1])
		lamp.light_energy=light[2]
		lamp.omni_range=5.
	rebuild()

func rebuild():
	if model: model.free()
	model=Avatar.new()
	add_child(model)
	model.build(slot,"",look)
	model.badge.hide()
	model.equip(Rules.gun(0))
	model.tick({"out":false,"pos":Vector3.ZERO,"yaw":0.,"pitch":-.75,"flags":1<<22,"down":0.},.1)
	model.head.rotation.x=.04
	model.legs[0].rotation.z=-.11
	model.legs[1].rotation.z=.11
	refresh()

func refresh():
	model.rotation.y=yaw
	camera.position=Vector3(0,lerpf(1.13,1.61,zoom),lerpf(4.23,1.64,zoom))
	camera.look_at(Vector3.UP*lerpf(.9,1.49,zoom))
	render_target_update_mode=SubViewport.UPDATE_ONCE

func handle(e,offset=Vector2.ZERO):
	if e is InputEventMouseMotion and dragging:
		yaw+=e.relative.x*.012
		refresh()
		return true
	if not e is InputEventMouseButton: return false
	if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
		dragging=false
		return true
	if not e.pressed or not AREA.has_point(e.position-offset): return false
	match e.button_index:
		MOUSE_BUTTON_LEFT: dragging=true
		MOUSE_BUTTON_WHEEL_UP: zoom=minf(1.,zoom+.2)
		MOUSE_BUTTON_WHEEL_DOWN: zoom=maxf(0.,zoom-.2)
	refresh()
	return true

func select_option(key):
	match key:
		"reset": look=Vector3i.ZERO
		"rotate":
			yaw+=PI
			refresh()
			return
		"zoom":
			zoom=1. if zoom<.5 else 0.
			refresh()
			return
		_:
			var index=int(key.get_slice("/",1))
			var value=int(key.get_slice("/",2))
			var next=look
			next[index]=value
			if not Avatar.valid_outfit(next) or next==look: return
			look=next
	rebuild()
