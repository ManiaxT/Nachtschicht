extends RefCounted

const Launch=preload("res://nuke_launch.gd")
const Atmosphere=preload("res://nuke_atmosphere.gd")
const SILO_SURFACE=Vector3(-24.5,0.,-53.)
const DET_POS=Vector3(-4.,0.,-84.)
const IGNITION=2.2
const LIFT=2.48
const FOLLOW=4.15
const WIDE=5.56
const BLAST=6.2
const TOTAL=11.5

var active:=false
var elapsed:=0.
var flash_alpha:=0.
var ignition_played:=false
var boom_played:=false
var fx_root:Node3D
var cut_cam:Camera3D
var prev_cam:Camera3D
var rocket_ext:Node3D
var pit_light:OmniLight3D
var rocket_light:OmniLight3D
var cloud_root:Node3D
var cap_root:Node3D
var det_light:OmniLight3D
var gas:Atmosphere
var lens:ShaderMaterial
var shaft:ShaderMaterial
var streak:MeshInstance3D

static func build_surface_silo(town) -> Dictionary:
	return Launch.new().platform(town,SILO_SURFACE)

func light(parent:Node3D,pos:Vector3,reach:float):
	var lamp=OmniLight3D.new()
	lamp.light_color=Color("ff913b")
	lamp.position=pos
	lamp.omni_range=reach
	lamp.light_energy=0.
	parent.add_child(lamp)
	return lamp

func start(g):
	stop(g)
	active=true
	elapsed=0.
	ignition_played=false
	boom_played=false
	g.audio.play_sfx("silo_doors",1.,.9)
	if g.view_model: g.view_model.hide()
	if g.blade: g.blade.hide()
	if g.yard.mystery: g.yard.mystery.set_beacon_visible(false)
	prev_cam=g.cam
	fx_root=Node3D.new()
	fx_root.name="NukeCutsceneFX"
	fx_root.set_meta("omit_voxel_bake",true)
	# Hard cuts must not interpolate between the tracking rig and the street.
	fx_root.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	g.yard.add_child(fx_root)
	cut_cam=Camera3D.new()
	cut_cam.near=.23
	cut_cam.far=750.
	fx_root.add_child(cut_cam)
	cut_cam.make_current()
	rocket_ext=Launch.new().vehicle()
	rocket_ext.position=SILO_SURFACE
	fx_root.add_child(rocket_ext)
	pit_light=light(fx_root,SILO_SURFACE+Vector3.UP*2.,16.)
	# Recess the shaft visually without cutting the terrain or its collision plane.
	var opening=MeshInstance3D.new()
	opening.position=SILO_SURFACE+Vector3.UP*.268
	var cover=PlaneMesh.new()
	cover.size=Vector2(7.84,7.84)
	shaft=ShaderMaterial.new()
	shaft.shader=preload("res://nuke_shaft.gdshader")
	cover.material=shaft
	opening.mesh=cover
	opening.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx_root.add_child(opening)
	rocket_light=light(rocket_ext,Vector3.DOWN*1.4,32.)
	cloud_root=Node3D.new()
	cloud_root.position=DET_POS
	fx_root.add_child(cloud_root)
	cap_root=Node3D.new()
	cloud_root.add_child(cap_root)
	det_light=light(cloud_root,Vector3(0.,18.,30.),150.)
	gas=Atmosphere.new()
	gas.install(fx_root,rocket_ext,cloud_root,cap_root,g.high_detail)

	# Distant approach seen from the street after the ascent shot.
	streak=MeshInstance3D.new()
	var entry=CylinderMesh.new()
	entry.height=16.
	entry.top_radius=.015
	entry.bottom_radius=.31
	entry.radial_segments=8
	var fire=StandardMaterial3D.new()
	fire.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.albedo_color=Color("fff1a7")
	entry.material=fire
	streak.mesh=entry
	streak.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx_root.add_child(streak)
	var filter=ColorRect.new()
	filter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	filter.mouse_filter=Control.MOUSE_FILTER_IGNORE
	filter.z_index=-1
	lens=ShaderMaterial.new()
	lens.shader=preload("res://nuke_lens.gdshader")
	filter.material=lens
	fx_root.add_child(filter)
	seek(g,0.)

func stop(g):
	active=false
	flash_alpha=0.
	if is_instance_valid(fx_root):
		if g.yard and g.yard.mystery: g.yard.mystery.set_beacon_visible(true)
		if g.yard and g.town: Launch.open_pad(g.yard.silo_pad,0.,0.)
		if is_instance_valid(prev_cam): prev_cam.make_current()
		if g.view_model: g.view_model.show()
		fx_root.hide()
		fx_root.queue_free()
	fx_root=null
	cut_cam=null
	rocket_ext=null
	cloud_root=null
	cap_root=null
	shaft=null
	lens=null
	gas=null
	prev_cam=null

func caption() -> String:
	if elapsed<LIFT: return "TITAN-06  ·  SILOKLAPPEN ÖFFNEN"
	if elapsed<BLAST: return "TITAN-06  ·  RAKETENSTART"
	if elapsed<8.: return "DETONATION BESTÄTIGT"
	return "NUKETOWN AUSGELÖSCHT  ·  +100 % BONUS"

func tick(g,dt:float):
	if not active: return
	seek(g,elapsed+dt)
	if elapsed>=TOTAL: g.finish_nuke_cutscene()

func seek(g,t:float):
	if not active: return
	elapsed=clampf(t,0.,TOTAL)
	if elapsed>=IGNITION and not ignition_played:
		ignition_played=true
		if elapsed<BLAST: g.audio.play_sfx("rocket_launch")
	if elapsed>=BLAST and not boom_played:
		boom_played=true
		g.audio.play_sfx("nuke_boom")
	var pulse=1.+5.5*pow(.5+.5*cos(elapsed*10.),3.)
	if g.town: Launch.open_pad(g.yard.silo_pad,smoothstep(.15,2.18,elapsed),pulse if elapsed<WIDE else 0.)
	var thrust=smoothstep(IGNITION-.14,IGNITION+.25,elapsed)
	shaft.set_shader_parameter("ignition",thrust)
	pit_light.light_energy=(thrust*4.+.55*smoothstep(.28,1.9,elapsed))*(1.-smoothstep(3.35,4.52,elapsed))
	rocket_light.light_energy=thrust*6.
	rocket_ext.visible=elapsed<WIDE
	var y=-16.94+4.*smoothstep(1.48,LIFT,elapsed)+10.55*pow(maxf(0.,elapsed-2.28),2.)
	rocket_ext.position=SILO_SURFACE+Vector3.UP*y+Atmosphere.drift(y)
	var tangent=(Vector3.UP+Atmosphere.drift(y+.5)-Atmosphere.drift(y-.5)).normalized()
	rocket_ext.basis=Basis(Quaternion(Vector3.UP,tangent))
	var dt=elapsed-BLAST
	streak.visible=elapsed>=WIDE and dt<0.
	var incoming=Vector3(.32,1.,-.12).normalized()
	streak.basis=Basis(Quaternion(Vector3.UP,incoming))
	streak.position=DET_POS+incoming*(8.-dt*100.)
	cloud_root.visible=dt>=0.
	flash_alpha=.85*smoothstep(0.,.068,dt)*(1.-smoothstep(.15,.80,dt))
	det_light.light_energy=lerpf(85.,2.,smoothstep(.1,2.65,dt))
	gas.update(elapsed,rocket_ext,cap_root,BLAST)
	frame_shot(dt)

func frame_shot(dt:float):
	var at:Vector3
	var eye:Vector3
	var glow:Vector3
	var intensity=0.
	var trauma=0.
	if elapsed<LIFT:
		var u=elapsed/LIFT
		eye=SILO_SURFACE+Vector3(4.6,11.8,8.4).lerp(Vector3(-.6,7.2,9.3),u)
		at=SILO_SURFACE+Vector3.UP*(.52+1.66*smoothstep(1.5,LIFT,elapsed))
		cut_cam.fov=52.-6.*u
		glow=SILO_SURFACE+Vector3.UP*.54
		intensity=.38*smoothstep(1.77,2.44,elapsed)
		trauma=.024*smoothstep(2.07,LIFT,elapsed)
	elif elapsed<FOLLOW:
		var u=(elapsed-LIFT)/(FOLLOW-LIFT)
		eye=SILO_SURFACE+Vector3(2.+u*6.7,2.54+u*3.25,17.1+6.*u)
		at=SILO_SURFACE+Vector3.UP*(2.9+smoothstep(LIFT,3.45,elapsed)*4.5+maxf(0.,rocket_ext.position.y))
		cut_cam.fov=lerpf(39.,63.,smoothstep(0.,.54,u))
		glow=rocket_ext.position
		glow.y=maxf(.85,glow.y)
		intensity=.46
		trauma=.096*(1.-u*.68)
	elif elapsed<WIDE:
		var u=(elapsed-FOLLOW)/(WIDE-FOLLOW)
		var slide=Vector3(-19.,6.,22.).lerp(Vector3(-24.,-16.,40.),u)
		eye=rocket_ext.position+slide
		at=rocket_ext.position+Vector3.UP*3.7
		cut_cam.fov=58.-9.*u
		glow=rocket_ext.position
		intensity=.36
		trauma=.034
	else:
		var u=smoothstep(-.64,4.9,dt)
		var pan=1.-pow(1.-clampf(dt/5.3,0.,1.),2.55)
		eye=Vector3(-1.9,3.55,17.4).lerp(Vector3(1.,6.15,24.3),u)
		at=DET_POS+Vector3.UP*(18.+14.*pan)
		cut_cam.fov=lerpf(47.,60.,pan)
		glow=streak.position-streak.basis.y*8. if dt<0. else DET_POS+Vector3.UP*(8.+27.*pan)
		intensity=.6 if dt<0. else 1.33*(1.-smoothstep(.18,2.8,dt))
		trauma=.72*exp(-maxf(dt,0.)*4.)*smoothstep(.0,.11,dt)
		trauma+=.94*smoothstep(2.94,3.18,dt)*(1.-smoothstep(3.24,4.06,dt))
	var wobble=Vector3(sin(elapsed*43.)+.36*cos(elapsed*23.),cos(elapsed*51.),0.)*trauma
	cut_cam.look_at_from_position(eye+wobble,at-wobble*.5)
	var size=cut_cam.get_viewport().get_visible_rect().size
	lens.set_shader_parameter("source",cut_cam.unproject_position(glow)/size)
	lens.set_shader_parameter("blast",dt)
	lens.set_shader_parameter("flare",intensity)
	lens.set_shader_parameter("flash",flash_alpha)
	lens.set_shader_parameter("fade",maxf(1.-smoothstep(.0,.23,elapsed),smoothstep(TOTAL-.58,TOTAL,elapsed)))
