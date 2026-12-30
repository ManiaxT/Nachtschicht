extends SceneTree
const Avatar=preload("res://teammate.gd")
const Town=preload("res://town.gd")
var failures=0
var count=0
var max_slide=0.
var jump=0.
var worst=0.
var lowest=1.
var plants=0
func _initialize():
	run.call_deferred()

func evaluate(op,town,side,front,up):
	var start=31. if front else 47.
	var frame=town.frames[side]
	var yaw=frame.get_euler().y+(PI*.5 if up else -PI*.5)
	var p={"out":false,"pos":Vector3.ZERO,"down":0.,"yaw":yaw,"pitch":0.,"flags":1<<22}
	var previous=[null,null]
	var last=[false,false]
	var r=op.anatomy
	for j in range(-30,181):
		var along=j*.04-.56
		if not up: along=6.-along
		p.pos=frame*Vector3(start-along,0.,6.5 if front else 10.)
		p.pos.y=town.ground(p.pos)
		op.tick(p,.02)
		if j<0: continue
		var distance=start-(op.position*frame).x
		if distance<0 or distance>6: continue
		count+=1
		for i in 2:
			var foot=op.transform*r.frames["Foot"+r.SIDE[i]]
			var sole=foot*Vector3(0,-.086,-.065)
			var point=sole*frame
			var step=floori((start-point.x)/.30)
			var top=r.tread_height({"rise":Town.RISE,"count":20,"top":Town.TREAD_TOP},step)
			var planted=absf(sole.y-top)<.002
			if planted: plants+=1
			var toe=foot*Vector3(0,-.086,-.209 if up else .080)
			var edge=floori((start-(toe*frame).x+.017)/.30)
			var floor_y=r.tread_height({"rise":Town.RISE,"count":20,"top":Town.TREAD_TOP},edge)
			var gap=toe.y-floor_y
			if gap<-.001: failures+=1
			worst=minf(worst,gap)
			var thigh=r.frames["Thigh"+r.SIDE[i]].origin
			var calf=r.knees[i].distance_to(r.ankles[i])
			if absf(calf-r.leg_b)>.001 or absf(thigh.distance_to(r.knees[i])-r.leg_a)>.001: failures+=1
			lowest=minf(lowest,r.hip_origin.y)
			if previous[i]!=null:
				jump=maxf(jump,previous[i].distance_to(sole))
				if planted and last[i]: max_slide=maxf(max_slide,previous[i].distance_to(sole))
			previous[i]=sole
			last[i]=planted

func run():
	var town=Town.new()
	town.frames={-1:Basis(Vector3.UP,PI-.33),1:Basis(Vector3.UP,.257),0:Basis.IDENTITY}
	var op=Avatar.new()
	root.add_child(op)
	op.build(1,"")
	op.equip(preload("res://rules.gd").gun(16))
	op.set_walk_surface(town)
	for side in [-1,1]:
		for front in [true,false]:
			for up in [true,false]:
				evaluate(op,town,side,front,up)
	# Sweep both turn directions on the same step, including sideways stances.
	for deg in range(0,360,3):
		var pos=town.at(1,28.18,6.5)
		pos.y=town.ground(pos)
		op.tick({"out":false,"pos":pos,"yaw":deg_to_rad(deg),"pitch":0.,"down":0.,"flags":0},.025)
		if op.anatomy.ankles[1].x-op.anatomy.ankles[0].x<.18: failures+=1
	print("stair poses ",count," contacts ",plants," worst ",worst," slip ",max_slide," max step ",jump," hip ",lowest," failures ",failures)
	op.free()
	town.mystery.lid.free()
	town.mystery.stage.free()
	town.mystery.lamp.free()
	town.mystery.free()
	town.solid_body.free()
	town.edge_guard.free()
	town.free()
	quit(1 if failures or max_slide>.002 or plants<count*.65 or jump>.2 else 0)
