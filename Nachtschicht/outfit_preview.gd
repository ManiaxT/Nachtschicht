extends SubViewport

const Avatar=preload("res://teammate.gd")
const Rules=preload("res://rules.gd")
const AREA=Rect2(660,95,540,540)
const Style=Avatar.Style
var part=1
var dyes=Style.memory()
var look=Vector3i.ZERO
var slot=0
var high_detail=true
var yaw=PI-.43
var zoom=0.
var dragging=false
var model
var camera=Camera3D.new()

func setup(value,team_slot,high=true,saved=null):
	dyes=Style.memory(saved)
	high_detail=high
	look=value
	slot=team_slot
	var supersample=high_detail and RenderingServer.get_current_rendering_method()!="gl_compatibility"
	size=Vector2i(AREA.size*(1.5 if supersample else 1.))
	own_world_3d=true
	transparent_bg=true
	physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	msaa_3d=Viewport.MSAA_2X if supersample else Viewport.MSAA_DISABLED
	add_child(camera)
	camera.fov=27.
	camera.environment=Environment.new()
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("cad9eb")
	camera.environment.ambient_light_energy=.75
	# Match the garment inspection stage. Fixed directional lighting keeps
	# swatches legible at both zoom levels and avoids extra local light passes.
	for light in [[Vector3(-1.3,1.8,1.6),"ffe7cc",1.24],[Vector3(1.3,.8,-1.),"c2dfff",1.02]]:
		var lamp=DirectionalLight3D.new()
		add_child(lamp)
		lamp.look_at_from_position(light[0],Vector3.UP*.38)
		lamp.light_color=Color(light[1])
		lamp.light_energy=light[2]
	rebuild()

func rebuild():
	if model: model.free()
	model=Avatar.new()
	add_child(model)
	model.build(slot,"",look,high_detail)
	model.badge.hide()
	model.equip(Rules.gun(0))
	model.tick({"out":false,"pos":Vector3.ZERO,"yaw":0.,"pitch":-.75,"flags":1<<22,"down":0.},.1)
	model.head.rotation.x=.04
	model.pose_arms()
	# Compatibility can upload the new skin one draw after the rigid gear.
	if not RenderingServer.frame_post_draw.is_connected(refresh):
		RenderingServer.frame_post_draw.connect(refresh,CONNECT_ONE_SHOT)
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
		"reset":
			look=Vector3i.ZERO
			dyes=Style.memory()
			part=1
		"rotate":
			yaw+=PI
			refresh()
			return
		"zoom":
			zoom=1. if zoom<.5 else 0.
			refresh()
			return
		_:
			var action=key.get_slice("/",0)
			var index=int(key.get_slice("/",1))
			var next=look
			match action:
				"pick":
					if index<0 or index>2: return
					next[index]=int(key.get_slice("/",2))
				"part":
					if index<0 or index>=Style.PARTS.size(): return
					part=index
					return
				"pattern","dye":
					var design=Style.pattern(look,part)
					var color=Style.shade(look,part)
					var offset=part*Style.PATTERNS.size()
					if action=="pattern":
						if index<0 or index>=Style.PATTERNS.size() or index==design: return
						dyes[offset+design]=color
						design=index
						if dyes[offset+design]>=0: color=dyes[offset+design]
					else:
						if index<0 or index>=Style.COLORS.size() or index==color: return
						color=index
					dyes[offset+design]=color
					next=Style.change(look,part,design,color)
				_: return
			if not Avatar.valid_outfit(next) or next==look: return
			look=next
	rebuild()
