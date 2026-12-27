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
	var g=n.g
	var view=n.preview
	var look=view.look
	var mouse=h.mouse_pos()
	var left_edge=-h.ui_offset.x
	var right_edge=1280.0+h.ui_offset.x
	var mx=56.0
	var rx_end=1224.0
	h.fill_screen(Color(0.006,0.011,0.018,0.92))
	# Top-left header matching Main Menu & Waffen-Editor visual language.
	h._draw_sector_badge(mx+20.0,46.0,t)
	h._tracked_txt(mx+52.0,51.0,"HAUPTMENÜ  /  OPERATOR-AUSRÜSTUNG" if n.outfit_from=="menu" else "KOOP  /  OPERATOR-AUSRÜSTUNG",12,Color("c0d0dc"),h.mono,2.4)
	h.ink(mx-2.0,122.0,"MEIN OUTFIT",64,Color("f4f1ea"),h.heading)
	h.rect(mx,132.0,152.0,3.2,t.accent)
	# Left frameless customization stack (matching Waffen-Editor square card style).
	var lw=548.0
	h.rect(mx,154.0,lw,1.0,Color(1,1,1,0.22))
	for row in 2:
		var y=178.0+row*104.0
		h._tracked_txt(mx,y,["HELM","KLEIDUNG"][row],12,Color("c8d6e0"),h.mono,2.4)
		var labels=[n.Avatar.HELMETS,n.Avatar.SUITS][row]
		var gap=12.0
		var cw=(lw-gap*2.0)/3.0
		for i in labels.size():
			var b=Rect2(mx+i*(cw+gap),y+14.0,cw,54.0)
			var active=look[row]==i
			var hover=b.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
			h.rect(b.position.x,b.position.y,b.size.x,b.size.y,Color(0.042,0.068,0.096,0.92 if (active or hover) else 0.72))
			h.draw_rect(b,t.accent if active else (Color(1,1,1,0.58) if hover else Color(1,1,1,0.20)),false,2.3 if active else 1.2)
			if active:
				h.rect(b.position.x,b.position.y,3.5,b.size.y,t.accent)
				h.draw_polyline(PackedVector2Array([Vector2(b.end.x-18,b.position.y+12),Vector2(b.end.x-13,b.position.y+17),Vector2(b.end.x-7,b.position.y+9)]),t.accent,2.2,true)
			h.txt(b.get_center().x,b.position.y+34.0,labels[i],h.fit_size(labels[i],cw-22.0,16,12,h.font),t.accent if active else Color("edf2f6"),h.font,0.5)
			h.buttons.append([b,"net/pick/%d/%d"%[row,i]])
	# Gear color swatches.
	var gy=386.0
	h._tracked_txt(mx,gy,"AUSRÜSTUNGSFARBE",12,Color("c8d6e0"),h.mono,2.4)
	h._tracked_txt(mx+lw,gy,n.Avatar.GEAR[look.z].to_upper(),12,t.accent,h.mono,1.8,1.0)
	var ggap=10.0
	var gw=(lw-ggap*4.0)/5.0
	for i in n.Avatar.GEAR.size():
		var b=Rect2(mx+i*(gw+ggap),gy+14.0,gw,52.0)
		var active=look.z==i
		var hover=b.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
		h.rect(b.position.x,b.position.y,b.size.x,b.size.y,Color(0.04,0.065,0.09,0.86))
		h.draw_rect(b,t.accent if active else (Color(1,1,1,0.55) if hover else Color(1,1,1,0.22)),false,2.4 if active else 1.2)
		h.draw_rect(Rect2(b.position.x+6.0,b.position.y+6.0,b.size.x-12.0,26.0),Color(n.Avatar.STRAPS[i]))
		h.draw_rect(Rect2(b.position.x+6.0,b.position.y+34.0,b.size.x-12.0,12.0),Color(n.Avatar.PANELS[i]))
		if active:
			h.draw_polyline(PackedVector2Array([Vector2(b.end.x-17,b.position.y+12),Vector2(b.end.x-12,b.position.y+17),Vector2(b.end.x-6,b.position.y+9)]),t.accent,2.2,true)
		h.buttons.append([b,"net/pick/2/"+str(i)])
	h.rect(mx,476.0,lw,1.0,Color(1,1,1,0.16))
	h.txt(mx,504.0,"·  Die Ärmel siehst du auch in der Ego-Perspektive.",14,Color("dce6ee"),h.font)
	h.txt(mx,528.0,"·  Armbinde und Name behalten im Koop die Teamfarbe.",14,Color("8ea0ae"),h.font)
	# Bottom-left primary + secondary action buttons (extra gap so hover expansion stays crisp).
	h._menu_primary_cta(mx,574.0,224.0,46.0,"ÜBERNEHMEN","net/save",t)
	h._summary_sec_btn(mx+248.0,574.0,148.0,46.0,"STANDARD","net/reset",t)
	h._summary_sec_btn(mx+408.0,574.0,140.0,46.0,"ZURÜCK","net/cancel",t)
	# Right 3D Operator Stage with crisp blueprint corner brackets (keeps view.AREA exact for mouse drag & zoom).
	h.rect(628.0,44.0,1.0,596.0,Color(1,1,1,0.18))
	var sx=656.0
	var sy=52.0
	var sw=554.0
	var sh=584.0
	h._tracked_txt(sx,68.0,"3D-VORSCHAU",12,t.accent,h.mono,2.4)
	h._tracked_txt(sx+sw,68.0,"ZIEHEN   ·   MAUSRAD",11,Color("8ea0ae"),h.mono,1.8,1.0)
	var bkl=18.0
	var bkc=Color(1,1,1,0.28)
	var py0=86.0
	var py1=636.0
	h.draw_polyline(PackedVector2Array([Vector2(sx,py0+bkl),Vector2(sx,py0),Vector2(sx+bkl,py0)]),bkc,1.3)
	h.draw_polyline(PackedVector2Array([Vector2(sx+sw-bkl,py0),Vector2(sx+sw,py0),Vector2(sx+sw,py0+bkl)]),bkc,1.3)
	h.draw_polyline(PackedVector2Array([Vector2(sx,py1-bkl),Vector2(sx,py1),Vector2(sx+bkl,py1)]),bkc,1.3)
	h.draw_polyline(PackedVector2Array([Vector2(sx+sw-bkl,py1),Vector2(sx+sw,py1),Vector2(sx+sw,py1-bkl)]),bkc,1.3)
	for i in range(1,9):
		h.rect(sx+8.0,py0+i*58.0,8.0 if i%2 else 14.0,1.0,Color(1,1,1,0.14))
		h.rect(sx+sw-(16.0 if i%2 else 22.0),py0+i*58.0,8.0 if i%2 else 14.0,1.0,Color(1,1,1,0.14))
	if view.zoom<.2:
		h.draw_set_transform(h.ui_offset+Vector2(930.0,602.0),0.,Vector2(1.,.165))
		h.draw_circle(Vector2.ZERO,116.0,Color(0.01,0.02,0.03,0.65))
		h.draw_arc(Vector2.ZERO,120.0,0.,TAU,92,Color(t.accent.r,t.accent.g,t.accent.b,0.45),2.,true)
		h.draw_set_transform(h.ui_offset)
	h.draw_texture_rect(view.get_texture(),view.AREA,false)
	h._summary_sec_btn(sx,648.0,268.0,36.0,"UMDREHEN","net/rotate",t)
	h._summary_sec_btn(sx+sw-268.0,648.0,268.0,36.0,"NAHANSICHT" if view.zoom<.5 else "GANZKÖRPER","net/zoom",t)
	# Sleek bottom footer matching Waffen-Editor.
	h.rect(mx,654.0,lw,1.0,Color(1,1,1,0.20))
	h.txt(mx,680.0,"↑ ↓ / Tab  Wählen   ·   ← →  Drehen   ·   Enter  Bestätigen   ·   Esc  Zurück",12,Color("8ea0ae"),h.mono)

static func _draw_side_fade(h,width=640.0):
	var left_edge=-h.ui_offset.x
	var steps=int(width/8.0)
	for i in steps:
		var a=.90*(1.0-smoothstep(steps*.36,float(steps-1),float(i)))
		h.rect(left_edge+i*8.0,-h.ui_offset.y,8.0,h.vp_size.y,Color(.006,.011,.018,a))

static func _draw_squad_plates(h,n,t):
	var g=n.g
	var cards=[]
	var w=174.0
	var bh=72.0
	var gap=14.0
	var left_lim=maxf(-h.ui_offset.x+476.0,476.0)
	var right_lim=1280.0+h.ui_offset.x-42.0
	for slot in 4:
		var member_id=0
		for id in n.roster:
			if n.roster[id].slot==slot:
				member_id=id
				break
		if member_id==0: continue
		var head=g.stage.slot_screen_pos(g,member_id,1.95)
		if head.x<-100.0:
			head=Vector2(left_lim+w*0.5+slot*(w+gap),228.0)
		cards.append({"id":member_id,"slot":slot,"head":head,"x":clampf(head.x-w*0.5,left_lim,right_lim-w)})
	cards.sort_custom(func(a,b): return a.head.x<b.head.x)
	# Spread horizontally so floating cards never overlap each other or cover any operator's face.
	for i in range(1,cards.size()):
		cards[i].x=maxf(cards[i].x,cards[i-1].x+w+gap)
	if not cards.is_empty() and cards[-1].x+w>right_lim:
		var shift=cards[-1].x+w-right_lim
		cards[-1].x-=shift
		for i in range(cards.size()-2,-1,-1):
			cards[i].x=minf(cards[i].x,cards[i+1].x-w-gap)
		if cards[0].x<left_lim:
			var push=left_lim-cards[0].x
			for c in cards: c.x+=push
	for c in cards:
		var member_id=c.id
		var slot=c.slot
		var p=n.roster[member_id]
		var col=Color(n.Avatar.COLORS[slot])
		var ready=bool(p.ready)
		var x=c.x
		var y=104.0+(14.0 if (slot%2)==1 else 0.0)
		var anchor_x=clampf(c.head.x,x+16.0,x+w-16.0)
		var target_y=clampf(c.head.y-6.0,y+bh+14.0,320.0)
		var accent_c=Color("52e596") if ready else col
		h.draw_line(Vector2(anchor_x,y+bh),Vector2(c.head.x,target_y),Color(accent_c.r,accent_c.g,accent_c.b,0.72),1.5,true)
		h.draw_circle(Vector2(c.head.x,target_y),3.4,accent_c)
		h.rect(x,y,w,bh,Color(0.018,0.030,0.046,0.90))
		h.draw_rect(Rect2(x,y,w,bh),Color(accent_c.r,accent_c.g,accent_c.b,0.60 if ready else 0.32),false,1.2)
		h.rect(x,y,3.5,bh,col)
		var nick=p.nick+(" (Du)" if member_id==n.me else "")
		h.txt(x+12,y+20,nick,h.fit_size(nick,w-22,15,11,h.font),Color("f4f1ea"),h.font)
		var wid=clampi(int(p.get("weapon",0)),0,g.R.NAMES.size()-1)
		var wname=g.R.NAMES[wid]
		h.txt(x+12,y+38,wname,h.fit_size(wname,w-72,11,9,h.mono),Color("9fb2c0"),h.mono)
		var ping_txt="HOST" if member_id==1 else "%d ms"%p.ping
		var pcol=t.accent if member_id==1 else (Color("7ce8c8") if p.ping<90 else (t.accent if p.ping<180 else t.danger))
		h.txt(x+w-10,y+38,ping_txt,11,pcol,h.mono,1)
		var pill_bg=Color("52e596") if ready else Color(1,1,1,0.08)
		h.rect(x+10,y+47,w-20,18,pill_bg)
		h.txt(x+w*0.5,y+60,"BEREIT" if ready else "WARTET",11,h.DARK if ready else Color("8ea0ae"),h.mono,.5)

static func _lobby_opt_row(h,x,y,w,h_row,key,value,act,is_host,t):
	var b=Rect2(x,y,w,h_row)
	var focus=(b.has_point(h.mouse_pos()) if h.game.pad_index<0 else h.buttons.size()==h.game.pad_index) if is_host else false
	var ht=h.hover_t("lopt:"+str(act),focus) if is_host else 0.0
	h.rect(x,y,w,h_row,Color(0.036,0.058,0.084,0.86).lerp(Color(0.075,0.118,0.160,0.95),ht))
	h.draw_rect(b,Color(1,1,1,0.18).lerp(t.accent,ht),false,1.2)
	h.rect(x,y,3.5,h_row,t.accent if (is_host and ht>0.1) else t.accent2)
	h._tracked_txt(x+14.0,y+17.0,key,10,Color("9fb2c0"),h.mono,2.0)
	h.txt(x+14.0,y+40.0,value,h.fit_size(value,w-54.0,19,13,h.heading),Color("f4f1ea").lerp(t.accent,ht*0.5),h.heading)
	if is_host:
		var acol=t.accent if focus else Color(1,1,1,0.55)
		var ay=y+h_row*0.5
		h.draw_polyline(PackedVector2Array([Vector2(x+w-20.0,ay-5.0),Vector2(x+w-14.0,ay),Vector2(x+w-20.0,ay+5.0)]),acol,1.8,true)
		h.buttons.append([b,act])

static func lobby(h,n,t):
	var g=n.g
	var room=n.phase=="room"
	if n.preview:
		wardrobe(h,n,t)
		return
	var left_edge=-h.ui_offset.x
	var right_edge=1280.0+h.ui_offset.x
	var mx=left_edge+46.0
	var rx_end=right_edge-46.0
	if room:
		_draw_side_fade(h,580.0)
	else:
		_draw_side_fade(h,740.0)
	# Top-left header matching Main Menu & Waffen-Editor visual identity.
	h._draw_sector_badge(mx+20.0,46.0,t)
	h._tracked_txt(mx+52.0,51.0,"NACHTSCHICHT  /  LAN  +  HAMACHI",12,Color("c0d0dc"),h.mono,2.6)
	h.ink(mx-2.0,122.0,"EINSATZGRUPPE" if room else "KOOP SPIELEN",62,Color("f4f1ea"),h.heading)
	h.rect(mx,132.0,158.0,3.2,t.accent)
	if not room:
		# Top-right sleek network status pill.
		var pil_w=352.0
		var pil_x=rx_end-pil_w
		h.rect(pil_x,36.0,pil_w,38.0,Color(0.016,0.028,0.044,0.84))
		h.draw_rect(Rect2(pil_x,36.0,pil_w,38.0),Color(1,1,1,0.20),false,1.0)
		h.rect(pil_x,36.0,3.0,38.0,t.accent2)
		h.txt(pil_x+16.0,60.0,"UDP %d"%n.Port,13,t.accent2,h.mono)
		h.txt(pil_x+pil_w-14.0,60.0,"2–4 SPIELER  ·  PRIVATES NETZ",11,Color("9fb2c0"),h.mono,1)
		# Left open connection frame (input fields live at mx+16, y=218+82*i).
		var fw=456.0
		h.rect(mx,156.0,fw,396.0,Color(0.012,0.022,0.036,0.72))
		h.rect(mx,156.0,fw,1.2,Color(1,1,1,0.24))
		h.rect(mx,156.0,3.0,396.0,t.accent)
		if n.phase=="connecting":
			h.ink(mx+22.0,248.0,"VERBINDE …",34,t.accent,h.heading)
			h.txt(mx+22.0,290.0,n.address,19,Color("f4f1ea"),h.mono)
			h.txt(mx+22.0,328.0,"Warte auf Antwort vom Host (UDP %d) …"%n.Port,14,Color("9fb2c0"),h.font)
		else:
			for i in 3:
				h._tracked_txt(mx+16.0,206.0+i*82.0,["DEIN NAME","HOST-IP  /  NUR ZUM BEITRETEN","LOBBY-PASSWORT"][i],11,Color("c0d0dc"),h.mono,2.0)
			h._menu_primary_cta(mx+16.0,478.0,204.0,46.0,"ERSTELLEN","net/host",t)
			h._summary_sec_btn(mx+242.0,478.0,198.0,46.0,"BEITRETEN","net/join",t)
		h._summary_sec_btn(mx,574.0,220.0,46.0,"ZURÜCK","net/leave",t)
		h._summary_sec_btn(mx+236.0,574.0,220.0,46.0,"MEIN OUTFIT","net/outfit",t)
		# Bottom-right concise coop briefing card.
		var bx=maxf(mx+fw+32.0,rx_end-634.0)
		var bw=rx_end-bx
		h.rect(bx,516.0,bw,104.0,Color(0.014,0.024,0.038,0.82))
		h.rect(bx,516.0,bw,1.2,Color(1,1,1,0.22))
		h.rect(bx,516.0,3.0,104.0,t.accent2)
		h._tracked_txt(bx+16.0,538.0,"MIT FREUNDEN SPIELEN",12,t.accent,h.mono,2.2)
		var kit_txt=g.R.NAMES[g.starter]+"  ·  "+g.R.ELEMENTS[g.element]
		h.txt(bx+bw-14.0,538.0,kit_txt,h.fit_size(kit_txt,250.0,12,10,h.mono),t.accent2,h.mono,1)
		for j in 3:
			var y=562.0+j*21.0
			h.txt(bx+16.0,y,"0%d"%(j+1),11,t.accent,h.mono)
			var line=["Im selben LAN oder Hamachi-Netz verbinden (gleiche Spielversion).","Eine Person erstellt die Lobby und teilt ihre IPv4-Adresse.","Die anderen geben diese IP ein und treten bei (Startwaffe aus Waffen-Editor)."][j]
			h.txt(bx+44.0,y,line,h.fit_size(line,bw-58.0,13,10,h.font),Color("e6eef2") if j<2 else Color("8ea0ae"),h.font)
	else:
		var ready_count=0
		for id in n.roster:
			if n.roster[id].ready: ready_count+=1
		var my_ping=n.roster[n.me].ping if n.roster.has(n.me) else 0
		var conn_col=Color("52e596") if (n.host or my_ping<90) else (t.accent if my_ping<180 else t.danger)
		var pil_w=468.0
		var pil_x=rx_end-pil_w
		h.rect(pil_x,36.0,pil_w,40.0,Color(0.016,0.028,0.044,0.88))
		h.draw_rect(Rect2(pil_x,36.0,pil_w,40.0),Color(conn_col.r,conn_col.g,conn_col.b,0.45),false,1.0)
		h.rect(pil_x,36.0,3.5,40.0,conn_col)
		h.draw_circle(Vector2(pil_x+18.0,56.0),4.0,conn_col)
		var conn_lbl="VERBUNDEN · HOST · UDP %d"%n.Port if n.host else "VERBUNDEN · %d ms · %s"%[my_ping,n.address]
		h.txt(pil_x+30.0,61.0,conn_lbl,h.fit_size(conn_lbl,290.0,12,10,h.mono),Color("edf2f6"),h.mono)
		h.txt(pil_x+pil_w-14.0,61.0,"%d/4 · %d BEREIT"%[n.roster.size(),ready_count],12,Color("52e596") if (ready_count==n.roster.size() and n.roster.size()>=2) else t.accent,h.mono,1)
		# Left Mission Control column (leaves 4-player 3D squad completely clear on the right!).
		var lw=396.0
		h.rect(mx,154.0,lw,408.0,Color(0.012,0.022,0.036,0.78))
		h.rect(mx,154.0,lw,1.2,Color(1,1,1,0.22))
		h.rect(mx,154.0,3.0,408.0,t.accent)
		h._tracked_txt(mx+18.0,180.0,"EINSATZ  /  "+("HOST" if n.host else "GAST"),12,t.accent,h.mono,2.2)
		for i in 3:
			var value=[g.LOCATIONS[n.options[0]],["Leicht","Normal","Schwer"][n.options[1]],g.TOD_NAMES[n.options[2]]][i]
			var key=["KARTE","SCHWIERIGKEIT","TAGESZEIT"][i]
			_lobby_opt_row(h,mx+16.0,194.0+i*58.0,lw-32.0,50.0,key,value,"net/"+["map","skill","time"][i],n.host,t)
		h.rect(mx+16.0,378.0,lw-32.0,1.0,Color(1,1,1,0.18))
		h._tracked_txt(mx+18.0,402.0,"VERBINDUNG",12,t.accent2,h.mono,2.2)
		if n.host and not n.ips.is_empty():
			h.txt(mx+lw-16.0,402.0,"KLICK WECHSELT IP",10,Color("8ea0ae"),h.mono,1)
			h._summary_sec_btn(mx+16.0,414.0,224.0,40.0,n.ips[0],"net/ip",t)
			h._summary_sec_btn(mx+248.0,414.0,132.0,40.0,"KOPIEREN","net/copy",t)
			h.txt(mx+18.0,478.0,"UDP-Port %d aktiv · Teile deine IPv4."%n.Port,13,Color("9fb2c0"),h.font)
		elif n.host:
			h.txt(mx+18.0,434.0,"Keine lokale IPv4 gefunden",14,t.danger,h.mono)
			h.txt(mx+18.0,460.0,"LAN oder Hamachi-Adapter prüfen.",13,Color("8ea0ae"),h.font)
		else:
			h.txt(mx+18.0,434.0,"Host   "+n.address,h.fit_size("Host   "+n.address,lw-36.0,15,12,h.mono),Color("f4f1ea"),h.mono)
			var q_lbl="Verbindung stabil (%d ms)"%my_ping if my_ping<90 else ("Mittlere Latenz (%d ms)"%my_ping if my_ping<180 else "Hohe Latenz (%d ms)"%my_ping)
			h.txt(mx+18.0,462.0,q_lbl,13,conn_col,h.font)
		var reset_note="Änderungen am Einsatz setzen Bereitschaft zurück."
		h.txt(mx+18.0,542.0,reset_note,h.fit_size(reset_note,lw-36.0,12,10,h.font),Color("7f92a0"),h.font)
		_draw_squad_plates(h,n,t)
		# Sleek 4-slot horizontal squad roster strip right above bottom action bar.
		var st_x=mx+lw+24.0
		var st_w=rx_end-st_x
		h.rect(st_x,512.0,st_w,50.0,Color(0.014,0.024,0.038,0.84))
		h.rect(st_x,512.0,st_w,1.0,Color(1,1,1,0.22))
		h.rect(st_x,561.0,st_w,1.0,Color(1,1,1,0.16))
		var slot_w=st_w/4.0
		for j in 4:
			var sx=st_x+j*slot_w
			if j>0: h.rect(sx,520.0,1.0,34.0,Color(1,1,1,0.16))
			var occupied=false
			for id in n.roster:
				var p=n.roster[id]
				if p.slot!=j: continue
				occupied=true
				var col=Color(n.Avatar.COLORS[j])
				h.rect(sx+8.0,522.0,3.5,30.0,col)
				h.txt(sx+18.0,536.0,p.nick,h.fit_size(p.nick,slot_w-56.0,13,10,h.font),Color("f4f1ea"),h.font)
				h.txt(sx+18.0,552.0,"BEREIT" if p.ready else "WARTET",10,Color("52e596") if p.ready else Color("8ea0ae"),h.mono)
				h.rect(sx+slot_w-28.0,526.0,18.0,14.0,Color(n.Avatar.STRAPS[p.outfit.z]))
				h.rect(sx+slot_w-28.0,540.0,18.0,6.0,Color(n.Avatar.PANELS[p.outfit.z]))
			if not occupied:
				h.rect(sx+8.0,522.0,2.5,30.0,Color(1,1,1,0.14))
				h.txt(sx+18.0,542.0,"0%d  Freier Platz"%(j+1),11,Color("708290"),h.mono)
		# Bottom action bar.
		h._summary_sec_btn(mx,584.0,192.0,46.0,"VERLASSEN","net/leave",t)
		if not n.roster[n.me].ready:
			h._summary_sec_btn(mx+204.0,584.0,192.0,46.0,"MEIN OUTFIT","net/outfit",t)
		var is_ready=bool(n.roster[n.me].ready)
		var act_right_w=minf(320.0,(rx_end-st_x-16.0)*0.5)
		var rdy_x=rx_end-act_right_w*2.0-16.0
		if not is_ready and not n.can_start():
			h._menu_primary_cta(rdy_x,584.0,act_right_w,46.0,"BEREIT","net/ready",t)
		else:
			h._summary_sec_btn(rdy_x,584.0,act_right_w,46.0,"DOCH NICHT BEREIT" if is_ready else "BEREIT","net/ready",t)
		if n.can_start():
			h._menu_primary_cta(rx_end-act_right_w,584.0,act_right_w,46.0,"PARTIE STARTEN","net/launch",t)
		else:
			h.rect(rx_end-act_right_w,584.0,act_right_w,46.0,Color(0.02,0.032,0.048,0.78))
			h.draw_rect(Rect2(rx_end-act_right_w,584.0,act_right_w,46.0),Color(1,1,1,0.16),false,1.0)
			var wait_lbl="MIND. 2 SPIELER NÖTIG" if (n.host and n.roster.size()<2) else ("WARTE AUF DAS TEAM" if n.host else "HOST STARTET DIE PARTIE")
			h.txt(rx_end-act_right_w*0.5,612.0,wait_lbl,h.fit_size(wait_lbl,act_right_w-24.0,13,10,h.mono),Color("7f92a0"),h.mono,0.5)
	# Soft bottom vignette + sleek status/hint bar so footer stays crisp over snow or bright terrain.
	for vi in 10:
		var va=0.72*(1.0-smoothstep(0.0,9.0,float(vi)))
		h.rect(left_edge,h.vp_size.y-h.ui_offset.y-(vi+1)*8.0,h.vp_size.x,8.0,Color(0.006,0.010,0.018,va))
	h.rect(mx,654.0,rx_end-mx,1.0,Color(1,1,1,0.22))
	if n.note!="":
		h.txt(mx,680.0,n.note,h.fit_size(n.note,rx_end-mx,14,11,h.font),t.danger,h.font)
	else:
		h.txt(mx,680.0,"↑ ↓ / Tab  Wählen   ·   ← →  Ändern   ·   Enter  Bestätigen   ·   Esc  Zurück",12,Color("b4c4d0"),h.mono)

static func scoreboard(h,n,t):
	var height=192+62*n.roster.size()
	var top=360-height*.5
	var bx=156.0
	var bw=968.0
	h.fill_screen(Color(0.005,0.010,0.018,0.72))
	# Sleek frameless dark tactical band with crisp white top/bottom hairlines & amber accent cap.
	h.rect(bx,top,bw,height,Color(0.022,0.036,0.052,0.92))
	h.rect(bx,top,bw,1.4,Color(1,1,1,0.34))
	h.rect(bx,top,142.0,3.0,t.accent)
	h.rect(bx,top+height-1.2,bw,1.2,Color(1,1,1,0.24))
	h._draw_sector_badge(bx+34.0,top+42.0,t)
	h._tracked_txt(bx+66.0,top+36.0,"NACHTSCHICHT  /  KOOP-EINSATZ",11,Color("9fb2c0"),h.mono,2.4)
	h.ink(bx+64.0,top+68.0,"EINSATZGRUPPE",38,Color("f4f1ea"),h.heading)
	h._tracked_txt(bx+bw-28.0,top+44.0,"RUNDE %02d  ·  %s"%[n.g.wave,n.g.LOCATIONS[n.g.location].to_upper()],13,t.accent,h.mono,2.0,1.0)
	h.rect(bx+28.0,top+82.0,bw-56.0,1.0,Color(1,1,1,0.20))
	var columns=[bx+500.0,bx+646.0,bx+796.0,bx+bw-32.0]
	h._tracked_txt(bx+32.0,top+106.0,"OPERATOR",11,Color("8ea0ae"),h.mono,2.0)
	for i in 4:
		h._tracked_txt(columns[i],top+106.0,["ABSCHÜSSE","SCHADEN","RETTUNGEN","PING"][i],11,Color("8ea0ae"),h.mono,1.8,1.0)
	var y=top+118.0
	for slot in 4:
		for id in n.roster:
			var who=n.roster[id]
			if who.slot!=slot: continue
			var p=n.actors[id]
			var color=Color(n.Avatar.COLORS[slot])
			h.rect(bx+28.0,y,bw-56.0,54.0,Color(1,1,1,0.08 if id==n.me else 0.03))
			h.rect(bx+28.0,y,4.0,54.0,color)
			var nick=who.nick+("  (Du)" if id==n.me else "")
			h.txt(bx+44.0,y+24.0,nick,h.fit_size(nick,240.0,18,12,h.font),Color("f4f1ea") if id==n.me else color,h.font)
			var status="Getrennt" if who.offline else ("Zuschauer" if p.out else ("Am Boden" if p.down>0 else "Im Einsatz"))
			h.txt(bx+44.0,y+43.0,status,12,Color("8ea0ae") if n.alive(id) else t.danger,h.mono)
			for i in 3: h.ink(columns[i],y+36.0,h.format_num([p.kills,roundi(p.damage),p.revives][i]),24,Color("f4f1ea"),h.heading,1.0)
			var quality=Color("7ce8c8") if who.ping<90 else (t.accent if who.ping<180 else t.danger)
			var latency="Offline" if who.offline else ("HOST" if id==1 else "%d ms"%who.ping)
			h.txt(columns[3],y+34.0,latency,14,Color("8ea0ae") if who.offline else quality,h.mono,1)
			y+=62.0
	h.rect(bx+28.0,y+4.0,bw-56.0,1.0,Color(1,1,1,0.18))
	h._tracked_txt(bx+32.0,y+30.0,"VERBINDUNG ZUM HOST AKTIV",11,Color("8ea0ae"),h.mono,1.8)
	h._draw_editor_keycap(bx+bw-28.0,y+26.0,n.g.controls.label("team").to_upper(),"Loslassen · Zurück","",true,t)

static func overlay(h,n,t):
	var g=n.g
	var a=n.actors[n.me]
	var mx=-h.ui_offset.x+24.0
	var active_buffs=0
	if g.wave>=5 and not g.sandbox_mode:
		for bv in g.buffs:
			if bv: active_buffs+=1
	var team_y0=92.0+(0.0 if active_buffs==0 else (40.0 if active_buffs<=2 else 60.0))
	var row=0
	for id in n.actors:
		if id==n.me: continue
		var p=n.actors[id]
		var y=team_y0+row*44.0
		var who=n.roster[id]
		h.rect(mx,y,212.0,38.0,Color(0.012,0.020,0.030,0.82))
		h.rect(mx,y,212.0,1.0,Color(1,1,1,0.18))
		h.rect(mx,y+37.0,212.0,1.0,Color(1,1,1,0.12))
		h.rect(mx,y,3.5,38.0,Color(n.Avatar.COLORS[who.slot]))
		h.txt(mx+12.0,y+16.0,who.nick,h.fit_size(who.nick,136.0,13,10,h.font),Color("f4f1ea"),h.font)
		h.txt(mx+202.0,y+16.0,"%d K"%p.kills,11,Color("9fb2c0"),h.mono,1)
		if who.offline: h.txt(mx+12.0,y+32.0,"GETRENNT",11,Color("8ea0ae"),h.mono)
		elif n.alive(id):
			h.rect(mx+12.0,y+25.0,190.0,5.0,Color(1,1,1,0.14))
			h.rect(mx+12.0,y+25.0,190.0*clampf(p.hp/p.maxhp,0.0,1.0),5.0,t.accent2)
		else: h.txt(mx+12.0,y+32.0,"ZUSCHAUER" if p.out else "HILFE  %d s"%ceili(p.down),11,t.danger,h.mono)
		row+=1
	if not n.host:
		h.txt(mx+2.0,team_y0+12.0+row*44.0,"%d ms"%n.roster[n.me].ping,11,Color("9fb2c0"),h.mono)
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
		h.rect(302,520,676,54,Color(0.024,0.040,0.056,0.90))
		h.rect(302,520,676,2.0,t.accent)
		h.txt(640,550,msg,h.fit_size(msg,644,18,12,h.font),Color("f4f1ea"),h.font,.5)
		if amount>0:
			h.rect(322,564,636,4,Color(1,1,1,0.16))
			h.rect(322,564,636*clampf(amount,0.0,1.0),4,t.accent)
