extends RefCounted
const R=preload("res://rules.gd")
const Aug=preload("res://augments.gd")
const Arsenal=preload("res://arsenal.gd")
const Dispenser=preload("res://dispenser.gd")
const EditorUI=preload("res://hud_editor.gd")
const LIGHT=Color("f3eddc")
const DARK=Color("0b191f")
const INK=Color("090e17")

static func card_meta(h,card_id,el,t):
	if card_id>=24:
		return {"cat":"VERSORGUNG","col":t.accent,"icon":"supply"}
	if card_id>=20:
		return {"cat":"ELEMENT  ·  "+R.ELEMENTS[el].to_upper(),"col":Color(R.TINT[el]),"icon":"el_"+str(el)}
	if card_id in [0,1,8,9,12,13,17]:
		return {"cat":"FEUERKRAFT","col":Color("ff9252"),"icon":"firepower"}
	if card_id in [2,5,10]:
		return {"cat":"MUNITION","col":t.accent2,"icon":"ammo"}
	if card_id in [4,11,14,15]:
		return {"cat":"VITALITÄT","col":Color("f0656a"),"icon":"vitality"}
	if card_id in [3,19]:
		return {"cat":"MOBILITÄT","col":Color("74e298"),"icon":"mobility"}
	if card_id in [7,18]:
		return {"cat":"NAHKAMPF","col":Color("e495ff"),"icon":"melee"}
	return {"cat":"BEUTE","col":t.accent,"icon":"bounty"}


static func draw_card_icon(h,c,kind,col,t):
	# Framed emblem medallion behind the category icon using the map's motif.
	h.draw_circle(c,43,Color(col.r,col.g,col.b,0.12))
	h.draw_circle(c,38,Color(t.bg.r,t.bg.g,t.bg.b,0.96))
	h.draw_arc(c,41,0,TAU,40,col,2.0,true)
	h.draw_arc(c,34,0,TAU,32,Color(col.r,col.g,col.b,0.38),1.0,true)
	if t.style=="town":
		h.draw_ellipse_ring(c,48,15,0.52,Color(col.r,col.g,col.b,0.35),1.2,28)
		h.draw_ellipse_ring(c,48,15,-0.52,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.32),1.2,28)
	elif t.style=="winter":
		for i in 4:
			var v=Vector2.RIGHT.rotated(i*PI*0.5)
			h.diamond(c+v*42,4.5,col)
	else:
		for i in 12:
			var v=Vector2.RIGHT.rotated(i*TAU/12.0)
			h.draw_line(c+v*37,c+v*44,Color(col.r,col.g,col.b,0.65),1.6,true)
	# Bespoke crisp geometric icon.
	match kind:
		"firepower":
			h.draw_arc(c,14,0,TAU,24,col,2.4,true)
			for i in 4:
				var d=Vector2.RIGHT.rotated(i*PI*0.5)
				h.draw_line(c+d*9,c+d*21,col,2.4,true)
			h.draw_circle(c,3.5,t.text)
		"ammo":
			for i in range(-1,2):
				var bx=c.x+i*11
				h.draw_colored_polygon(PackedVector2Array([Vector2(bx,c.y-17),Vector2(bx+4,c.y-8),Vector2(bx+4,c.y+15),Vector2(bx-4,c.y+15),Vector2(bx-4,c.y-8)]),col)
				h.rect(bx-4,c.y+7,8,3,INK)
		"vitality":
			h.rect(c.x-15,c.y-5.5,30,11,col)
			h.rect(c.x-5.5,c.y-15,11,30,col)
			h.draw_arc(c,20,0,TAU,24,Color(col.r,col.g,col.b,0.45),1.4,true)
		"mobility":
			for dx in [-10.0,0.0,10.0]:
				h.draw_polyline(PackedVector2Array([c+Vector2(dx-5,-12),c+Vector2(dx+6,0),c+Vector2(dx-5,12)]),col,3.0,true)
		"melee":
			h.draw_colored_polygon(PackedVector2Array([c+Vector2(16,-17),c+Vector2(6,6),c+Vector2(-2,12),c+Vector2(-8,6),c+Vector2(-2,-2)]),col)
			h.draw_line(c+Vector2(-15,15),c+Vector2(-5,5),t.text,3.2,true)
			h.draw_line(c+Vector2(-10,0),c+Vector2(0,10),t.accent,2.8,true)
		"bounty":
			h.diamond(c,15,col)
			h.diamond(c,8,t.text)
			h.draw_circle(c,3.2,col)
		"el_0":
			for i in 3:
				var d=Vector2.RIGHT.rotated(i*PI/3.0)
				h.draw_line(c-d*19,c+d*19,col,2.6,true)
				for s in [-1.0,1.0]:
					var tip=c+d*13*s
					h.draw_line(tip,tip+d.rotated(0.7)*6*s,col,2.0,true)
					h.draw_line(tip,tip+d.rotated(-0.7)*6*s,col,2.0,true)
		"el_1":
			h.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-20),c+Vector2(14,-2),c+Vector2(12,13),c+Vector2(0,19),c+Vector2(-12,13),c+Vector2(-14,-2)]),col)
			h.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-6),c+Vector2(6,4),c+Vector2(4,12),c+Vector2(0,15),c+Vector2(-4,12),c+Vector2(-6,4)]),Color("fff0ba"))
		"el_2":
			h.draw_colored_polygon(PackedVector2Array([c+Vector2(4,-20),c+Vector2(-11,2),c+Vector2(-1,2),c+Vector2(-5,20),c+Vector2(12,-3),c+Vector2(2,-3)]),col)
		"el_3":
			for rad in [7.0,13.5,20.0]:
				h.draw_arc(c,rad,0,TAU,24,Color(col.r,col.g,col.b,1.0-(rad-7.0)*0.032),2.4,true)
			h.draw_circle(c,3.5,t.text)
		"el_4":
			var hex=PackedVector2Array()
			for i in 6: hex.append(c+Vector2.RIGHT.rotated(i*TAU/6.0-PI*0.5)*18)
			h.draw_polyline(h.closed_poly(hex),col,2.8,true)
			h.draw_line(c+Vector2(-12,10),c+Vector2(12,-10),t.text,2.4,true)
			h.diamond(c,5,col)
		_:
			h.rect(c.x-16,c.y-11,32,22,col)
			h.rect(c.x-16,c.y-3,32,6,INK)
			h.rect(c.x-3,c.y-11,6,22,INK)


static func draw_draft(h,g,t):
	var left_edge=-h.ui_offset.x
	var right_edge=1280.0+h.ui_offset.x
	var mx=left_edge+44.0
	var rx_end=right_edge-44.0
	h.fill_screen(Color(0.006,0.011,0.018,0.88))
	var el_col=Color(R.TINT[g.element])
	# Top header matching Main Menu & Waffen-Editor.
	h._draw_sector_badge(mx+20.0,46.0,t)
	h._tracked_txt(mx+52.0,51.0,"RUNDE %02d  /  ELEMENT %s"%[g.wave,R.ELEMENTS[g.element].to_upper()],13,Color("c0d0dc"),h.mono,2.8)
	h.ink(mx-2.0,118.0,"WÄHLE EIN AUGMENT",58,Color("f4f1ea"),h.heading)
	h.rect(mx,128.0,156.0,3.0,t.accent)
	# Upcoming zombie buff warning on the top-right (clean frameless bar with left red accent).
	var next_buff=5*(floori(g.wave/5.)+1)
	var upcoming=R.threat(next_buff,g.game_seed)
	if g.wave>=4:
		var danger=R.THREATS[upcoming]
		var dw=minf(540.0,rx_end-(mx+410.0))
		if dw>220.0:
			var dx=rx_end-dw
			h.rect(dx,52.0,dw,56.0,Color(t.danger.r,t.danger.g,t.danger.b,0.12))
			h.rect(dx,52.0,4.0,56.0,t.danger)
			h._tracked_txt(dx+16.0,73.0,"AB RUNDE %02d  ·  %s"%[next_buff,danger[0].to_upper()],12,t.danger,h.mono,2.0)
			h.txt(dx+16.0,96.0,"Zombies "+R.buff_label(upcoming)+" bis Schichtende",h.fit_size("Zombies "+R.buff_label(upcoming)+" bis Schichtende",dw-28.0,14,11,h.font),Color("e8eef2"),h.font)
	var pulse=0.55+0.45*sin(Time.get_ticks_msec()*0.007)
	var mouse=h.mouse_pos()
	var card_w=368.0
	var card_gap=24.0
	var strip_x=640.0-(card_w*3.0+card_gap*2.0)*0.5
	for i in 3:
		var bx=strip_x+(card_w+card_gap)*i
		var by=162.0
		var bw=card_w
		var bh=408.0
		var hit=Rect2(bx,by,bw,bh)
		var hover=hit.has_point(mouse) if g.pad_index<0 else g.pad_index==i
		var ht=h.hover_t("draft:"+str(i),hover)
		var cy=by-8.0*ht
		var card_id=g.picks[i]
		var data=R.card(card_id,g.element,g.qualities[i])
		var meta=card_meta(h,card_id,g.element,t)
		var tier=g.qualities[i]
		var col=Color(Aug.COLORS[tier])
		# Clean dark framed card matching Waffen-Editor cards (no chamfered polygons).
		h.rect(bx,cy,bw,bh,Color(0.032,0.052,0.074,0.88).lerp(Color(0.048,0.076,0.106,0.96),ht))
		h.draw_rect(Rect2(bx,cy,bw,bh),Color(col.r,col.g,col.b,0.45+0.55*ht),false,2.4 if hover else 1.3)
		h.rect(bx,cy,bw,4.0,col)
		# Top bar: Crisp outlined keycap [1]/[2]/[3] + rarity + category tag.
		if hover: h.draw_rect(Rect2(bx+18,cy+18,28,24),col)
		else: h.draw_rect(Rect2(bx+18,cy+18,28,24),Color(1,1,1,0.38),false,1.4)
		h.txt(bx+32,cy+35,str(i+1),13,DARK if hover else LIGHT,h.mono,0.5)
		h._tracked_txt(bx+56,cy+35,Aug.NAMES[tier].to_upper(),12,col,h.mono,1.8)
		h.txt(bx+bw-18,cy+35,meta.cat,11,Color("9fb2c0"),h.mono,1)
		h.rect(bx+18,cy+52,bw-36,1.0,Color(1,1,1,0.14))
		# Centerpiece vector icon medallion.
		draw_card_icon(h,Vector2(bx+bw*0.5,cy+132),meta.icon,col,t)
		# Card title + thin accent rule + effect description.
		var family=R.card(card_id,g.element)[0].to_upper()
		var tag="EINZIGARTIG" if tier>0 else "STAPELBAR"
		if card_id>=24: tag=family if tier>0 else "SOFORT"
		h._tracked_txt(bx+bw*.5,cy+189,tag,11,col,h.mono,1.8,.5)
		var title_s=data[0].to_upper()
		h.ink(bx+bw*0.5,cy+222,title_s,h.fit_size(title_s,bw-36,30,20,h.heading),Color("f4f1ea"),h.heading,0.5)
		h.rect(bx+bw*0.5-46,cy+234,92,2.0,Color(col.r,col.g,col.b,0.72))
		var lines=h.augment_lines(data[1])
		for line in lines.size():
			var message=lines[line]
			h.txt(bx+bw*.5,cy+(277 if lines.size()==1 else 266)+line*22,message,h.fit_size(message,bw-36,17,13,h.font),Color("dde6ec"),h.font,.5)
		# Clean flat 5-segment rank progression bar.
		if card_id<24:
			var cur=g.augments.rank(g.levels,card_id)
			var pip_w=46.0
			var pip_gap=8.0
			var start_px=bx+bw*0.5-(5*pip_w+4*pip_gap)*0.5
			for k in 5:
				var ppx=start_px+k*(pip_w+pip_gap)
				if k<cur:
					h.rect(ppx,cy+322,pip_w,6.0,col)
				elif k==cur:
					h.rect(ppx,cy+322,pip_w,6.0,Color(col.r,col.g,col.b,0.42+0.55*pulse))
				else:
					h.rect(ppx,cy+322,pip_w,6.0,Color(1,1,1,0.14))
			h.txt(bx+bw*0.5,cy+346,"%s  ·  %d → %d / 5"%[family,cur,cur+1],12,col if hover else Color("8ea2b0"),h.mono,0.5)
		else:
			h.txt(bx+bw*0.5,cy+336,"SOFORT-BONUS",12,col,h.mono,0.5)
		# Bottom clean CTA footer bar (fills solid rarity color on hover!).
		h.rect(bx+1,cy+bh-44,bw-2,43,col if hover else Color(col.r,col.g,col.b,0.10))
		h.rect(bx+1,cy+bh-44,bw-2,1.0,Color(col.r,col.g,col.b,0.38))
		h.txt(bx+bw*0.5,cy+bh-17,"AUSWÄHLEN   ·   TASTE %d"%(i+1),13,DARK if hover else Color("eef2f5"),h.mono,0.5)
		h.buttons.append([hit,i])
	# Centered Draft-Reroll button ([R] key or click).
	var rr_w=368.0
	var rr_h=38.0
	var rr_x=640.0-rr_w*0.5
	var rr_y=582.0
	var rr_hit=Rect2(rr_x,rr_y,rr_w,rr_h)
	var rr_avail=g.draft_rerolls>0 and not (g.coop.playing and g.coop.selected)
	var rr_hover=rr_hit.has_point(mouse) and g.pad_index<0
	var rr_lit=rr_avail and rr_hover
	var rr_col=t.accent if rr_avail else Color(1,1,1,0.22)
	h.rect(rr_x,rr_y,rr_w,rr_h,rr_col if rr_lit else Color(0.032,0.052,0.074,0.92 if rr_avail else 0.55))
	h.draw_rect(rr_hit,Color.WHITE if rr_lit else rr_col,false,1.8 if rr_lit else 1.2)
	h.draw_rect(Rect2(rr_x+12.0,rr_y+8.0,26.0,22.0),DARK if rr_lit else rr_col,false,1.4)
	h.txt(rr_x+25.0,rr_y+23.5,"R",12,DARK if rr_lit else rr_col,h.mono,0.5)
	h._tracked_txt(rr_x+48.0,rr_y+24.0,"NEU WÜRFELN",13,DARK if rr_lit else (Color("f4f1ea") if rr_avail else Color("7c8f9c")),h.mono,1.8)
	var max_rr=g.career.max_rerolls()
	for k in max_rr:
		var px_rr=rr_x+rr_w-16.0-(max_rr-1-k)*12.0-8.0
		h.rect(px_rr,rr_y+14.0,8.0,10.0,(DARK if rr_lit else t.accent) if k<g.draft_rerolls else Color(1,1,1,0.16))
	h.txt(rr_x+rr_w-16.0-max_rr*12.0-12.0,rr_y+24.0,"%d / %d"%[g.draft_rerolls,max_rr],12,DARK if rr_lit else (t.accent2 if rr_avail else Color("788a96")),h.mono,1.0)
	h.buttons.append([rr_hit,"draft_reroll"])
	if g.picks.any(func(id): return id>=20 and id<24) or g.augments.element_rank(g.levels)>0:
		var effect=["Frost macht verwundbar","Feuer entzündet Gegner","Blitz trifft die Gruppe","Druck stößt stärker zurück","Metall trifft Bosse härter"][g.element]
		h.txt(640,644,"Schockwelle · "+effect+"   ·   Passende Infusion lädt 15 % schneller",14,el_col,h.font,0.5)
	h.rect(mx,664.0,rx_end-mx,1.0,Color(1,1,1,0.22))
	var foot_msg="TASTE 1  2  3   ·   [R] NEU WÜRFELN   ·   NOCH %d s   ·   SONST KARTE 1"%maxi(0,ceili(g.coop.draft_left)) if g.coop.playing else "TASTE 1  2  3   ·   [R] NEU WÜRFELN (%d/%d)   ·   AUGMENT WÄHLEN"%[g.draft_rerolls,max_rr]
	h._tracked_txt(640.0,692.0,foot_msg,12,Color("a4b6c4"),h.mono,2.0,0.5)


static func draw_career(h,g,t):
	var book=g.career
	var tab=g.career_tab
	var coins=book.balance
	var tips=["Gilt auch für Startwaffen und Funde. Seltenheit und Aufsätze wirken zusätzlich.","Verstärkt das jeweilige Getränk, sobald du es im Spiel am Automaten kaufst.","Verstärkt die Wirkung an der Schmiede. Die Abklingzeit bleibt gleich.","Gilt ab der nächsten Partie in Solo und Koop."]
	var left_edge=-h.ui_offset.x
	var right_edge=1280.0+h.ui_offset.x
	var mx=left_edge+46.0
	var rx_end=right_edge-46.0
	var span_w=rx_end-mx
	h.fill_screen(Color(0.006,0.011,0.018,0.92))
	# Top header matching Main Menu & Waffen-Editor visual language.
	h._draw_sector_badge(mx+20.0,46.0,t)
	var sub_txt="NACHTSCHICHT  /  OPERATOR-LAUFBAHN"+("  /  PRESTIGE I" if book.prestige else "")
	h._tracked_txt(mx+52.0,51.0,sub_txt,13,t.accent if book.prestige else Color("c0d0dc"),h.mono,2.4)
	h.ink(mx-2.0,118.0,"KARRIERE",64,Color("f4f1ea"),h.heading)
	if book.has_titan_badge():
		var tbx=mx+286.0
		h.draw_colored_polygon(PackedVector2Array([Vector2(tbx,76),Vector2(tbx+232,76),Vector2(tbx+222,106),Vector2(tbx,106)]),Color("ffb43a"))
		h.txt(tbx+112.0,97.0,"TITAN-ABZEICHEN  ·  %d×"%book.titan_clears,14,DARK,h.heading,0.5)
	h.rect(mx,128.0,148.0,3.2,t.accent)
	h._tracked_txt(rx_end,46.0,"TEST-ACCOUNT" if g.test_account else "GUTHABEN",12,t.accent if g.test_account else Color("a4b6c4"),h.mono,2.2,1.0)
	h.ink(rx_end,86.0,"∞ MARKEN" if book.infinite_marks else "%d MARKEN"%coins,40,t.accent,h.heading,1.0)
	h.txt(rx_end,110.0,"UNENDLICH MARKEN   ·   ALLE TARNUNGEN FREI" if g.test_account else "+2 JE ÜBERLEBTER RUNDE   ·   +1 JE 10 ABSCHÜSSE",11,Color("8ea0ae"),h.mono,1)
	# Sleek horizontal tab bar + Test-Account toggle + right-aligned Zurück action.
	h.rect(mx,144.0,span_w,1.0,Color(1,1,1,0.22))
	var n_tabs=book.CATEGORIES.size()
	var back_w=122.0
	var acc_w=156.0
	var tab_gap=7.0
	var tab_w=minf(142.0,(span_w-back_w-acc_w-26.0-(n_tabs-1)*tab_gap)/float(n_tabs))
	for i in n_tabs:
		h.tab_btn(mx+i*(tab_w+tab_gap),154.0,tab_w,38.0,book.CATEGORIES[i].to_upper(),"category/"+str(i),tab==i,"",t)
	h.tab_btn(rx_end-back_w-acc_w-10.0,154.0,acc_w,38.0,"TEST-ACC: AN" if g.test_account else "TEST-ACCOUNT","toggle_test_account",g.test_account,"",t)
	h._summary_sec_btn(rx_end-back_w,154.0,back_w,38.0,"ZURÜCK","back",t)
	h.rect(mx,202.0,span_w,1.0,Color(1,1,1,0.20))
	if tab==4:
		draw_tasks(h,book,t,mx,rx_end)
		return
	if tab==5:
		draw_prestige(h,g,book,t,mx,rx_end)
		return
	h.txt(mx,226.0,tips[tab],14,t.accent2,h.font)
	var col_eff=mx+span_w*0.195
	var col_rank=mx+span_w*0.440
	var col_cur=mx+span_w*0.585
	var col_price=rx_end-184.0
	h._tracked_txt(mx+16.0,254.0,"BEREICH",11,Color("9fb2c0"),h.mono,2.0)
	h._tracked_txt(col_eff,254.0,"WIRKUNG",11,Color("9fb2c0"),h.mono,2.0)
	h._tracked_txt(col_rank,254.0,"RANG",11,Color("9fb2c0"),h.mono,2.0)
	h._tracked_txt(col_cur,254.0,"AKTIV / NÄCHST.",11,Color("9fb2c0"),h.mono,1.6)
	h._tracked_txt(col_price,254.0,"PREIS",11,Color("9fb2c0"),h.mono,2.0)
	h.rect(mx,262.0,span_w,1.0,Color(1,1,1,0.18))
	var tab_rows=book.tab_ids(tab)
	for i in tab_rows.size():
		var id=tab_rows[i]
		var y=272.0+i*54.0
		var rank=book.ranks[id]
		var price=book.cost(id)
		var enough=(book.infinite_marks or coins>=price) and price>0
		var b=Rect2(col_price,y+5.0,184.0,36.0)
		var focus=b.has_point(h.mouse_pos()) if g.pad_index<0 else h.buttons.size()==g.pad_index
		var col=t.accent2
		var title=""
		h.rect(mx,y,span_w,46.0,Color(1,1,1,0.08 if focus else (0.04 if i%2==0 else 0.018)))
		match tab:
			0: title=R.CLASS_NAMES[i]
			3: title=book.FIELD_NAMES[i]
			1:
				title=R.PERKS[i]
				col=Color(Dispenser.GLOW[i])
				h.perk_badge(Vector2(mx+26.0,y+23.0),i)
			2:
				title=R.ELEMENTS[i]
				col=Color(R.TINT[i])
				h.diamond(Vector2(mx+26.0,y+23.0),9.0,col)
				h.diamond(Vector2(mx+26.0,y+23.0),4.5,DARK)
		h.rect(mx,y,3.5,46.0,col)
		var tx_name=mx+(16.0 if tab in [0,3] else 50.0)
		h.txt(tx_name,y+29.0,title,h.fit_size(title,col_eff-tx_name-12.0,18,13,h.font),Color("f4f1ea"),h.font)
		h.txt(col_eff,y+28.0,book.description(id),h.fit_size(book.description(id),col_rank-col_eff-14.0,15,11,h.font),Color("cdd8e0"),h.font)
		for j in book.COSTS.size():
			h.rect(col_rank+j*20.0,y+19.0,15.0,8.0,col if j<rank else Color(1,1,1,0.14))
		h.txt(col_cur,y+28.0,book.bonus(id,rank) if rank or id==book.VOLT_PERK else "—",13,col if rank else Color("788a96"),h.mono)
		if price>0:
			h.txt(col_cur+78.0,y+28.0,"→ "+book.bonus(id,rank+1),13,Color("f4f1ea"),h.mono)
		var label="MAXIMUM" if price==0 else ("FREISCHALTEN" if book.infinite_marks else "%d MARKEN"%price)
		var lit=enough and focus
		var rim=t.accent if enough else (col if price==0 else Color(1,1,1,0.20))
		h.rect(b.position.x,b.position.y,b.size.x,b.size.y,rim if lit else Color(0.032,0.052,0.075,0.92))
		h.draw_rect(b,Color.WHITE if focus else rim,false,1.5 if focus else 1.2)
		h.txt(b.position.x+b.size.x*0.5,y+28.0,label,13,DARK if lit else (rim if (enough or price==0) else Color("7c8f9c")),h.mono,0.5)
		h.buttons.append([b,"rank/"+str(id)])
	if tab==3:
		var ry=272.0+tab_rows.size()*54.0
		var r_rank=book.reroll_rank
		var r_price=book.reroll_cost()
		var r_enough=(book.infinite_marks or coins>=r_price) and r_price>0
		var rb=Rect2(col_price,ry+5.0,184.0,36.0)
		var r_focus=rb.has_point(h.mouse_pos()) if g.pad_index<0 else h.buttons.size()==g.pad_index
		var r_col=t.accent
		h.rect(mx,ry,span_w,46.0,Color(1,1,1,0.08 if r_focus else 0.04))
		h.rect(mx,ry,3.5,46.0,r_col)
		h.txt(mx+16.0,ry+29.0,"Neu würfeln",18,Color("f4f1ea"),h.font)
		h.txt(col_eff,ry+28.0,"Augment-Rerolls pro Partie",h.fit_size("Augment-Rerolls pro Partie",col_rank-col_eff-14.0,15,11,h.font),Color("cdd8e0"),h.font)
		for j in book.REROLL_COSTS.size():
			h.rect(col_rank+j*25.0,ry+19.0,19.0,8.0,r_col if j<r_rank else Color(1,1,1,0.14))
		h.txt(col_cur,ry+28.0,"%d / Lauf"%book.max_rerolls(),13,r_col if r_rank>0 else Color("cfd8de"),h.mono)
		if r_price>0:
			h.txt(col_cur+78.0,ry+28.0,"→ %d / Lauf"%(book.max_rerolls()+1),13,Color("f4f1ea"),h.mono)
		var r_lbl="MAXIMUM" if r_price==0 else ("FREISCHALTEN" if book.infinite_marks else "%d MARKEN"%r_price)
		var r_lit=r_enough and r_focus
		var r_rim=t.accent if r_enough else (r_col if r_price==0 else Color(1,1,1,0.20))
		h.rect(rb.position.x,rb.position.y,rb.size.x,rb.size.y,r_rim if r_lit else Color(0.032,0.052,0.075,0.92))
		h.draw_rect(rb,Color.WHITE if r_focus else r_rim,false,1.5 if r_focus else 1.2)
		h.txt(rb.position.x+rb.size.x*0.5,ry+28.0,r_lbl,13,DARK if r_lit else (r_rim if (r_enough or r_price==0) else Color("7c8f9c")),h.mono,0.5)
		h.buttons.append([rb,"buy_reroll"])
	h.rect(mx,664.0,span_w,1.0,Color(1,1,1,0.22))
	var tip="Preis auswählen, um den nächsten Rang sofort zu kaufen. Alle Ränge bleiben im Profil gespeichert."
	if tab==1:
		tip="Funkenschlag pro Rang bei leerem Magazin  +12 Schaden · +0,25 m Radius · −0,3 s Abklingzeit. Elementchance je Einzelschuss +2,5 Prozentpunkte."
	h.txt(mx,692.0,tip,h.fit_size(tip,span_w-170.,13,10,h.font),Color("8ea0ae"),h.font)
	h._draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)


static func draw_tasks(h,book,t,mx,rx_end):
	var span_w=rx_end-mx
	var gap=40.0
	var lw=(span_w-gap)*0.5
	var rx=mx+lw+gap
	h.rect(mx+lw+gap*0.5,218.0,1.0,322.0,Color(1,1,1,0.18))
	h._tracked_txt(mx,232.0,"AUFTRÄGE",13,t.accent,h.mono,2.4)
	h._tracked_txt(rx,232.0,"ERFOLGE & TARNUNGEN",13,t.accent2,h.mono,2.4)
	h.rect(mx,240.0,lw,1.0,Color(1,1,1,0.18))
	h.rect(rx,240.0,lw,1.0,Color(1,1,1,0.18))
	for i in book.TASKS.size():
		var y=254.0+i*70.0
		var task=book.TASKS[i]
		var done=book.progress[i]>=task[1]
		h.rect(mx,y,lw,60.0,Color(1,1,1,0.045 if i%2==0 else 0.02))
		h.rect(mx,y,3.5,60.0,Color("52e596") if done else t.accent)
		h._tracked_txt(mx+14.0,y+19.0,"TÄGLICH" if i<2 else "WÖCHENTLICH",10,t.accent,h.mono,1.8)
		h.txt(mx+14.0,y+42.0,task[0],17,Color("f4f1ea"),h.font)
		h.txt(mx+lw-148.0,y+41.0,"%d / %d"%[book.progress[i],task[1]],14,Color("e4ecf0"),h.mono,1)
		h.txt(mx+lw-14.0,y+41.0,"AUSGEZAHLT" if done else "+%d MARKEN"%task[2],12,Color("52e596") if done else t.accent2,h.mono,1)
		h.rect(mx+3.5,y+56.0,lw-3.5,4.0,Color(1,1,1,0.12))
		h.rect(mx+3.5,y+56.0,(lw-3.5)*minf(1.0,float(book.progress[i])/task[1]),4.0,Color("52e596") if done else t.accent)
		# Right column: Feats & Camo unlocks with mini swatch.
		h.rect(rx,y,lw,60.0,Color(1,1,1,0.045 if i%2==0 else 0.02))
		var unl=book.unlocked(i)
		var eq=book.camo==i
		h.rect(rx,y,3.5,60.0,t.accent if eq else (t.accent2 if unl else Color(1,1,1,0.18)))
		EditorUI._draw_camo_swatch(h,i,rx+14.0,y+13.0,44.0,34.0,not unl)
		var feat_lbl=book.FEATS[i-1] if i>0 else "Standardausrüstung"
		h.txt(rx+70.0,y+26.0,book.CAMOS[i],16,t.accent if eq else (Color("f4f1ea") if unl else Color("7c8f9c")),h.font)
		h.txt(rx+70.0,y+46.0,feat_lbl,h.fit_size(feat_lbl,lw-256.0,12,10,h.font),Color("9fb2c0"),h.font)
		var cname="AKTIV" if eq else ("WÄHLEN" if unl else "GESPERRT")
		h.tab_btn(rx+lw-164.0,y+11.0,152.0,38.0,cname,"camo/"+str(i),eq,"",t)
	# Bottom KPI Record strip matching Endscreen.
	var rec_y=556.0
	h.rect(mx,rec_y,span_w,1.0,Color(1,1,1,0.26))
	h.rect(mx,rec_y+92.0,span_w,1.0,Color(1,1,1,0.18))
	h._tracked_txt(mx,rec_y+20.0,"REKORDE PRO PARTIE",11,t.accent2,h.mono,2.2)
	var labels=["ABSCHÜSSE","KOPF-KILLS","RUNDEN","BOSSE"]
	var kw=span_w/4.0
	for i in 4:
		var kx=mx+i*kw
		if i>0: h.rect(kx,rec_y+30.0,1.0,50.0,Color(1,1,1,0.18))
		h._tracked_txt(kx+16.0,rec_y+42.0,labels[i],10,Color("8ea0ae"),h.mono,1.8)
		h.ink(kx+16.0,rec_y+76.0,h.format_num(book.best[i]),32,t.accent if i==2 else Color("f4f1ea"),h.heading)
	h.txt(mx,692.0,"Auszahlung bei Schichtende. Neue Aufträge 00 Uhr UTC, Wochenwechsel Montag. Tarnungen gelten bis zum Schmieden.",12,Color("8ea0ae"),h.font)
	h._draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)


static func draw_prestige(h,g,book,t,mx,rx_end):
	var span_w=rx_end-mx
	var count=book.rank_count()
	h._tracked_txt(mx,238.0,"PRESTIGE I   /   GOLDADER",14,t.accent,h.mono,2.6)
	h.ink(mx-2.0,286.0,"PRESTIGE-RESET",44,Color("f4f1ea"),h.heading)
	h.rect(mx,295.0,132.0,3.0,t.accent)
	if book.prestige:
		h.txt(mx,342.0,"Prestige I erreicht. Die Waffentarnung Goldader ist unter Aufgaben und im Waffen-Editor freigeschaltet.",18,Color("e6eef2"),h.font)
		h.rect(mx,664.0,span_w,1.0,Color(1,1,1,0.22))
		h._draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)
		return
	var prog_ratio=clampf(float(count)/float(maxi(1,book.PRESTIGE_RANKS)),0.0,1.0)
	h.txt(rx_end,282.0,"Einmalig ab %d gekauften Rängen   ·   Aktuell %d / %d"%[book.PRESTIGE_RANKS,count,book.PRESTIGE_RANKS],15,t.accent2 if count>=book.PRESTIGE_RANKS else Color("a4b6c4"),h.mono,1.0)
	h.rect(mx,312.0,span_w,5.0,Color(1,1,1,0.12))
	h.rect(mx,312.0,span_w*prog_ratio,5.0,t.accent)
	var rows=[
		["DU ERHÄLTST","Prestige I im Profil und die exklusive Waffentarnung Goldader",t.accent],
		["ZURÜCKGESETZT","Alle %d gekauften Karriere-Ränge auf 0, ohne Marken-Rückzahlung"%count,t.danger],
		["DU BEHÄLTST","%d Marken, Waffen-EP, Aufsätze, Startwaffen und Einstellungen"%book.balance,t.accent2],
		["EBENFALLS ERHALTEN","Aufträge, Erfolge, Tarnungen, Rerolls, TITAN-Abzeichen & Rekorde",Color("7ce8c8")]
	]
	for i in rows.size():
		var ry=338.0+i*52.0
		h.rect(mx,ry,span_w,44.0,Color(1,1,1,0.045 if i%2==0 else 0.02))
		h.rect(mx,ry,3.5,44.0,rows[i][2])
		h._tracked_txt(mx+16.0,ry+27.0,rows[i][0],12,rows[i][2],h.mono,1.8)
		h.txt(mx+268.0,ry+28.0,rows[i][1],h.fit_size(rows[i][1],span_w-286.0,16,12,h.font),Color("eef2f5"),h.font)
	if count<book.PRESTIGE_RANKS or (not g.testing and not g.profile_ready):
		var lock_msg="Noch %d Ränge bis Prestige I"%(book.PRESTIGE_RANKS-count) if count<book.PRESTIGE_RANKS else "Speichern derzeit nicht möglich"
		h.txt(mx,586.0,lock_msg,16,Color("8ea0ae"),h.mono)
	elif g.confirm_prestige:
		h.txt(mx,562.0,"ACHTUNG: Das Zurücksetzen der Ränge ist endgültig.",15,t.danger,h.mono)
		h._summary_sec_btn(mx,580.0,224.0,46.0,"ABBRECHEN","cancel_prestige",t)
		h._menu_primary_cta(mx+244.0,580.0,420.0,46.0,"PRESTIGE I AUSLÖSEN","confirm_prestige",t)
	else:
		h._menu_primary_cta(mx,580.0,320.0,46.0,"PRESTIGE VORBEREITEN","prestige",t)
	h.rect(mx,664.0,span_w,1.0,Color(1,1,1,0.22))
	h._draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)


static func draw_summary(h,g,t):
	var s=g.run_summary
	if s.is_empty():
		s={"location":g.LOCATIONS[g.location],"difficulty":["Leicht","Normal","Schwer"][g.difficulty],"coop":g.coop.last_result,"cleared":g.cleared,"record":maxi(g.high,g.cleared),"new_record":g.cleared>g.high and g.cleared>0,"kills":g.kills,"head_kills":g.head_kills,"boss_kills":g.boss_kills,"damage":roundi(g.run_damage),"revives":g.run_revives,"assists":g.coop.assists if g.coop.last_result else 0,"marks_total":g.career.reward,"marks_rounds":2*g.cleared,"marks_kills":floori(g.kills/10.),"marks_tasks":g.career.extra,"balance_after":g.career.balance,"weapons":[],"unlocks":[],"team":[]}
	var left_edge=-h.ui_offset.x
	var right_edge=1280.0+h.ui_offset.x
	var mx=left_edge+46.0
	var rx_end=right_edge-46.0
	var span_w=rx_end-mx
	h.fill_screen(Color(0.006,0.011,0.018,0.91))
	# Top header matching Main Menu & Waffen-Editor visual language.
	h._draw_sector_badge(mx+20.0,46.0,t)
	var mode_tag=("%s  /  %s  /  %s"%["KOOP-BERICHT" if s.coop else "EINSATZBERICHT",s.location,s.difficulty.to_upper()])
	h._tracked_txt(mx+52.0,51.0,mode_tag,13,Color("c0d0dc"),h.mono,2.4)
	var is_exfil=bool(s.get("exfil",false))
	var is_nuke=bool(s.get("nuke_exfil",false))
	var title_str="TITAN ABGESCHLOSSEN" if is_nuke else ("EVAKUIERT" if is_exfil else "SCHICHTENDE")
	var title_col=Color("ffb43a") if is_nuke else (Color("58e6b8") if is_exfil else Color("f4f1ea"))
	var line_col=Color("ffb43a") if is_nuke else (Color("58e6b8") if is_exfil else (t.accent if s.new_record else t.danger))
	var title_sz=54 if is_nuke else 68
	h.ink(mx-2.0,114.0 if is_nuke else 122.0,title_str,title_sz,title_col,h.heading)
	if is_nuke:
		var bx=mx
		var by=122.0
		h.draw_colored_polygon(PackedVector2Array([Vector2(bx,by),Vector2(bx+186,by),Vector2(bx+176,by+24),Vector2(bx,by+24)]),Color("ffb43a"))
		h.txt(bx+89.0,by+17.0,"+100 % ATOM-EXFIL",13,DARK,h.heading,0.5)
		bx+=194.0
		h.draw_colored_polygon(PackedVector2Array([Vector2(bx,by),Vector2(bx+168,by),Vector2(bx+158,by+24),Vector2(bx,by+24)]),Color("ff5636"))
		h.txt(bx+80.0,by+17.0,"TITAN-ABZEICHEN",13,Color("f4f1ea"),h.heading,0.5)
		bx+=176.0
		if s.new_record:
			h.draw_colored_polygon(PackedVector2Array([Vector2(bx,by),Vector2(bx+148,by),Vector2(bx+138,by+24),Vector2(bx,by+24)]),t.accent)
			h.txt(bx+70.0,by+17.0,"NEUER REKORD",13,DARK,h.heading,0.5)
	else:
		h.rect(mx,132.0,164.0,3.5,line_col)
		var tw_title=h.heading.get_string_size(title_str,HORIZONTAL_ALIGNMENT_LEFT,-1,title_sz).x
		var badge_x=minf(mx+tw_title+22.0,rx_end-500.0)
		if is_exfil:
			h.draw_colored_polygon(PackedVector2Array([Vector2(badge_x,82),Vector2(badge_x+188,82),Vector2(badge_x+178,112),Vector2(badge_x,112)]),Color("58e6b8"))
			h.txt(badge_x+90.0,103.0,"+50 % EVAKUIERUNG",15,DARK,h.heading,0.5)
			badge_x+=198.0
		if s.new_record:
			h.draw_colored_polygon(PackedVector2Array([Vector2(badge_x,82),Vector2(badge_x+152,82),Vector2(badge_x+142,112),Vector2(badge_x,112)]),t.accent)
			h.txt(badge_x+72.0,103.0,"NEUER REKORD",15,DARK,h.heading,0.5)
	if s.coop and g.coop.note!="":
		h.txt(mx+182.0,141.0,g.coop.note,h.fit_size(g.coop.note,520.0,13,10,h.mono),t.accent2,h.mono)
	# Top-right balance & record telemetry.
	h._tracked_txt(rx_end,48.0,"TEST-ACCOUNT" if g.test_account else "GUTHABEN",12,t.accent if g.test_account else Color("a4b6c4"),h.mono,2.2,1.0)
	h.ink(rx_end,86.0,"∞ MARKEN" if g.career.infinite_marks else "%d MARKEN"%g.career.balance,38,t.accent,h.heading,1.0)
	h.txt(rx_end,112.0,"REKORD RUNDE %02d   ·   +%d MARKEN VERDIENT"%[s.record,s.marks_total],12,Color("9fb2c0"),h.mono,1)
	# Clean open 5-column KPI bar (floating typography separated by crisp 1px hairlines).
	var kpi_y=156.0
	var kpi_h=88.0
	h.rect(mx,kpi_y,span_w,1.2,Color(1,1,1,0.30))
	h.rect(mx,kpi_y+kpi_h,span_w,1.2,Color(1,1,1,0.22))
	var boss_lbl="%d Boss" if s.boss_kills==1 else "%d Bosse"
	var kpis=[
		["RUNDEN",str(s.cleared),"Neuer Rekord!" if s.new_record else "Rekord %d"%s.record,t.accent2],
		["ABSCHÜSSE",h.format_num(s.kills),"%d Kopf · "%s.head_kills+(boss_lbl%s.boss_kills),Color("f4f1ea")],
		["SCHADEN",h.format_num(s.damage),("%d Vorlagen"%s.assists if s.coop else "Verursacht"),Color("f4f1ea")],
		["WIEDERBELEBUNGEN",str(s.revives),"Team-Rettungen" if s.coop else "Selbstrettungen",t.accent2 if s.revives>0 else Color("8fa2b0")],
		["MARKEN","+%d"%s.marks_total,("%d R · %d K · %d A · +%d Exfil"%[s.marks_rounds,s.marks_kills,s.marks_tasks,int(s.get("marks_exfil",0))]) if int(s.get("marks_exfil",0))>0 else "%d R · %d K · %d A"%[s.marks_rounds,s.marks_kills,s.marks_tasks],t.accent],
	]
	var kw=span_w/float(kpis.size())
	for i in kpis.size():
		var kx=mx+i*kw
		var k=kpis[i]
		if i>0: h.rect(kx,kpi_y+14.0,1.0,kpi_h-28.0,Color(1,1,1,0.22))
		h._tracked_txt(kx+18.0,kpi_y+24.0,k[0],11,Color("9fb2c0"),h.mono,2.0)
		h.ink(kx+18.0,kpi_y+60.0,k[1],h.fit_size(k[1],kw-32.0,36,22,h.heading),k[3],h.heading)
		h.txt(kx+18.0,kpi_y+78.0,k[2],h.fit_size(k[2],kw-30.0,12,10,h.font),Color("8ea0ae"),h.font)
	# Two clean open detail columns below KPI bar.
	var col_gap=44.0
	var lw=(span_w-col_gap)*0.5
	var lx=mx
	var rx=mx+lw+col_gap
	var body_y=266.0
	var body_h=316.0
	h.rect(mx+lw+col_gap*0.5,body_y,1.0,body_h,Color(1,1,1,0.20))
	# Left Column: Team Breakdown (in Co-op) + Weapon XP Progress.
	var cur_y=body_y+16.0
	var max_weapons=4
	if s.coop and not s.team.is_empty():
		h._tracked_txt(lx,cur_y,"TEAM-ABRECHNUNG",13,t.accent,h.mono,2.2)
		h.txt(lx+lw*0.58,cur_y,"KILLS",11,Color("8ea0ae"),h.mono,1)
		h.txt(lx+lw*0.80,cur_y,"SCHADEN",11,Color("8ea0ae"),h.mono,1)
		h.txt(lx+lw,cur_y,"RETT.",11,Color("8ea0ae"),h.mono,1)
		h.rect(lx,cur_y+8.0,lw,1.0,Color(1,1,1,0.20))
		cur_y+=16.0
		for row_i in mini(4,s.team.size()):
			var m=s.team[row_i]
			h.rect(lx,cur_y,lw,26.0,Color(1,1,1,0.08 if m.me else (0.03 if row_i%2==0 else 0.015)))
			h.rect(lx,cur_y,3.5,26.0,Color(g.coop.Avatar.COLORS[clampi(int(m.slot),0,3)]))
			var nlabel=m.nick+(" (Du)" if m.me else "")
			h.txt(lx+12.0,cur_y+18.0,nlabel,h.fit_size(nlabel,lw*0.46,14,11,h.font),Color("f4f1ea"),h.font)
			h.txt(lx+lw*0.58,cur_y+18.0,str(m.kills),14,Color("f4f1ea"),h.mono,1)
			h.txt(lx+lw*0.80,cur_y+18.0,h.format_num(m.damage),14,Color("f4f1ea"),h.mono,1)
			h.txt(lx+lw-6.0,cur_y+18.0,str(m.revives),14,t.accent2 if m.revives>0 else Color("8ea0ae"),h.mono,1)
			cur_y+=29.0
		cur_y+=14.0
		max_weapons=2
	h._tracked_txt(lx,cur_y,"WAFFENFORTSCHRITT",13,Color("d4dfe8"),h.mono,2.2)
	h.txt(lx+lw,cur_y,"GESPEICHERT IM PROFIL",11,Color("7f92a0"),h.mono,1)
	h.rect(lx,cur_y+8.0,lw,1.0,Color(1,1,1,0.20))
	cur_y+=18.0
	var wlist=s.weapons
	if wlist.is_empty():
		var fallback_id=clampi(g.weapons[0].id if not g.weapons.is_empty() else g.starter,0,R.NAMES.size()-1)
		var fxp=int(g.weapon_xp.get(fallback_id,0))
		var fprog=Arsenal.xp_progress(fxp)
		wlist=[{"id":fallback_id,"name":R.NAMES[fallback_id],"gained":0,"old_level":fprog.level,"new_level":fprog.level,"cur":fprog.cur,"need":fprog.need,"maxed":fprog.maxed}]
	for wi in mini(max_weapons,wlist.size()):
		var w=wlist[wi]
		var rh=56.0 if max_weapons==4 else 52.0
		var leveled=w.new_level>w.old_level
		h.rect(lx,cur_y,lw,rh,Color(1,1,1,0.045 if wi%2==0 else 0.02))
		h.rect(lx,cur_y,3.5,rh,t.accent if leveled else t.accent2)
		h.txt(lx+14.0,cur_y+18.0,w.name,h.fit_size(w.name,lw*0.44,16,12,h.font),Color("f4f1ea"),h.font)
		var lvl_txt=("LVL %d → %d"%[w.old_level,w.new_level]) if leveled else ("LVL %d / %d"%[w.new_level,Arsenal.MAX_LEVEL])
		h.txt(lx+lw-96.0,cur_y+18.0,lvl_txt,13,t.accent if leveled else t.accent2,h.mono,1)
		var xp_txt="+%d XP"%w.gained if w.gained>0 else "0 XP"
		h.txt(lx+lw-10.0,cur_y+18.0,xp_txt,13,t.accent if w.gained>0 else Color("8ea0ae"),h.mono,1)
		var ratio=1.0 if w.maxed else clampf(float(w.cur)/maxf(1.0,float(w.need)),0.0,1.0)
		h.rect(lx+14.0,cur_y+26.0,lw-26.0,4.5,Color(1,1,1,0.14))
		h.rect(lx+14.0,cur_y+26.0,(lw-26.0)*ratio,4.5,t.accent if (w.maxed or leveled) else Color("7ce8c8"))
		var bar_lbl="MAXIMALLEVEL ERREICHT" if w.maxed else ("%d / %d XP bis Level %d"%[w.cur,w.need,w.new_level+1])
		h.txt(lx+14.0,cur_y+rh-6.0,bar_lbl,11,Color("8ea0ae"),h.mono)
		cur_y+=rh+8.0
	if wlist.size()>max_weapons:
		h.txt(lx,body_y+body_h-4.0,"+%d weitere Waffen mit XP-Zuwachs"%[wlist.size()-max_weapons],11,Color("8ea0ae"),h.mono)
	# Right Column: New Unlocks & Milestones.
	h._tracked_txt(rx,body_y+16.0,"FREISCHALTUNGEN & AUFTRÄGE",13,t.accent if not s.unlocks.is_empty() else Color("d4dfe8"),h.mono,2.2)
	h.txt(rx+lw,body_y+16.0,"%d NEU"%s.unlocks.size(),12,t.accent if not s.unlocks.is_empty() else Color("7f92a0"),h.mono,1)
	h.rect(rx,body_y+24.0,lw,1.0,Color(1,1,1,0.20))
	if s.unlocks.is_empty():
		h.txt(rx,body_y+56.0,"Keine neuen Freischaltungen in dieser Partie.",15,Color("8ea0ae"),h.font)
		h._tracked_txt(rx,body_y+98.0,"NÄCHSTE MEILENSTEINE",12,t.accent2,h.mono,2.0)
		var next_lines=[]
		if g.unlocked()<5:
			next_lines.append("Startpistole %s ab Runde %d"%[R.NAMES[g.unlocked()],g.unlocked()*5])
		if not g.career.unlocked(1):
			next_lines.append("Tarnung Gletscher: 50 Abschüsse in einer Partie (Bestwert %d)"%g.career.best[0])
		if not g.career.unlocked(2):
			next_lines.append("Tarnung Glut: Einen Boss besiegen")
		for ti in g.career.TASKS.size():
			var task=g.career.TASKS[ti]
			if g.career.progress[ti]<task[1]:
				next_lines.append("Auftrag %s: %d / %d (+%d Marken)"%[task[0],g.career.progress[ti],task[1],task[2]])
				break
		for ni in mini(4,next_lines.size()):
			var ny=body_y+124.0+ni*38.0
			h.rect(rx,ny-12.0,3.0,24.0,Color(1,1,1,0.26))
			h.txt(rx+14.0,ny+4.0,next_lines[ni],h.fit_size(next_lines[ni],lw-20.0,14,11,h.font),Color("dde6ec"),h.font)
	else:
		var uy=body_y+36.0
		var max_u=6
		for ui in mini(max_u,s.unlocks.size()):
			var u=s.unlocks[ui]
			var tag="AUFSATZ"
			var ucol=t.accent2
			match u.kind:
				"starter": tag="STARTWAFFE"; ucol=t.accent
				"camo": tag="TARNUNG"; ucol=t.accent
				"task": tag="AUFTRAG"; ucol=Color("52e596")
				"badge": tag="ABZEICHEN"; ucol=Color("ffb43a")
			h.rect(rx,uy,lw,38.0,Color(1,1,1,0.045 if ui%2==0 else 0.02))
			h.rect(rx,uy,3.5,38.0,ucol)
			h.rect(rx+12.0,uy+9.0,90.0,20.0,Color(ucol.r,ucol.g,ucol.b,0.16))
			h.txt(rx+57.0,uy+23.0,tag,10,ucol,h.mono,0.5)
			h.txt(rx+114.0,uy+17.0,u.title,h.fit_size(u.title,lw-124.0,14,11,h.font),Color("f4f1ea"),h.font)
			h.txt(rx+114.0,uy+33.0,u.detail,h.fit_size(u.detail,lw-124.0,11,9,h.mono),Color("8ea0ae"),h.mono)
			uy+=43.0
		if s.unlocks.size()>max_u:
			h.txt(rx,body_y+body_h-4.0,"+%d weitere Freischaltungen im Profil gespeichert"%[s.unlocks.size()-max_u],11,t.accent2,h.mono)
	# Bottom Action Bar (strict 3-button order preserved for phase6 keyboard flow: restart/party, menu, career!).
	h.rect(mx,598.0,span_w,1.0,Color(1,1,1,0.22))
	var act_y=616.0
	var btn_h=46.0
	var primary_w=318.0
	var sec_w=minf(280.0,(span_w-primary_w-48.0)*0.5)
	h._menu_primary_cta(mx,act_y,primary_w,btn_h,"NEUE LOBBY" if s.coop else "NEUE PARTIE","net/party" if s.coop else "restart",t)
	h._summary_sec_btn(mx+primary_w+24.0,act_y,sec_w,btn_h,"HAUPTMENÜ","menu",t)
	h._summary_sec_btn(rx_end-sec_w,act_y,sec_w,btn_h,"KARRIERE  ·  "+("∞ M" if g.career.infinite_marks else "%d M"%g.career.balance),"career",t)
	h.txt(mx,692.0,"↑ ↓ / Tab  Wählen   ·   Enter  Bestätigen   ·   Esc  Hauptmenü",12,Color("7f92a0"),h.mono)


static func draw_active_bonuses(h,g,t):
	var list=[]
	for id in 24:
		for tier in 4:
			var copies=g.levels[id] if tier==0 else g.augments.counts[id*3+tier-1]
			if copies: list.append([id,tier,copies])
	var rows=list.size()
	var pages=maxi(1,ceili(rows/float(h.AUG_PAGE_SIZE)))
	h.augment_page=posmod(h.augment_page,pages)
	var active_buffs=[]
	for id in g.buffs.size():
		if g.buffs[id]: active_buffs.append([id,g.buffs[id]])
	if rows==0 and g.wave<5 and active_buffs.is_empty(): return
	var right_edge=1280.0+h.ui_offset.x
	var bx=maxf(440.0,right_edge-640.0)
	var bw=right_edge-46.0-bx
	var buff_rows=maxi(1,ceili(active_buffs.size()/2.0))
	var aug_y=214.0+buff_rows*24.0
	var panel_h=minf(510.0,(aug_y-146.0)+74.0+clampi(rows,1,h.AUG_PAGE_SIZE)*34.0)
	h.rect(bx-22.0,146.0,bw+40.0,panel_h,Color(0.008,0.014,0.022,0.74))
	h.rect(bx-22.0,146.0,bw+40.0,1.0,Color(1,1,1,0.18))
	h.rect(bx-22.0,146.0+panel_h,bw+40.0,1.0,Color(1,1,1,0.14))
	h.rect(bx-22.0,146.0,2.5,panel_h,Color(t.accent.r,t.accent.g,t.accent.b,0.55))
	h._tracked_txt(bx,172.0,"ZOMBIE-BONI  /  BIS SCHICHTENDE",13,t.danger,h.mono,2.2)
	h.rect(bx,182.0,bw,1.0,Color(t.danger.r,t.danger.g,t.danger.b,0.45))
	if active_buffs.is_empty():
		h.txt(bx,208.0,"Der erste Zombie-Bonus startet ab Runde 5.",14,Color("a4b6c4"),h.font)
	else:
		for bi in active_buffs.size():
			var id=active_buffs[bi][0]
			var label=R.THREATS[id][0]+"  "+R.buff_label(id,active_buffs[bi][1])
			h.txt(bx+(bi%2)*(bw*0.5),208.0+floori(bi/2.)*24.0,label,14,Color("edf2f6"),h.font)
	h._tracked_txt(bx,aug_y,"AKTIVE AUGMENTS",13,t.accent,h.mono,2.2)
	if pages>1:
		h.txt(bx+bw,aug_y,"Mausrad  ·  Bild ↑ ↓  ·  LB/RB     %d / %d"%[h.augment_page+1,pages],12,t.accent2,h.mono,1)
	h.rect(bx,aug_y+10.0,bw,1.0,Color(1,1,1,0.20))
	var y=aug_y+34.0
	if rows==0:
		h.txt(bx,y,"Noch keine Augments gewählt.",14,Color("8ea0ae"),h.font)
		y+=24.0
	else:
		for entry in list.slice(h.augment_page*h.AUG_PAGE_SIZE,(h.augment_page+1)*h.AUG_PAGE_SIZE):
			var id=entry[0]
			var tier=entry[1]
			var data=R.card(id,g.element,tier)
			var col=Color(Aug.COLORS[tier])
			var title=data[0]+(" ×%d"%entry[2] if entry[2]>1 else "")
			h.rect(bx,y-12,3,28,col)
			h.txt(bx+12,y,title,15,col,h.font)
			var label=Aug.NAMES[tier] if tier==0 else R.card(id,g.element)[0]+"  ·  "+Aug.NAMES[tier]
			h.txt(bx+bw,y,label,12,col,h.mono,1)
			h.txt(bx+12,y+15,data[1],h.fit_size(data[1],bw-18,13,10,h.font),Color("edf2f6"),h.font)
			y+=34
	h.txt(bx,y+10.0,"Abschüsse heilen zusammen höchstens %d LP pro Sekunde."%Aug.KILL_HEAL_LIMIT,12,Color("8ea0ae"),h.font)
