extends RefCounted

# A seat lives for the match. ENet peer IDs only live for one connection.
const GRACE=60.
var peers={}
var tickets={}
var reserved={}
var outstanding={}
var serial=0
var receipt=0
var ticket=PackedByteArray()
var until=0.
var next_try=0.
var attempt_end=0.
var personal={}

func issue(n,id):
	tickets[id]=Crypto.new().generate_random_bytes(32)
	outstanding[id]=[]
	n.send(id,["ticket",tickets[id]])

func proof(secret,challenge):
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256,secret,challenge)

func reserve(n,id):
	peers.erase(id)
	reserved[id]=n.clock+GRACE
	n.roster[id].offline=true
	if n.phase=="fight" and not n.g.exfil.active: n.g.exfil.refresh_votes(n.g)
	n.g.pings.remove(id)
	var p=n.actors[id]
	p.hold=false
	p.help=0.
	p.vel=Vector3.ZERO
	p.action.clear()

func expire(n):
	for id in reserved.keys():
		if n.clock>=reserved[id]:
			n.drop(id)
			n.publish()

func forget(id):
	peers.erase(id)
	tickets.erase(id)
	reserved.erase(id)
	outstanding.erase(id)

# Only unacknowledged, personal transactions need replay. Both normal and
# replayed events use the same reliable stream and the same monotonic cursor.
func record(event,owners):
	serial+=1
	event.append(serial)
	for id in owners:
		if outstanding.has(id): outstanding[id].append(event.duplicate(true))

func confirm(id,number):
	if number>serial or not outstanding.has(id): return
	var events=outstanding[id]
	while events.size() and events.front().back()<=number: events.pop_front()

func received(n,event):
	if event.back()<=receipt: return false
	receipt=event.back()
	var mine=event[1]==n.me if event[0]=="sale" else (event[2]==n.me or n.me in event[3])
	if mine: n.send(1,["receipt",receipt])
	return true

func deliver(n,event):
	if not received(n,event): return
	if event[0]=="reward": n.pay(event)
	elif event[0]=="sale" and event[1]==n.me:
		n.g.money-=event[3]
		var st=n.station_list[event[2]]
		if st.kind=="perk": n.g.receive_perk(st)
		elif event[4]>=0: n.g.acquire_weapon(event[4],event[6])

func lost(n):
	if n.link:
		n.link.close()
		n.link=null
	n.quitting=false
	next_try=n.clock+1.
	if n.phase=="reconnect": return
	# Local purchases, cards and individual magazines are client-owned. Freeze
	# them at the exact last frame, not the last movement packet seen by host.
	var g=n.g
	personal={"weapons":g.weapons.duplicate(true),"slot":g.slot,"money":g.money,
		"hp":g.hp,"max_hp":g.max_hp,"levels":g.levels.duplicate(),"perks":g.perks.duplicate(),
		"perk_tiers":g.perk_tiers.duplicate(),"armor":g.armor,"armor_tier":g.armor_tier,
		"self_revives":g.self_revives,"pulse_charges":g.pulse_charges,"draft_rerolls":g.draft_rerolls,
		"phase":n.phase,"selected":n.selected,"wave":g.wave,"alive":n.alive(n.me)}
	until=n.clock+GRACE
	n.phase="reconnect"
	g.change("reconnect")

func retry(n):
	if n.clock>=until:
		n.close_party("Host nicht erreichbar. Partie abgerechnet.")
		return
	if n.link:
		if n.clock>=attempt_end: lost(n)
		return
	if n.clock<next_try: return
	n.link=ENetMultiplayerPeer.new()
	n.link.peer_connected.connect(n.on_join)
	n.link.peer_disconnected.connect(n.on_leave)
	attempt_end=n.clock+5.
	if n.link.create_client(n.address,n.Port)!=OK: lost(n)

func accept(n,peer,msg):
	if not n.nonce.has(peer): return
	var challenge=n.nonce[peer]
	n.nonce.erase(peer)
	if msg.size()!=3 or msg[0]!="resume" or not msg[1] is int or not tickets.has(msg[1]) or not msg[2] is PackedByteArray or proof(tickets[msg[1]],challenge)!=msg[2]:
		n.send_raw(peer,["reject","Partie läuft bereits oder Platz nicht mehr verfügbar."])
		n.pending[peer]=n.clock+1.
		return
	var id=msg[1]
	n.pending.erase(peer)
	# With an asymmetric outage the host may still be timing out the old peer.
	var old=peers.get(id,0)
	peers[id]=peer
	if old: n.link.disconnect_peer(old)
	reserved.erase(id)
	n.roster[id].offline=false
	var p=n.actors[id]
	p.last=n.clock
	p.action.clear()
	p.hold=false
	n.publish()
	var g=n.g
	var doors=[]
	for st in n.station_list:
		if st.kind=="door" and st not in g.yard.stations: doors.append(st.net_id)
	var b=g.yard.mystery
	var team={}
	for key in n.actors:
		var a=n.actors[key]
		team[key]=[a.pos,a.hp,a.maxhp,a.down,a.out,a.help,a.kills,a.damage,a.revives,a.fx]
	if n.phase=="fight" and not g.exfil.active: g.exfil.refresh_votes(g)
	n.send(id,["resumed",{"wave":g.wave,"size":n.wave_size,"phase":n.phase,"left":n.draft_left,
		"cleared":g.cleared,"remaining":g.spawn_list.size(),"boss":g.boss,"doors":doors,"power":g.yard.power,
		"exfil":g.exfil.snapshot() if n.phase=="fight" else {},
		"titan":[g.yard.targets.mask,g.yard.bunker.elapsed,g.yard.bunker.fuses_found_mask,g.yard.bunker.fuses_installed,g.yard.bunker.high_voltage] if g.town else [],
		"box":[b.phase,b.age,b.sequence,n.box_owner,b.quality,b.spot_index],"team":team}])
	for event in outstanding[id]: n.send(id,["missed",event])
	for key in n.actors:
		if key==id: continue
		var data=n.last_loadout if key==n.me else n.actors[key].get("loadout",[])
		if data.size(): n.send(id,["gear",key,data])
	for z in g.enemies: n.send(id,["spawn",z.net_id,z.kind,z.node.position,z.spawn_scale,true])
	n.world_snapshot(id)
	for h in g.yard.arrivals.hatches:
		if h.alarm!=null: n.send(id,["warning",g.yard.arrivals.hatches.find(h)])

func restore(n,s):
	var g=n.g
	g.pings.clear()
	g.clear_zombies()
	g.yard.arrivals.waiting=0
	n.undead.clear()
	n.purchase=-1
	n.spectate=0
	n.remaining=s.remaining
	n.wave_size=s.size
	n.phase=s.phase
	n.draft_left=s.left
	n.selected=personal.phase=="draft" and personal.wave==s.wave and personal.selected
	g.wave=s.wave
	g.buffs=n.R.buff_ranks(s.wave,g.game_seed)
	g.boss=s.boss
	g.cleared=s.cleared
	g.records[g.key_id()]=maxi(g.records.get(g.key_id(),0),g.cleared)
	g.weapons=personal.weapons
	g.slot=personal.slot
	g.money=personal.money
	g.levels=personal.levels
	g.perks=personal.perks
	g.perk_tiers=personal.get("perk_tiers",{})
	g.armor=float(personal.get("armor",0.0))
	g.armor_tier=int(personal.get("armor_tier",0))
	g.self_revives=int(personal.get("self_revives",0))
	g.pulse_charges=int(personal.get("pulse_charges",1))
	g.draft_rerolls=int(personal.get("draft_rerolls",g.career.max_rerolls()))
	g.max_hp=personal.max_hp
	for key in s.team:
		var a=n.actors[key]
		var v=s.team[key]
		a.pos=v[0]
		a.hp=v[1]
		a.maxhp=v[2]
		a.down=v[3]
		a.out=v[4]
		a.help=v[5]
		a.kills=v[6]
		a.damage=v[7]
		a.revives=v[8]
		a.fx=v[9]
		a.action.clear()
	var p=n.actors[n.me]
	g.body.position=p.pos
	g.body.velocity=Vector3.ZERO
	g.body.reset_physics_interpolation()
	g.hp=personal.hp
	if not personal.alive and personal.wave<g.wave: g.hp=g.max_hp
	# Match the regular timeout rule for drafts that ended during the outage.
	for completed in range(personal.wave,g.wave):
		var same_draft=completed==personal.wave and personal.phase=="draft"
		if not same_draft: g.roll_cards(completed)
		if not same_draft or not personal.selected: g.apply_card(g.picks[0],g.qualities[0])
		g.augments.on_wave(g)
	if not n.alive(n.me): g.hp=0.
	elif g.hp<=0: g.hp=maxf(1.,p.hp)
	g.cam.position=Vector3.UP*(.56 if p.down>0 else 1.63)
	g.interact=null
	g.knife_time=0.
	g.contact_time=0.
	g.reload_time=0.
	g.slide_time=0.
	g.dash_time=0.
	g.zoom=false
	g.view_model.visible=n.alive(n.me)
	g.last_room=g.yard.room(p.pos)
	restore_stations(n,s)
	if n.phase=="draft": g.exfil.reset_run(g)
	elif s.has("exfil"): g.exfil.restore(g,s.exfil)
	n.last_loadout=[]
	g.equip()
	if n.phase=="draft":
		if personal.phase!="draft" or personal.wave!=g.wave: g.roll_cards(g.wave)
		g.change("waiting" if n.selected else "draft")
		if n.selected: n.send(1,["picked",g.wave])
	else: g.change("fight")
	personal.clear()

func restore_stations(n,s):
	var g=n.g
	for index in s.doors:
		var st=n.station_list[index]
		if st in g.yard.stations: g.yard.unlock(st)
	if s.power and not g.yard.power:
		for st in n.station_list:
			if st.kind=="power": g.activate_power(st)
	if g.town:
		g.yard.targets.restore(s.titan[0])
		var door=g.yard.bunker
		door.pose_gate(g.yard)
		if not door.active and s.titan[1]>door.elapsed:
			door.advance_gate(g.yard,s.titan[1]-door.elapsed)
		if s.titan.size()>=5:
			door.apply_generator_state(int(s.titan[2]),int(s.titan[3]),bool(s.titan[4]))
			g.yard.refresh_machines(g.perks,g.perk_tiers,door.high_voltage)
		door.sync_machines(g.armor_tier,g.armor)
	g.yard.repath(g.last_room)
	var b=g.yard.mystery
	var key=g.controls.label("use")
	if b.phase!=b.IDLE:
		b.close()
		b.advance(b.CLOSE,g.audio,key)
	if s.box.size()>=6:
		b.move_to(int(s.box[5]))
	n.box_owner=s.box[3]
	if s.box[0] in [b.ROLLING,b.READY]:
		b.start([],g.yard.stations,key)
		b.sequence=s.box[2]
		b.offer=b.sequence.back()
		b.quality=s.box[4]
		if s.box[0]==b.READY: b.advance(b.DURATION,g.audio,key)
		b.advance(s.box[1],g.audio,key)
