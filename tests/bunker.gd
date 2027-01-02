extends SceneTree

const C=preload("res://material_library.gd")
const H=preload("res://workshop.gd")

var town
var player := CharacterBody3D.new()
var failures := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, why: String):
	if not ok:
		failures += 1
		push_error(why)

func at(x, z):
	return Vector3(x-40., -4.48, z-70.)

func step(dir: Vector3):
	player.velocity = dir*5.9 + Vector3.DOWN*2.
	player.move_and_slide()

func walk(a: Vector3, b: Vector3, desc: String):
	player.position = a
	for i in 6: step(Vector3.ZERO)
	for i in 540:
		var delta = b-player.position
		delta.y = 0.
		if delta.length() < .13:
			check(absf(player.position.y-b.y)<.13, desc+" wrong level "+str(player.position))
			return
		step(delta.normalized())
	check(false,desc+" blocked at "+str(player.position))

func check_labels():
	var titles=["UMKLEIDE","FALLOUT SHELTER","GARDEN SUPPLY","FIRE STATION","FIRE   •   03","QUARTIERE","KANTINE"]
	for i in town.NAMES.size():
		check(town.sector_title(town.center(i),i)==town.NAMES[i],"Outdoor HUD label %d" % i)
		titles.append(town.NAMES[i].to_upper())
	for zone in town.bunker.ZONES:
		var center=zone[0].get_center()
		var pos=at(center.x,center.y)
		check(town.sector_title(pos,town.room(pos))==zone[1],"HUD label "+zone[1])
		for title in zone[1].substr(4).split(" · "):
			titles.append(title.to_upper())
	for label in town.find_children("*","Label3D",true,false):
		for title in titles:
			check(not label.text.to_upper().contains(title),"Duplicate area name "+label.text)
	for door in town.stations:
		if not door.get("shutter",false): continue
		for label in [door.label,door.back]:
			check(label.text.contains(str(door.price)+" P"),"Door price missing")
			if door.pair[1]==4: check(label.text.contains("STROM"),"Missing power hint")

func check_materials():
	var bunker=town.bunker
	check((town.daylight.sun.light_cull_mask & bunker.BUNKER_LAYER)==0,"Sunlight leaks into bunker")
	check((town.daylight.sun.light_cull_mask & 1)!=0,"Exterior lost sunlight")
	var groups=[bunker.root,bunker.gate,town.get_node("Schutzraum")]
	for hatch in town.arrivals.hatches:
		if hatch.style=="shelter": groups.append(hatch.root)
	check(groups.size()==4,"Shelter hatch missing")
	var dispenser_count=0
	for station in town.stations:
		if station.kind!="perk": continue
		var machine=station.machine
		check(machine.variant_c==(station.id==1),"Wrong dispenser finish")
		if not machine.variant_c: continue
		dispenser_count+=1
		groups.append(machine)
		machine.refresh(true,false)
		var lamp=machine.bulb.get_active_material(0)
		var panel=machine.skin.get_active_material(0)
		check(lamp!=panel and lamp.get_shader_parameter("switch_power")>1.,"Button power")
		machine.refresh(true,true)
		check(lamp.get_shader_parameter("switch_power")<.05 and panel.get_shader_parameter("switch_power")>.7,"Button state affected housing")
		machine.refresh(false,false)
	check(dispenser_count==1,"Missing shelter dispenser")
	var ids={}
	var custom=[]
	for group in groups:
		for node in group.find_children("*","MeshInstance3D",true,false):
			var mat=node.get_active_material(0)
			if not mat is ShaderMaterial: continue
			if mat.shader!=C.FINISH:
				custom.append(mat.shader.resource_path)
				continue
			if node.mesh is ArrayMesh:
				for uv in node.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]:
					var kind=roundi(uv.x)
					if kind>=40:
						check(get_nodes_in_group("titan_display").any(func(g): return g.is_ancestor_of(node)),"Sight flag on prop")
						kind-=40
					ids[kind]=true
	for path in custom:
		check(path in ["res://titan_radar.gdshader","res://titan_deck.gdshader","res://titan_tiles.gdshader","res://titan_lab_floor.gdshader","res://titan_instruments.gdshader","res://cabinet.gdshader"],"Unexpected shader "+path)
	for id in ids: check(id>=0 and id<C.PROFILES.size(),"Unknown profile %d" % id)
	for id in [H.ENAMEL,H.STEEL,H.CHROME,H.WOOD,H.BRASS,H.CLOTH,C.PLASTER,C.LACQUER,C.SEALED_CONCRETE]:
		check(ids.has(id),"Missing bunker profile %d" % id)
	check(C.material().get_shader_parameter("switch_power")==0.,"Dispenser changed shared finish")

func check_loop(label: String, loop: Array):
	for i in loop.size():
		walk(loop[i-1],loop[i],label+" clockwise %d" % i)
		walk(loop[i],loop[i-1],label+" counterclockwise %d" % i)
		check(town.lanes.clear_path(loop[i-1],loop[i]),label+" navigation %d" % i)

func check_rooms():
	for part in ["Overclock/Pruefmuster","Dynamo","Schaltwand","Schacht","Startpult","Kuechenzeile","Kantine","Quartier","Ruestungsstation","Waffenbank","Arsenal"]:
		check(town.bunker.root.has_node(part),"Missing bunker display "+part)
	var badge=town.bunker.root.find_children("*","Label3D",true,false).filter(func(label): return label.text=="OVERCLOCK")
	check(badge.size()==1 and badge[0].global_basis.z.dot(Vector3.FORWARD)>.99,"Overclock must face the north instrument wall")
	check(get_nodes_in_group("titan_display").size()==9,"Expected one lab and eight armory displays")
	check_loop("Lab",[at(67.8,4),at(75.6,4),at(75.6,10.1),at(67.8,10.1)])
	check_loop("Generator",[at(39,4),at(50,4),at(50,13),at(39,13)])
	check_loop("Dining area",[at(40,20.9),at(52,20.9),at(52,29.3),at(40,29.3)])
	check_loop("Workbench",[at(66,24.14),at(77.9,24.14),at(77.9,29.72),at(66,29.72)])
	check_loop("Console",[at(12,2),at(19,2),at(19,7),at(12,7)])
	check(not town.lanes.clear_path(at(15.5,2),at(15.5,7)),"Launch console missing from the silo centreline")
	for x in [11.,15.5,20.]:
		walk(at(x,9.5),at(15.5,6.6),"Approach console from silo ring")
		check(town.lanes.clear_path(at(x,9.5),at(15.5,6.6)),"Blocked launch console approach")
	check(town.lanes.clear_path(at(26,1.5),at(26,4.7)),"Old console position still blocked")
	var ring=[]
	for i in 12:
		var angle=TAU*i/12.
		ring.append(at(15.5+cos(angle)*8.35,17.+sin(angle)*8.35))
	check_loop("Silo",ring)
	check(not town.lanes.clear_path(at(71.75,4),at(71.75,10)),"Path crosses the Overclock bench")
	check(not town.lanes.clear_path(at(71.75,24),at(71.75,30)),"Path crosses the workbench")
	check(not town.lanes.clear_path(at(23,17),at(8,17)),"Path crosses the shaft")
	player.position=at(23,17)
	for i in 80: step(Vector3.LEFT)
	check(player.position.x>at(21,17).x,"Silo guard breached")

func check_decon():
	var rinse=town.bunker.rinse
	var phases=rinse.Phase
	var center=Vector3(83.94,0,17.)
	var clear=Vector3(78.5,0,17.)
	var space=town.get_world_3d().direct_space_state
	for s in [-1,1]:
		# Check the narrow strips at both jambs, even where a capsule cannot fit.
		for x in [82.31,83.94,85.57]:
			var eye=at(x,17)+Vector3.UP*1.6
			var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,eye+Vector3.BACK*s*4.5,1))
			check(not hit.is_empty() and absf(eye.distance_to(hit.position)-3.5)<.05,"Unsealed decon jamb at "+str(eye))
	for z in [14.5,17.,19.5]:
		walk(at(90,z),at(60,z),"Clear lane to shower %.1f" % z)
		walk(at(60,z),at(90,z),"Return from shower %.1f" % z)
		check(town.lanes.clear_path(at(90,z),at(60,z)),"Shower pathfinding %.1f" % z)
	for x in [65.,78.5]:
		rinse.tick(Vector3(x,0,17.),.1)
		check(rinse.phase==phases.READY,"Crossing to armory triggered rinse")
	rinse.tick(center,.016)
	check(rinse.phase==phases.RINSING,"Rinse did not start")
	for jet in rinse.jets: check(jet.emitting,"Dry nozzle")
	rinse.tick(center,rinse.DURATION+.01)
	check(rinse.phase==phases.CLEAR,"Rinse did not finish")
	for jet in rinse.jets: check(not jet.emitting,"Spray still running")
	rinse.tick(center,rinse.HOLD+.01)
	check(rinse.phase==phases.CLEAR,"Repeated rinse while stationary")
	rinse.tick(clear,.016)
	check(rinse.phase==phases.READY,"Rinse did not rearm")
	rinse.tick(center,.016)
	check(rinse.phase==phases.RINSING,"Second pass did not trigger rinse")

func run():
	town = preload("res://town.gd").new()
	root.add_child(town)
	town.build(9214)
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .33
	shape.shape.height = 1.84
	shape.position.y = .92
	player.add_child(shape)
	player.collision_layer = 2
	player.collision_mask = 5
	player.floor_snap_length = .24
	root.add_child(player)
	await physics_frame
	var start = town.at(1,55.25,-9.3,.04)
	var turn = Vector3(50.,-4.48,-53.)
	var grid = town.lanes
	check(grid.grid.get_id_path(grid.cell(start),grid.cell(turn)).is_empty(),"Closed shelter leaks")
	check(not town.bunker.gate_shape.disabled,"Closed door collider disabled")
	var door=town.bunker
	var heads=town.targets
	check(heads.heads.size()==6 and heads.hits()==0,"Fresh mannequin set")
	for i in 6:
		var pos=heads.center(i)
		var front=heads.heads[i].global_basis.z
		var query=PhysicsRayQueryParameters3D.create(pos+front*.55,pos-front*.55,heads.HEAD_LAYER)
		var hit=town.get_world_3d().direct_space_state.intersect_ray(query)
		check(not hit.is_empty() and hit.collider==heads.heads[i],"Missing head target %d"%i)
		check(heads.remove(i) and not heads.remove(i),"Double count %d"%i)
	door.advance_gate(town,10.)
	check(not door.active and door.elapsed==0. and not door.gate_shape.disabled,"Six hits without power")
	town.power=true
	door.advance_gate(town,.32)
	check(door.wheel.rotation.z<-.1 and is_zero_approx(door.leaves[0].rotation.y),"Wheel must release before leaves move")
	door.advance_gate(town,1.)
	check(door.leaves[0].rotation.y>.1 and door.leaves[1].rotation.y<-.1,"Missing inward swing")
	check(not door.gate_shape.disabled and grid.grid.get_id_path(grid.cell(start),grid.cell(turn)).is_empty(),"Passage opened mid-animation")
	door.advance_gate(town,2.)
	await physics_frame
	await physics_frame
	check(door.active and door.gate_shape.disabled and not door.stops[0].disabled,"Door still closed")
	walk(start,turn,"Shelter descent")
	walk(turn,start,"Shelter ascent")
	walk(turn,at(65,17),"Airlock")
	for x in [65.,78.5]:
		for offset in [-2.5,0.,2.5]:
			walk(at(x+offset,6),at(x+offset,28),"Armory north to south")
			walk(at(x+offset,28),at(x+offset,6),"Armory south to north")
			check(grid.clear_path(at(x+offset,6),at(x+offset,28)),"Armory navigation")
	# Follow the outer circuit in both directions, including the west armory door.
	var circuit=[at(78.5,4),at(65,4),at(59,7.75),at(54,7.75),at(51,4),at(38,4),
		at(34,7.75),at(15.5,7.75),at(8.5,10),at(6,17),at(8.5,24),at(15.5,26.25),
		at(36,26.25),at(41,30),at(50,30),at(55,26.25),at(65,26.25),at(65,30),at(78.5,30)]
	for i in circuit.size():
		walk(circuit[i-1],circuit[i],"Circuit forward %d" % i)
		walk(circuit[i],circuit[i-1],"Circuit back %d" % i)
	for x in [32.,38.,44.,50.,53.9,57.]:
		player.position=at(x,14)
		for i in 80: step(Vector3.BACK)
		check(player.position.z < -53.,"Kitchen wall breached at "+str(x))
		check(not grid.clear_path(at(x,14),at(x,20)),"Kitchen nav leak")
	for target in [at(65,16),at(65,6),at(37,6),at(5,17),at(37,26),at(65,26)]:
		check(not grid.grid.get_id_path(grid.cell(start),grid.cell(target)).is_empty(),"Disconnected room "+str(target))
	check_labels()
	check_materials()
	check_rooms()
	check_decon()
	town.bunker.set_open(town,false)
	check(town.bunker.rinse.phase==town.bunker.rinse.Phase.READY,"Closing did not reset rinse")
	check(not town.bunker.gate_shape.disabled and town.bunker.gate.visible,"Missing closed door")
	for jet in town.bunker.rinse.jets: check(not jet.emitting and not jet.visible,"Spray leaked outside preview")
	await physics_frame
	check(grid.grid.get_id_path(grid.cell(start),grid.cell(turn)).is_empty(),"Preview exit leaves shelter open")
	door.advance_gate(town,door.OPEN_TIME)
	await physics_frame
	walk(start,turn,"Reopened shelter")
	print("TITAN: gate, descent, decon, lab, generator, silo, dining area, armory, HUD, lighting, kitchen wall, return. Errors: ",failures)
	quit(1 if failures else 0)
