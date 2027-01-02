extends Node

# Private LAN parties. ENet is polled here, independent of the scene tree's RPC
# interface. Only the host advances opponents, wave phases and shared objects.
const Actor=preload("res://actors.gd")
const R=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const Career=preload("res://career.gd")
const Avatar=preload("res://teammate.gd")
const Actions=preload("res://coop_actions.gd")
const Wardrobe=preload("res://outfit_preview.gd")
const Port=24567
const VERSION=15
const MAX_PLAYERS=4
const BLEED=30.
const REVIVE=3.
const DRAFT=20.
const COUNTS=[1.,1.75,2.4,3.1]
const HEALTH=[1.,1.1,1.2,1.3]
const BOSSES=[1.,1.8,2.5,3.3]
const ACTIVE=[42,45,48,51]
var wave_size=1
var test_board=false
const Recovery=preload("res://recovery.gd")
var recovery=Recovery.new()
const DEFAULT_NAMES=["Adler","Fuchs","Luchs","Rabe"]
var g
var link: ENetMultiplayerPeer
var host=false
var me=0
var phase="off"
var playing=false
var roster={}
var pending={}
var actors={}
var undead={}
var nonce={}
var next_id=0
var note=""
var password=""
var nick=""
var address=""
var ips=[]
var options=[0,1,0]
var original=[]
var clock=0.
var deadline=0.
var sync_in=0.
var ping_in=0.
var draft_left=0.
var selected=false
var spectate=0
var respawn_at=Vector3.ZERO
var remaining=0
var station_list=[]
var purchase=-1
var box_owner=0
var build_seed=0
var last_loadout=[]
var input_fields=[]
var quitting=false
var retired: ENetMultiplayerPeer
var retire_at=0.
var packet_seq=0
var world_seq=-1
var poses_seq=-1
var local_action=0
var action_time=0.
var local_fx=0
var spawn_index=0
var last_result=false
var last_summary={}
var assists=0
var outfit=Vector3i.ZERO
var dye_memory=Avatar.Style.memory()
var outfit_from="lobby"
var preview
var kit_sent=false

func restore_outfit(profile):
	dye_memory=Avatar.Style.memory(profile.get_value("profil","outfit_farben",PackedInt32Array()))
	var saved=profile.get_value("profil","outfit",Vector3i.ZERO)
	outfit=saved if Avatar.valid_outfit(saved) else Vector3i.ZERO

func write_outfit(profile):
	profile.set_value("profil","outfit",outfit)
	profile.set_value("profil","outfit_farben",dye_memory)

func edit_outfit():
	if preview: return
	if g.state=="menu":
		outfit_from="menu"
		preview=Wardrobe.new()
		add_child(preview)
		preview.setup(outfit,0,g.high_detail,dye_memory)
		g.change("lobby")
		return
	if phase not in ["setup","room"]: return
	if phase=="room" and roster[me].ready: return
	outfit_from="lobby"
	fields(false)
	preview=Wardrobe.new()
	add_child(preview)
	preview.setup(outfit,roster[me].slot if phase=="room" else 0,g.high_detail,dye_memory)

func close_outfit(apply=false):
	if not preview: return
	if apply and (preview.look!=outfit or preview.dyes!=dye_memory):
		dye_memory=preview.dyes.duplicate()
		outfit=preview.look
		g.save()
		if phase=="room":
			if host:
				roster[me].outfit=outfit
				publish()
			else: send(1,["outfit",outfit])
	preview.queue_free()
	preview=null
	var return_menu=outfit_from=="menu" and phase=="off"
	outfit_from="lobby"
	if return_menu:
		g.change("menu")
		g.stage.sync(g,0.)
	else:
		fields(phase=="setup")
	g.hud.buttons.clear()

func setup(game):
	g=game
	for ip in IP.get_local_addresses():
		if ip.contains(":") or ip.begins_with("127.") or ip.begins_with("169.254."): continue
		ips.append(ip)
	for i in 3:
		var field=LineEdit.new()
		field.placeholder_text=["Rufname","IPv4 des Hosts","Optional"][i]
		field.max_length=[15,15,32][i]
		field.secret=i==2
		field.position=Vector2(120,237+94*i)
		field.size=Vector2(406,46)
		field.add_theme_font_override("font",g.hud.mono)
		field.add_theme_font_size_override("font_size",17)
		field.add_theme_color_override("font_color",Color("f4f1ea"))
		field.add_theme_color_override("font_placeholder_color",Color("6e8290"))
		for state in ["normal","focus"]:
			var skin=StyleBoxFlat.new()
			skin.bg_color=Color(0.032,0.052,0.075,0.92) if state=="normal" else Color(0.05,0.08,0.115,0.98)
			skin.border_color=Color("efb340") if state=="focus" else Color(1.0,1.0,1.0,0.22)
			skin.set_border_width_all(1)
			skin.border_width_left=3 if state=="focus" else 1
			skin.content_margin_left=14
			field.add_theme_stylebox_override(state,skin)
		g.hud.add_child(field)
		field.hide()
		input_fields.append(field)

func layout_fields():
	var off_y=g.hud.ui_offset.y if g and g.hud else 0.0
	for i in input_fields.size():
		input_fields[i].position=Vector2(62.0,off_y+218.0+82.0*i)
		input_fields[i].size=Vector2(424.0,42.0)

func fields(active):
	layout_fields()
	for field in input_fields: field.visible=active

func sync_lobby_world():
	if playing or not g or not g.yard or phase!="room": return
	var want_loc=clampi(options[0],0,g.LOCATIONS.size()-1)
	var want_tod=clampi(options[2],0,g.tod_count(want_loc)-1)
	if g.location!=want_loc:
		g.location=want_loc
		g.time_of_day=want_tod
		g.menu_background()
	elif g.time_of_day!=want_tod:
		g.time_of_day=want_tod
		g.yard.apply_time_of_day(want_tod)
	g.stage.sync(g,0.)

func send_kit():
	if phase!="room" or not roster.has(me): return
	var wid=clampi(g.starter,0,R.NAMES.size()-1)
	var camo_idx=clampi(g.weapon_camo(wid),0,Arsenal.CAMOS.size()-1)
	if host:
		roster[me].weapon=wid
		roster[me].camo=camo_idx
		publish()
	else:
		send(1,["kit",wid,camo_idx])

func lobby():
	phase="setup"
	note=""
	kit_sent=false
	original=[g.location,g.difficulty,g.time_of_day,g.sandbox_mode]
	options=original.slice(0,3)
	# Prototype is solo only. Keep the existing three-map protocol.
	if g.fortress:
		options[0]=0
		g.location=0
		g.menu_background()
	fields(true)
	g.change("lobby")
	g.stage.sync(g,0.)

func update_option(i):
	if phase=="room" and not host: return
	options[i]=(options[i]+1)%[3,3,g.tod_count(options[0])][i]
	options[2] %= g.tod_count(options[0])
	if phase=="room":
		for p in roster.values(): p.ready=false
		publish()
		sync_lobby_world()

func connect_party(server):
	if link: return
	if retired: retire(true)
	host=server
	password=input_fields[2].text
	nick=input_fields[0].text.strip_edges()
	address=input_fields[1].text.strip_edges()
	if not host and (not address.is_valid_ip_address() or address.contains(":")):
		note="Bitte die IPv4-Adresse des Hosts eingeben."
		return
	link=ENetMultiplayerPeer.new()
	if server and g.testing: link.set_bind_ip("127.0.0.1")
	link.peer_connected.connect(on_join)
	link.peer_disconnected.connect(on_leave)
	# Leave a transport slot for a returning guest while the old link times out.
	var err=link.create_server(Port,MAX_PLAYERS) if host else link.create_client(address,Port)
	if err!=OK:
		link=null
		note="UDP-Port %d belegt oder nicht verfügbar."%Port if host else "Verbindung fehlgeschlagen."
		return
	me=link.get_unique_id()
	note=""
	fields(false)
	phase="room" if host else "connecting"
	deadline=clock+12.
	if host:
		add_member(me,nick,outfit)
		sync_lobby_world()

func add_member(id,label,look):
	if id!=me: recovery.peers[id]=id
	var slot=0
	for i in MAX_PLAYERS:
		if not roster.values().any(func(p): return p.slot==i):
			slot=i
			break
	var clean=label.strip_edges().replace("\n"," ").replace("\r"," ").left(15)
	if clean=="": clean=DEFAULT_NAMES[slot]
	var wid=clampi(g.starter,0,R.NAMES.size()-1) if id==me else 0
	var camo_idx=clampi(g.weapon_camo(wid),0,Arsenal.CAMOS.size()-1) if id==me else 0
	roster[id]={"nick":clean,"slot":slot,"ready":false,"ping":0,"outfit":look,"offline":false,"weapon":wid,"camo":camo_idx}
	publish()

func digest(challenge):
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256,("coop/"+password).to_utf8_buffer(),challenge)

func on_join(id):
	if not host: return
	if (phase=="room" and roster.size()>=MAX_PLAYERS) or phase not in ["room","fight","draft"]:
		link.disconnect_peer(id)
		return
	nonce[id]=Crypto.new().generate_random_bytes(24)
	pending[id]=clock+10.
	send_raw(id,["challenge",VERSION,nonce[id]])

func on_leave(peer):
	if phase=="cutscene": return
	if not host:
		if peer==1: quitting=true
		return
	nonce.erase(peer)
	pending.erase(peer)
	var id=recovery.peers.find_key(peer)
	if id==null: return
	if phase in ["fight","draft"]: recovery.reserve(self,id)
	else: drop(id)
	publish()

func drop(id):
	recovery.forget(id)
	g.pings.remove(id)
	roster.erase(id)
	if actors.has(id):
		var a=actors[id]
		if a.model: a.model.queue_free()
		actors.erase(id)
	if box_owner==id: box_owner=0
	if spectate==id: spectate=0

func close_party(reason=""):
	g.pings.clear()
	close_outfit()
	var match_was_running=playing
	if match_was_running:
		var members=[]
		for s in MAX_PLAYERS:
			for id in roster:
				var who=roster[id]
				if who.slot!=s or not actors.has(id): continue
				var p=actors[id]
				members.append({"id":id,"slot":s,"nick":who.nick,"me":id==me,"kills":p.kills,"damage":roundi(p.damage),"revives":p.revives,"offline":bool(who.offline)})
		var my_actor=actors.get(me)
		var my_damage=my_actor.damage if my_actor else 0.0
		var my_revives=my_actor.revives if my_actor else 0
		g.run_damage=my_damage
		g.run_revives=my_revives
		last_summary={"members":members,"damage":my_damage,"revives":my_revives,"assists":assists,"kills":g.kills,"reason":reason}
	if link:
		link.peer_connected.disconnect(on_join)
		link.peer_disconnected.disconnect(on_leave)
		if host:
			# Allow ENet to deliver final reliable kills, payout and wave changes
			# even when the host quits on the frame that completed a wave.
			retired=link
			retired.refuse_new_connections=true
			retire_at=clock+1.
		else: link.close()
		link=null
	recovery=Recovery.new()
	wave_size=1
	quitting=false
	host=false
	playing=false
	me=0
	phase="off"
	roster.clear()
	pending.clear()
	nonce.clear()
	actors.clear()
	undead.clear()
	station_list.clear()
	last_loadout=[]
	purchase=-1
	box_owner=0
	spectate=0
	fields(false)
	password=""
	input_fields[2].clear()
	if not original.is_empty():
		var restore_loc=original[0]
		var restore_tod=original[2]
		var changed_world=not match_was_running and (g.location!=restore_loc or g.time_of_day!=restore_tod)
		g.location=restore_loc
		g.difficulty=original[1]
		g.time_of_day=restore_tod
		g.sandbox_mode=original[3]
		original=[]
		if changed_world and g.yard: g.menu_background()
	kit_sent=false
	if match_was_running:
		g.settle_run()
		last_result=true
		g.change("dead")
		g.save()
	else:
		if reason=="" and last_result: g.menu()
		else: g.change("lobby" if reason!="" else "menu")
		if reason!="":
			phase="setup"
			original=[g.location,g.difficulty,g.time_of_day,g.sandbox_mode]
			fields(true)
		g.stage.sync(g,0.)
	note=reason

func retire(force=false):
	if retired==null: return
	retired.poll()
	if force or clock>=retire_at:
		retired.close()
		retired=null

func leave():
	if host and link:
		broadcast(["end",g.cleared])
		link.host.flush()
	elif link and playing and phase!="reconnect" and link.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
		send(1,["quit"])
		link.host.flush()
	close_party("Host hat die Partie beendet." if playing and host else "")

# Reliable control events and an independent unreliable stream for movement.
func send(id,msg,fast=false):
	if id==me: return
	send_raw(recovery.peers.get(id,0) if host else id,msg,fast)

func send_raw(id,msg,fast=false):
	if not link or id==0 or link.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return
	# During a disconnect ENet can already have released a guest's channels
	# while the server itself is connected and the old seat is still listed.
	if host:
		var peer=link.get_peer(id)
		if not peer or not peer.is_active() or peer.get_state()!=ENetPacketPeer.STATE_CONNECTED: return
	link.set_target_peer(id)
	link.transfer_mode=MultiplayerPeer.TRANSFER_MODE_UNRELIABLE if fast else MultiplayerPeer.TRANSFER_MODE_RELIABLE
	link.put_packet(var_to_bytes(msg))

func broadcast(msg,fast=false):
	for id in roster:
		if id!=me: send(id,msg,fast)

func publish():
	broadcast(["room",roster,options])

func ready_up():
	if host:
		roster[me].ready=not roster[me].ready
		publish()
	else: send(1,["ready"])

func can_start():
	return host and phase=="room" and roster.size()>=2 and roster.values().all(func(p): return p.ready)

func launch():
	if not can_start(): return
	build_seed=randi_range(1,999999)
	broadcast(["load",build_seed])
	link.host.flush()
	phase="build"

func load_world():
	close_outfit()
	phase="loading"
	g.location=options[0]
	g.difficulty=options[1]
	g.time_of_day=options[2]
	g.sandbox_mode=false
	playing=true
	last_summary={}
	assists=0
	next_id=0
	world_seq=-1
	poses_seq=-1
	packet_seq=0
	spawn_index=0
	remaining=0
	sync_in=0.
	local_action=0
	action_time=0.
	local_fx=0
	selected=false
	g.start(build_seed)
	g.change("loading")
	g.spawn_list=[]
	station_list=g.yard.stations.duplicate()
	for index in station_list.size():
		var st=station_list[index]
		if shared_purchase(st): st.net_id=index
	var home=g.body.position
	for id in roster:
		var slot=roster[id].slot
		var point=home+Vector3([0.,-1.25,1.25,0.][slot],0,1.25 if slot==3 else 0.)
		var model=null
		if id==me:
			respawn_at=point
			g.body.position=point
			g.body.reset_physics_interpolation()
		else:
			model=Avatar.new()
			g.yard.add_child(model)
			model.build(slot,roster[id].nick,roster[id].outfit,g.high_detail)
			model.set_walk_surface(g.yard)
			model.position=point
		if host and id!=me: recovery.issue(self,id)
		actors[id]={"pos":point,"home":point,"yaw":0.,"pitch":0.,"vel":Vector3.ZERO,"flags":0,"hp":100.,"maxhp":100.,
			"loaded":false,"down":0.,"out":false,"help":0.,"hold":false,"model":model,"picked":false,
			"money":500,"gear":null,"flux":0.,"pop":0.,"cherry":0.,"volt":false,"volt_tier":0,"kills":0,"damage":0.,"revives":0,"last":clock,"pulse":0.,"action":Actions.new(),"fx":0}
	actors[me].loaded=true
	deadline=clock+65.
	if not host: send(1,["loaded"])
	sync_gear()

func begin_wave():
	phase="fight"
	if host: wave_size=clampi(roster.values().filter(func(p): return not p.offline).size(),1,MAX_PLAYERS)
	for id in actors:
		var a=actors[id]
		if a.down>0 or a.out: restore(id,true)
		a.picked=false
	g.next_wave()
	selected=false
	sync_gear()
	if host:
		remaining=g.spawn_list.size()
		broadcast(["wave",g.wave,remaining,wave_size])

func finish_wave():
	if host: broadcast(["draft",g.wave])
	phase="draft"
	draft_left=DRAFT
	selected=false
	g.finish_wave()

func picked():
	if phase!="draft" or selected: return
	selected=true
	actors[me].picked=true
	g.change("waiting")
	if not host: send(1,["picked",g.wave])

func process_net(dt):
	clock+=dt
	retire()
	if phase=="reconnect": recovery.retry(self)
	if not link: return
	# Keep delivering the final reliable packets. A peer can skip independently.
	if phase=="cutscene":
		if link.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED: link.poll()
		return
	link.poll()
	for i in mini(256,link.get_available_packet_count()):
		var id=link.get_packet_peer()
		var bytes=link.get_packet()
		if bytes.size()>16384 or bytes.is_empty(): continue
		var msg=bytes_to_var(bytes)
		if not msg is Array or msg.is_empty() or not msg[0] is String: continue
		if host: receive_client(id,msg)
		elif id==1: receive_host(msg)
		if not link or phase=="cutscene": return
	if not host and (quitting or link.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED):
		if phase in ["fight","draft","reconnect"] and not recovery.ticket.is_empty(): recovery.lost(self)
		else: close_party("Verbindung zum Host getrennt.")
		return
	if phase=="connecting" and clock>deadline:
		close_party("Keine Antwort. IP, Netzwerk und Firewall prüfen.")
		return
	if phase=="build":
		load_world()
		return
	if host:
		recovery.expire(self)
		for id in pending.keys():
			if clock>pending[id]:
				pending.erase(id)
				nonce.erase(id)
				link.disconnect_peer(id)
		if phase=="loading" and actors.values().all(func(p): return p.loaded): begin_wave()
		ping_in-=dt
		if ping_in<=0:
			ping_in=1.5
			for id in roster:
				if recovery.peers.has(id):
					var peer=link.get_peer(recovery.peers[id])
					if peer and peer.is_active(): roster[id].ping=roundi(peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))
			if phase=="room": publish()
	if phase=="loading" and clock>deadline:
		leave()
		return
	if not playing: return
	if phase=="draft":
		draft_left-=dt
		if draft_left<=0. and not selected: g.choice(0)
		if host and (actors.keys().all(func(id): return roster[id].offline or actors[id].picked) or draft_left<-.65): begin_wave()
	if phase!="fight": return
	for p in actors.values():
		p.flux=maxf(0,p.flux-dt)
		p.pop=maxf(0,p.pop-dt)
	tick_rescue(dt)
	if not playing: return
	sync_in-=dt
	if sync_in<=0:
		sync_in=.05
		packet_seq+=1
		var move=local_move()
		if host:
			var poses=[]
			for key in actors:
				var p=actors[key]
				poses.append([key,p.pos,p.yaw,p.pitch,p.flags,p.hp,p.maxhp,p.down,p.out,p.help,p.kills,roster[key].ping,p.action.sequence,p.fx,p.action.cursor,p.damage,p.revives])
			broadcast(["poses",g.wave,poses,g.spawn_list.size(),packet_seq],true)
			world_snapshot()
		else: send(1,["move",g.wave,move,packet_seq],true)
	tick_models(dt)

func receive_client(peer,m):
	var id=recovery.peers.find_key(peer)
	if id==null:
		if phase in ["fight","draft"]:
			recovery.accept(self,peer,m)
			return
		id=peer
		if phase=="room" and nonce.has(id) and m.size()==5 and m[0]=="auth" and m[1]==VERSION and m[2] is String and m[3] is PackedByteArray and Avatar.valid_outfit(m[4]):
			if digest(nonce[id])==m[3] and roster.size()<MAX_PLAYERS:
				nonce.erase(id)
				pending.erase(id)
				add_member(id,m[2],m[4])
			else:
				send_raw(id,["reject","Passwort falsch oder Lobby voll."])
				pending[id]=clock+1.
		return
	if phase=="room" and m[0]=="outfit":
		if m.size()==2 and Avatar.valid_outfit(m[1]) and not roster[id].ready:
			roster[id].outfit=m[1]
			publish()
		return
	if phase=="room" and m[0]=="ready":
		roster[id].ready=not roster[id].ready
		publish()
		return
	if phase=="room" and m[0]=="kit":
		if m.size()==3 and m[1] is int and m[2] is int:
			roster[id].weapon=clampi(m[1],0,R.NAMES.size()-1)
			roster[id].camo=clampi(m[2],0,Arsenal.CAMOS.size()-1)
			publish()
		return
	if not playing or not actors.has(id): return
	var p=actors[id]
	match m[0]:
		"loaded": p.loaded=true
		"quit":
			drop(id)
			publish()
			link.disconnect_peer(peer)
		"receipt":
			if m.size()==2 and m[1] is int: recovery.confirm(id,m[1])
		"gear":
			if m.size()==2: set_gear(id,m[1])
		"action":
			if m.size()==3 and m[1]==g.wave: receive_action(id,m[2])
		"picked":
			if phase=="draft" and m.size()==2 and m[1]==g.wave: p.picked=true
		"move":
			if phase=="fight" and m.size()==4 and m[1]==g.wave and m[3] is int and m[3]>p.get("seq",-1):
				p.seq=m[3]
				accept_move(p,m[2])
		"down":
			if phase=="fight" and m.size()==2 and m[1]==g.wave and alive(id): knock(id)
		"hit":
			if phase=="fight" and alive(id): receive_hit(id,m)
		"mannequin":
			if phase=="fight" and alive(id): receive_mannequin(id,m)
		"bunker_fuse":
			if g.town and phase=="fight" and alive(id) and m.size()==2 and m[1] is int:
				var idx=int(m[1])
				if idx>=0 and idx<g.yard.bunker.fuse_pickups.size():
					var fp=g.yard.bunker.fuse_pickups[idx]
					if actors[id].pos.distance_to(fp.p)<=4.5 and g.collect_bunker_fuse(idx):
						broadcast(["bunker_fuse",idx])
		"bunker_gen":
			if g.town and g.yard.bunker.active and phase=="fight" and alive(id):
				var gp=g.yard.bunker.ORIGIN+Vector3(44.75,0,10.45)
				if actors[id].pos.distance_to(gp)<=4.8 and g.activate_bunker_generator():
					broadcast(["bunker_gen",g.yard.bunker.fuses_installed,g.yard.bunker.high_voltage])
		"ping":
			if m.size()==4 and m[1]==g.wave: g.pings.resolve(g,id,m[2],m[3])
		"pulse":
			if phase=="fight" and alive(id) and p.gear and clock>=p.pulse:
				p.pulse=clock+(0.8 if g.is_high_voltage() else 4.8)
				g.pulse_at(p.pos,false,id)
		"buy":
			if m.size()==5 and m[1] is int and m[2] is int and m[3] is Array and m[4] is int:
				resolve_purchase(id,m[1],m[2],m[3],m[4])
		"exfil_vote","nuke_vote":
			# Earlier v15 clients sent only the action name.
			if phase=="fight" and (m.size()==1 or (m.size()==2 and m[1]==g.wave)):
				g.exfil.receive_vote(g,id,m[0]=="nuke_vote")

func receive_host(m):
	match m[0]:
		"challenge":
			if m[1]!=VERSION:
				close_party("Andere Spielversion. Bitte beide PCs aktualisieren.")
				return
			if phase=="reconnect": send(1,["resume",me,recovery.proof(recovery.ticket,m[2])])
			else: send(1,["auth",VERSION,nick,digest(m[2]),outfit])
		"ticket": recovery.ticket=m[1]
		"resumed":
			if phase=="reconnect": recovery.restore(self,m[1])
		"missed": recovery.deliver(self,m[1])
		"reject": close_party(m[1])
		"end":
			if playing: g.cleared=maxi(g.cleared,m[1])
			close_party("Host hat die Sitzung beendet.")
		"marker": g.pings.receive(g,m)
		"defeat": close_party("Die ganze Gruppe ist gefallen.")
		"room":
			for id in roster.keys():
				if not m[1].has(id): drop(id)
			roster=m[1]
			options=m[2]
			if not playing:
				phase="room"
				sync_lobby_world()
				if not kit_sent:
					kit_sent=true
					send_kit()
		"load":
			if phase=="room":
				build_seed=m[1]
				load_world()
		"wave":
			if not playing: return
			if phase=="draft" and not selected: g.choice(0)
			g.wave=m[1]-1
			wave_size=m[3]
			begin_wave()
			remaining=m[2]
		"draft":
			if phase=="fight" and m[1]==g.wave: finish_wave()
		"gear":
			if actors.has(m[1]) and m[1]!=me: set_gear(m[1],m[2])
		"action":
			if m[1]==g.wave and m[2]!=me: receive_action(m[2],m[3])
		"mannequin":
			if playing and m.size()==2 and m[1] is int: g.break_mannequin(m[1])
		"bunker_fuse":
			if playing and g.town and m.size()==2 and m[1] is int: g.collect_bunker_fuse(int(m[1]))
		"bunker_gen":
			if playing and g.town and m.size()==3 and m[1] is int and m[2] is bool:
				g.yard.bunker.apply_generator_state(g.yard.bunker.fuses_found_mask,int(m[1]),bool(m[2]))
				if bool(m[2]):
					g.yard.refresh_machines(g.perks,g.perk_tiers,true)
					g.audio.play_sfx("generator")
					g.hint("HOCHSPANNUNG AKTIV  ·  OVERCLOCK & PERKS II–III FREI",4.2)
				else:
					g.audio.play_sfx("fuse",1.12,0.95)
					g.hint("SICHERUNGEN EINGESETZT  ·  %d / 3"%int(m[1]),2.8)
				g.refresh_prices()
		"poses":
			if phase!="fight" or g.wave!=m[1] or m[4]<=poses_seq: return
			poses_seq=m[4]
			remaining=m[3]
			for v in m[2]:
				if not actors.has(v[0]): continue
				var p=actors[v[0]]
				roster[v[0]].ping=v[11]
				p.kills=v[10]
				p.damage=v[15]
				p.revives=v[16]
				p.help=v[9]
				if p.down>0 and v[7]>0: p.down=v[7]
				if v[0]==me: continue
				p.pos=v[1]
				p.yaw=v[2]
				p.pitch=v[3]
				read_pose(p,v[4],v[12],v[14])
				p.hp=v[5]
				p.maxhp=v[6]
				if v[13]>p.fx: g.pulse_at(p.pos,true)
				p.fx=maxi(p.fx,v[13])
		"world":
			if phase=="fight" and m[1]==g.wave and m[3]>world_seq:
				world_seq=m[3]
				read_world(m[2])
		"spawn":
			var z=Actor.zombie(g.yard,m[2],m[3],m[4],m[1])
			if m.size()==5:
				z.rising=g.yard.arrivals.RISE
				z.node.position.y-=1.98*z.scale
			z.net_id=m[1]
			z.dest=z.node.position
			z.angle=0.
			undead[z.net_id]=z
			g.enemies.append(z)
			if m.size()==5 and (z.boss or z.kind=="Läufer"): g.audio.play_sfx("roar",.82 if z.boss else 1.55)
		"warning":
			if m.size()>=2 and m[1] is int and m[1]>=0 and m[1]<g.yard.arrivals.hatches.size():
				var h=g.yard.arrivals.hatches[m[1]]
				if h.alarm==null: g.yard.arrivals.warn(h,g)
		"cancel":
			if m.size()>=2 and m[1] is int and m[1]>=0 and m[1]<g.yard.arrivals.hatches.size():
				var h=g.yard.arrivals.hatches[m[1]]
				if h.alarm!=null: g.yard.arrivals.close(h)
		"reward":
			if not undead.has(m[1]): return
			var z=undead[m[1]]
			z.last_head=m[5]
			z.impact_zone=m[8]
			z.impact_dir=m[9]
			g.enemies.erase(z)
			g.corpse(z)
			undead.erase(m[1])
			recovery.deliver(self,m)
		"damage":
			if phase=="fight" and m[1]==g.wave and alive(me): g.damage(m[2])
		"down": knock(m[1])
		"out": bleed_out(m[1])
		"revive": restore(m[1],false)
		"sale":
			if recovery.received(self,m): apply_purchase(m)
		"deny":
			purchase=-1
			g.audio.play_sfx("ui_deny")
		"effect":
			if m[4]==me and m[5]>0.: g.flux_wait=m[5]
			if undead.has(m[1]):
				var z=undead[m[1]]
				g.puff(z.node.position+Vector3.UP*z.scale,"!"+R.TINT[m[2]],9)
				if m[2]==2:
					for other in m[3]:
						if undead.has(other): g.Flux.arc(g.yard,g.Flux.chest(z),g.Flux.chest(undead[other]))
		"shock_fx":
			if m.size()==4 and m[1]!=me:
				g.shock_reload_at(m[2],float(m[3]),true,0)
		"pu_spawn":
			if m.size()==4:
				g.powerups.spawn_local(g,int(m[1]),int(m[2]),m[3])
		"pu_take":
			if m.size()==4:
				g.powerups.remove_by_id(int(m[1]))
				g.powerups.collect(g,int(m[2]),int(m[3]))
		"pu_expire":
			if m.size()==2:
				g.powerups.remove_by_id(int(m[1]))
		"pu_nuke_clear":
			if m.size()==2 and m[1] is Array:
				for nid in m[1]:
					if undead.has(nid):
						var z=undead[nid]
						g.enemies.erase(z)
						g.corpse(z)
						undead.erase(nid)
		"exfil_vote","nuke_vote":
			if phase=="fight" and m.size()==3:
				g.exfil.apply_vote_update(g,int(m[1]),int(m[2]),m[0]=="nuke_vote")
		"exfil_start":
			if phase=="fight" and m.size()==2: g.exfil.start_exfil(g,float(m[1]))
		"nuke_start":
			if phase=="fight" and m.size()==2: g.exfil.start_nuke_exfil(g,float(m[1]))
		"exfil_end","nuke_end":
			if phase=="fight" and m.size()==2:
				g.exfil.finish_exfil(g,bool(m[1]),m[0]=="nuke_end")
		"box_move":
			if m.size()==2 and g.yard and g.yard.mystery:
				var idx=int(m[1])
				g.yard.mystery.begin_relocate(idx,g.audio)
				if idx>=0 and idx<g.yard.mystery.spots.size():
					g.hint("MYSTERY BOX ZIEHT UM  ·  "+g.yard.mystery.spots[idx].label.to_upper(),3.2)
		"contract_set":
			if m.size()==5: g.contracts.start_contract(g,int(m[1]),int(m[4]),int(m[2]),float(m[3]))
		"contract_upd":
			if m.size()==2: g.contracts.progress=float(m[1])
		"contract_done":
			if m.size()==3: g.contracts.apply_result(g,bool(m[1]),int(m[2]))
		"signal":
			if undead.has(m[1]):
				undead[m[1]].blast=m[2]
				g.special_warning(undead[m[1]])

func weapon_flags():
	var flags=4*int(g.reload_time>0)+8*int(g.knife_time>0 or g.knife_out)+64*int(g.knife_time>0)
	flags|=g.gun().mag_set<<20
	if g.reload_time>0 or g.gun().group==0:
		# High bits carry the normalized reload pose without an extra message.
		flags|=roundi(g.reload_progress()*255.)<<8
		if g.reload_time>0: flags|=g.reload_count<<16
		if (g.reload_empty if g.reload_time>0 else (g.gun().ammo==0 or g.gun().needs_cycle)): flags|=128
	if g.gun().ammo>0: flags|=1<<22
	return flags

func local_move():
	var p=actors[me]
	var holding=g.state=="fight" and (g.controls.held("use") or Input.is_joy_button_pressed(0,JOY_BUTTON_A))
	var flags=int(g.slide_time>0)+2*int(g.dash_time>0)+16*int(holding)+32*int(g.zoom)+weapon_flags()
	p.pos=g.body.position
	p.yaw=g.body.rotation.y+g.weapon_motion.offset.y
	p.pitch=g.cam.rotation.x
	p.vel=g.body.velocity
	flags|=int(g.weapon_motion.run>.5)<<23
	flags|=roundi(g.weapon_motion.inspect_phase()*127.)<<24
	p.flags=flags
	p.hp=g.hp
	p.maxhp=g.max_hp
	p.hold=holding
	p.action.sequence=local_action
	p.action.cursor=action_time
	p.fx=local_fx
	p.money=g.money
	return [p.pos,p.yaw,p.pitch,flags,p.hp,p.maxhp,g.money,g.kills,local_action,local_fx,action_time]

func accept_move(p,v):
	if not v is Array or v.size()!=11 or not v[0] is Vector3 or not v[0].is_finite() or v[0].length()>300: return
	for i in range(1,11):
		if not (v[i] is float or v[i] is int) or not is_finite(v[i]): return
	if p.down<=0 and not p.out:
		var dt=clampf(clock-p.last,.016,2.)
		if p.pos.distance_to(v[0])<dt*35.+3.:
			p.vel=((v[0]-p.pos)/dt).limit_length(28.)
			p.pos=v[0]
			p.last=clock
		p.hp=clampf(v[4],0,500)
		p.maxhp=clampf(v[5],1,500)
	p.yaw=v[1]
	p.pitch=clampf(v[2],-1.42,1.42)
	read_pose(p,int(v[3]),int(v[8]),v[10])
	p.hold=bool(p.flags&16)
	p.money=clampi(v[6],0,1000000000)
	p.fx=maxi(p.fx,int(v[9]))

func read_pose(p,flags,seq,stamp):
	# A delayed movement packet must never restart an interrupted reload.
	p.flags=(flags&~Actions.WEAPON_BITS)|(p.flags&Actions.WEAPON_BITS)
	if p.down>0 or p.out or seq!=p.action.sequence: return
	p.flags=flags
	p.action.cursor=clampf(stamp,p.action.stamp,1e8)

func action(kind,arg=0):
	if not playing or phase!="fight" or not alive(me): return
	local_action+=1
	var tracks=Actions.reload_tracks(g) if kind=="reload" else []
	var event=[local_action,g.gun().id,action_time,kind,arg,tracks,weapon_flags()]
	if host: broadcast(["action",g.wave,me,event])
	else: send(1,["action",g.wave,event])

func receive_action(id,event):
	if phase!="fight" or not alive(id) or id==me: return
	var p=actors[id]
	if not p.gear or not p.action.accept(event,p.gear.weapon,clock): return
	p.flags=(p.flags&~Actions.WEAPON_BITS)|(event[6]&Actions.WEAPON_BITS)
	if host:
		var fraction=p.action.reload_fraction(p.gear)
		if fraction>0. and p.volt and clock>=p.cherry:
			p.cherry=clock+R.shock_cooldown(p.gear.career.perk(6))
			g.shock_reload_at(p.pos,fraction,false,id)
		for peer in actors:
			if peer!=me and peer!=id: send(peer,["action",g.wave,id,event])
	var gain=clampf(1.-g.body.position.distance_to(p.pos)/33.,0.,1.)*.37
	match p.action.kind:
		"shot":
			p.model.fire(p.action.detail==1)
			if gain>.01:
				var w=p.gear.weapon
				var pitch=[1.04,0.96,1.07,0.91,1.00][clampi(w.infusion,0,4)] if w.level>0 else 1.
				g.audio.play_sfx(g.weapon_sfx(w),pitch,gain*(.88 if w.mods.suppressed else 1.))
		"knife":
			if gain>.01: g.audio.play_sfx("knife",.86 if abs(p.action.detail)==2 else 1.08,gain)
		"equip","draw":
			if gain>.01: g.audio.play_sfx("draw",1.,gain)

func sync_gear():
	if not playing or not actors.has(me): return
	var w=g.gun()
	var data=[w.id,w.level,w.infusion,w.atts.duplicate(),g.levels.duplicate(),g.element,g.career.ranks.duplicate(),
		w.quality,w.camo,g.augments.counts.duplicate(),g.perk_tier(6),int(w.get("oc_level",0)),int(w.get("infusion2",-1))]
	if last_loadout==data: return
	last_loadout=data
	if host: broadcast(["gear",me,data])
	else: send(1,["gear",data])

func set_gear(id,data):
	if not data is Array or data.size()!=13 or not data[3] is Dictionary: return
	for i in [0,1,2,5,11,12]:
		if not data[i] is int: return
	if data[0]<0 or data[0]>=R.NAMES.size() or data[1]<0 or data[1]>R.FORGE_MAX or data[5]<0 or data[5]>4: return
	if data[2]<(-1 if data[1]==0 else 0) or data[2]>4: return
	if data[11]<0 or data[11]>R.FORGE_MAX-R.NORMAL_FORGE_MAX or data[12]<-1 or data[12]>4: return
	for i in [4,6]:
		if not data[i] is Array or data[i].size()!=(24 if i==4 else Career.COUNT): return
		for n in data[i]:
			if not n is int or n<0 or n>5: return
	if not data[7] is int or data[7]<0 or data[7]>=R.Augments.NAMES.size(): return
	if not data[8] is int or data[8]<0 or data[8]>=Arsenal.CAMOS.size() or not data[9] is Array: return
	if not data[10] is int or data[10]<0 or data[10]>3: return
	# On the host, only a confirmed machine purchase grants the perk tier.
	var vtier=int(actors[id].get("volt_tier",1 if actors[id].volt else 0)) if host else int(data[10])
	var has_volt=vtier>0
	var bonuses=R.Augments.new()
	bonuses.counts=data[9]
	if not bonuses.valid_for(data[4]): return
	var w=R.gun(data[0],data[3],data[7])
	w.camo=data[8]
	w.level=data[1]
	w.infusion=data[2]
	w.oc_level=data[11]
	w.infusion2=data[12]
	var career=Career.new()
	career.ranks=data[6]
	w.mods.dmg_mul*=career.damage_multiplier(w.group)
	var p=actors[id]
	if p.gear and p.gear.weapon.id!=w.id:
		p.action.clear()
		p.flags&=~Actions.WEAPON_BITS
	p.gear={"weapon":w,"levels":data[4],"element":data[5],"career":career,"augments":bonuses,"volt":has_volt,"volt_tier":vtier}
	p.model.equip(w)
	p.loadout=[w.id,w.level,w.infusion,w.atts,data[4],data[5],data[6],w.quality,w.camo,bonuses.counts,vtier,data[11],data[12]]
	if host: broadcast(["gear",id,p.loadout])

func tick_models(dt):
	for id in actors:
		if id==me: continue
		if roster[id].offline: actors[id].model.hide()
		else: actors[id].model.tick(actors[id],dt)
	if not host:
		for z in g.enemies:
			var n=z.node
			var speed=minf(8.,n.position.distance_to(z.dest)*15.)
			var pos=n.position.lerp(z.dest,1.-exp(-22.*dt))
			n.rotation.y=lerp_angle(n.rotation.y,z.angle,1.-exp(-18.*dt))
			Actor.animate(z,dt,speed)
			n.position=pos
	if actors[me].out: follow()

# Six floats per zombie keep 51 active enemies below a typical ENet MTU.
func world_snapshot(recipient=0):
	var data=PackedFloat32Array()
	for z in g.enemies:
		var n=z.node
		var bits=(clampi(roundi(1000.*z.hp/z.max),0,1000)<<8)+int(z.crawl)+2*int(z.arm)+4*int(z.wind>0)+8*int(z.rush>0)+16*int(z.rising>.85)+32*int(z.hurt>0)+64*int(z.fire>0 or z.ember>0)+128*int(z.rime>0)
		# Bits 18..21 fit exactly into a float32 alongside flags and HP.
		bits|=(z.get("impact_zone",1)<<18)|(z.get("missing",1)<<21)
		data.append_array(PackedFloat32Array([z.net_id,n.position.x,n.position.y,n.position.z,n.rotation.y,bits]))
	var msg=["world",g.wave,data,packet_seq]
	if recipient: send(recipient,msg)
	else: broadcast(msg,true)

func read_world(data):
	for i in range(0,data.size(),6):
		var id=int(data[i])
		if not undead.has(id): continue
		var z=undead[id]
		z.dest=Vector3(data[i+1],data[i+2],data[i+3])
		z.angle=data[i+4]
		var f=int(data[i+5])
		z.hp=maxf(.01,z.max*((f>>8)&1023)/1000.)
		z.impact_zone=(f>>18)&7
		z.missing=(f>>21)&1
		z.crawl=bool(f&1)
		z.arm=bool(f&2)
		z.wind=f&4
		if not (f&8) and z.rush>0 and is_instance_valid(z.get("warning")): z.warning.queue_free()
		z.rush=f&8
		z.rising=1. if f&16 else 0.
		z.hurt=.15 if f&32 else 0.
		if f&64: g.Flux._ensure_flames(z)
		var fire=z.body.get_node_or_null("Embers")
		if fire: fire.visible=bool(f&64)
		if f&128 and z.rime<=0: g.Flux.freeze(z,1,1.)
		elif (f&128)==0 and z.rime>0:
			z.rime=0.
			z.ice.visible=false

func spawned(z,point,scale_hp):
	next_id+=1
	z.net_id=next_id
	z.spawn_scale=scale_hp
	undead[next_id]=z
	broadcast(["spawn",next_id,z.kind,point,scale_hp])

func target(z):
	var best=0
	var score=INF
	var room=g.yard.room(z.node.position)
	for id in actors:
		if not alive(id): continue
		var a=actors[id]
		var d=z.node.position.distance_to(a.pos)
		if z.get("attacker",0)==id and clock-z.get("last_hit",0.)<2.: d*=.73
		if g.yard.room(a.pos)==room: d*=.82
		if z.get("focus",0)==id: d*=.85
		if d<score:
			score=d
			best=id
	if best and (not alive(z.get("focus",0)) or (z.wind<=0 and z.rush<=0)): z.focus=best
	return z.get("focus",me)

func hurt(id,amount):
	if id==me: g.damage(amount)
	elif alive(id):
		if host: g.contracts.on_damage(g)
		send(id,["damage",g.wave,amount])

func scale_wave(plan):
	var index=wave_size-1
	var queue=plan.queue
	var first=int(plan.boss!="")
	var base=queue.size()-first
	for i in range(base,roundi(base*COUNTS[index])): queue.append(queue[first+i%base])
	plan.scale*=HEALTH[index]

func boss_factor():
	var i=wave_size-1
	return BOSSES[i]/HEALTH[i]

# Weapons and hit detection respond locally. The host checks target, distance
# and line of sight, then computes damage with the normal solo combat rules.
func report_hit(z,zone,point,knife,weak,pellet):
	send(1,["hit",g.wave,z.net_id,zone,point,knife,g.knife_stab,weak,local_action,pellet])
	g.hit_time=.135
	g.hit_head=zone==0 or zone==Actor.CORE
	if zone!=Actor.CORE: g.impacts.blood(g,point,g.cam.global_position.direction_to(point))
	g.audio.play_sfx("headshot" if zone==0 else "hit",1.,.55)
	g.puff(point,"!ff9b59" if zone==0 else "8c2f26",4)

func receive_mannequin(id,m):
	if not g.town or m.size()!=6 or m[1]!=g.wave or not m[2] is int: return
	if not m[3] is Vector3 or not m[3].is_finite() or not m[4] is int or not m[5] is int: return
	var targets=g.yard.targets
	var p=actors[id]
	if not p.gear or not targets.intact(m[2]): return
	var origin=p.pos+Vector3.UP*(.88 if p.flags&1 else 1.63)
	if origin.distance_to(m[3])>76. or targets.center(m[2]).distance_to(m[3])>.32: return
	var end=m[3]+origin.direction_to(m[3])*.06
	var query=PhysicsRayQueryParameters3D.create(origin,end,1|targets.HEAD_LAYER)
	var hit=g.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.collider!=targets.heads[m[2]]: return
	# Consume the same pellet budget as a zombie hit, using disjoint target IDs.
	if p.action.take_hit(m[4],-1-m[2],false,false,m[5],p.gear,clock):
		g.break_mannequin(m[2])

func receive_hit(id,m):
	if m.size()!=10 or m[1]!=g.wave or not m[2] is int or not undead.has(m[2]): return
	if not m[8] is int or not m[9] is int: return
	if not m[3] is int or m[3]<0 or m[3]>Actor.CORE or not m[4] is Vector3 or not m[4].is_finite(): return
	if not m[5] is bool or not m[6] is bool or not m[7] is bool: return
	var z=undead[m[2]]
	var p=actors[id]
	var gear=p.gear
	if not gear or z.hp<=0 or z.rising>.85: return
	var origin=p.pos+Vector3.UP*(.88 if p.flags&1 else 1.63)
	var point=m[4]
	if m[3]==Actor.CORE and (m[5] or z.kind not in ["Zünder","Echogeber"] or point.distance_to(Actor.core_position(z))>.29*z.scale): return
	var dist=origin.distance_to(point)
	if dist>(4.5 if m[5] else 76.) or point.distance_to(z.node.position)>3.5*z.scale: return
	var ray=PhysicsRayQueryParameters3D.create(origin,point,1)
	if not g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): return
	if not p.action.take_hit(m[8],m[2],m[5],m[6],m[9],gear,clock): return
	var dir=origin.direction_to(point)
	var amount=R.damage(gear.weapon,gear.levels[0])
	if m[5]:
		amount=(165 if m[6] else 110)*(1.+gear.levels[7]*.40)*(.72 if p.action.contacts.size()>1 else 1.)
		if not z.boss:
			Actor.interrupt_attack(z)
			z.delay=maxf(z.delay,.28)
			z.push+=dir*2.6
	elif m[7] and gear.weapon.infusion==4: amount*=gear.career.power(4)
	g.apply_hit(z,m[3],amount,dist,dir,point,m[5],id)

func damage_done(id,before,after):
	if host and actors.has(id):
		actors[id].damage+=maxf(0.,before-maxf(0.,after))

func credit(z,id):
	z.attacker=id
	z.last_hit=clock
	if not z.has("contributors"): z.contributors={}
	z.contributors[id]=clock

func reward(z):
	if not undead.has(z.net_id): return
	var winner=z.get("attacker",me)
	if actors.has(winner): actors[winner].kills+=1
	var helpers=[]
	for id in z.get("contributors",{}):
		if id!=winner and clock-z.contributors[id]<12.: helpers.append(id)
	var event=["reward",z.net_id,winner,helpers,z.get("last_gun",-1),z.get("last_head",false),z.kind,z.boss,z.get("impact_zone",1),z.get("impact_dir",z.node.global_basis.z),z.get("last_melee",false)]
	recovery.record(event,helpers+[winner])
	broadcast(event)
	pay(event)
	undead.erase(z.net_id)

func pay(m):
	var mult=g.powerups.point_multiplier()
	if me==m[2]:
		g.kill_reward(m[4],m[5],m[6],m[7],m[10])
		if m[5]: g.money+=(25+g.levels[6]*20)*mult
	elif me in m[3]:
		assists+=1
		g.money+=40*mult

func shared_purchase(st):
	return st.kind in ["door","power","mystery"] or (st.kind=="perk" and st.id==6)

func buy(st):
	if purchase!=-1 or not st.has("net_id"): return
	purchase=st.net_id
	var owned=[]
	for w in g.weapons: owned.append(w.id)
	var offer=g.yard.mystery.offer if st.kind=="mystery" and g.yard.mystery.phase==g.yard.mystery.READY else -1
	if host: resolve_purchase(me,purchase,g.money,owned,offer)
	else: send(1,["buy",purchase,g.money,owned,offer])

func deny(id):
	if id==me:
		purchase=-1
		g.audio.play_sfx("ui_deny")
	else: send(id,["deny"])

func resolve_purchase(id,index,cash,owned,offer):
	if phase!="fight" or not alive(id) or index<0 or index>=station_list.size(): return deny(id)
	var st=station_list[index]
	if not st.has("net_id") or not st in g.yard.stations: return deny(id)
	var pos=g.body.position if id==me else actors[id].pos
	if pos.distance_to(st.p)>4.8 or (st.kind=="power" and g.yard.power): return deny(id)
	var price=st.price
	if st.kind=="perk":
		var cur_vt=int(actors[id].get("volt_tier",1 if actors[id].volt else 0))
		if not g.yard.power or st.id!=6: return deny(id)
		if cur_vt>=3 or (cur_vt>=1 and not g.is_high_voltage()): return deny(id)
		if cur_vt>=1: price=R.PERK_UPGRADE_PRICES[cur_vt]
	var sequence=[]
	if st.kind=="mystery":
		var box=st.box
		if offer>=0:
			if id!=box_owner or box.phase!=box.READY or box.offer!=offer: return deny(id)
			price=0
			box_owner=0
		else:
			if cash<price or owned.size()>3: return deny(id)
			var weapons=[]
			for n in owned:
				if not n is int: return deny(id)
				weapons.append({"id":n})
			if not box.start(weapons,g.yard.stations,g.controls.label("use"),g.wave): return deny(id)
			sequence=box.sequence.duplicate()
			box_owner=id
	if cash<price: return deny(id)
	if st.kind=="perk":
		var next_vt=int(actors[id].get("volt_tier",1 if actors[id].volt else 0))+1
		actors[id].volt=true
		actors[id].volt_tier=next_vt
		if actors[id].gear:
			actors[id].gear.volt=true
			actors[id].gear.volt_tier=next_vt
		if actors[id].has("loadout") and actors[id].loadout.size()>10:
			actors[id].loadout[10]=next_vt
	var msg=["sale",id,index,price,offer,sequence,st.box.quality if st.kind=="mystery" else 0]
	recovery.record(msg,[id])
	broadcast(msg)
	apply_purchase(msg)

func apply_purchase(m):
	var st=station_list[m[2]]
	if m[1]==me:
		purchase=-1
		g.money-=m[3]
		g.audio.play_purchase(st,m[3])
	elif st.kind=="door":
		g.audio.spatial_sfx(g.audio.door_cue(st),st.p)
	match st.kind:
		"door":
			g.yard.unlock(st)
			g.yard.repath(g.last_room)
			if g.interact==st: g.interact=null
		"perk":
			if m[1]==me: g.receive_perk(st)
		"power": g.activate_power(st)
		"mystery":
			if m[4]>=0:
				if m[1]==me: g.acquire_weapon(m[4],m[6])
				if st.box.phase!=st.box.IDLE: st.box.close()
				box_owner=0
			elif not host:
				box_owner=m[1]
				st.box.start([],g.yard.stations,g.controls.label("use"))
				st.box.sequence=m[5]
				st.box.offer=m[5].back()
				st.box.quality=m[6]
	g.refresh_prices()

func alive(id):
	return actors.has(id) and not roster[id].offline and actors[id].down<=0 and not actors[id].out

func knock(id):
	if not alive(id): return
	var p=actors[id]
	p.down=BLEED
	p.action.clear()
	p.flags&=~Actions.WEAPON_BITS
	p.hp=0.
	p.help=0.
	if id==me:
		g.reload_time=0.
		g.clear_dual_reload()
		g.knife_time=0.
		g.knife_out=false
		g.contact_time=0.
		g.blade_switch=0.
		g.hp=0.
		g.body.velocity=Vector3.ZERO
		g.view_model.visible=false
		g.weapon_motion.reset(g.cam)
		g.cam.position.y=.56
		g.cam.fov=75.
		g.interact=null
		g.aimlight.light_energy=0.
		g.zoom=false
	if host: broadcast(["down",id])
	elif id==me: send(1,["down",g.wave])

func bleed_out(id):
	var p=actors[id]
	p.out=true
	p.down=0.
	p.help=0.
	if host: broadcast(["out",id])

func restore(id,new_wave):
	if not actors.has(id): return
	var p=actors[id]
	p.down=0.
	p.out=false
	p.help=0.
	p.hp=p.maxhp*(1. if new_wave else .6)
	if new_wave: p.pos=p.home
	if id==me:
		spectate=0
		g.cam.position=Vector3.UP*1.63
		g.cam.rotation=Vector3.ZERO
		g.hp=g.max_hp*(1. if new_wave else .6)
		g.safe=3.
		g.hurt_time=0.
		g.view_model.visible=true
		g.slide_time=0.
		g.dash_time=0.
		g.body.velocity=Vector3.ZERO
		if new_wave:
			g.body.position=respawn_at
			g.body.reset_physics_interpolation()
			g.last_room=g.yard.room(respawn_at)
			g.yard.repath(g.last_room)
	if new_wave: p.last=clock-2.
	elif host: broadcast(["revive",id])

func rescue_target(id):
	if not alive(id): return 0
	var a=actors[id].pos+Vector3.UP*.8
	for other in actors:
		var b=actors[other]
		if roster[other].offline or b.down<=0 or a.distance_to(b.pos+Vector3.UP*.8)>2.35: continue
		var ray=PhysicsRayQueryParameters3D.create(a,b.pos+Vector3.UP*.55,1)
		if g.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): return other
	return 0

func tick_rescue(dt):
	if not host: return
	var any_alive=false
	var rescuing={}
	for id in actors:
		if alive(id):
			any_alive=true
			if actors[id].hold and (id==me or clock-actors[id].last<.4):
				var target_id=rescue_target(id)
				if target_id and not rescuing.has(target_id): rescuing[target_id]=id
	if not any_alive:
		broadcast(["defeat"])
		link.host.flush()
		close_party("Die ganze Gruppe ist gefallen.")
		return
	for id in actors:
		var p=actors[id]
		if p.down<=0: continue
		p.down-=dt
		p.help=p.help+dt if rescuing.has(id) else 0.
		if p.help>=REVIVE:
			actors[rescuing[id]].revives+=1
			restore(id,false)
		elif p.down<=0: bleed_out(id)

func follow():
	if not alive(spectate):
		for id in actors:
			if alive(id):
				spectate=id
				break
	if not alive(spectate): return
	var a=actors[spectate]
	var view=Basis(Vector3.UP,a.yaw)*Basis(Vector3.RIGHT,a.pitch)
	var head=a.pos+Vector3.UP*1.52
	var end=head+view.z*2.6+Vector3.UP*.53
	var hit=g.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(head,end,1))
	g.cam.global_position=hit.position.lerp(head,.12) if hit else end
	g.cam.global_basis=view

func cycle_view():
	var list=actors.keys().filter(func(id): return alive(id))
	if list.size()>0: spectate=list[(list.find(spectate)+1)%list.size()]
