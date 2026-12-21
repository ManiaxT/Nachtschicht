extends RefCounted

const Actor=preload("res://actors.gd")
const LIFE=6.
const DELAY=1.
const REACH=75.
var marks={}
var cooldown={}
var pending=[]

func clear():
	marks.clear()
	cooldown.clear()
	pending.clear()

func remove(id):
	marks.erase(id)
	cooldown.erase(id)

func request(g):
	var id=g.coop.me
	if not pending.is_empty() or cooldown.has(id): return
	# Capture the actual crosshair now, query physics on the next tick.
	pending=[g.cam.global_position,-g.cam.global_basis.z]

func tick(g,dt):
	for id in cooldown.keys():
		cooldown[id]-=dt
		if cooldown[id]<=0.: cooldown.erase(id)
	for id in marks.keys():
		var m=marks[id]
		m.left-=dt
		if m.left<=0. or (m.enemy and (m.enemy.hp<=0 or not is_instance_valid(m.enemy.node) or m.enemy.node.is_queued_for_deletion())):
			marks.erase(id)
		elif m.enemy:
			m.pos=m.enemy.head.global_position+Vector3.UP*.24*m.enemy.scale
	if pending.is_empty(): return
	var ray=pending
	pending=[]
	var n=g.coop
	if g.state!="fight" or (n.playing and not n.alive(n.me)): return
	if n.playing and not n.host:
		cooldown[n.me]=DELAY
		n.send(1,["ping",g.wave,ray[0],ray[1]])
	else: resolve(g,n.me,ray[0],ray[1])

# Guests supply a ray only. The host resolves the first visible target and
# supplies the display name, owner and network ID for the entire party.
func resolve(g,id,origin,dir):
	var n=g.coop
	if cooldown.has(id) or not origin is Vector3 or not dir is Vector3: return
	if not origin.is_finite() or not dir.is_finite() or absf(dir.length_squared()-1.)>.01: return
	var space=g.get_world_3d().direct_space_state
	if n.playing:
		if not n.host or n.phase!="fight" or not n.alive(id): return
		if id!=n.me:
			var eye=n.actors[id].pos+Vector3.UP*1.35
			if origin.distance_to(eye)>2.6: return
			if not space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,origin,1)).is_empty(): return
	cooldown[id]=DELAY
	dir=dir.normalized()
	var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+dir*REACH,1))
	var distance=origin.distance_to(hit.position) if hit else REACH
	var enemy=null
	for z in g.enemies:
		if z.hp<=0. or z.rising>.85: continue
		var contact=Actor.trace(z,origin,dir,distance)
		if contact.is_empty(): continue
		distance=contact[0]
		enemy=z
	var kind="place"
	var label="Hier"
	var pos=origin+dir*distance
	if enemy:
		kind="enemy"
		label=enemy.kind
		pos=enemy.head.global_position+Vector3.UP*.24*enemy.scale
	elif hit:
		var col=hit.collider
		if col is CollisionObject3D:
			var shape=col.shape_owner_get_owner(col.shape_find_owner(hit.shape))
			if shape and shape.has_meta("ping"):
				var data=shape.get_meta("ping")
				kind=data[0]
				label=data[1]
				# Anchor above the sign so the price and buy prompt stay legible.
				pos=shape.global_position+Vector3.UP*shape.shape.size.y*.5
	else: return
	var previous=marks.get(id)
	if previous and previous.kind==kind and (previous.enemy==enemy if enemy else previous.pos.distance_to(pos)<.75):
		kind="clear"
	show(g,id,kind,label,pos,enemy)
	if n.playing: n.broadcast(["marker",g.wave,id,kind,label,pos,enemy.net_id if enemy else 0])

func receive(g,msg):
	var n=g.coop
	if msg.size()!=7 or n.phase!="fight" or msg[1]!=g.wave or not n.roster.has(msg[2]): return
	var enemy=n.undead.get(msg[6])
	if msg[3]=="enemy" and not enemy: return
	show(g,msg[2],msg[3],msg[4],msg[5],enemy)

func show(g,id,kind,label,pos,enemy):
	if kind=="clear":
		marks.erase(id)
		return
	marks[id]={"kind":kind,"label":label,"pos":pos,"enemy":enemy,"left":LIFE}
	g.audio.play_sfx("ping",1.17 if enemy else 1.,.65)
