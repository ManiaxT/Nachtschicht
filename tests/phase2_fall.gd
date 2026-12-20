extends SceneTree

class Sample:
	extends "res://game.gd"

	func verify():
		location=1
		start(654)
		# A level test floor above the map keeps cars and stair edges out of the measurement.
		var floor_body=StaticBody3D.new()
		var floor_shape=CollisionShape3D.new()
		floor_shape.shape=BoxShape3D.new()
		floor_shape.shape.size=Vector3(40,1,40)
		floor_body.add_child(floor_shape)
		yard.add_child(floor_body)
		var origin=Vector3(0,20,0)
		floor_body.position=origin+Vector3.DOWN*.5
		await get_tree().physics_frame
		for kind in ["Infizierter","Läufer","Echogeber","Kriecher"]:
			var samples=[]
			var scale=1.
			for i in 6:
				var pos=origin+Vector3.RIGHT*(i-3)*3.
				var z=Actor.zombie(yard,"Infizierter" if kind=="Kriecher" else kind,pos,1.,i)
				z.node.rotation.y=PI
				scale=z.scale
				z.t=i*.54
				z.crawl=kind=="Kriecher"
				for frame in 20: Actor.animate(z,1./60.,4. if kind=="Läufer" else 1.8)
				z.impact_zone=i
				z.last_head=i==0
				z.impact_dir=Vector3(0,.35 if i==0 else 0.,-1).normalized()
				if i>=3: z.push=Vector3.FORWARD*19.
				var chest=remains.drop(z).get_child(0)
				samples.append({"chest":chest,"start":chest.global_position,"travel":0.,"lift":0.})
			for tick in 150:
				await get_tree().physics_frame
				for sample in samples:
					var offset=sample.chest.global_position-sample.start
					sample.travel=maxf(sample.travel,Vector2(offset.x,offset.z).length())
					sample.lift=maxf(sample.lift,offset.y)
			var furthest=0.
			for sample in samples:
				furthest=maxf(furthest,sample.travel)
				if sample.travel>1.65*scale or sample.lift>.12*scale:
					return fail("%s travel %.3f lift %.3f"%[kind,sample.travel,sample.lift])
				if sample.chest.global_position.y<origin.y: return fail("fell through floor")
			print("PASS %s max travel %.3f m"%[kind,furthest])
			remains.reset()
		get_tree().quit()

func _initialize():
	root.add_child(Sample.new())
