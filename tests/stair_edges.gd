extends SceneTree
# Move the player capsule against both sides of both flights, then release
# towards the centre. Run headless with --fixed-fps 60.
const Town=preload("res://town.gd")
var town=Town.new()
var body=CharacterBody3D.new()
var dt=1./60.
var failures=0
var runs=0
var worst=0
var radius=.33

func _initialize():
	run.call_deferred()

func move(side,x,z,correct=true):
	body.velocity=town.frame(side)*Vector3(x,-2.,z)
	if correct and body.is_on_floor():
		body.velocity=town.stair_velocity(body.position,body.velocity,radius,dt)
	body.move_and_slide()

func check(ok,msg):
	if ok: return
	if failures<8: printerr(msg)
	failures+=1

func traverse(side,start,dir,wall,drift,speed,inset=.30):
	var b=town.frame(side)
	var mid=6.5 if start==31. else 10.
	var z=mid+wall*(.9 if start==31. else 1.4)
	var x=start-3.-dir*(3.-inset)
	body.position=town.at(side,x,z,town.ground(town.at(side,x,z))+.08)
	# Include players who already touch a guard when they start walking.
	for k in 20: move(side,0,wall*4.,false)
	var forward=speed*sqrt(1.-drift*drift)
	var stuck=0
	var reached=false
	var key=str("side=",side," inset=",inset," x=",start," dir=",dir," wall=",wall," drift=",drift," speed=",speed)
	for k in ceili(15./(dt*forward)):
		var old=body.position*b
		move(side,dir*forward,wall*drift*speed)
		var pos=body.position*b
		if dir*(pos.x-x)>6.-inset+.46:
			reached=true
			break
		if pos.x>start-6. and pos.x<start and absf(pos.z-mid)>(1.5 if start==31. else 2.)-.30:
			check(false,"crossed edge "+key)
			break
		stuck=stuck+1 if (pos.x-old.x)*dir<.0005 else 0
		worst=maxi(worst,stuck)
		if stuck>8: break
	check(reached,str("blocked ",key," at ",body.position*b))
	var pos=body.position*b
	for k in ceili(.24/dt): move(side,0,-wall*4.)
	check((pos.z-(body.position*b).z)*wall>.60,"cannot leave "+key)
	runs+=1

func leave_edge(side,start,wall):
	var axis=town.frame(side)
	var mid=6.5 if start==31. else 10.
	var edge=1.04 if start==31. else 1.59
	for offset in [.02,3.,5.98]:
		var x=start-offset
		var point=town.at(side,x,mid+wall*(edge-.1))
		body.position=point+Vector3.UP*(town.ground(point)+.08)
		# Deliberately press into the actual collider without assistance.
		for k in 18: move(side,0,wall*3.,false)
		var contact=body.position*axis
		check(absf((contact.z-mid)*wall-edge)<.025,"missing guard or wall")
		for k in 12: move(side,0,0)
		var resting=body.position*axis
		check(Vector2(resting.x-contact.x,resting.z-contact.z).length()<.02,"idle drift")
		for k in 12: move(side,0,-wall*4.)
		check((resting.z-(body.position*axis).z)*wall>.60,"stuck leaving edge")

func run():
	root.add_child(town)
	town.build(9214)
	var shape=CollisionShape3D.new()
	shape.position.y=.92
	shape.shape=CapsuleShape3D.new()
	shape.shape.height=1.84
	shape.shape.radius=radius
	body.add_child(shape)
	body.collision_layer=2
	body.collision_mask=5
	body.floor_snap_length=.24
	root.add_child(body)
	await physics_frame
	await physics_frame
	dt=body.get_physics_process_delta_time()
	for side in [-1,1]:
		for start in [31.,47.]:
			for wall in [-1.,1.]: leave_edge(side,start,wall)
			for dir in [-1.,1.]:
				for wall in [-1.,1.]:
					for drift in [0.,.26,.707,.90,.98,.994]:
						var speed=5.4 if drift in [.26,.90] else 5.9
						traverse(side,start,dir,wall,drift,speed)
					traverse(side,start,dir,wall,.707,9.5)
					for drift in [0.,.707,.98]:
						traverse(side,start,dir,wall,drift,5.9,.02)
		for point in [Vector3(24.8,3.45,7.53),Vector3(31.3,0.,5.46),Vector3(47.31,0.,11.58)]:
			var v=town.frame(side)*Vector3(0,-2.,-5. if point.x==31.3 else 5.)
			check(town.stair_velocity(town.frame(side)*point,v,radius,dt)==v,"blocked open corner")
		var jump=town.frame(side)*Vector3(-3.,5.,4.)
		check(town.stair_velocity(town.at(side,28.,7.53,1.77),jump,radius,dt)==jump,"changed jump")
	print(runs," stair routes at ",roundi(1./dt)," Hz, longest stall ",worst," ticks, failures ",failures)
	body.free()
	town.free()
	quit(1 if failures else 0)
