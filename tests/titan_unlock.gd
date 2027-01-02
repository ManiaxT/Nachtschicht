extends SceneTree

# Full player firing path, both orderings and the host's shot validation.
class Sample:
	extends "res://game.gd"
	var failures=0

	func check(ok,why):
		if not ok:
			push_error(why)
			failures+=1

	func point_at(index,offset=Vector3.ZERO):
		var face=yard.targets.center(index)+offset
		cam.global_position=face+yard.targets.heads[index].global_basis.z*.85
		cam.look_at(face)
		cam.force_update_transform()

	func fire_at(index,offset=Vector3.ZERO):
		point_at(index,offset)
		gun().ammo=10
		gun().spread=0.
		shoot()

	func switch_on():
		for station in yard.stations:
			if station.kind=="power":
				interact=station
				use()
				break
		check(yard.power,"Garage switch did not activate")

	func check_peer():
		var heads=yard.targets
		var ledger=coop.Actions.new()
		var gear={"weapon":gun(),"levels":levels,"element":element}
		point_at(4)
		var observer=cam.global_position-Vector3.UP*1.63
		coop.playing=true
		coop.host=true
		coop.phase="fight"
		coop.recovery.peers[2]=42
		coop.roster[2]={"offline":false}
		coop.actors[2]={"gear":gear,"pos":observer,"flags":0,"action":ledger,"down":0.,"out":false}
		var hit=["mannequin",wave,4,heads.center(4),1,0]
		coop.receive_client(42,hit)
		check(heads.intact(4),"Unfired remote shot accepted")
		check(ledger.accept([1,gun().id,0.,"shot",0,[],0],gun(),coop.clock),"Shot missing")
		coop.actors[2].pos=observer+Vector3.RIGHT*100.
		coop.receive_client(42,hit)
		check(heads.intact(4),"Out-of-range shot accepted")
		coop.actors[2].pos=observer
		coop.receive_client(42,hit)
		coop.receive_client(42,hit)
		check(not heads.intact(4) and heads.hits()==5,"Team progress or duplicate handling")
		coop.host=false
		coop.receive_host(["mannequin",4])
		check(heads.hits()==5,"Duplicate acknowledgement changed progress")
		coop.playing=false
		coop.phase="off"
		coop.recovery.peers.erase(2)
		coop.roster.erase(2)
		coop.actors.erase(2)

	func verify():
		location=1
		for first in [true,false]:
			start(9214)
			await get_tree().physics_frame
			var door=yard.bunker
			var heads=yard.targets
			check(heads.hits()==0 and not door.active and not yard.power,"Run did not reset")
			if not first:
				toggle_sandbox()
				check(not door.active,"F4 bypassed lock")
			if first: switch_on()
			fire_at(0,Vector3.DOWN*.43)
			check(heads.hits()==0,"Body shot counted")
			for i in 4:
				fire_at(i)
				fire_at(i)
				check(heads.hits()==i+1,"Bad count after repeated shot %d"%i)
			if first: check_peer()
			else: fire_at(4)
			tick_bunker(12.)
			check(not door.active and door.elapsed==0.,"Premature opening with five heads")
			fire_at(5)
			check(heads.hits()==6,"Sixth head missing")
			if not first:
				tick_bunker(12.)
				check(not door.active and door.elapsed==0. and door.lock_label.text=="KEIN STROM","Missing electricity bypass")
				switch_on()
			tick_bunker(.1)
			check(door.elapsed>0. and not door.active,"Unlock not started")
			for i in 150: tick_bunker(1./60.)
			check(door.active and door.gate_shape.disabled,"Gate did not open")
			if not first:
				toggle_sandbox()
				check(door.active,"F4 reset earned progress")
			print("TITAN power first=",first," heads=",heads.hits()," open=",door.active)
		# Rejoin after the host has opened the shelter. Restore without replaying hits.
		start(9214)
		coop.station_list=yard.stations.duplicate()
		var snapshot={"doors":[],"power":false,"box":[yard.mystery.IDLE,0.,[],0],"titan":[63,0.]}
		coop.recovery.restore_stations(coop,snapshot)
		check(not yard.bunker.active and yard.targets.hits()==6,"Unpowered rejoin")
		snapshot.power=true
		snapshot.titan[1]=yard.bunker.OPEN_TIME
		coop.recovery.restore_stations(coop,snapshot)
		check(yard.power and yard.bunker.active and yard.bunker.gate_shape.disabled,"Powered rejoin")
		print("TITAN live shooting errors: ",failures)
		get_tree().quit(1 if failures else 0)

func _initialize():
	root.add_child(Sample.new())
