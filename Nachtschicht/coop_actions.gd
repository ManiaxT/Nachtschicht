extends RefCounted

# Times are seconds on the acting player's simulation clock. Movement packets
# carry that clock too, so no wall clock synchronisation between PCs is needed.
const Rules=preload("res://rules.gd")
const WEAPON_BITS=4|8|64|128|(0x7fff<<8)
var sequence=0
var stamp=0.
var cursor=0.
var kind="idle"
var detail=0
var tracks=[]
var reload_start=0.
var contacts={}
var expires=0.
# Per weapon and hand. A reload can only discharge shots the host actually saw.
var spent={}

func reload_fraction(gear):
	var w=gear.weapon
	var cap=Rules.magazine_size(w,gear.levels[5])
	if not spent.has(w.id): spent[w.id]=[0,0]
	var rounds=spent[w.id]
	if kind=="shot":
		rounds[detail]=mini(cap,rounds[detail]+1)
		return 0.
	if kind!="reload": return 0.
	var missing=0
	var capacity=0
	for hand in tracks.size():
		var track=tracks[hand]
		# Skip inactive hands, ongoing reloads and chambering-only strokes.
		if track.y<=0. or track.z>0. or rounds[hand]==0: continue
		var size=cap if not w.akimbo else (cap>>1 if hand==0 else cap-(cap>>1))
		missing+=mini(rounds[hand],size)
		capacity+=size
		rounds[hand]=0
	return float(missing)/capacity if capacity>0 else 0.

static func reload_tracks(g):
	# Delay, time left, starting phase, empty chamber. Akimbo can reload
	# just one pistol while the other one is still firing.
	if not g.gun().akimbo:
		return [Vector4(0.,g.reload_time,g.reload_progress(),float(g.reload_empty))]
	var result=[]
	for i in 2:
		var phase=g.dual_rel_from[i] if g.dual_rel_delay[i]>0 else g.hand_progress(i)
		result.append(Vector4(g.dual_rel_delay[i],g.dual_rel_time[i],phase,float(g.dual_rel_empty[i])))
	return result

func clear():
	kind="idle"
	tracks=[]
	contacts.clear()
	expires=0.

func accept(event,weapon,now):
	if not event is Array or event.size()!=7: return false
	var seq=event[0]
	var when=event[2]
	var action=event[3]
	var arg=event[4]
	var data=event[5]
	if not seq is int or seq<=sequence or not event[1] is int or event[1]!=weapon.id: return false
	if not action is String: return false
	if not when is float or not is_finite(when) or when<stamp or when>1e8: return false
	if not arg is int or not data is Array or not event[6] is int: return false
	if action!="reload" and not data.is_empty(): return false
	match action:
		"shot":
			if arg!=0 and (arg!=1 or not weapon.akimbo): return false
		"knife":
			if arg not in [-2,-1,1,2]: return false
		"reload":
			if data.size()!=(2 if weapon.akimbo else 1): return false
			for t in data:
				if not t is Vector4 or not t.is_finite(): return false
				if t.x<0 or t.x>10 or t.y<0 or t.y>30 or t.z<0 or t.z>1 or t.w not in [0.,1.]: return false
		"equip","draw","idle": pass
		_: return false
	sequence=seq
	# Preserve a newer time sample if a movement packet overtook this event.
	cursor=clampf(cursor,when,when+.25)
	stamp=when
	kind=action
	detail=arg
	contacts.clear()
	expires=now+(.95 if action=="knife" else .45)
	if action!="shot":
		tracks=data
		reload_start=when
	return true

func progress(hand):
	if hand>=tracks.size(): return 0.
	var t=tracks[hand]
	var elapsed=cursor-reload_start-t.x
	if elapsed<0. or elapsed>=t.y: return 0.
	return lerpf(t.z,1.,elapsed/t.y)

func take_hit(seq,target,knife,stab,pellet,gear,now):
	if seq!=sequence or now>expires: return false
	var weapon=gear.weapon
	if knife:
		if kind!="knife" or pellet!=0 or stab!=(abs(detail)==2) or contacts.has(target): return false
		if contacts.size()>=(1 if stab else 2): return false
		contacts[target]=true
	else:
		if kind!="shot" or pellet<0 or pellet>=weapon.pellets: return false
		# Each pellet may pierce several enemies, but can touch each only once.
		if not contacts.has(pellet): contacts[pellet]=[]
		var ray=contacts[pellet]
		var cap=Rules.pierce_count(weapon)+gear.levels[17]+(gear.levels[20] if gear.element==4 else 0)
		if target in ray or ray.size()>=cap: return false
		ray.append(target)
	return true
