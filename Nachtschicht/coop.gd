extends Node

# Private LAN parties. ENet is polled here, independent of the scene tree's RPC
# interface. Only the host advances opponents, wave phases and shared objects.
const Actor=preload("res://actors.gd")
const R=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const Career=preload("res://career.gd")
const Avatar=preload("res://teammate.gd")
const Port=24567
const VERSION=2
const MAX_PLAYERS=4
const BLEED=30.
const REVIVE=3.
const DRAFT=20.
const COUNTS=[1.,1.75,2.4,3.1]
const HEALTH=[1.,1.1,1.2,1.3]
const BOSSES=[1.,1.8,2.5,3.3]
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
var local_fx=0
var spawn_index=0
var last_result=false
var assists=0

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
		field.add_theme_font_size_override("font_size",19)
		field.add_theme_color_override("font_color",Color("fff1d2"))
		for state in ["normal","focus"]:
			var skin=StyleBoxFlat.new()
			skin.bg_color=Color("0a1921")
			skin.border_color=Color("dcac5e" if state=="focus" else "416064")
			skin.set_border_width_all(1)
			skin.content_margin_left=12
			field.add_theme_stylebox_override(state,skin)
		g.hud.add_child(field)
		field.hide()
		input_fields.append(field)

func fields(active):
	for field in input_fields: field.visible=active

func lobby():
	phase="setup"
	note=""
	original=[g.location,g.difficulty,g.time_of_day,g.sandbox_mode]
	options=original.slice(0,3)
	fields(true)
	g.change("lobby")

func update_option(i):
	if phase=="room" and not host: return
	options[i]=(options[i]+1)%[3,3,4][i]
	if phase=="room":
		for p in roster.values(): p.ready=false
		publish()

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
	link.peer_connected.connect(on_join)
	link.peer_disconnected.connect(on_leave)
	var err=link.create_server(Port,MAX_PLAYERS-1) if host else link.create_client(address,Port)
	if err!=OK:
		link=null
		note="UDP-Port %d belegt oder nicht verfügbar."%Port if host else "Verbindung fehlgeschlagen."
		return
	me=link.get_unique_id()
	note=""
	fields(false)
	phase="room" if host else "connecting"
	deadline=clock+12.
	if host: add_member(me,nick)

func add_member(id,label):
	var slot=0
	for i in MAX_PLAYERS:
		if not roster.values().any(func(p): return p.slot==i):
			slot=i
			break
	var clean=label.strip_edges().replace("\n"," ").replace("\r"," ").left(15)
	if clean=="": clean=DEFAULT_NAMES[slot]
	roster[id]={"nick":clean,"slot":slot,"ready":false,"ping":0}
	publish()

func digest(challenge):
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256,("coop/"+password).to_utf8_buffer(),challenge)

func on_join(id):
	if not host: return
	if phase!="room" or roster.size()>=MAX_PLAYERS:
		link.disconnect_peer(id)
		return
	nonce[id]=Crypto.new().generate_random_bytes(24)
	pending[id]=clock+10.
	send(id,["challenge",VERSION,nonce[id]])

func on_leave(id):
	if not host:
		quitting=true
		return
	nonce.erase(id)
	pending.erase(id)
	if not roster.has(id): return
	drop(id)
	publish()

func drop(id):
	roster.erase(id)
	if actors.has(id):
		var a=actors[id]
		if a.model: a.model.queue_free()
		actors.erase(id)
	if box_owner==id: box_owner=0
	if spectate==id: spectate=0

func close_party(reason=""):
	var match_was_running=playing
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
		g.location=original[0]
		g.difficulty=original[1]
		g.time_of_day=original[2]
		g.sandbox_mode=original[3]
		original=[]
	if match_was_running:
		g.career.settle(g.cleared,g.kills)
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
	note=reason

func retire(force=false):
	if retired==null: return
	retired.poll()
	if force or clock>=retire_at:
		retired.close()
		retired=null

func leave():
	if host and link:
		broadcast(["end"])
		link.host.flush()
	close_party("Host hat die Partie beendet." if playing and host else "")

# Reliable control events and an independent unreliable stream for movement.
func send(id,msg,fast=false):
	if not link or id==me or link.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return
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
	link.refuse_new_connections=true
	build_seed=randi_range(1,999999)
	broadcast(["load",build_seed])
	link.host.flush()
	phase="build"

func load_world():
	phase="loading"
	g.location=options[0]
	g.difficulty=options[1]
	g.time_of_day=options[2]
	g.sandbox_mode=false
	playing=true
	assists=0
	next_id=0
	world_seq=-1
	poses_seq=-1
	packet_seq=0
	spawn_index=0
	remaining=0
	sync_in=0.
	local_action=0
	local_fx=0
	selected=false
	g.start(build_seed)
	g.change("loading")
	g.spawn_list=[]
	station_list=g.yard.stations.duplicate()
	for index in station_list.size():
		var st=station_list[index]
		if st.kind in ["door","power","mystery"]: st.net_id=index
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
			model.build(slot,roster[id].nick)
			model.position=point
		actors[id]={"pos":point,"yaw":0.,"pitch":0.,"vel":Vector3.ZERO,"flags":0,"hp":100.,"maxhp":100.,
			"loaded":false,"down":0.,"out":false,"help":0.,"hold":false,"model":model,"picked":false,
			"money":500,"gear":null,"flux":0.,"kills":0,"last":clock,"pulse":0.,"shot":0,"fx":0}
	actors[me].loaded=true
	deadline=clock+65.
	if not host: send(1,["loaded"])
	sync_gear()

func begin_wave():
	phase="fight"
	for id in actors:
		var a=actors[id]
		if a.down>0 or a.out: restore(id,true)
		a.picked=false
	g.next_wave()
	selected=false
	sync_gear()
	if host:
		remaining=g.spawn_list.size()
		broadcast(["wave",g.wave,remaining])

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
	if not link: return
	link.poll()
	if quitting or (not host and link.get_connection_status()==MultiplayerPeer.CONNECTION_DISCONNECTED):
		close_party("Verbindung zum Host getrennt.")
		return
	for i in mini(256,link.get_available_packet_count()):
		var id=link.get_packet_peer()
		var bytes=link.get_packet()
		if bytes.size()>16384 or bytes.is_empty(): continue
		var msg=bytes_to_var(bytes)
		if not msg is Array or msg.is_empty() or not msg[0] is String: continue
		if host: receive_client(id,msg)
		elif id==1: receive_host(msg)
		if not link: return
	if phase=="connecting" and clock>deadline:
		close_party("Keine Antwort. IP, Netzwerk und Firewall prüfen.")
		return
	if phase=="build":
		load_world()
		return
	if host:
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
				if id!=me:
					var peer=link.get_peer(id)
					if peer: roster[id].ping=roundi(peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))
			if phase=="room": publish()
	if phase=="loading" and clock>deadline:
		leave()
		return
	if not playing: return
	if phase=="draft":
		draft_left-=dt
		if draft_left<=0. and not selected: g.choice(0)
		if host and (actors.values().all(func(p): return p.picked) or draft_left<-.65): begin_wave()
	if phase!="fight": return
	for p in actors.values(): p.flux=maxf(0,p.flux-dt)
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
				poses.append([key,p.pos,p.yaw,p.pitch,p.flags,p.hp,p.maxhp,p.down,p.out,p.help,p.kills,roster[key].ping,p.shot,p.fx])
			broadcast(["poses",g.wave,poses,g.spawn_list.size(),packet_seq],true)
			world_snapshot()
		else: send(1,["move",g.wave,move,packet_seq],true)
	tick_models(dt)

func receive_client(id,m):
	if not roster.has(id):
		if phase=="room" and nonce.has(id) and m.size()==4 and m[0]=="auth" and m[1]==VERSION and m[2] is String and m[3] is PackedByteArray:
			if digest(nonce[id])==m[3] and roster.size()<MAX_PLAYERS:
				nonce.erase(id)
				pending.erase(id)
				add_member(id,m[2])
			else:
				send(id,["reject","Passwort falsch oder Lobby voll."])
				pending[id]=clock+1.
		return
	if phase=="room" and m[0]=="ready":
		roster[id].ready=not roster[id].ready
		publish()
		return
	if not playing or not actors.has(id): return
	var p=actors[id]
	match m[0]:
		"loaded": p.loaded=true
		"gear":
			if m.size()==2: set_gear(id,m[1])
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
		"pulse":
			if phase=="fight" and alive(id) and clock>=p.pulse:
				p.pulse=clock+4.8
				g.pulse_at(p.pos)
		"buy":
			if m.size()==5 and m[1] is int and m[2] is int and m[3] is Array and m[4] is int:
				resolve_purchase(id,m[1],m[2],m[3],m[4])

func receive_host(m):
	match m[0]:
		"challenge":
			if m[1]!=VERSION:
				close_party("Andere Spielversion. Bitte beide PCs aktualisieren.")
				return
			send(1,["auth",VERSION,nick,digest(m[2])])
		"reject": close_party(m[1])
		"end": close_party("Host hat die Sitzung beendet.")
		"defeat": close_party("Die ganze Gruppe ist gefallen.")
		"room":
			for id in roster.keys():
				if not m[1].has(id): drop(id)
			roster=m[1]
			options=m[2]
			if not playing: phase="room"
		"load":
			if phase=="room":
				build_seed=m[1]
				load_world()
		"wave":
			if not playing: return
			if phase=="draft" and not selected: g.choice(0)
			g.wave=m[1]-1
			begin_wave()
			remaining=m[2]
		"draft":
			if phase=="fight" and m[1]==g.wave: finish_wave()
		"gear":
			if actors.has(m[1]) and m[1]!=me: set_gear(m[1],m[2])
		"poses":
			if phase!="fight" or g.wave!=m[1] or m[4]<=poses_seq: return
			poses_seq=m[4]
			remaining=m[3]
			for v in m[2]:
				if not actors.has(v[0]): continue
				var p=actors[v[0]]
				roster[v[0]].ping=v[11]
				p.help=v[9]
				if p.down>0 and v[7]>0: p.down=v[7]
				if v[0]==me: continue
				p.pos=v[1]
				p.yaw=v[2]
				p.pitch=v[3]
				p.flags=v[4]
				p.hp=v[5]
				p.maxhp=v[6]
				p.kills=v[10]
				remote_actions(p,v[12],v[13])
		"world":
			if phase=="fight" and m[1]==g.wave and m[3]>world_seq:
				world_seq=m[3]
				read_world(m[2])
		"spawn":
			var z=Actor.zombie(g.yard,m[2],m[3],m[4],m[1])
			z.rising=g.yard.arrivals.RISE
			z.node.position.y-=1.98*z.scale
			z.net_id=m[1]
			z.dest=z.node.position
			z.angle=0.
			undead[z.net_id]=z
			g.enemies.append(z)
			if z.boss or z.kind=="Läufer": g.audio.play_sfx("roar",.82 if z.boss else 1.55)
		"warning":
			var h=g.yard.arrivals.hatches[m[1]]
			if h.alarm==null: g.yard.arrivals.warn(h,g)
		"cancel":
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
			pay(m)
		"damage":
			if phase=="fight" and m[1]==g.wave and alive(me): g.damage(m[2])
		"down": knock(m[1])
		"out": bleed_out(m[1])
		"revive": restore(m[1],false)
		"sale": apply_purchase(m)
		"deny":
			purchase=-1
			g.audio.play_sfx("ui_deny")
		"effect":
			if undead.has(m[1]):
				var z=undead[m[1]]
				g.puff(z.node.position+Vector3.UP*z.scale,"!"+R.TINT[m[2]],9)
				if m[2]==2:
					for other in m[3]:
						if undead.has(other): g.Flux.arc(g.yard,g.Flux.chest(z),g.Flux.chest(undead[other]))
		"signal":
			if undead.has(m[1]):
				undead[m[1]].blast=m[2]
				g.special_warning(undead[m[1]])

func local_move():
	var p=actors[me]
	var holding=g.state=="fight" and (g.controls.held("use") or Input.is_joy_button_pressed(0,JOY_BUTTON_A))
	var flags=int(g.slide_time>0)+2*int(g.dash_time>0)+4*int(g.reload_time>0)+8*int(g.knife_time>0 or g.knife_out)+16*int(holding)+32*int(g.zoom)+64*int(g.knife_time>0)
	p.pos=g.body.position
	p.yaw=g.body.rotation.y+g.weapon_motion.offset.y
	p.pitch=g.cam.rotation.x
	p.vel=g.body.velocity
	flags|=g.gun().mag_set<<20
	flags|=int(g.weapon_motion.run>.5)<<23
	flags|=roundi(g.weapon_motion.inspect_phase()*127.)<<24
	if g.reload_time>0 or g.gun().group==0:
		# High bits carry the normalized reload pose without an extra message.
		flags|=roundi(g.reload_progress()*255.)<<8
		if g.reload_time>0: flags|=g.reload_count<<16
		if (g.reload_empty if g.reload_time>0 else (g.gun().ammo==0 or g.gun().needs_cycle)): flags|=128
	if g.gun().ammo>0: flags|=1<<22
	p.flags=flags
	p.hp=g.hp
	p.maxhp=g.max_hp
	p.kills=g.kills
	p.hold=holding
	p.shot=local_action
	p.fx=local_fx
	p.money=g.money
	return [p.pos,p.yaw,p.pitch,flags,p.hp,p.maxhp,g.money,g.kills,local_action,local_fx]

func accept_move(p,v):
	if not v is Array or v.size()!=10 or not v[0] is Vector3 or not v[0].is_finite() or v[0].length()>300: return
	for i in range(1,10):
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
	p.flags=int(v[3])
	p.hold=bool(p.flags&16)
	p.money=clampi(v[6],0,1000000000)
	p.kills=clampi(v[7],0,10000000)
	remote_actions(p,int(v[8]),int(v[9]))

func remote_actions(p,shot,fx):
	if shot>p.shot and p.gear:
		p.model.fire()
		var gain=clampf(1.-g.body.position.distance_to(p.pos)/33.,0.,1.)*.37
		if gain>.01: g.audio.play_sfx(g.weapon_sfx(p.gear.weapon),1.,gain)
	if fx>p.fx and not host: g.pulse_at(p.pos,true)
	p.shot=maxi(p.shot,shot)
	p.fx=maxi(p.fx,fx)

func sync_gear():
	if not playing or not actors.has(me): return
	var w=g.gun()
	var data=[w.id,w.level,w.infusion,w.atts.duplicate(),g.levels.duplicate(),g.element,g.career.ranks.duplicate()]
	if last_loadout==data: return
	last_loadout=data
	if host: broadcast(["gear",me,data])
	else: send(1,["gear",data])

func set_gear(id,data):
	if not data is Array or data.size()!=7 or not data[3] is Dictionary: return
	for i in [0,1,2,5]:
		if not data[i] is int: return
	if data[0]<0 or data[0]>=R.NAMES.size() or data[1]<0 or data[1]>R.FORGE_MAX or data[5]<0 or data[5]>4: return
	if data[2]<(-1 if data[1]==0 else 0) or data[2]>4: return
	for i in [4,6]:
		if not data[i] is Array or data[i].size()!=(24 if i==4 else Career.COUNT): return
		for n in data[i]:
			if not n is int or n<0 or n>5: return
	var w=R.gun(data[0],data[3])
	w.level=data[1]
	w.infusion=data[2]
	var career=Career.new()
	career.ranks=data[6]
	w.mods.dmg_mul*=career.damage_multiplier(w.group)
	var p=actors[id]
	p.gear={"weapon":w,"levels":data[4],"element":data[5],"career":career}
	p.model.equip(w)
	if host: broadcast(["gear",id,[w.id,w.level,w.infusion,w.atts,data[4],data[5],data[6]]])

func tick_models(dt):
	for id in actors:
		if id!=me: actors[id].model.tick(actors[id],dt)
	if not host:
		for z in g.enemies:
			var n=z.node
			var speed=minf(8.,n.position.distance_to(z.dest)*15.)
			var pos=n.position.lerp(z.dest,1.-exp(-22.*dt))
			n.rotation.y=lerp_angle(n.rotation.y,z.angle,1.-exp(-18.*dt))
			Actor.animate(z,dt,speed)
			n.position=pos
	if actors[me].out: follow()

# Six floats per zombie keep 42 active enemies below a typical ENet MTU.
func world_snapshot():
	var data=PackedFloat32Array()
	for z in g.enemies:
		var n=z.node
		var bits=(clampi(roundi(1000.*z.hp/z.max),0,1000)<<8)+int(z.crawl)+2*int(z.arm)+4*int(z.wind>0)+8*int(z.rush>0)+16*int(z.rising>.85)+32*int(z.hurt>0)+64*int(z.fire>0 or z.ember>0)+128*int(z.rime>0)
		# Bits 18..21 fit exactly into a float32 alongside flags and HP.
		bits|=(z.get("impact_zone",1)<<18)|(z.get("missing",1)<<21)
		data.append_array(PackedFloat32Array([z.net_id,n.position.x,n.position.y,n.position.z,n.rotation.y,bits]))
	broadcast(["world",g.wave,data,packet_seq],true)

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
	elif alive(id): send(id,["damage",g.wave,amount])

func scale_wave(plan):
	var index=clampi(actors.size()-1,0,3)
	var queue=plan.queue
	var first=int(plan.boss!="")
	var base=queue.size()-first
	for i in range(base,roundi(base*COUNTS[index])): queue.append(queue[first+i%base])
	plan.scale*=HEALTH[index]

func boss_factor():
	var i=clampi(actors.size()-1,0,3)
	return BOSSES[i]/HEALTH[i]

# Weapons and hit detection respond locally. The host checks target, distance
# and line of sight, then computes damage with the normal solo combat rules.
func report_hit(z,zone,point,knife,weak):
	send(1,["hit",g.wave,z.net_id,zone,point,knife,g.knife_stab,weak])
	g.hit_time=.135
	g.hit_head=zone==0 or zone==Actor.CORE
	if zone!=Actor.CORE: g.impacts.blood(g,point,g.cam.global_position.direction_to(point))
	g.audio.play_sfx("headshot" if zone==0 else "hit",1.,.55)
	g.puff(point,"!ff9b59" if zone==0 else "8c2f26",4)

func receive_hit(id,m):
	if m.size()!=8 or m[1]!=g.wave or not m[2] is int or not undead.has(m[2]): return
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
	var dir=origin.direction_to(point)
	var amount=R.damage(gear.weapon,gear.levels[0])
	if m[5]:
		amount=(165 if m[6] else 110)*(1.+gear.levels[7]*.45)*(.72 if m[7] else 1.)
		if not z.boss:
			Actor.interrupt_attack(z)
			z.delay=maxf(z.delay,.28)
			z.push+=dir*2.6
	elif m[7] and gear.weapon.infusion==4: amount*=gear.career.power(4)
	g.apply_hit(z,m[3],amount,dist,dir,point,m[5],id)

func credit(z,id):
	z.attacker=id
	z.last_hit=clock
	if not z.has("contributors"): z.contributors={}
	z.contributors[id]=clock

func reward(z):
	if not undead.has(z.net_id): return
	var winner=z.get("attacker",me)
	var helpers=[]
	for id in z.get("contributors",{}):
		if id!=winner and clock-z.contributors[id]<12.: helpers.append(id)
	var event=["reward",z.net_id,winner,helpers,z.get("last_gun",-1),z.get("last_head",false),z.kind,z.boss,z.get("impact_zone",1),z.get("impact_dir",z.node.global_basis.z)]
	broadcast(event)
	pay(event)
	undead.erase(z.net_id)

func pay(m):
	if me==m[2]:
		g.kill_reward(m[4],m[5],m[6],m[7])
		if m[5]: g.money+=25+g.levels[6]*20
	elif me in m[3]:
		assists+=1
		g.money+=40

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
	var sequence=[]
	if st.kind=="mystery":
		var box=st.box
		if offer>=0:
			if id!=box_owner or box.phase!=box.READY or box.offer!=offer: return deny(id)
			price=0
			box_owner=0
		else:
			if cash<price or owned.size()>2: return deny(id)
			var weapons=[]
			for n in owned:
				if not n is int: return deny(id)
				weapons.append({"id":n})
			if not box.start(weapons,g.yard.stations,g.controls.label("use")): return deny(id)
			sequence=box.sequence.duplicate()
			box_owner=id
	if cash<price: return deny(id)
	var msg=["sale",id,index,price,offer,sequence]
	broadcast(msg)
	apply_purchase(msg)

func apply_purchase(m):
	var st=station_list[m[2]]
	if m[1]==me:
		purchase=-1
		g.money-=m[3]
		g.audio.play_sfx("power" if st.kind=="power" else "buy")
	match st.kind:
		"door":
			g.yard.unlock(st)
			g.yard.repath(g.last_room)
			if g.interact==st: g.interact=null
		"power": g.activate_power(st)
		"mystery":
			if m[4]>=0:
				if m[1]==me: g.acquire_weapon(m[4])
				if st.box.phase!=st.box.IDLE: st.box.close()
				box_owner=0
			elif not host:
				box_owner=m[1]
				st.box.start([],g.yard.stations,g.controls.label("use"))
				st.box.sequence=m[5]
				st.box.offer=m[5].back()
	g.refresh_prices()

func alive(id):
	return actors.has(id) and actors[id].down<=0 and not actors[id].out

func knock(id):
	if not alive(id): return
	var p=actors[id]
	p.down=BLEED
	p.hp=0.
	p.help=0.
	if id==me:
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
	p.hp=p.maxhp*.6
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
		if b.down<=0 or a.distance_to(b.pos+Vector3.UP*.8)>2.35: continue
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
			if actors[id].hold and (id==me or clock-actors[id].last<.4): rescuing[rescue_target(id)]=true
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
		if p.help>=REVIVE: restore(id,false)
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
