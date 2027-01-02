extends SceneTree
# Verify smooth ground-floor movement across both Nuketown kitchens, backyards,
# and street with the exact player capsule and downward floor bias from game.gd.
# Run headless with --fixed-fps 60.
const Town = preload("res://town.gd")
const PLAYER_RADIUS: float = 0.33
const STAND_HEIGHT: float = 1.84
const SLIDE_HEIGHT: float = 1.04
const GRAVITY: float = 24.0
const DOWN_BIAS: float = -2.0
const MAX_DY: float = 0.002

var town: Node3D
var body: CharacterBody3D
var shape: CollisionShape3D
var capsule: CapsuleShape3D
var dt: float = 1.0 / 60.0
var failures: int = 0
var checks: int = 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, msg: String) -> void:
	checks += 1
	if ok:
		return
	if failures < 12:
		printerr("FAIL: ", msg)
	failures += 1

func step_body(move_dir: Vector3, speed: float, sliding: bool) -> void:
	var h: float = SLIDE_HEIGHT if sliding else STAND_HEIGHT
	if not is_equal_approx(capsule.height, h):
		capsule.height = h
		shape.position.y = h * 0.5
	if body.is_on_floor():
		body.velocity = move_dir * speed + Vector3(0.0, DOWN_BIAS, 0.0)
		body.velocity = town.stair_velocity(body.position, body.velocity, PLAYER_RADIUS, dt)
	else:
		body.velocity.x = move_dir.x * speed
		body.velocity.z = move_dir.z * speed
		body.velocity.y = maxf(-28.0, body.velocity.y - GRAVITY * dt)
	body.move_and_slide()

func settle(start_pos: Vector3, sliding: bool) -> void:
	body.position = start_pos
	body.velocity = Vector3.ZERO
	for _s in range(8):
		step_body(Vector3.ZERO, 0.0, sliding)

func walk_kitchens() -> void:
	var total_jumps: int = 0
	var worst_span: float = 0.0
	var worst_dy: float = 0.0
	var total_unfloored: int = 0
	for side in [-1, 1]:
		var b: Basis = town.frames[side]
		for speed in [6.8, 10.2, 15.0]:
			var sliding: bool = speed > 12.0
			for ang_i in range(8):
				var ang: float = ang_i * TAU / 8.0
				var d_loc := Vector3(cos(ang), 0.0, sin(ang))
				var d_w: Vector3 = (b * d_loc).normalized()
				var start_pos: Vector3 = town.at(side, 32.0 - d_loc.x * 2.2, 1.4 - d_loc.z * 1.4, 0.02)
				settle(start_pos, sliding)
				var prev_y: float = body.position.y
				var min_y: float = prev_y
				var max_y: float = prev_y
				var jumps: int = 0
				var unfloored: int = 0
				for _i in range(45):
					step_body(d_w, speed, sliding)
					var loc: Vector3 = b.inverse() * body.position
					# Stay strictly clear of the kitchen counter (z<=-0.685), divider (x<=27.13), fridge (x>=36.35) and rear wall.
					if loc.x < 28.0 or loc.x > 36.0 or loc.z < -0.2 or loc.z > 3.2:
						break
					var y: float = body.position.y
					min_y = minf(min_y, y)
					max_y = maxf(max_y, y)
					var dy: float = absf(y - prev_y)
					worst_dy = maxf(worst_dy, dy)
					if dy > MAX_DY:
						jumps += 1
					if not body.is_on_floor():
						unfloored += 1
					prev_y = y
				var span: float = max_y - min_y
				worst_span = maxf(worst_span, span)
				total_jumps += jumps
				total_unfloored += unfloored
				var tag: String = "side=%d spd=%.1f ang=%d" % [side, speed, ang_i * 45]
				check(jumps == 0, "kitchen bounce (%s): jumps=%d span=%.5f" % [tag, jumps, span])
				check(span <= MAX_DY, "kitchen vertical span (%s): %.5f" % [tag, span])
				check(unfloored == 0, "kitchen unfloored (%s): %d" % [tag, unfloored])
	print("Kitchens: jumps=%d max_dy=%.5f span=%.5f unfloored=%d" % [total_jumps, worst_dy, worst_span, total_unfloored])

func walk_zones() -> void:
	var zones: Array = [
		["Mint backyard", town.at(-1, 42.0, 0.0, 0.02), (town.frames[-1] * Vector3(1.0, 0.0, 0.0)).normalized(), 110],
		["Sonne backyard", town.at(1, 42.0, 0.0, 0.02), (town.frames[1] * Vector3(1.0, 0.0, 0.0)).normalized(), 110],
		["Street N-S", Vector3(0.0, 0.02, -12.0), Vector3(0.0, 0.0, 1.0), 150],
		["Street E-W", Vector3(-12.0, 0.02, 5.0), Vector3(1.0, 0.0, 0.0), 150],
	]
	for zone in zones:
		var name_str: String = zone[0]
		var start_pos: Vector3 = zone[1]
		var move_dir: Vector3 = zone[2]
		var ticks: int = zone[3]
		for speed in [6.8, 15.0]:
			var sliding: bool = speed > 12.0
			settle(start_pos, sliding)
			var prev_y: float = body.position.y
			var min_y: float = prev_y
			var max_y: float = prev_y
			var jumps: int = 0
			var unfloored: int = 0
			for _i in range(ticks):
				step_body(move_dir, speed, sliding)
				var y: float = body.position.y
				min_y = minf(min_y, y)
				max_y = maxf(max_y, y)
				if absf(y - prev_y) > MAX_DY:
					jumps += 1
				if not body.is_on_floor():
					unfloored += 1
				prev_y = y
			var span: float = max_y - min_y
			var tag: String = "%s spd=%.1f" % [name_str, speed]
			check(jumps == 0, "zone bounce (%s): jumps=%d span=%.5f" % [tag, jumps, span])
			check(span <= MAX_DY, "zone vertical span (%s): %.5f" % [tag, span])
			check(unfloored == 0, "zone unfloored (%s): %d" % [tag, unfloored])
	print("Zones checked: ", zones.size(), " (walk + slide)")

func check_rays_and_surfaces() -> void:
	var space: PhysicsDirectSpaceState3D = root.get_world_3d().direct_space_state
	var kitchen_from: Vector3 = town.at(-1, 32.0, 1.0, 1.5)
	var kitchen_to: Vector3 = town.at(-1, 32.0, 1.0, -0.5)
	var khit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(kitchen_from, kitchen_to, 1))
	check(not khit.is_empty(), "kitchen downward ray missed floor")
	if not khit.is_empty():
		var kpos: Vector3 = khit.position
		var knorm: Vector3 = khit.normal
		check(absf(kpos.y) < 0.001, "kitchen ray y expected 0.0 got %.5f" % kpos.y)
		check(knorm.distance_to(Vector3.UP) < 0.001, "kitchen ray normal expected UP got %s" % str(knorm))
		var ksurf: String = town.casing_surface(khit)
		check(ksurf == "wood", "kitchen casing_surface expected wood got %s" % ksurf)

	var shit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0.0, 1.5, 0.0), Vector3(0.0, -0.5, 0.0), 1))
	check(not shit.is_empty(), "street downward ray missed floor")
	if not shit.is_empty():
		var spos: Vector3 = shit.position
		var snorm: Vector3 = shit.normal
		check(absf(spos.y) < 0.001, "street ray y expected 0.0 got %.5f" % spos.y)
		check(snorm.distance_to(Vector3.UP) < 0.001, "street ray normal expected UP got %s" % str(snorm))
		var ssurf: String = town.casing_surface(shit)
		check(ssurf == "stone", "street casing_surface expected stone got %s" % ssurf)

	print("Raycasts and casing_surface checked")

func run() -> void:
	town = Town.new()
	root.add_child(town)
	town.build(9214)

	body = CharacterBody3D.new()
	shape = CollisionShape3D.new()
	capsule = CapsuleShape3D.new()
	capsule.radius = PLAYER_RADIUS
	capsule.height = STAND_HEIGHT
	shape.shape = capsule
	shape.position.y = STAND_HEIGHT * 0.5
	body.add_child(shape)
	body.collision_layer = 2
	body.collision_mask = 5
	body.floor_snap_length = 0.24
	root.add_child(body)

	await physics_frame
	await physics_frame
	dt = body.get_physics_process_delta_time()

	walk_kitchens()
	walk_zones()
	check_rays_and_surfaces()

	print("Floor stability checks=%d failures=%d" % [checks, failures])
	body.free()
	town.free()
	quit(1 if failures else 0)
