extends RefCounted

const H=preload("res://workshop.gd")
const CAP=60
const COLORS={"metal":"!ffc76a","wood":"ad7947","stone":"a99b8c","soft":"806747","blood":"751919"}
var marks=[]
var rng=RandomNumberGenerator.new()

func reset():
	marks.clear()

func tick(dt):
	while marks.size()>0 and not is_instance_valid(marks[0].node): marks.pop_front()
	for entry in marks: entry.left-=dt
	while not marks.is_empty() and marks[0].left<=0.:
		marks.pop_front().node.queue_free()

func stamp(yard,hit,kind):
	# A ray starting inside a collider can return no surface direction.
	if hit.normal.is_zero_approx(): return
	if marks.size()>=CAP: marks.pop_front().node.queue_free()
	var key="impact/"+kind
	var m=H.new()
	if not H.cache.has(key):
		if kind=="blood":
			m.smooth_ellipsoid(Vector3.ZERO,Vector3(.073,.045,.002),"561114",H.RUBBER,Basis.IDENTITY,10,4)
			for i in 15:
				var p=Vector3.RIGHT.rotated(Vector3.BACK,2.4*i)*(.033+.009*i)
				m.cyl(p,.004+.015*(1.-i/15.),.002,"631416",H.RUBBER,Basis.IDENTITY,7)
		else:
			var rim={"wood":"af834e","metal":"979590","stone":"736b60","soft":"584538"}[kind]
			m.cyl(Vector3.ZERO,.027,.002,rim,H.PAINT,Basis.IDENTITY,9)
			m.cyl(Vector3.BACK*.0015,.017,.002,"170f0b",H.RUBBER,Basis.IDENTITY,8)
			for i in 6:
				var axis=Vector3.RIGHT.rotated(Vector3.BACK,i*2.39)
				m.rod(axis*.017,axis*(.029+.006*(i%3)),.002,rim,H.PAINT,4)
	var mark=m.attach(yard,key)
	var rot=Basis(Quaternion(Vector3.BACK,hit.normal))*Basis(Vector3.BACK,rng.randf_range(0.,TAU))
	mark.transform=Transform3D(rot,hit.position+hit.normal*.005)
	mark.scale=Vector3(1.,1.9,1.) if kind=="wood" else Vector3.ONE*rng.randf_range(.8,1.3)
	marks.append({"node":mark,"left":12.})

func wall(game,hit):
	var kind=game.yard.casing_surface(hit)
	stamp(game.yard,hit,kind)
	game.puff(hit.position+hit.normal*.035,COLORS[kind],4 if kind=="metal" else 3)

func blood(game,p,dir):
	var ray=PhysicsRayQueryParameters3D.create(p,p+dir*1.65-Vector3.UP*.38,1)
	var space=game.get_world_3d().direct_space_state
	var hit=space.intersect_ray(ray)
	if not hit:
		ray.to=p+dir*.28-Vector3.UP*3.25
		hit=space.intersect_ray(ray)
	if hit: stamp(game.yard,hit,"blood")
