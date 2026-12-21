extends SceneTree
# godot --headless --path Nachtschicht --script ../tests/pings.gd -- --verify
class Sample:
	extends "res://game.gd"

	func verify():
		var render=DisplayServer.get_name()!="headless"
		var button=InputEventMouseButton.new()
		button.button_index=MOUSE_BUTTON_MIDDLE
		button.pressed=true
		if not audio.bank.has("ping"): return fail("sound")
		for map in 3:
			location=map
			start(654 if map==1 else 752)
			await get_tree().physics_frame
			var seen={}
			for st in yard.stations:
				if st.kind=="door": continue
				var normal=st.get("normal",Vector3.BACK)
				if st.kind=="perk": normal=st.machine.global_basis.z
				var height={"gun":1.72,"ammo":.54,"bench":1.2,"perk":1.3,"power":.85,"mystery":.74}[st.kind]
				var target=st.p+Vector3.UP*height
				var origin=st.p+normal*1.35+Vector3.UP*1.6
				pings.clear()
				pings.resolve(self,0,origin,origin.direction_to(target))
				var mark=pings.marks.get(0)
				if not mark or mark.kind!=("gun" if st.kind=="gun" else "station"):
					return fail("station %d %s %s %s"%[map,st.kind,st.p,mark])
				if st.kind=="gun" and mark.label!=R.NAMES[st.id]: return fail("weapon name")
				if st.kind=="perk" and mark.label!=R.PERKS[st.id]: return fail("perk name")
				if render and map==1 and st.kind=="gun" and not seen.has("gun"):
					body.position=st.p+normal*3.3
					cam.position=Vector3.UP*1.6
					cam.look_at(target)
					await screenshot("ping_weapon",6)
					await get_tree().physics_frame
				seen[st.kind]=seen.get(st.kind,0)+1
			print("PASS map ",map," ",seen)
		pings.clear()
		var start_pos=yard.center(9)
		body.position=start_pos+Vector3.BACK*3.5
		cam.position=Vector3.UP*1.63
		var z=Actor.zombie(yard,"Läufer",start_pos,1.,1)
		enemies.append(z)
		z.node.rotation.y=PI
		Actor.animate(z,.016,0.)
		cam.look_at(z.body.to_global(Vector3.UP*.34))
		_input(button)
		pings.tick(self,.016)
		if not pings.marks.has(0) or pings.marks[0].enemy!=z: return fail("enemy aim")
		if render:
			await screenshot("ping_enemy",5)
			test_map=true
			await screenshot("ping_map",4)
			test_map=false
			cam.rotation.y+=2.1
			await screenshot("ping_edge",4)
			await get_tree().physics_frame
		var before=pings.marks[0].pos
		z.node.position.x+=1.
		pings.tick(self,.2)
		if absf(pings.marks[0].pos.x-before.x-1.)>.001: return fail("follow")
		z.hp=0.
		pings.tick(self,.1)
		if not pings.marks.is_empty(): return fail("dead target")
		pings.tick(self,1.)
		var origin=start_pos+Vector3.UP*1.63
		z.hp=100.
		z.node.position=start_pos-Vector3.UP*3.
		var point=z.body.to_global(Vector3.UP*.34)
		pings.resolve(self,0,origin,origin.direction_to(point))
		if not pings.marks.has(0) or pings.marks[0].kind!="place": return fail("occlusion")
		before=pings.marks[0].pos
		pings.resolve(self,0,origin,Vector3.DOWN)
		if pings.marks[0].pos!=before: return fail("cooldown")
		pings.tick(self,1.1)
		pings.resolve(self,0,origin,origin.direction_to(point))
		if not pings.marks.is_empty(): return fail("toggle off")
		pings.tick(self,1.1)
		var pad=InputEventJoypadButton.new()
		pad.button_index=JOY_BUTTON_DPAD_RIGHT
		pad.pressed=true
		cam.rotation=Vector3(-1.,0,0)
		_input(pad)
		pings.tick(self,.016)
		if not pings.marks.has(0): return fail("controller")
		pings.tick(self,pings.LIFE+.1)
		if not pings.marks.is_empty(): return fail("timeout")
		print("PASS enemy, movement, death, occlusion, throttle, cancel, pad, expiry")
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
