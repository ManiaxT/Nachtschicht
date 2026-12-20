extends RefCounted

static func action(n,key):
	match key:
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

static func lobby(h,n,t):
	var g=n.g
	var room=n.phase=="room"
	h.rect(0,0,1280,720,Color("061016de"))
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
				h.txt(690,y+28,p.nick+("  (Du)" if id==n.me else ""),19,t.text)
				h.txt(690,y+47,"HOST" if id==1 else "%d ms"%p.ping,13,t.muted,h.mono)
				h.txt(1140,y+36,"BEREIT" if p.ready else "WARTET",16,t.accent2 if p.ready else t.muted,h.mono,1)
			if not occupied: h.txt(690,y+36,"Freier Platz",17,t.muted)
		h.txt(620,540,"Änderungen am Einsatz setzen die Bereitschaft zurück.",15,t.muted)
		h.btn(586,596,289,54,"Doch nicht bereit" if n.roster[n.me].ready else "Bereit","net/ready",not n.roster[n.me].ready)
		if n.can_start(): h.btn(889,596,306,54,"Partie starten","net/launch",true)
		else: h.txt(1042,629,"Warte auf das Team" if n.host else "Host startet die Partie",18,t.muted,h.font,.5)
	h.btn(82,596,235,54,"Lobby verlassen" if room else "Zurück","net/leave")
	if n.note!="": h.txt(82,688,n.note,18,t.danger)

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
		if n.alive(id): h.gauge(39,y+24,178,5,clampf(p.hp/p.maxhp,0.,1.),t.accent2,t)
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
