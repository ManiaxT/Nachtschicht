extends Control
const R=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const LIGHT=Color("f3eddc")
const ORANGE=Color("edbf77")
const MINT=Color("9ee6ee")
const MUTED=Color("a7bbc1")
const DARK=Color("0b191f")
const PANEL=Color("101f27f2")
const GOLD=Color("f1c880")
const BLOOD=Color("e15148")
const ICE=Color("99dbe3")
const INK=Color("090e17")
const CLASS_SHORT=["PISTOLE","SMG","SCHROT","STURM","PRÄZISION","MG","SPEZIAL"]
var game
var heading=SystemFont.new()
var font=SystemFont.new()
var mono=SystemFont.new()
var serif=SystemFont.new()
var buttons=[]
var drag=""
var map_scale=1.
var map_origin=Vector2.ZERO
var mist:GradientTexture2D
var scrim_l:GradientTexture2D
var scrim_r:GradientTexture2D
var ability_was_ready=[true,true,true]
var ability_flash=[0.0,0.0,0.0]

func _ready():
	serif.font_names=PackedStringArray(["Cambria","Georgia","Times New Roman"])
	serif.font_weight=700
	heading.font_names=PackedStringArray(["Impact","Bahnschrift","Arial"])
	font.font_names=PackedStringArray(["Segoe UI","Arial"])
	mono.font_names=PackedStringArray(["Consolas","Courier New"])
	mono.font_weight=700
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _process(dt):
	for i in 3:
		ability_flash[i]=maxf(0.0,ability_flash[i]-dt*2.2)
	if game and game.state=="fight":
		var ready_now=[game.dash_cooldown<=0.0,game.pulse_cooldown<=0.0,game.slide_cooldown<=0.0]
		for i in 3:
			if ready_now[i] and not ability_was_ready[i]:
				ability_flash[i]=1.0
			ability_was_ready[i]=ready_now[i]
	queue_redraw()

func theme(g=null):
	if g==null: g=game
	if g and g.town:
		return {
			"style":"town",
			"accent":Color("ffb946"),
			"accent2":Color("52e5d4"),
			"bg":Color("0d2327eb"),
			"bg_hi":Color("183d44f2"),
			"border":Color("e8dbb8"),
			"border_dim":Color("3f6e72"),
			"overlay":Color("07171be0"),
			"text":Color("faf3e0"),
			"muted":Color("a5c5c7"),
			"danger":Color("ef4d3e"),
			"bar_bg":Color("26181ae8"),
			"menu_tint":Color(0.030,0.088,0.096,1.0),
			"tag":"TESTGELÄNDE   ·   NEVADA 1957"
		}
	if g and g.winter:
		return {
			"style":"winter",
			"accent":Color("f2cb7c"),
			"accent2":Color("82ebf5"),
			"bg":Color("0b1525eb"),
			"bg_hi":Color("172844f2"),
			"border":Color("c9a663"),
			"border_dim":Color("3e5270"),
			"overlay":Color("050c19e2"),
			"text":Color("f3f6fb"),
			"muted":Color("9cb3cc"),
			"danger":Color("de4648"),
			"bar_bg":Color("211524e8"),
			"menu_tint":Color(0.024,0.048,0.095,1.0),
			"tag":"BERGWACHT   ·   FESTUNG SEKTOR 12"
		}
	return {
		"style":"harbor",
		"accent":Color("f79640"),
		"accent2":Color("57ded2"),
		"bg":Color("0a171feb"),
		"bg_hi":Color("142b38f2"),
		"border":Color("6c8e9c"),
		"border_dim":Color("324d59"),
		"overlay":Color("041016e2"),
		"text":Color("ebf2f2"),
		"muted":Color("8faeb8"),
		"danger":Color("e84c3d"),
		"bar_bg":Color("24181ce8"),
		"menu_tint":Color(0.018,0.053,0.071,1.0),
		"tag":"KÜSTENSCHUTZ   ·   HAFEN SEKTOR 07"
	}

func rect(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)

func txt(x,y,s,sz=18,c=LIGHT,f=null,alignment=0):
	if not f: f=font
	var w=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	draw_string(f,Vector2(roundf(x-w*alignment),y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func fit_size(s,max_w,base_sz,min_sz,f):
	var sz=base_sz
	while sz>min_sz and f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>max_w:
		sz-=1
	return sz

func chamfer_poly(x,y,w,h,cut=10.0):
	var c=minf(cut,minf(w,h)*0.4)
	return PackedVector2Array([
		Vector2(x+c,y),Vector2(x+w-c,y),
		Vector2(x+w,y+c),Vector2(x+w,y+h-c),
		Vector2(x+w-c,y+h),Vector2(x+c,y+h),
		Vector2(x,y+h-c),Vector2(x,y+c)
	])

func closed_poly(poly):
	var out=poly.duplicate()
	out.append(poly[0])
	return out

func diamond(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func styled_panel(x,y,w,h,t,hi=false,rim=null,cut=10.0):
	var poly=chamfer_poly(x,y,w,h,cut)
	draw_colored_polygon(poly,t.bg_hi if hi else t.bg)
	# Subtle upper glass sheen for depth.
	var sheen_h=minf(h*0.36,42.0)
	draw_colored_polygon(chamfer_poly(x+2,y+2,w-4,sheen_h,maxf(2.0,cut-2.0)),Color(1,1,1,0.05 if hi else 0.03))
	var edge=rim if rim!=null else (t.accent if hi else t.border)
	draw_polyline(closed_poly(poly),Color(edge.r,edge.g,edge.b,0.92 if hi else 0.78),1.8 if hi else 1.4,true)
	if cut>=6.0 and w>60 and h>36:
		var inner=chamfer_poly(x+4,y+4,w-8,h-8,maxf(2.0,cut-3.0))
		draw_polyline(closed_poly(inner),Color(t.border_dim.r,t.border_dim.g,t.border_dim.b,0.55),1.0,true)
	# Map-specific panel ornamentation.
	if t.style=="town":
		# 1950s cream/chrome corner rivets and retro boomerang top accent bar.
		var bw=minf(68.0,w*0.26)
		rect(x+cut+6,y+1,bw,3,t.accent2 if hi else t.accent)
		if w>80 and h>48:
			for rp in [Vector2(x+9,y+9),Vector2(x+w-9,y+9),Vector2(x+9,y+h-9),Vector2(x+w-9,y+h-9)]:
				draw_circle(rp,2.1,t.border)
	elif t.style=="winter":
		# Stepped brass fortress brackets & diamond corner clasps.
		var bl=minf(14.0,minf(w,h)*0.22)
		for cs in [[x,y,1,1],[x+w,y,-1,1],[x,y+h,1,-1],[x+w,y+h,-1,-1]]:
			var p0=Vector2(cs[0]+cs[2]*2,cs[1]+cs[3]*2)
			draw_line(p0,p0+Vector2(cs[2]*bl,0),edge,2.0,true)
			draw_line(p0,p0+Vector2(0,cs[3]*bl),edge,2.0,true)
		if h>44:
			draw_line(Vector2(x+cut+8,y+2),Vector2(x+w-cut-8,y+2),Color(t.accent2.r,t.accent2.g,t.accent2.b,0.36),1.2,true)
			diamond(Vector2(x+w*0.5,y),4.0,edge)
	else:
		# Harbor riveted corners + subtle 45° diagonal industrial warning ticks top-right.
		if w>90 and h>42:
			for k in 4:
				var sx=x+w-cut-16-k*9
				draw_line(Vector2(sx,y+8),Vector2(sx+5,y+3),Color(t.accent.r,t.accent.g,t.accent.b,0.65),2.2,true)
		for rp in [Vector2(x+8,y+8),Vector2(x+w-8,y+h-8)]:
			draw_circle(rp,1.8,t.accent2 if hi else t.border)

func keycap(x,y,label,t,active=false,w_pad=16.0):
	var s=str(label)
	var tw=mono.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
	var kw=maxf(24.0,tw+w_pad)
	var kh=22.0
	var poly=chamfer_poly(x,y,kw,kh,4.0)
	draw_colored_polygon(poly,t.accent if active else Color(t.bg_hi.r,t.bg_hi.g,t.bg_hi.b,0.94))
	draw_polyline(closed_poly(poly),t.accent if active else t.border,1.2,true)
	txt(x+kw*0.5,y+15.5,s,12,DARK if active else t.text,mono,0.5)
	return kw

func btn(x,y,w,h,s,action,selected=false):
	var t=theme(game)
	var b=Rect2(x,y,w,h)
	var hover=b.has_point(get_local_mouse_position()) if game.pad_index<0 else buttons.size()==game.pad_index
	var poly=PackedVector2Array([Vector2(x,y),Vector2(x+w-10,y),Vector2(x+w,y+10),Vector2(x+w,y+h),Vector2(x+10,y+h),Vector2(x,y+h-10)])
	var bg=t.accent if selected else t.bg
	if hover: bg=t.accent2
	draw_colored_polygon(poly,bg)
	draw_polyline(closed_poly(poly),LIGHT if hover or selected else t.border_dim,1.6 if hover or selected else 1.2,true)
	if not hover and not selected:
		rect(x+2,y+6,3,h-18,t.accent)
		if t.style=="winter":
			diamond(Vector2(x+4,y+h*0.5),3.2,t.accent)
		elif t.style=="harbor":
			draw_line(Vector2(x+w-18,y+2),Vector2(x+w-12,y+8),Color(t.accent.r,t.accent.g,t.accent.b,0.6),2.0,true)
		elif t.style=="town":
			draw_circle(Vector2(x+w-34,y+h*0.5),2.0,Color(t.border.r,t.border.g,t.border.b,0.5))
	var fsz=fit_size(s,w-56,19,15,mono)
	txt(x+18,y+h*0.5+7,s,fsz,DARK if selected or hover else t.text,mono)
	txt(x+w-16,y+h*0.5+7,"›",24,DARK if selected or hover else t.accent2,font,1)
	buttons.append([b,action])

func click(p):
	var g=game
	for item in buttons:
		if not item[0].has_point(p): continue
		var act=item[1]
		if g.state=="controls":
			var c=g.controls
			if act.begins_with("bind/"):
				c.capture=act.trim_prefix("bind/")
				c.note=""
			elif act=="return": g.close_controls()
			elif act=="reset": c.reset(); g.save()
			elif act.begins_with("drag"):
				drag=act.trim_prefix("drag")
				move_slider(p.x)
				if g.pad_index>=0: drag=""; g.save()
			else:
				var id=act.left(-1)
				c.adjust(id,c.get(id)+(0.05 if act.ends_with("+") else -0.05))
				g.save()
			return true
		if g.state=="editor":
			if act=="ed_close": g.close_editor()
			elif act=="ed_strip":
				g.strip_attachments(g.editor_weapon)
				g.audio.play_sfx("draw",0.85)
				g.rebuild_editor_preview()
			elif act=="ed_starter":
				if g.editor_weapon<5 and g.editor_weapon<g.unlocked():
					g.starter=g.editor_weapon
					g.save()
					g.audio.play_sfx("buy",1.1)
			elif act.begins_with("ed_grp/"):
				g.editor_group=int(act.trim_prefix("ed_grp/"))
				g.editor_weapon=Arsenal.group_ids(g.editor_group)[0]
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.0)
			elif act.begins_with("ed_wpn/"):
				g.editor_weapon=int(act.trim_prefix("ed_wpn/"))
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.05)
			elif act.begins_with("ed_slot/"):
				g.editor_slot=act.trim_prefix("ed_slot/")
				g.editor_hover=-1
				g.audio.play_sfx("draw",0.95)
			elif act.begins_with("ed_att/"):
				var att_id=int(act.trim_prefix("ed_att/"))
				if g.equip_attachment(g.editor_weapon,g.editor_slot,att_id):
					g.audio.play_sfx("buy",1.08)
					g.rebuild_editor_preview()
				else:
					g.audio.play_sfx("draw",0.55)
			buttons=[]
			return true
		match act:
			"location":
				g.location=(g.location+1)%g.LOCATIONS.size()
				g.save()
				g.menu()
			"endless": g.start(true)
			"story": g.start(false)
			"editor": g.open_editor()
			"menu": g.menu()
			"help": g.change("help")
			"resume": g.change(g.previous)
			"restart": g.start(g.endless)
			"quit": g.get_tree().quit()
			"difficulty": g.difficulty=(g.difficulty+1)%3; g.save()
			"element": g.element=(g.element+1)%5; g.save()
			"starter": g.starter=(g.starter+1)%g.unlocked(); g.save()
			"detail": g.high_detail=not g.high_detail; g.yard.set_detail(g.high_detail); g.save()
			"controls": g.open_controls()
			"laut": g.loudness=fmod(snappedf(g.loudness+0.2,0.2),1.2); g.audio.volume=g.loudness; g.save()
			"music_vol": g.music_volume=fmod(snappedf(g.music_volume+0.2,0.2),1.2); g.audio.music_volume=0.0 if g.testing else g.music_volume; g.save()
			"music_dir": g.audio.open_music_folder()
			"music_reload": g.audio.reload_music()
			"music_next": g.audio.next_track()
			_: g.choice(act)
		buttons=[]
		return true
	return false

func move_slider(x):
	if drag=="": return
	var first=drag=="sens"
	var start=135.0 if first else 718.0
	var max_value=4.0 if first else 1.5
	game.controls.adjust(drag,lerpf(0.1,max_value,clampf((x-start)/391.0,0,1)))

func slider(x,id,label,value,maximum,t):
	var y=157
	txt(x,128,label,19,t.text)
	txt(x+501,128,"%.2f ×"%value,19,t.accent,mono,1)
	var a=x+55
	var b=a+391
	var center=lerpf(a,b,(value-0.1)/(maximum-0.1))
	rect(a,y-2,391,4,t.border_dim)
	rect(a,y-2,center-a,4,t.accent)
	for i in 2:
		var r=Rect2(x+461*i,y-16,40,32)
		var focus=buttons.size()==game.pad_index if game.pad_index>=0 else r.has_point(get_local_mouse_position())
		rect(r.position.x,r.position.y,40,32,t.accent if focus else t.bg_hi)
		draw_rect(r,t.border_dim,false,1.2)
		txt(r.position.x+20,y+7,"+" if i else "−",22,DARK if focus else t.text,mono,0.5)
		buttons.append([r,id+("+" if i else "-")])
	draw_circle(Vector2(center,y),9,INK)
	draw_circle(Vector2(center,y),7,t.text if drag==id else t.accent)
	buttons.append([Rect2(a-10,y-14,411,28),"drag"+id])

func bindings(g):
	var t=theme(g)
	var ctrl=g.controls
	styled_panel(54,28,1172,664,t,false,t.border,14.0)
	txt(80,76,"STEUERUNG",47,t.text,heading)
	txt(1164,70,"TASTATUR   /   MAUS",16,t.accent,mono,1)
	slider(80,"sens","Empfindlichkeit",ctrl.sens,4.0,t)
	slider(663,"aim","Faktor beim Zielen",ctrl.aim,1.5,t)
	for i in ctrl.DEFAULTS.size():
		var action=ctrl.DEFAULTS.keys()[i]
		var x=80+583*int(i>=12)
		var y=192+(i%12)*32
		var r=Rect2(x,y,501,31)
		var focus=buttons.size()==g.pad_index if g.pad_index>=0 else r.has_point(get_local_mouse_position())
		var capture=ctrl.capture==action
		if capture or focus: rect(x,y,501,31,t.bg_hi)
		rect(x,y+31,501,1,t.border_dim)
		txt(x+10,y+23,ctrl.NAMES[action],17,t.text)
		var label="Taste drücken …" if capture else ctrl.label(action)
		txt(x+485,y+23,label,16,t.accent2 if capture else t.accent,mono,1)
		buttons.append([r,"bind/"+action])
	txt(80,605,"Esc bricht die Eingabe ab" if ctrl.capture!="" else (ctrl.note if ctrl.note!="" else "Aktion anklicken und Taste drücken. Bereits belegte Tasten werden getauscht."),16,t.muted)
	btn(80,622,237,48,"Zurück","return",true)
	btn(832,622,332,48,"Standard wiederherstellen","reset")

func header(x,y,t=null):
	if t==null: t=theme(game)
	if t.style=="town":
		# Retro atomic starburst emblem mark.
		var c=Vector2(x+22,y-9)
		for i in 4:
			var d=Vector2.RIGHT.rotated(i*PI*0.25)
			draw_line(c-d*12,c+d*12,t.accent,2.2 if i%2==0 else 1.4,true)
		draw_circle(c,4.5,t.danger)
		draw_arc(c,15.0,0,TAU,24,t.accent2,1.2,true)
	elif t.style=="winter":
		for i in 3:
			diamond(Vector2(x+8+i*14,y-9),5.0 if i==1 else 3.5,t.accent if i==1 else t.accent2)
	else:
		for i in 4:
			draw_line(Vector2(x+i*10,y),Vector2(x+i*10+8,y-18),t.accent,4.5)
	txt(x+54,y-2,t.tag,15,t.accent2,mono)

func menu(g):
	var t=theme(g)
	var mt=t.menu_tint
	for i in range(84):
		rect(i*12,0,12,720,Color(mt.r,mt.g,mt.b,clampf(1.14-i/80.0,0,0.97)))
	header(71,82,t)
	ink(65,191,"NACHTSCHICHT",92,t.text,heading)
	rect(73,198,394,3,t.accent)
	rect(73,201,110,2,t.accent2)
	# Exact button coordinates preserved for check_controls (Steuerung & Maus at 73,562,394,43).
	btn(73,207,394,42,"Karte   /   "+g.LOCATIONS[g.location],"location")
	btn(73,258,394,48,"ENDLOS","endless",true)
	txt(74,325,"Überlebe so viele Runden wie möglich.",16,t.text)
	btn(73,336,394,44,"FUNKSPUR","story")
	txt(74,399,"Entschlüssle das Signal und besiege seinen Ursprung.",16,t.text)
	btn(73,412,394,44,"WAFFEN-EDITOR   /   GUNSMITH","editor")
	btn(73,464,190,41,["Leicht","Normal","Schwer"][g.difficulty],"difficulty")
	btn(275,464,192,41,R.ELEMENTS[g.element],"element")
	btn(73,513,394,41,"Start   /   "+R.NAMES[g.starter]+"     "+str(g.unlocked())+"/5","starter")
	btn(73,562,394,43,"Steuerung & Maus","controls")
	btn(73,614,190,43,"Anleitung","help")
	btn(275,614,192,43,"Beenden","quit")
	styled_panel(68,668,404,34,t,false,t.border_dim,6.0)
	txt(84,691,"BESTE RUNDE   ·   ENDLOS  %02d    FUNKSPUR  %02d"%[g.records.get(g.key_id(true),0),g.records.get(g.key_id(false),0)],14,t.accent2,mono)
	# Bottom-right custom MP3 music bar widget (keeps left column & zombie clear).
	styled_panel(816,634,438,68,t,false,t.border,9.0)
	var mtitle="♪  "+(g.audio.current_track if g.audio.current_track!="" else "Eigene MP3 in music/menu & music/game")
	txt(832,654,mtitle,fit_size(mtitle,406,12,10,mono),t.accent2 if g.audio.current_track!="" else t.muted,mono)
	var mvol="Musik %d%%"%roundi(g.music_volume*100)
	if g.audio.current_playlist.size()>1:
		tab_btn(823,664,114,28,mvol,"music_vol",g.music_volume>0.01,"",t)
		tab_btn(943,664,92,28,"Ordner","music_dir",false,"",t)
		tab_btn(1041,664,108,28,"Neu laden","music_reload",false,"",t)
		tab_btn(1155,664,92,28,"Weiter ›","music_next",false,"",t)
	else:
		tab_btn(826,664,138,28,mvol,"music_vol",g.music_volume>0.01,"",t)
		tab_btn(970,664,132,28,"Ordner","music_dir",false,"",t)
		tab_btn(1108,664,136,28,"Neu laden","music_reload",false,"",t)

func tab_btn(x,y,w,h,s,action,selected=false,sub="",t=null):
	if t==null: t=theme(game)
	var b=Rect2(x,y,w,h)
	var hover=b.has_point(get_local_mouse_position())
	var bg=t.accent if selected else (t.bg_hi if hover else t.bg)
	var poly=chamfer_poly(x,y,w,h,5.0)
	draw_colored_polygon(poly,bg)
	draw_polyline(closed_poly(poly),t.accent2 if hover and not selected else (t.border if selected else t.border_dim),1.2,true)
	rect(x+3,y+h-3,w-6,2,t.accent2 if hover and not selected else (DARK if selected else t.border_dim))
	if sub=="":
		txt(x+w*.5,y+h*.5+5,s,13,DARK if selected else t.text,mono,.5)
	else:
		txt(x+10,y+16,s,12,DARK if selected else t.accent,mono)
		txt(x+10,y+31,sub,11,DARK if selected else t.muted,font)
	buttons.append([b,action])

func draw_editor(g):
	var t=theme(g)
	var mouse=get_local_mouse_position()
	rect(0,0,1280,76,Color(t.bg.r*0.7,t.bg.g*0.7,t.bg.b*0.7,0.96))
	rect(0,75,1280,1.5,t.border_dim)
	styled_panel(20,86,260,390,t,false,t.border_dim,10.0)
	styled_panel(940,86,320,390,t,false,t.border_dim,10.0)
	styled_panel(20,486,1240,222,t,false,t.border_dim,10.0)
	var sx=290; var sy=86; var sw=640; var sh=390
	for c in [[sx,sy,1,1],[sx+sw,sy,-1,1],[sx,sy+sh,1,-1],[sx+sw,sy+sh,-1,-1]]:
		rect(c[0]+(0 if c[2]>0 else -22),c[1],22,2.5,t.accent2)
		rect(c[0]+(0 if c[2]>0 else -2.5),c[1]+(0 if c[3]>0 else -22),2.5,22,t.accent2)
	txt(26,52,"WAFFEN-EDITOR",36,t.text,heading)
	txt(28,68,"BO4 / MW   ·   GUNSMITH",11,t.accent2,mono)
	for grp in CLASS_SHORT.size():
		tab_btn(336+grp*112,18,106,38,CLASS_SHORT[grp],"ed_grp/"+str(grp),g.editor_group==grp,"",t)
	tab_btn(1134,18,126,38,"ZURÜCK","ed_close",false,"",t)
	var ids=Arsenal.group_ids(g.editor_group)
	for idx in ids.size():
		var wid=ids[idx]
		var wx=28; var wy=94+idx*62; var ww=244; var wh=56
		var r=Rect2(wx,wy,ww,wh)
		var hover=r.has_point(mouse)
		var sel=wid==g.editor_weapon
		rect(wx,wy,ww,wh,t.bg_hi if sel or hover else Color(t.bg.r,t.bg.g,t.bg.b,0.8))
		rect(wx,wy,3,wh,t.accent if sel else (t.accent2 if hover else t.border_dim))
		var xp=int(g.weapon_xp.get(wid,0))
		var prog=Arsenal.xp_progress(xp)
		var spec=Arsenal.spec(wid)
		var cur_load=g.weapon_loadout(wid)
		var eq_n=Arsenal.equipped_count(cur_load)
		txt(wx+10,wy+20,R.NAMES[wid],16,t.accent if sel else t.text,font)
		txt(wx+ww-8,wy+19,"LVL %d"%prog.level,13,t.accent2,mono,1)
		txt(wx+10,wy+36,spec.tag,11,t.muted,font)
		txt(wx+ww-8,wy+36,"%d/5"%eq_n,11,t.accent if eq_n>0 else t.muted,mono,1)
		rect(wx+10,wy+46,ww-20,3,t.bar_bg)
		var ratio=1.0 if prog.maxed else clampf(float(prog.cur)/maxf(1.0,float(prog.need)),0.0,1.0)
		rect(wx+10,wy+46,(ww-20)*ratio,3,t.accent if prog.maxed else t.accent2)
		buttons.append([r,"ed_wpn/"+str(wid)])
	var w_id=g.editor_weapon
	var w_spec=Arsenal.spec(w_id)
	var w_xp=int(g.weapon_xp.get(w_id,0))
	var w_prog=Arsenal.xp_progress(w_xp)
	ink(sx+16,sy+34,R.NAMES[w_id].to_upper(),28,t.text,heading)
	ink(sx+17,sy+52,R.CLASS_NAMES[R.gun(w_id).group].to_upper()+"   ·   "+w_spec.tag,13,t.accent2,mono)
	ink(sx+sw-16,sy+28,"LVL %d / %d"%[w_prog.level,Arsenal.MAX_LEVEL],16,t.accent,mono,1)
	var xp_label="MAX LEVEL" if w_prog.maxed else ("%d / %d XP"%[w_prog.cur,w_prog.need])
	ink(sx+sw-16,sy+45,xp_label,11,t.muted,mono,1)
	rect(sx+sw-176,sy+52,160,5,t.bar_bg)
	var xp_ratio=1.0 if w_prog.maxed else clampf(float(w_prog.cur)/maxf(1.0,float(w_prog.need)),0.0,1.0)
	rect(sx+sw-176,sy+52,160*xp_ratio,5,t.accent)
	ink(sx+16,sy+sh-14,"Ziehen: Drehen  ·  Mausrad: Zoom  ·  R: Reset  ·  Esc: Zurück",12,t.muted,mono)
	var active_load=g.weapon_loadout(w_id)
	for s_idx in Arsenal.SLOTS.size():
		var sl=Arsenal.SLOTS[s_idx]
		var eq_opt=Arsenal.option_by_id(w_id,sl,active_load[sl])
		tab_btn(32+s_idx*204,496,196,38,Arsenal.SLOT_NAMES[sl].to_upper(),"ed_slot/"+sl,g.editor_slot==sl,eq_opt.name,t)
	tab_btn(1068,496,180,38,"ALLE ENTFERNEN","ed_strip",false,"",t)
	var opts=Arsenal.options_for(w_id,g.editor_slot)
	var hovered_opt=null
	g.editor_hover=-1
	for o_idx in opts.size():
		var opt=opts[o_idx]
		var cx=32+o_idx*244; var cy=544; var cw=236; var ch=152
		var r=Rect2(cx,cy,cw,ch)
		var hover=r.has_point(mouse)
		if hover:
			g.editor_hover=opt.id
			hovered_opt=opt
		var unlocked=opt.req<=w_prog.level
		var equipped=active_load[g.editor_slot]==opt.id
		styled_panel(cx,cy,cw,ch,t,equipped or (hover and unlocked),t.accent if equipped else (t.accent2 if hover and unlocked else (t.border_dim if unlocked else t.danger)),7.0)
		rect(cx+4,cy,cw-8,4,t.accent if equipped else (t.accent2 if unlocked and hover else (t.border_dim if unlocked else t.danger)))
		txt(cx+12,cy+28,opt.name,16,t.text if unlocked else t.muted,font)
		var status_txt="AUSGERÜSTET" if equipped else ("BEREIT" if unlocked else "LVL %d NÖTIG"%opt.req)
		var status_col=t.accent if equipped else (t.accent2 if unlocked else t.danger)
		txt(cx+12,cy+48,status_txt,12,status_col,mono)
		draw_multiline_string(font,Vector2(cx+12,cy+72),opt.desc,HORIZONTAL_ALIGNMENT_LEFT,cw-24,13,-1,t.text if unlocked else t.muted)
		if not unlocked: txt(cx+12,cy+ch-14,"Durch Abschüsse freischalten",11,t.muted,font)
		elif equipped: txt(cx+12,cy+ch-14,"Aktiv im Durchlauf",11,t.accent,font)
		else: txt(cx+12,cy+ch-14,"Klicken zum Ausrüsten",11,t.accent2,font)
		buttons.append([r,"ed_att/"+str(opt.id)])
	var preview_load=active_load.duplicate()
	if hovered_opt!=null: preview_load[g.editor_slot]=hovered_opt.id
	var base_gun=R.gun(w_id)
	var bars=Arsenal.stat_bars(base_gun,preview_load)
	txt(956,114,"WAFFENWERTE",17,t.text,heading)
	txt(1244,113,("VORSCHAU" if hovered_opt!=null else "%d / 5 AUFSÄTZE"%Arsenal.equipped_count(active_load)),11,t.accent2 if hovered_opt!=null else t.accent,mono,1)
	rect(956,124,288,1,t.border_dim)
	for b_idx in bars.size():
		var st=bars[b_idx]
		var by=148+b_idx*32
		txt(956,by,st.name,11,t.muted,mono)
		txt(1244,by,st.text,11,t.text,mono,1)
		rect(956,by+6,288,8,t.bar_bg)
		var bw=288.0*st.base
		var cw=288.0*st.cur
		rect(956,by+6,minf(bw,cw),8,Color("5a7e8f"))
		if cw>bw+0.5: rect(956+bw,by+6,cw-bw,8,Color("4ce09a"))
		elif cw<bw-0.5: rect(956+cw,by+6,bw-cw,8,t.danger)
	rect(956,342,288,1,t.border_dim)
	if hovered_opt!=null:
		txt(956,364,hovered_opt.name.to_upper(),13,t.accent if hovered_opt.req<=w_prog.level else t.danger,mono)
		draw_multiline_string(font,Vector2(956,384),hovered_opt.desc,HORIZONTAL_ALIGNMENT_LEFT,288,12,-1,t.text)
	else:
		txt(956,364,"FORTSCHRITT",12,t.accent2,mono)
		draw_multiline_string(font,Vector2(956,384),"Jede Waffe startet auf Level 1 ohne Aufsätze. Abschüsse bringen XP für Visiere, Mündungen, Griffe, Magazine und Schäfte.",HORIZONTAL_ALIGNMENT_LEFT,288,12,-1,t.muted)
	if w_id<5 and w_id<g.unlocked():
		var is_start=g.starter==w_id
		tab_btn(956,426,288,38,"AKTIVE STARTWAFFE" if is_start else "ALS STARTWAFFE WÄHLEN","ed_starter",is_start,"",t)

func projected(q):
	return map_origin+q*map_scale

func draw_map(g):
	var t=theme(g)
	var yard=g.yard
	var plan=yard.layout
	var extent=plan.courts.bounds[0]
	for bounds in plan.courts.bounds: extent=extent.merge(bounds)
	map_scale=minf(510./extent.size.x,496./extent.size.y)
	map_origin=Vector2(367,370)-extent.get_center()*map_scale
	var here=g.last_room
	var floor_open=Color("2a6668") if t.style=="town" else (Color("24415e") if t.style=="winter" else Color("2a575e"))
	var floor_closed=Color("1d2d3a")
	styled_panel(65,30,1150,660,t,false,t.border,14.0)
	txt(98,82,g.LOCATIONS[g.location].to_upper(),36,t.text,heading)
	txt(624,78,"FUNK   "+(g.code_text() if yard.power else "KEIN STROM"),15,t.accent if yard.power else t.danger,mono,1)
	rect(96,96,1091,1.5,t.border_dim)
	rect(646,114,1.5,524,t.border_dim)
	if g.town:
		yard.draw_plan(self,here)
	else:
		for key in plan.spans:
			var data=plan.spans[key]
			var open=key.y in yard.opened
			var edge=PackedVector2Array()
			var route=PackedVector2Array()
			for n in data.points.size():
				var side=data.normals[n].orthogonal()*data.width[n]
				edge.append(projected(data.points[n]+side))
				route.append(projected(data.points[n]))
			for n in range(data.points.size()-1,-1,-1):
				edge.append(projected(data.points[n]-data.normals[n].orthogonal()*data.width[n]))
			draw_colored_polygon(edge,floor_open if open else floor_closed)
			draw_polyline(route,t.accent2 if open else Color("50616b"),2,true)
			if key in plan.FORKS: draw_circle(route[route.size()/2],6,INK)
		for i in 16:
			var p=projected(plan.POS[i])
			var col=floor_open if i in yard.opened else floor_closed
			var polygon=PackedVector2Array()
			for q in plan.courts.outlines[i]: polygon.append(projected(q))
			draw_colored_polygon(polygon,col)
			polygon.append(polygon[0])
			draw_polyline(polygon,t.accent2 if i==here else Color("567381"),2.2 if i==here else 1.0,true)
			var actor_delta=projected(Vector2(g.body.position.x,g.body.position.z))-p
			var shift=Vector2.ZERO
			if actor_delta.length()<20: shift=Vector2(0,14 if actor_delta.y<0 else -14)
			txt(p.x,p.y+shift.y+5,"%02d"%(i+1),15,t.text if i in yard.opened else t.muted,mono,.5)
		for link in plan.LINKS:
			var key=Vector2i(link[0],link[1])
			var p=projected(plan.spans[key].points[0])
			if yard.gates.has(key):
				draw_circle(p,7,INK)
				draw_circle(p,4.7,t.accent if g.winter and key in yard.LIFTS else t.muted)
	var actor=projected(Vector2(g.body.position.x,g.body.position.z))
	var forward=Vector2(-sin(g.body.rotation.y),-cos(g.body.rotation.y))
	draw_circle(actor,9,INK)
	draw_colored_polygon(PackedVector2Array([actor+forward*11,actor-forward*6+forward.orthogonal()*6,actor-forward*6-forward.orthogonal()*6]),t.accent2)
	var gear=[]
	var services=[]
	for i in 16:
		gear.append([])
		services.append([])
	for st in yard.stations:
		if st.kind=="door": continue
		var i=yard.room(st.p)
		if st.kind=="gun": gear[i].append(R.NAMES[st.id])
		elif st.kind=="perk": services[i].append(R.PERKS[st.id])
		elif st.kind=="radio": services[i].append("Funk "+"ABC"[st.id])
		else: services[i].append({"mystery":"Mystery Box","power":"Strom","ammo":"Munition","tower":"Sender","bench":"Schmiede"}[st.kind])
	txt(670,78,"GEBIET",15,t.muted,mono)
	txt(832,78,"WANDKAUF",15,t.accent2,mono)
	txt(1045,78,"STATIONEN",15,t.accent,mono)
	for i in 16:
		var y=134+i*32
		if i==here: rect(660,y-21,529,29,t.bg_hi)
		elif i%2==0: rect(660,y-21,529,29,Color(t.bg_hi.r,t.bg_hi.g,t.bg_hi.b,0.38))
		txt(670,y,"%02d"%(i+1),15,t.accent2 if i in yard.opened else t.muted,mono)
		txt(700,y,yard.NAMES[i] if g.winter or g.town else "Sektor %02d"%(i+1),15,t.text if i in yard.opened else t.muted)
		txt(832,y,"—" if gear[i].is_empty() else gear[i][0],14,t.muted if gear[i].is_empty() else t.accent2)
		txt(1045,y," · ".join(services[i]),13,t.accent)
	rect(96,640,1091,1.5,t.border_dim)
	txt(100,668,"▲ Du    •    Gelb markiert Treppen" if g.town else "▲ Du    •    Helle Wege sind offen",15,t.accent2)
	txt(390,668,"● Kauftor",15,t.muted)
	if g.winter: txt(500,668,"● Netztor",15,t.accent)
	txt(1186,668,g.controls.label("map").to_upper()+"   /   ZURÜCK      •      DIE ZEIT LÄUFT WEITER",14,t.muted,mono,1)

func shade(x,y,width,height):
	if mist==null:
		mist=GradientTexture2D.new()
		mist.width=192
		mist.height=96
		mist.fill=GradientTexture2D.FILL_RADIAL
		mist.fill_from=Vector2(0.5,0.5)
		mist.fill_to=Vector2(1,0.5)
		mist.gradient=Gradient.new()
		mist.gradient.offsets=PackedFloat32Array([0,0.37,1])
		mist.gradient.colors=PackedColorArray([Color("03070dc8"),Color("05091088"),Color("05091000")])
	draw_texture_rect(mist,Rect2(x-width/2,y-height/2,width,height),false)

func ink(x,y,s,sz,col=LIGHT,f=null,alignment=0):
	if not f: f=mono
	var w=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pos=Vector2(roundf(x-w*alignment),roundf(y))
	draw_string_outline(f,pos+Vector2(0,1),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,3,Color("080b11c4"))
	draw_string(f,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func draw_ellipse_ring(p,rx,ry,angle,col,width=1.4,steps=32):
	var pts=PackedVector2Array()
	for i in steps+1:
		var a=i*TAU/steps
		pts.append(p+Vector2(cos(a)*rx,sin(a)*ry).rotated(angle))
	draw_polyline(pts,col,width,true)

func hud_scrim(x,y,w,h,from_right=false):
	if scrim_l==null:
		scrim_l=GradientTexture2D.new()
		scrim_l.width=160
		scrim_l.height=16
		scrim_l.fill=GradientTexture2D.FILL_LINEAR
		scrim_l.fill_from=Vector2(0.0,0.5)
		scrim_l.fill_to=Vector2(1.0,0.5)
		scrim_l.gradient=Gradient.new()
		scrim_l.gradient.offsets=PackedFloat32Array([0.0,0.58,1.0])
		scrim_l.gradient.colors=PackedColorArray([Color(0.015,0.032,0.045,0.68),Color(0.015,0.032,0.045,0.34),Color(0.015,0.032,0.045,0.0)])
	if scrim_r==null:
		scrim_r=GradientTexture2D.new()
		scrim_r.width=160
		scrim_r.height=16
		scrim_r.fill=GradientTexture2D.FILL_LINEAR
		scrim_r.fill_from=Vector2(1.0,0.5)
		scrim_r.fill_to=Vector2(0.0,0.5)
		scrim_r.gradient=Gradient.new()
		scrim_r.gradient.offsets=PackedFloat32Array([0.0,0.58,1.0])
		scrim_r.gradient.colors=PackedColorArray([Color(0.015,0.032,0.045,0.68),Color(0.015,0.032,0.045,0.34),Color(0.015,0.032,0.045,0.0)])
	draw_texture_rect(scrim_r if from_right else scrim_l,Rect2(x,y,w,h),false)

func emblem(p,r,t):
	draw_circle(p,r+1.5,Color(0.02,0.04,0.06,0.82))
	draw_circle(p,r,Color(t.bg.r,t.bg.g,t.bg.b,0.86))
	if t.style=="town":
		draw_arc(p,r-0.8,0,TAU,48,t.border,1.3,true)
		draw_arc(p,r-3.5,0,TAU,40,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.45),0.9,true)
		draw_ellipse_ring(p,r-4.0,r*0.33,0.58,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.72),1.0,28)
		draw_ellipse_ring(p,r-4.0,r*0.33,-0.58,Color(t.accent.r,t.accent.g,t.accent.b,0.72),1.0,28)
		draw_circle(p+Vector2(r-4.0,0).rotated(0.58),1.6,t.accent2)
		draw_circle(p+Vector2(-(r-4.0),0).rotated(-0.58),1.6,t.accent)
	elif t.style=="winter":
		draw_arc(p,r-0.8,0,TAU,48,t.accent,1.4,true)
		draw_arc(p,r-3.8,0,TAU,40,Color(t.border.r,t.border.g,t.border.b,0.55),0.9,true)
		draw_arc(p,r-6.2,0,TAU,32,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.35),0.8,true)
		for j in 8:
			var v=Vector2.RIGHT.rotated(j*PI/4.0)
			var d=v.orthogonal()
			var end=p+v*(r+(3.5 if j%2==0 else 1.8))
			draw_colored_polygon(PackedVector2Array([end,p+v*(r-1.8)+d*2.4,p+v*(r-4.0),p+v*(r-1.8)-d*2.4]),t.accent)
	else:
		draw_arc(p,r-0.8,0,TAU,48,t.border,1.3,true)
		draw_arc(p,r*0.62,0,TAU,32,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.32),0.9,true)
		var sweep=fmod(Time.get_ticks_msec()*0.0014,TAU)
		draw_arc(p,r-2.8,sweep-0.95,sweep,18,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.82),1.8,true)
		for j in 12:
			var v=Vector2.RIGHT.rotated(j*TAU/12.0)
			draw_line(p+v*(r-1.0),p+v*(r-(4.0 if j%3==0 else 2.2)),t.accent if j%3==0 else t.border,1.1 if j%3==0 else 0.8,true)

func gauge(x,y,w,h,amount,col,t):
	var step=clampf(amount,0.0,1.0)*w
	rect(x,y,w,h,Color(0.03,0.05,0.08,0.78))
	draw_rect(Rect2(x,y,w,h),Color(t.border.r,t.border.g,t.border.b,0.52),false,1.0)
	if step>1:
		rect(x+1,y+1,maxf(0.0,step-2.0),h-2.0,col)
		draw_line(Vector2(x+1,y+1.5),Vector2(x+step-1,y+1.5),Color(1,1,1,0.36),1.0,true)

func ability_bar(x,y,w,fill,kind,glow_col,flash,t):
	var f=clampf(fill,0.0,1.0)
	var ready=f>=0.999
	var shimmer=0.78+0.22*sin(Time.get_ticks_msec()*0.005+kind*1.4)
	var ip=Vector2(x+6,y+2.75)
	var icon_col=(glow_col.lerp(Color.WHITE,0.28+0.5*flash)) if ready else Color(t.muted.r,t.muted.g,t.muted.b,0.58)
	if ready:
		draw_circle(ip,7.5,Color(glow_col.r,glow_col.g,glow_col.b,0.14*shimmer+0.22*flash))
	if kind==0:
		for dx in [-3.4,0.6]:
			draw_polyline(PackedVector2Array([ip+Vector2(dx,-3.6),ip+Vector2(dx+3.2,0),ip+Vector2(dx,3.6)]),icon_col,1.5,true)
	elif kind==2:
		draw_line(ip+Vector2(-4.0,2.8),ip+Vector2(3.0,-2.8),icon_col,1.5,true)
		draw_line(ip+Vector2(-1.6,3.4),ip+Vector2(4.2,3.4),icon_col,1.3,true)
	else:
		draw_circle(ip,1.8,icon_col)
		draw_arc(ip,4.6,0,TAU,18,icon_col,1.1,true)
	var bx=x+15.0
	var bw=w-15.0
	var bh=5.5
	if ready:
		for gi in range(1,5):
			var pad=gi*1.35
			var ga=(0.24/gi)*shimmer+0.16*flash/gi
			draw_rect(Rect2(bx-pad,y-pad,bw+pad*2.0,bh+pad*2.0),Color(glow_col.r,glow_col.g,glow_col.b,ga),false,1.5)
	rect(bx,y,bw,bh,Color(0.04,0.07,0.10,0.76))
	draw_rect(Rect2(bx,y,bw,bh),Color(glow_col.r,glow_col.g,glow_col.b,0.85 if ready else 0.28) if ready else Color(t.border_dim.r,t.border_dim.g,t.border_dim.b,0.62),false,1.0)
	if f>0.01:
		var fw=bw*f
		if ready:
			rect(bx,y,bw,bh,glow_col.lerp(Color.WHITE,0.22+0.55*flash))
			draw_line(Vector2(bx+1,y+1),Vector2(bx+bw-1,y+1),Color(1,1,1,0.72),1.0,true)
		else:
			rect(bx+1,y+1,maxf(0.0,fw-1.0),bh-2.0,Color(glow_col.r,glow_col.g,glow_col.b,0.68))
			rect(bx+maxf(0.0,fw-2.0),y,2.0,bh,glow_col.lerp(Color.WHITE,0.45))

func counters(g,w):
	var t=theme(g)
	var c=g.controls
	var pulse=0.5+0.5*sin(Time.get_ticks_msec()*0.006)
	# 1) Top-left compact round & zone indicator (top-right box removed cleanly).
	hud_scrim(14,16,224,54,false)
	rect(16,22,2,42,t.accent)
	emblem(Vector2(44,43),22,t)
	ink(44,50,str(g.wave),20 if g.wave<100 else (16 if g.wave<1000 else 13),t.text,serif,0.5)
	var place=g.yard.NAMES[g.last_room] if g.winter or g.town else "Hafen"
	ink(74,30,"RUNDE",9,t.accent)
	draw_line(Vector2(114,27),Vector2(196,27),Color(t.accent.r,t.accent.g,t.accent.b,0.40),1.0,true)
	var place_font=serif if g.winter else font
	ink(74,48,place,fit_size(place,146,17,13,place_font),t.text,place_font)
	var count=g.enemies.size()+g.spawn_list.size()
	draw_circle(Vector2(77,59),2.2,t.accent2)
	ink(84,63,("1 Infizierter" if count==1 else "%d Infizierte"%count),11,t.accent2)
	# 2) Bottom-left compact perks, points, health & 3 luminous ability charge bars.
	hud_scrim(14,614,260,86,false)
	rect(20,626,2,64,t.accent)
	# Horizontal compact active perks row.
	for i in g.perks.size():
		var px=36+i*26
		var py=602
		var pcol=Color(preload("res://dispenser.gd").GLOW[g.perks[i]])
		diamond(Vector2(px,py),9.0,Color(0.03,0.06,0.08,0.82))
		var edge=PackedVector2Array([Vector2(px,py-9),Vector2(px+9,py),Vector2(px,py+9),Vector2(px-9,py),Vector2(px,py-9)])
		draw_polyline(edge,pcol,1.3,true)
		diamond(Vector2(px,py),3.6,pcol)
	# Points.
	var coin=Vector2(34,621)
	draw_circle(coin,5.5,Color(0.03,0.05,0.07,0.85))
	draw_arc(coin,4.8,0,TAU,20,t.accent,1.2,true)
	diamond(coin,2.1,t.accent)
	ink(45,627,str(g.money),18,t.accent,serif)
	if g.info_time>0:
		ink(122,626,g.feedback,12,t.text)
	# Health readout + slim 6px segmented bar.
	var hp_ratio=clampf(g.hp/g.max_hp,0.0,1.0)
	var low_hp=hp_ratio<0.35
	ink(28,648,str(ceili(g.hp)),19,t.danger if low_hp else t.text,serif)
	ink(70,647,"/ "+str(g.max_hp),11,t.muted)
	var hbx=28.0; var hby=655.0; var hbw=198.0; var hbh=6.0
	if low_hp:
		for gi in range(1,4):
			var gp=gi*1.4
			draw_rect(Rect2(hbx-gp,hby-gp,hbw+gp*2,hbh+gp*2),Color(t.danger.r,t.danger.g,t.danger.b,(0.24/gi)*(0.5+0.5*pulse)),false,1.3)
	rect(hbx,hby,hbw,hbh,Color(0.04,0.06,0.08,0.80))
	draw_rect(Rect2(hbx,hby,hbw,hbh),Color(t.danger.r,t.danger.g,t.danger.b,0.75) if low_hp else Color(t.border.r,t.border.g,t.border.b,0.45),false,1.0)
	if hp_ratio>0.01:
		var hw=maxf(0.0,hbw*hp_ratio-2.0)
		rect(hbx+1,hby+1,hw,hbh-2.0,t.danger)
		draw_line(Vector2(hbx+1,hby+1.5),Vector2(hbx+1+hw,hby+1.5),Color(1,1,1,0.38),1.0,true)
	for n in range(1,5):
		var sx=hbx+hbw*n/5.0
		draw_line(Vector2(sx,hby),Vector2(sx,hby+hbh),Color(0.02,0.04,0.06,0.72),1.0)
	# 3 sleek horizontal ability charge bars (no key text, glow brightly when full).
	var dash_fill=1.0-g.dash_cooldown/maxf(0.01,g.ability_delay(2.4))
	var pulse_fill=1.0-g.pulse_cooldown/maxf(0.01,g.ability_delay(9.0))
	var slide_fill=1.0-g.slide_cooldown/maxf(0.01,g.SLIDE_INTERVAL)
	ability_bar(28.0,673.0,60.0,dash_fill,0,t.accent2,ability_flash[0],t)
	ability_bar(97.0,673.0,60.0,pulse_fill,1,t.accent,ability_flash[1],t)
	ability_bar(166.0,673.0,60.0,slide_fill,2,t.accent2.lerp(Color.WHITE,0.28),ability_flash[2],t)
	# 3) Bottom-right compact weapon, ammo & XP module.
	var blade=g.knife_out or g.knife_time>0
	var forged=not blade and w.level>0
	var tint=Color(R.TINT[w.infusion]) if forged else t.accent
	hud_scrim(1018,614,248,86,true)
	rect(1256,624,2,66,tint)
	if not blade:
		if forged:
			var ftxt="%s  ·  %s %02d/20"%[R.NAMES[w.id].to_upper(),R.ELEMENTS[w.infusion].to_upper(),w.level]
			ink(1248,626,ftxt,fit_size(ftxt,198,10,9,mono),tint,mono,1)
			var fw=mono.get_string_size(ftxt,HORIZONTAL_ALIGNMENT_LEFT,-1,fit_size(ftxt,198,10,9,mono)).x
			draw_circle(Vector2(1248-fw-8,622),2.5,tint)
		else:
			var prog=Arsenal.xp_progress(int(g.weapon_xp.get(w.id,0)))
			ink(1152,626,"LVL %d"%prog.level,10,t.accent if prog.maxed else t.accent2,mono,1)
			rect(1160,621,88,3,Color(0.05,0.08,0.11,0.78))
			var pr=1.0 if prog.maxed else clampf(float(prog.cur)/maxf(1.0,float(prog.need)),0.0,1.0)
			if pr>0.01:
				var xp_col=t.accent if prog.maxed else t.accent2
				rect(1160,621,88*pr,3,xp_col)
				draw_line(Vector2(1160,621.5),Vector2(1160+88*pr,621.5),Color(1,1,1,0.45),1.0,true)
	else:
		ink(1248,626,"NAHKAMPF",10,t.accent,mono,1)
	var nameplate="Messer" if blade else w.name
	ink(1248,644,nameplate,fit_size(nameplate,216,15,12,serif),tint if forged else t.text,serif,1)
	if blade:
		var desc=c.label("fire")+" Hieb  ·  "+c.label("aim")+" Stich" if g.knife_out else "Schnellhieb"
		ink(1248,671,desc,12,t.text,mono,1)
		rect(1092,684,156,4,Color(0.04,0.06,0.08,0.78))
		rect(1092,684,156*clampf(1.0-g.knife_time/g.knife_duration,0.0,1.0),4,t.accent)
	else:
		var low=w.ammo<=maxi(2,int(g.mag(w)*0.18))
		ink(1176,676,"%02d"%w.ammo,34,t.danger if low else t.text,heading,1)
		draw_line(Vector2(1184,675),Vector2(1192,652),tint,1.5,true)
		ink(1248,675,"%03d"%w.reserve,17,t.muted if w.reserve==0 else t.text,mono,1)
		var total=mini(24,g.mag(w))
		var filled=ceili(total*float(w.ammo)/g.mag(w))
		for n in total:
			var bx=1247-n*6.5
			var col=(t.danger if low else tint) if n<filled else Color(t.border_dim.r,t.border_dim.g,t.border_dim.b,0.42)
			draw_line(Vector2(bx-1.5,690),Vector2(bx,684),col,2.0,true)
		if g.reload_time>0 or w.ammo==0:
			var rhint="NACHLADEN …" if g.reload_time>0 else ("["+c.label("reload").to_upper()+"] NACHLADEN" if w.reserve else "["+c.label("swap").to_upper()+"] WECHSELN")
			var rcol=t.danger if low else t.accent
			ink(1108,672,rhint,11,Color(rcol.r,rcol.g,rcol.b,0.65+0.35*pulse),mono,1)

func gameplay(g):
	var t=theme(g)
	if g.controls.held("map") or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK) or g.test_map:
		rect(0,0,1280,720,Color("020809bb"))
		draw_map(g)
		return
	if g.hurt_time>2.8:
		for i in 14:
			draw_rect(Rect2(i*5,i*5,1280-10*i,720-10*i),Color(0.82,0.08,0.02,(14-i)*0.041*(g.hurt_time-2.8)),false,5)
	var w=g.gun()
	counters(g,w)
	for h in g.yard.arrivals.hatches:
		if not h.reserved or h.room!=g.last_room: continue
		var local=g.body.to_local(h.p)
		var heading2d=Vector2(local.x,local.z).normalized()
		var marker=Vector2(640,360)+heading2d*162
		var htint=Color("ff993f")
		htint.a=0.78+0.22*sin(16*h.age)
		for j in 2:
			var point=marker-heading2d*j*8
			draw_polyline(PackedVector2Array([point-heading2d.rotated(0.74)*12,point,point-heading2d.rotated(-0.74)*12]),htint,3,true)
	for z in g.enemies:
		if z.rising>0: continue
		if z.boss:
			rect(485,20,310,40,Color(0.02,0.04,0.06,0.78))
			draw_rect(Rect2(485,20,310,40),Color(t.danger.r,t.danger.g,t.danger.b,0.65),false,1.0)
			ink(640,39,z.kind.to_upper(),13,t.text,serif,0.5)
			gauge(501,46,278,6,z.hp/z.max,t.danger,t)
			if z.rush>0:
				var warn={"Taucher":"RAMMSTOSS   /   AUSWEICHEN","Lotsin":"PEILSTRAHL   /   SEITLICH LAUFEN","Echogeber":"SCHALLIMPULS   /   ABSTAND HALTEN"}[z.kind]
				rect(495,66,290,22,Color(0.03,0.05,0.07,0.82))
				draw_rect(Rect2(495,66,290,22),Color(t.accent.r,t.accent.g,t.accent.b,0.75),false,1.0)
				txt(640,81,warn,11,t.accent,mono,0.5)
		var delta=g.body.to_local(z.node.position)
		if delta.length()<5.5 and (delta.z>0 or absf(delta.x)>-delta.z):
			var d=Vector2(delta.x,delta.z).normalized()
			var tip=Vector2(640,360)+d*134
			var near=delta.length()<2.6
			var pcol=t.danger if near else Color(t.accent.r,t.accent.g,t.accent.b,0.72)
			draw_polyline(PackedVector2Array([tip-d.rotated(0.58)*11,tip,tip-d.rotated(-0.58)*11]),INK,4.5,true)
			draw_polyline(PackedVector2Array([tip-d.rotated(0.58)*11,tip,tip-d.rotated(-0.58)*11]),pcol,2.4,true)
	if g.title_time>0 and (g.boss!="" or g.wave>=15 and g.wave%10==5):
		ink(640,188,g.banner,30,t.accent,serif,0.5)
	if g.weapon_toast_time>0:
		var alpha=clampf(g.weapon_toast_time/0.6,0.0,1.0)
		var tw=clampf(mono.get_string_size(g.weapon_toast,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+48.0,260.0,1000.0)
		var tx=640.0-tw*0.5
		rect(tx,96,tw,28,Color(0.02,0.04,0.06,0.78*alpha))
		draw_rect(Rect2(tx,96,tw,28),Color(t.accent.r,t.accent.g,t.accent.b,0.72*alpha),false,1.0)
		diamond(Vector2(tx+14,110),3.5,Color(t.accent.r,t.accent.g,t.accent.b,alpha))
		txt(640+5,114,g.weapon_toast,12,Color(t.text.r,t.text.g,t.text.b,alpha),mono,0.5)
	var optic_id=int(w.get("atts",{}).get("optic",0))
	var reading=g.inspect_station>.55 and g.interact!=null and g.interact.kind=="bench" and not g.zoom
	for i in 4:
		var dir=Vector2.RIGHT.rotated(i*PI/2)
		var center=Vector2(640,360)
		if reading: continue
		if g.aim_fraction<0.92 or g.knife_out or g.knife_time>0:
			var gap=6+(9 if w.pellets>1 else 0)+g.kick*6
			draw_line(center+dir*gap,center+dir*(gap+7),Color.BLACK,4)
			draw_line(center+dir*gap,center+dir*(gap+7),LIGHT,2)
		elif i==0:
			match optic_id:
				0: pass
				1:
					draw_circle(center,3.6,Color("3a1614"))
					draw_circle(center,2.3,Color("ff5f43"))
				2:
					draw_arc(center,10.0,0,TAU,28,Color("ff5f43cc"),1.6,true)
					draw_circle(center,2.2,Color("ff7a5c"))
				3:
					for s in [-1,1]:
						draw_line(center+Vector2(s*4,0),center+Vector2(s*11,0),Color("ffb64a"),1.6)
						draw_line(center+Vector2(0,s*4),center+Vector2(0,s*11),Color("ffb64a"),1.6)
					draw_circle(center,2.1,Color("ff5f43"))
				4:
					draw_circle(center,1.9,Color("ff5f43"))
		if g.hit_time>0:
			dir=dir.rotated(PI/4)
			draw_line(center+dir*8,center+dir*17,t.accent if g.hit_head else Color.WHITE,3)
	if g.interact!=null and g.interact.kind in ["power","radio","tower"]:
		var pr_txt=g.prompt(g.interact)
		var ukey=g.controls.label("use").to_upper()
		var prw=font.get_string_size(pr_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+58.0
		var px=640.0-prw*0.5
		rect(px,598,prw,28,Color(0.02,0.04,0.06,0.78))
		draw_rect(Rect2(px,598,prw,28),Color(t.accent.r,t.accent.g,t.accent.b,0.65),false,1.0)
		var kw=keycap(px+8,601,ukey,t,true,10.0)
		ink(px+16+kw,617,pr_txt,13,t.text,font)

func card_meta(card_id,el,t):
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

func draw_card_icon(c,kind,col,t):
	# Framed emblem medallion behind the category icon using the map's motif.
	draw_circle(c,43,Color(col.r,col.g,col.b,0.12))
	draw_circle(c,38,Color(t.bg.r,t.bg.g,t.bg.b,0.96))
	draw_arc(c,41,0,TAU,40,col,2.0,true)
	draw_arc(c,34,0,TAU,32,Color(col.r,col.g,col.b,0.38),1.0,true)
	if t.style=="town":
		draw_ellipse_ring(c,48,15,0.52,Color(col.r,col.g,col.b,0.35),1.2,28)
		draw_ellipse_ring(c,48,15,-0.52,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.32),1.2,28)
	elif t.style=="winter":
		for i in 4:
			var v=Vector2.RIGHT.rotated(i*PI*0.5)
			diamond(c+v*42,4.5,col)
	else:
		for i in 12:
			var v=Vector2.RIGHT.rotated(i*TAU/12.0)
			draw_line(c+v*37,c+v*44,Color(col.r,col.g,col.b,0.65),1.6,true)
	# Bespoke crisp geometric icon.
	match kind:
		"firepower":
			draw_arc(c,14,0,TAU,24,col,2.4,true)
			for i in 4:
				var d=Vector2.RIGHT.rotated(i*PI*0.5)
				draw_line(c+d*9,c+d*21,col,2.4,true)
			draw_circle(c,3.5,t.text)
		"ammo":
			for i in range(-1,2):
				var bx=c.x+i*11
				draw_colored_polygon(PackedVector2Array([Vector2(bx,c.y-17),Vector2(bx+4,c.y-8),Vector2(bx+4,c.y+15),Vector2(bx-4,c.y+15),Vector2(bx-4,c.y-8)]),col)
				rect(bx-4,c.y+7,8,3,INK)
		"vitality":
			rect(c.x-15,c.y-5.5,30,11,col)
			rect(c.x-5.5,c.y-15,11,30,col)
			draw_arc(c,20,0,TAU,24,Color(col.r,col.g,col.b,0.45),1.4,true)
		"mobility":
			for dx in [-10.0,0.0,10.0]:
				draw_polyline(PackedVector2Array([c+Vector2(dx-5,-12),c+Vector2(dx+6,0),c+Vector2(dx-5,12)]),col,3.0,true)
		"melee":
			draw_colored_polygon(PackedVector2Array([c+Vector2(16,-17),c+Vector2(6,6),c+Vector2(-2,12),c+Vector2(-8,6),c+Vector2(-2,-2)]),col)
			draw_line(c+Vector2(-15,15),c+Vector2(-5,5),t.text,3.2,true)
			draw_line(c+Vector2(-10,0),c+Vector2(0,10),t.accent,2.8,true)
		"bounty":
			diamond(c,15,col)
			diamond(c,8,t.text)
			draw_circle(c,3.2,col)
		"el_0":
			for i in 3:
				var d=Vector2.RIGHT.rotated(i*PI/3.0)
				draw_line(c-d*19,c+d*19,col,2.6,true)
				for s in [-1.0,1.0]:
					var tip=c+d*13*s
					draw_line(tip,tip+d.rotated(0.7)*6*s,col,2.0,true)
					draw_line(tip,tip+d.rotated(-0.7)*6*s,col,2.0,true)
		"el_1":
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-20),c+Vector2(14,-2),c+Vector2(12,13),c+Vector2(0,19),c+Vector2(-12,13),c+Vector2(-14,-2)]),col)
			draw_colored_polygon(PackedVector2Array([c+Vector2(0,-6),c+Vector2(6,4),c+Vector2(4,12),c+Vector2(0,15),c+Vector2(-4,12),c+Vector2(-6,4)]),Color("fff0ba"))
		"el_2":
			draw_colored_polygon(PackedVector2Array([c+Vector2(4,-20),c+Vector2(-11,2),c+Vector2(-1,2),c+Vector2(-5,20),c+Vector2(12,-3),c+Vector2(2,-3)]),col)
		"el_3":
			for rad in [7.0,13.5,20.0]:
				draw_arc(c,rad,0,TAU,24,Color(col.r,col.g,col.b,1.0-(rad-7.0)*0.032),2.4,true)
			draw_circle(c,3.5,t.text)
		"el_4":
			var hex=PackedVector2Array()
			for i in 6: hex.append(c+Vector2.RIGHT.rotated(i*TAU/6.0-PI*0.5)*18)
			draw_polyline(closed_poly(hex),col,2.8,true)
			draw_line(c+Vector2(-12,10),c+Vector2(12,-10),t.text,2.4,true)
			diamond(c,5,col)
		_:
			rect(c.x-16,c.y-11,32,22,col)
			rect(c.x-16,c.y-3,32,6,INK)
			rect(c.x-3,c.y-11,6,22,INK)

func draw_draft(g,t):
	# Subtle map-themed atmospheric backdrop patterns.
	if t.style=="town":
		for i in range(-4,5):
			var base_x=640.0+i*180.0
			draw_colored_polygon(PackedVector2Array([Vector2(640,-40),Vector2(base_x+55,720),Vector2(base_x-55,720)]),Color(t.accent.r,t.accent.g,t.accent.b,0.024))
	elif t.style=="winter":
		for b in range(3):
			var by=35.0+b*44.0
			rect(0,by,1280,36,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.035-b*0.008))
	else:
		for sy in range(0,720,16):
			rect(0,sy,1280,1,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.032))
	header(80,74,t)
	ink(80,136,"WÄHLE EINE VERBESSERUNG",50,t.text,heading)
	var el_col=Color(R.TINT[g.element])
	styled_panel(80,152,368,36,t,false,el_col,7.0)
	diamond(Vector2(100,170),5.5,el_col)
	ink(116,176,"RUNDE  %02d   ·   ELEMENT:  %s"%[g.wave,R.ELEMENTS[g.element].to_upper()],14,el_col,mono)
	var pulse=0.55+0.45*sin(Time.get_ticks_msec()*0.007)
	var mouse=get_local_mouse_position()
	for i in 3:
		var bx=76.0+382.0*i
		var by=218.0
		var bw=364.0
		var bh=372.0
		var hit=Rect2(bx,by,bw,bh)
		var hover=hit.has_point(mouse) if g.pad_index<0 else g.pad_index==i
		var lift=-10.0 if hover else 0.0
		var cy=by+lift
		var card_id=g.picks[i]
		var data=R.card(card_id,g.element)
		var meta=card_meta(card_id,g.element,t)
		var col=meta.col
		if hover:
			for gl in range(1,4):
				var gp=chamfer_poly(bx-gl*3,cy-gl*3,bw+gl*6,bh+gl*6,14.0+gl*2)
				draw_polyline(closed_poly(gp),Color(col.r,col.g,col.b,0.28/gl),2.8,true)
		styled_panel(bx,cy,bw,bh,t,hover,col,12.0)
		rect(bx+10,cy+1,bw-20,5,col)
		# Top bar: Keycap badge left + category pill right.
		keycap(bx+20,cy+20,str(i+1),t,hover,18.0)
		var cat_w=mono.get_string_size(meta.cat,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x+18.0
		var cat_p=chamfer_poly(bx+bw-20-cat_w,cy+20,cat_w,22,4.0)
		draw_colored_polygon(cat_p,Color(col.r,col.g,col.b,0.18))
		draw_polyline(closed_poly(cat_p),Color(col.r,col.g,col.b,0.72),1.1,true)
		txt(bx+bw-20-cat_w*0.5,cy+35,meta.cat,11,col,mono,0.5)
		# Centerpiece vector icon medallion.
		draw_card_icon(Vector2(bx+bw*0.5,cy+116),meta.icon,col,t)
		# Card title + accent divider + effect description.
		var title_s=data[0].to_upper()
		ink(bx+bw*0.5,cy+198,title_s,fit_size(title_s,bw-36,27,19,heading),t.text,heading,0.5)
		draw_line(Vector2(bx+56,cy+212),Vector2(bx+bw-56,cy+212),Color(col.r,col.g,col.b,0.45),1.2,true)
		diamond(Vector2(bx+bw*0.5,cy+212),3.5,col)
		draw_multiline_string(font,Vector2(bx+24,cy+238),data[1],HORIZONTAL_ALIGNMENT_CENTER,bw-48,16,-1,t.text)
		# 5-step rank progression pips (or instant bonus tag for fallback cards).
		if card_id<24:
			var cur=int(g.levels[card_id])
			var pip_w=34.0
			var pip_gap=8.0
			var start_px=bx+bw*0.5-(5*pip_w+4*pip_gap)*0.5
			for k in 5:
				var ppx=start_px+k*(pip_w+pip_gap)
				var pp=chamfer_poly(ppx,cy+290,pip_w,9,2.5)
				if k<cur:
					draw_colored_polygon(pp,col)
				elif k==cur:
					draw_colored_polygon(pp,Color(col.r,col.g,col.b,0.42+0.55*pulse))
					draw_polyline(closed_poly(pp),col,1.3,true)
				else:
					draw_colored_polygon(pp,t.bar_bg)
					draw_polyline(closed_poly(pp),t.border_dim,1.0,true)
			txt(bx+bw*0.5,cy+319,"STUFE %d → %d / 5"%[cur,cur+1],12,col if hover else t.muted,mono,0.5)
		else:
			txt(bx+bw*0.5,cy+308,"SOFORT-BONUS",13,col,mono,0.5)
		# Bottom angled CTA footer strip.
		var foot=PackedVector2Array([Vector2(bx+4,cy+bh-38),Vector2(bx+bw-4,cy+bh-38),Vector2(bx+bw-4,cy+bh-12),Vector2(bx+bw-12,cy+bh-4),Vector2(bx+12,cy+bh-4),Vector2(bx+4,cy+bh-12)])
		draw_colored_polygon(foot,col if hover else Color(col.r,col.g,col.b,0.14))
		txt(bx+bw*0.5,cy+bh-15,"TASTE %d   ·   AUSWÄHLEN"%(i+1),13,DARK if hover else t.text,mono,0.5)
		buttons.append([hit,i])
	styled_panel(412,626,456,36,t,false,t.border_dim,7.0)
	txt(640,649,"1  2  3   ·   KARTE WÄHLEN UND SOFORT WEITERSPIELEN",13,t.muted,mono,0.5)

func _draw():
	var g=game
	if not g or not g.yard: return
	buttons=[]
	if g.state=="menu": menu(g); return
	if g.state=="editor": draw_editor(g); return
	if g.state=="fight": gameplay(g); return
	var t=theme(g)
	rect(0,0,1280,720,t.overlay)
	if g.state=="controls":
		bindings(g)
		return
	if g.state=="draft":
		draw_draft(g,t)
		return
	header(80,78,t)
	match g.state:
		"help":
			styled_panel(58,96,1164,580,t,false,t.border_dim,14.0)
			txt(84,158,"DIE NACHT ÜBERLEBEN",52,t.text,heading)
			var c=g.controls
			var rows=[[c.label("forward")+c.label("left")+c.label("back")+c.label("right")+"  /  "+c.label("sprint"),"Laufen und sprinten"],[c.label("slide")+"  /  "+c.label("slide2"),"Im Sprint einmal drücken, 1,15 s bis zum nächsten Slide"],[c.label("dash")+"  /  "+c.label("pulse"),"Dash in Laufrichtung, Schockwelle gegen nahe Gegner"],[c.label("jump"),"Slide-Jump im Rutschen, für Hops bei Landung neu drücken"],[c.label("fire")+"  /  "+c.label("aim"),"Feuern und zielen"],[c.label("reload")+" / "+c.label("strike")+" / "+c.label("swap"),"Nachladen, schneller Messerhieb, Waffe wechseln"],[c.label("blade"),"Messer ziehen oder wegstecken"],[c.label("use")+"  /  "+c.label("mod")+"  /  "+c.label("map"),"Direkt kaufen, Element an der Schmiede wählen, Karte halten"],["1  2  3","Karte wählen und direkt die nächste Runde starten"],["Esc   /   "+c.label("fullscreen"),"Pause und Optionen, Vollbild umschalten"]]
			for i in rows.size():
				txt(86,201+i*31,rows[i][0],17,t.accent2,mono)
				txt(430,201+i*31,rows[i][1],18,t.text)
			txt(86,522,"Mit Strom erhöht die Schmiede Schaden, Feuerrate und Munition in 20 Stufen.",18,t.text)
			txt(86,554,"Funkspur: Aktiviere die drei Empfänger in der angezeigten Reihenfolge, dann den Sendemast.",17,t.muted)
			txt(86,583,"Waffen sammeln durch Abschüsse XP und schalten Aufsätze für den Waffen-Editor frei.",17,t.accent2)
			btn(84,605,275,51,"Zurück","menu")
		"pause":
			styled_panel(56,110,452,548,t,false,t.border,14.0)
			txt(80,174,"PAUSE",56,t.text,heading)
			rect(80,186,400,3,t.accent)
			btn(80,214,400,50,"Weiterspielen","resume",true)
			btn(80,276,400,46,"Steuerung & Maus","controls")
			btn(80,334,194,46,"SFX   %d %%"%roundi(g.loudness*100),"laut")
			btn(286,334,194,46,"Musik   %d %%"%roundi(g.music_volume*100),"music_vol")
			btn(80,392,400,46,"Grafik   "+("Hoch" if g.high_detail else "Leistung"),"detail")
			btn(80,450,194,46,"Musik-Ordner","music_dir")
			btn(286,450,194,46,"Neu laden","music_reload")
			btn(80,508,400,46,"Partie beenden","menu")
			var pt="♪  "+(g.audio.current_track if g.audio.current_track!="" else "Keine MP3 geladen")
			txt(80,582,pt,fit_size(pt,400,13,11,mono),t.accent2 if g.audio.current_track!="" else t.muted,mono)
			txt(80,616,"Esc    Weiterspielen",15,t.muted,mono)
		"dead","win":
			styled_panel(56,142,1168,382,t,true,t.accent2 if g.state=="win" else t.danger,14.0)
			txt(80,224,"SIGNAL EMPFANGEN" if g.state=="win" else "SCHICHTENDE",70,t.text,heading)
			txt(81,287,"RUNDEN   %d        ABSCHÜSSE   %d        REKORD   %d"%[g.cleared,g.kills,maxi(g.high,g.cleared)],22,t.accent2,mono)
			var reply="„Signal aus dem Testgelände empfangen. Wir holen euch raus.“" if g.town else "„Hier Bergwacht. Wir haben euer Signal. Haltet die Stellung.“" if g.winter else "„Hier Küstenwache. Wir haben euch auf dem Schirm.“"
			var loss="Zwischen den Häusern verstummt der Funk." if g.town else "Über der Festung erlischt das letzte Licht." if g.winter else "Die Anlage verstummt. Morgen liegen die Wege anders."
			txt(81,345,reply if g.state=="win" else loss,21,t.text)
			btn(80,421,325,59,"Neue Partie","restart",true)
			btn(424,421,286,59,"Hauptmenü","menu")
