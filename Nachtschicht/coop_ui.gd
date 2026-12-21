extends RefCounted

static func action(n,key):
	if n.preview:
		if key in ["save","cancel"]: n.close_outfit(key=="save")
		else: n.preview.select_option(key)
		return
	match key:
		"outfit": n.edit_outfit()
		"party": n.lobby()
		"host": n.connect_party(true)
		"join": n.connect_party(false)
		"leave": n.leave()
		"ready": n.ready_up()
		"launch": n.launch()
		"map": n.update_option(0)
		"skill": n.update_option(1)
		"time": n.update_option(2)
		"ip":
			if n.ips.size()>1: n.ips.append(n.ips.pop_front())
		"copy":
			if n.ips.size()>0: DisplayServer.clipboard_set(n.ips[0])

static func wardrobe(h,n,t):
	var view=n.preview
	var look=view.look
	h.txt(82,77,"KOOP    /    MEIN PROFIL",17,t.accent,h.mono)
	h.txt(80,140,"MEIN OUTFIT",56,t.text,h.heading)
	h.styled_panel(82,167,542,400,t,false,t.border,12)
	for row in 2:
		var y=211+row*99
		h.txt(112,y,["HELM","KLEIDUNG"][row],16,t.accent2,h.mono)
		var labels=[n.Avatar.HELMETS,n.Avatar.SUITS][row]
		for i in labels.size():
			var b=Rect2(112+i*164,y+13,154,48)
			var active=look[row]==i
			var hover=b.has_point(h.get_local_mouse_position())
			h.draw_rect(b,t.accent if active else (t.bg_hi if hover else h.DARK))
			h.draw_rect(b,t.accent2 if hover else (t.accent if active else t.border_dim),false,1.4)
			h.txt(b.get_center().x,b.position.y+30,labels[i],18,h.DARK if active else t.text,h.font,.5)
			h.buttons.append([b,"net/pick/%d/%d"%[row,i]])
	h.txt(112,409,"AUSRÜSTUNGSFARBE",16,t.accent2,h.mono)
	h.txt(594,409,n.Avatar.GEAR[look.z],18,t.text,h.font,1)
	for i in n.Avatar.GEAR.size():
		var b=Rect2(112+i*98,425,90,44)
		var rim=t.accent if look.z==i else (t.accent2 if b.has_point(h.get_local_mouse_position()) else t.border_dim)
		h.draw_rect(b,rim,false,2.)
		h.draw_rect(b.grow(-5.),Color(n.Avatar.STRAPS[i]))
		h.rect(b.position.x+5,453,80,11,Color(n.Avatar.PANELS[i]))
		h.buttons.append([b,"net/pick/2/"+str(i)])
	h.txt(112,512,"Die Ärmel siehst du auch in der Ego-Perspektive.",16,t.text)
	h.txt(112,537,"Armbinde und Name behalten die Teamfarbe.",16,t.muted)
	h.btn(82,596,152,54,"Zurück","net/cancel")
	h.btn(246,596,163,54,"Standard","net/reset")
	h.btn(421,596,203,54,"Übernehmen","net/save",true)
	h.styled_panel(649,52,551,601,t,false,t.border,12)
	h.txt(680,91,"3D-VORSCHAU",16,t.accent,h.mono)
	h.txt(1169,91,"ZIEHEN   /   MAUSRAD",14,t.muted,h.mono,1)
	for i in range(1,10):
		h.rect(675,109+50*i,11 if i%2 else 20,1,t.border_dim)
		h.rect(1176-(11 if i%2 else 20),109+50*i,11 if i%2 else 20,1,t.border_dim)
	if view.zoom<.2:
		h.draw_set_transform(Vector2(930,603),0.,Vector2(1.,.165))
		h.draw_circle(Vector2.ZERO,119,Color("030a1088"))
		h.draw_arc(Vector2.ZERO,123,0.,TAU,92,t.border_dim,2.,true)
		h.draw_set_transform(Vector2.ZERO)
	h.draw_texture_rect(view.get_texture(),view.AREA,false)
	h.btn(662,661,246,42,"Umdrehen","net/rotate")
	h.btn(919,661,266,42,"Nahansicht" if view.zoom<.5 else "Ganzkörper","net/zoom")

static func lobby(h,n,t):
	var g=n.g
	var room=n.phase=="room"
	h.rect(0,0,1280,720,Color("061016de"))
	if n.preview:
		wardrobe(h,n,t)
		return
	h.txt(82,77,"NACHTSCHICHT    /    LAN   +   HAMACHI",17,t.accent,h.mono)
	h.txt(80,140,"EINSATZGRUPPE" if room else "KOOP SPIELEN",56,t.text,h.heading)
	h.txt(1194,129,"UDP   %d     /     2–4 SPIELER"%n.Port,16,t.accent2,h.mono,1)
	h.styled_panel(82,167,484,400,t,false,t.border,12)
	h.styled_panel(587,167,608,400,t,false,t.border,12)
	if not room:
		if n.phase=="connecting":
			h.txt(120,260,"VERBINDE …",31,t.accent,h.heading)
			h.txt(120,308,n.address,20,t.text,h.mono)
		else:
			for i in 3:
				h.txt(120,223+i*94,["DEIN NAME","HOST-IP   /   NUR ZUM BEITRETEN","LOBBY-PASSWORT"][i],15,t.accent2,h.mono)
			h.btn(120,494,194,48,"Erstellen","net/host",true)
			h.btn(326,494,200,48,"Beitreten","net/join")
		h.txt(620,218,"MIT FREUNDEN SPIELEN",28,t.text,h.heading)
		for j in 3:
			var y=268+j*75
			h.txt(620,y,"0%d"%(j+1),19,t.accent,h.mono)
			h.txt(666,y,["Im selben LAN oder Hamachi-Netz verbinden.","Eine Person erstellt die Lobby und teilt ihre IP.","Die anderen geben diese IP ein und treten bei."][j],18,t.text)
			h.txt(666,y+24,["Auf allen PCs dieselbe Spielversion verwenden.","Bei Hamachi die virtuelle IPv4-Adresse wählen.","Passwort nur eingeben, wenn eins vereinbart ist."][j],15,t.muted)
		h.txt(620,507,"Nur für private Gruppen. Der Host muss im Spiel bleiben.",16,t.accent2)
		h.txt(620,533,"Startwaffe und Element vorab im Hauptmenü wählen.",16,t.muted)
	else:
		h.txt(118,216,"EINSATZ   /   "+("HOST" if n.host else "GAST"),17,t.accent,h.mono)
		for i in 3:
			var value=[g.LOCATIONS[n.options[0]],["Leicht","Normal","Schwer"][n.options[1]],g.TOD_NAMES[n.options[2]]][i]
			var key=["KARTE","SCHWIERIGKEIT","TAGESZEIT"][i]
			if n.host: h.menu_row(117,238+i*68,410,58,key,value,"net/"+["map","skill","time"][i],t)
			else:
				h.txt(118,257+i*68,key,14,t.accent2,h.mono)
				h.txt(118,281+i*68,value,19,t.text)
		if n.host and not n.ips.is_empty():
			h.txt(118,471,"HOST-IP    /    KLICK ZUM WECHSELN",14,t.muted,h.mono)
			h.btn(117,487,245,46,n.ips[0],"net/ip")
			h.btn(372,487,155,46,"Kopieren","net/copy")
		else: h.txt(118,501,"Host   "+n.address,19,t.accent2,h.mono)
		h.txt(620,216,"TEAM    /    %d VON 4"%n.roster.size(),17,t.accent,h.mono)
		for j in 4:
			var y=238+j*69
			h.rect(620,y,541,60,Color("101e27"))
			h.txt(640,y+36,"0%d"%(j+1),18,t.accent,h.mono)
			var occupied=false
			for id in n.roster:
				var p=n.roster[id]
				if p.slot!=j: continue
				occupied=true
				h.rect(620,y,4,60,Color(n.Avatar.COLORS[j]))
				h.rect(1001,y+18,24,24,Color(n.Avatar.STRAPS[p.outfit.z]))
				h.rect(1001,y+34,24,8,Color(n.Avatar.PANELS[p.outfit.z]))
				h.txt(690,y+28,p.nick+("  (Du)" if id==n.me else ""),19,t.text)
				h.txt(690,y+47,"HOST" if id==1 else "%d ms"%p.ping,13,t.muted,h.mono)
				h.txt(1140,y+36,"BEREIT" if p.ready else "WARTET",16,t.accent2 if p.ready else t.muted,h.mono,1)
			if not occupied: h.txt(690,y+36,"Freier Platz",17,t.muted)
		h.txt(620,540,"Änderungen am Einsatz setzen die Bereitschaft zurück.",15,t.muted)
		h.btn(586,596,289,54,"Doch nicht bereit" if n.roster[n.me].ready else "Bereit","net/ready",not n.roster[n.me].ready)
		if n.can_start(): h.btn(889,596,306,54,"Partie starten","net/launch",true)
		else: h.txt(1042,629,"Warte auf das Team" if n.host else "Host startet die Partie",18,t.muted,h.font,.5)
	h.btn(82,596,235,54,"Lobby verlassen" if room else "Zurück","net/leave")
	if n.phase=="setup" or (room and not n.roster[n.me].ready):
		h.btn(331,596,235,54,"Mein Outfit","net/outfit")
	if n.note!="": h.txt(82,688,n.note,18,t.danger)

static func scoreboard(h,n,t):
	var height=169+64*n.roster.size()
	var top=360-height*.5
	h.rect(0,0,1280,720,Color("02071375"))
	h.styled_panel(164,top,952,height,t,false,t.border,12)
	h.txt(197,top+53,"EINSATZGRUPPE",35,t.text,h.heading)
	h.txt(1080,top+47,"RUNDE %02d   /   %s"%[n.g.wave,n.g.LOCATIONS[n.g.location].to_upper()],17,t.accent,h.mono,1)
	h.txt(198,top+92,"SPIELER",14,t.muted,h.mono)
	var columns=[575,721,899,1081]
	for i in 4:
		h.txt(columns[i],top+92,["ABSCHÜSSE","SCHADEN","RETTUNGEN","VERBINDUNG"][i],14,t.muted,h.mono,1)
	var y=top+105
	for slot in 4:
		for id in n.roster:
			var who=n.roster[id]
			if who.slot!=slot: continue
			var p=n.actors[id]
			var color=Color(n.Avatar.COLORS[slot])
			h.rect(194,y,892,57,t.bg_hi if id==n.me else Color("101e27"))
			h.rect(194,y,4,57,color)
			var nick=who.nick+("  (Du)" if id==n.me else "")
			h.txt(212,y+24,nick,h.fit_size(nick,219,19,12,h.font),color,h.font)
			var status="Getrennt" if who.offline else ("Zuschauer" if p.out else ("Am Boden" if p.down>0 else "Im Einsatz"))
			h.txt(212,y+44,status,14,t.muted if n.alive(id) else t.danger,h.mono)
			for i in 3: h.txt(columns[i],y+36,str([p.kills,roundi(p.damage),p.revives][i]),20,t.text,h.mono,1)
			var quality=t.accent2 if who.ping<90 else (t.accent if who.ping<180 else t.danger)
			var latency="Offline" if who.offline else ("Host" if id==1 else "%d ms"%who.ping)
			h.txt(columns[3]-8,y+36,latency,17,t.muted if who.offline else quality,h.mono,1)
			y+=64
	h.txt(198,y+29,"VERBINDUNG ZUM HOST",13,t.muted,h.mono)
	h.txt(1080,y+29,n.g.controls.label("team").to_upper()+" LOSLASSEN   /   ZURÜCK",14,t.accent,h.mono,1)

static func overlay(h,n,t):
	var g=n.g
	var a=n.actors[n.me]
	var row=0
	for id in n.actors:
		if id==n.me: continue
		var p=n.actors[id]
		var y=103+row*41
		var who=n.roster[id]
		h.rect(28,y,199,37,Color("07141eda"))
		h.rect(28,y,3,37,Color(n.Avatar.COLORS[who.slot]))
		h.txt(39,y+16,who.nick,14,t.text,h.mono)
		h.txt(218,y+16,"%d K"%p.kills,13,t.muted,h.mono,1)
		if who.offline: h.txt(39,y+32,"Getrennt",13,t.muted,h.mono)
		elif n.alive(id): h.gauge(39,y+24,178,5,clampf(p.hp/p.maxhp,0.,1.),t.accent2,t)
		else: h.txt(39,y+32,"Zuschauer" if p.out else "Hilfe   %d s"%ceili(p.down),13,t.danger,h.mono)
		row+=1
	if not n.host:
		h.txt(29,117+row*41,"%d ms"%n.roster[n.me].ping,13,t.text,h.mono)
	var msg=""
	var amount=0.
	if a.out:
		var mate=n.roster[n.spectate].nick if n.roster.has(n.spectate) else "Team"
		msg="Zuschauen   /   "+mate+"   ·   Leertaste wechseln   ·   Rückkehr nächste Welle"
	elif a.down>0:
		msg="Am Boden   ·   Noch %d s"%ceili(a.down)
		amount=a.help/n.REVIVE
	else:
		var target=n.rescue_target(n.me)
		if target!=0:
			msg="[%s] halten    /    %s wiederbeleben"%[g.controls.label("use"),n.roster[target].nick]
			amount=n.actors[target].help/n.REVIVE
		elif g.interact!=null and g.interact.kind=="mystery" and n.box_owner!=0 and n.box_owner!=n.me and n.roster.has(n.box_owner) and g.yard.mystery.phase!=g.yard.mystery.IDLE:
			msg="Reserviert für "+n.roster[n.box_owner].nick
	if msg!="":
		h.styled_panel(302,516,676,58,t,false,t.accent,7.)
		h.txt(640,549,msg,h.fit_size(msg,644,19,12,h.font),t.text,h.font,.5)
		if amount>0: h.gauge(329,558,622,5,amount,t.accent,t)
