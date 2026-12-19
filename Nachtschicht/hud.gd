extends Control
const R=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const LIGHT=Color("f3eddc")
const ORANGE=Color("edbf77")
const MINT=Color("9ee6ee")
const MUTED=Color("a7bbc1")
const DARK=Color("0b191f")
const PANEL=Color("101f27f2")
var game
var heading=SystemFont.new()
var font=SystemFont.new()
var mono=SystemFont.new()
var buttons=[]
var drag=""
var serif=SystemFont.new()

func _ready():
	serif.font_names=PackedStringArray(["Cambria","Georgia","Times New Roman"])
	serif.font_weight=700
	heading.font_names=PackedStringArray(["Impact","Bahnschrift","Arial"])
	font.font_names=PackedStringArray(["Segoe UI","Arial"])
	mono.font_names=PackedStringArray(["Consolas","Courier New"])
	mono.font_weight=700
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _process(_dt): queue_redraw()

func rect(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)

func txt(x,y,s,sz=18,c=LIGHT,f=null,alignment=0):
	if not f: f=font
	var w=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	draw_string(f,Vector2(roundf(x-w*alignment),y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func btn(x,y,w,h,s,action,selected=false):
	var b=Rect2(x,y,w,h)
	var hover=b.has_point(get_local_mouse_position()) if game.pad_index<0 else buttons.size()==game.pad_index
	var bg=ORANGE if selected else Color("172431ec")
	if hover: bg=MINT
	draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w-9,y),Vector2(x+w,y+9),Vector2(x+w,y+h),Vector2(x+9,y+h),Vector2(x,y+h-9)]),bg)
	if not hover and not selected: rect(x+1,y+4,2,h-15,Color("b18c59"))
	txt(x+18,y+h*0.5+7,s,19,DARK if selected or hover else LIGHT,mono)
	txt(x+w-16,y+h*0.5+7,"›",24,DARK if selected or hover else MINT,font,1)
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

func slider(x,id,label,value,maximum):
	var y=157
	txt(x,128,label,19,LIGHT)
	txt(x+501,128,"%.2f ×"%value,19,ORANGE,mono,1)
	var a=x+55
	var b=a+391
	var center=lerpf(a,b,(value-0.1)/(maximum-0.1))
	rect(a,y-2,391,4,Color("526068"))
	rect(a,y-2,center-a,4,ORANGE)
	for i in 2:
		var r=Rect2(x+461*i,y-16,40,32)
		var focus=buttons.size()==game.pad_index if game.pad_index>=0 else r.has_point(get_local_mouse_position())
		rect(r.position.x,r.position.y,40,32,ORANGE if focus else Color("27343d"))
		txt(r.position.x+20,y+7,"+" if i else "−",22,DARK if focus else LIGHT,mono,0.5)
		buttons.append([r,id+("+" if i else "-")])
	draw_circle(Vector2(center,y),9,DARK)
	draw_circle(Vector2(center,y),7,LIGHT if drag==id else ORANGE)
	buttons.append([Rect2(a-10,y-14,411,28),"drag"+id])

func bindings(g):
	var ctrl=g.controls
	txt(80,76,"STEUERUNG",47,LIGHT,heading)
	txt(1164,70,"TASTATUR   /   MAUS",16,ORANGE,mono,1)
	slider(80,"sens","Empfindlichkeit",ctrl.sens,4.0)
	slider(663,"aim","Faktor beim Zielen",ctrl.aim,1.5)
	for i in ctrl.DEFAULTS.size():
		var action=ctrl.DEFAULTS.keys()[i]
		var x=80+583*int(i>=12)
		var y=192+(i%12)*32
		var r=Rect2(x,y,501,31)
		var focus=buttons.size()==g.pad_index if g.pad_index>=0 else r.has_point(get_local_mouse_position())
		var capture=ctrl.capture==action
		if capture or focus: rect(x,y,501,31,Color("36444a"))
		rect(x,y+31,501,1,Color("48525b"))
		txt(x+10,y+23,ctrl.NAMES[action],17,LIGHT)
		var label="Taste drücken …" if capture else ctrl.label(action)
		txt(x+485,y+23,label,16,MINT if capture else ORANGE,mono,1)
		buttons.append([r,"bind/"+action])
	txt(80,605,"Esc bricht die Eingabe ab" if ctrl.capture!="" else (ctrl.note if ctrl.note!="" else "Aktion anklicken und Taste drücken. Bereits belegte Tasten werden getauscht."),17,MUTED)
	btn(80,622,237,48,"Zurück","return",true)
	btn(832,622,332,48,"Standard wiederherstellen","reset")

func header(x,y):
	for i in 4:
		draw_line(Vector2(x+i*10,y),Vector2(x+i*10+8,y-18),ORANGE,5)
	txt(x+62,y-2,"TESTGELÄNDE    /    NEVADA" if game.town else "BERGWACHT    /    SEKTOR 12" if game.winter else "KÜSTENSCHUTZ    /    SEKTOR 07",16,MINT,mono)

func menu(g):
	for i in range(80):
		rect(i*12,0,12,720,Color(0.018,0.053,0.071,clampf(1.14-i/78.0,0,0.98)))
	header(71,82)
	txt(65,191,"NACHTSCHICHT",92,LIGHT,heading)
	btn(73,207,394,42,"Karte   /   "+g.LOCATIONS[g.location],"location")
	btn(73,258,394,48,"ENDLOS","endless",true)
	txt(74,325,"Überlebe so viele Runden wie möglich.",16,LIGHT)
	btn(73,336,394,44,"FUNKSPUR","story")
	txt(74,399,"Entschlüssle das Signal und besiege seinen Ursprung.",16,LIGHT)
	btn(73,412,394,44,"WAFFEN-EDITOR   /   GUNSMITH","editor")
	btn(73,464,190,41,["Leicht","Normal","Schwer"][g.difficulty],"difficulty")
	btn(275,464,192,41,R.ELEMENTS[g.element],"element")
	btn(73,513,394,41,"Start   /   "+R.NAMES[g.starter]+"     "+str(g.unlocked())+"/5","starter")
	btn(73,562,394,43,"Steuerung & Maus","controls")
	btn(73,614,190,43,"Anleitung","help")
	btn(275,614,192,43,"Beenden","quit")
	txt(74,694,"BESTE RUNDE   /   ENDLOS  %02d    FUNKSPUR  %02d"%[g.records.get(g.key_id(true),0),g.records.get(g.key_id(false),0)],15,MINT,mono)

const CLASS_SHORT=["PISTOLE","SMG","SCHROT","STURM","PRÄZISION","MG","SPEZIAL"]

func tab_btn(x,y,w,h,s,action,selected=false,sub=""):
	var b=Rect2(x,y,w,h)
	var hover=b.has_point(get_local_mouse_position())
	var bg=ORANGE if selected else (Color("24424ef2") if hover else Color("11212aed"))
	rect(x,y,w,h,bg)
	rect(x,y+h-2,w,2,MINT if hover and not selected else (LIGHT if selected else Color("344b57")))
	if sub=="":
		txt(x+w*.5,y+h*.5+5,s,13,DARK if selected else LIGHT,mono,.5)
	else:
		txt(x+10,y+16,s,12,DARK if selected else ORANGE,mono)
		txt(x+10,y+31,sub,11,DARK if selected else MUTED,font)
	buttons.append([b,action])

func draw_editor(g):
	var mouse=get_local_mouse_position()
	# Solid framed panels around the transparent 3D turntable showcase (290, 86, 640, 390)
	rect(0,0,1280,76,Color("07141bf2"))
	rect(0,75,1280,1,Color("3c5561"))
	rect(20,86,260,390,Color("0a1820eb"))
	rect(940,86,320,390,Color("0a1820eb"))
	rect(20,486,1240,222,Color("0a1820f2"))
	# Showcase corner brackets only (no opaque fill over the 3D weapon!)
	var sx=290; var sy=86; var sw=640; var sh=390
	for c in [
		[sx,sy,1,1],[sx+sw,sy,-1,1],
		[sx,sy+sh,1,-1],[sx+sw,sy+sh,-1,-1]]:
		rect(c[0]+(0 if c[2]>0 else -20),c[1],20,2,MINT)
		rect(c[0]+(0 if c[2]>0 else -2),c[1]+(0 if c[3]>0 else -20),2,20,MINT)
	txt(26,52,"WAFFEN-EDITOR",36,LIGHT,heading)
	txt(28,68,"BO4 / MW   ·   GUNSMITH",11,MINT,mono)
	for grp in CLASS_SHORT.size():
		tab_btn(336+grp*112,18,106,38,CLASS_SHORT[grp],"ed_grp/"+str(grp),g.editor_group==grp)
	tab_btn(1134,18,126,38,"ZURÜCK","ed_close",false)
	# Left weapon list
	var ids=Arsenal.group_ids(g.editor_group)
	for idx in ids.size():
		var wid=ids[idx]
		var wx=28; var wy=94+idx*62; var ww=244; var wh=56
		var r=Rect2(wx,wy,ww,wh)
		var hover=r.has_point(mouse)
		var sel=wid==g.editor_weapon
		rect(wx,wy,ww,wh,Color("213f4bf2") if sel else (Color("182d38ed") if hover else Color("102029dd")))
		rect(wx,wy,3,wh,ORANGE if sel else (MINT if hover else Color("304753")))
		var xp=int(g.weapon_xp.get(wid,0))
		var prog=Arsenal.xp_progress(xp)
		var spec=Arsenal.spec(wid)
		var cur_load=g.weapon_loadout(wid)
		var eq_n=Arsenal.equipped_count(cur_load)
		txt(wx+10,wy+20,R.NAMES[wid],16,ORANGE if sel else LIGHT,font)
		txt(wx+ww-8,wy+19,"LVL %d"%prog.level,13,MINT,mono,1)
		txt(wx+10,wy+36,spec.tag,11,MUTED,font)
		txt(wx+ww-8,wy+36,"%d/5"%eq_n,11,ORANGE if eq_n>0 else MUTED,mono,1)
		rect(wx+10,wy+46,ww-20,3,Color("22343d"))
		var ratio=1.0 if prog.maxed else clampf(float(prog.cur)/maxf(1.0,float(prog.need)),0.0,1.0)
		rect(wx+10,wy+46,(ww-20)*ratio,3,GOLD if prog.maxed else MINT)
		buttons.append([r,"ed_wpn/"+str(wid)])
	# Showcase overlays
	var w_id=g.editor_weapon
	var w_spec=Arsenal.spec(w_id)
	var w_xp=int(g.weapon_xp.get(w_id,0))
	var w_prog=Arsenal.xp_progress(w_xp)
	txt(sx+16,sy+34,R.NAMES[w_id].to_upper(),28,LIGHT,heading)
	txt(sx+17,sy+52,R.CLASS_NAMES[R.gun(w_id).group].to_upper()+"   ·   "+w_spec.tag,13,MINT,mono)
	txt(sx+sw-16,sy+28,"LVL %d / %d"%[w_prog.level,Arsenal.MAX_LEVEL],16,GOLD if w_prog.maxed else ORANGE,mono,1)
	var xp_label="MAX LEVEL" if w_prog.maxed else ("%d / %d XP"%[w_prog.cur,w_prog.need])
	txt(sx+sw-16,sy+45,xp_label,11,MUTED,mono,1)
	rect(sx+sw-176,sy+52,160,5,Color("1e3038"))
	var xp_ratio=1.0 if w_prog.maxed else clampf(float(w_prog.cur)/maxf(1.0,float(w_prog.need)),0.0,1.0)
	rect(sx+sw-176,sy+52,160*xp_ratio,5,GOLD if w_prog.maxed else ORANGE)
	txt(sx+16,sy+sh-14,"Ziehen: Drehen  ·  Mausrad: Zoom  ·  R: Reset  ·  Esc: Zurück",12,MUTED,mono)
	# Bottom slot tabs & cards (evaluate hover before drawing right-hand stat deltas!)
	var active_load=g.weapon_loadout(w_id)
	for s_idx in Arsenal.SLOTS.size():
		var sl=Arsenal.SLOTS[s_idx]
		var eq_opt=Arsenal.option_by_id(w_id,sl,active_load[sl])
		tab_btn(32+s_idx*204,496,196,38,Arsenal.SLOT_NAMES[sl].to_upper(),"ed_slot/"+sl,g.editor_slot==sl,eq_opt.name)
	tab_btn(1068,496,180,38,"ALLE ENTFERNEN","ed_strip",false)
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
		var bg=Color("293a3fef") if equipped else (Color("1a313ced") if hover else Color("101f27e8"))
		rect(cx,cy,cw,ch,bg)
		rect(cx,cy,cw,4,ORANGE if equipped else (MINT if unlocked and hover else (Color("486370") if unlocked else Color("6e302c"))))
		txt(cx+12,cy+28,opt.name,16,LIGHT if unlocked else MUTED,font)
		var status_txt="AUSGERÜSTET" if equipped else ("BEREIT" if unlocked else "LVL %d NÖTIG"%opt.req)
		var status_col=ORANGE if equipped else (MINT if unlocked else BLOOD)
		txt(cx+12,cy+48,status_txt,12,status_col,mono)
		draw_multiline_string(font,Vector2(cx+12,cy+72),opt.desc,HORIZONTAL_ALIGNMENT_LEFT,cw-24,13,-1,LIGHT if unlocked else MUTED)
		if not unlocked:
			txt(cx+12,cy+ch-14,"Durch Abschüsse freischalten",11,MUTED,font)
		elif equipped:
			txt(cx+12,cy+ch-14,"Aktiv im Durchlauf",11,ORANGE,font)
		else:
			txt(cx+12,cy+ch-14,"Klicken zum Ausrüsten",11,MINT,font)
		buttons.append([r,"ed_att/"+str(opt.id)])
	# Right stats & starter panel (uses live hover preview!)
	var preview_load=active_load.duplicate()
	if hovered_opt!=null:
		preview_load[g.editor_slot]=hovered_opt.id
	var base_gun=R.gun(w_id)
	var bars=Arsenal.stat_bars(base_gun,preview_load)
	txt(956,114,"WAFFENWERTE",17,LIGHT,heading)
	txt(1244,113,("VORSCHAU" if hovered_opt!=null else "%d / 5 AUFSÄTZE"%Arsenal.equipped_count(active_load)),11,MINT if hovered_opt!=null else ORANGE,mono,1)
	rect(956,124,288,1,Color("304753"))
	for b_idx in bars.size():
		var st=bars[b_idx]
		var by=148+b_idx*32
		txt(956,by,st.name,11,MUTED,mono)
		txt(1244,by,st.text,11,LIGHT,mono,1)
		rect(956,by+6,288,8,Color("1a2a33"))
		var bw=288.0*st.base
		var cw=288.0*st.cur
		rect(956,by+6,minf(bw,cw),8,Color("5a7e8f"))
		if cw>bw+0.5:
			rect(956+bw,by+6,cw-bw,8,Color("4ce09a"))
		elif cw<bw-0.5:
			rect(956+cw,by+6,bw-cw,8,Color("e85c4f"))
	rect(956,342,288,1,Color("304753"))
	if hovered_opt!=null:
		txt(956,364,hovered_opt.name.to_upper(),13,ORANGE if hovered_opt.req<=w_prog.level else BLOOD,mono)
		draw_multiline_string(font,Vector2(956,384),hovered_opt.desc,HORIZONTAL_ALIGNMENT_LEFT,288,12,-1,LIGHT)
	else:
		txt(956,364,"FORTSCHRITT",12,MINT,mono)
		draw_multiline_string(font,Vector2(956,384),"Jede Waffe startet auf Level 1 ohne Aufsätze. Abschüsse bringen XP für Visiere, Mündungen, Griffe, Magazine und Schäfte.",HORIZONTAL_ALIGNMENT_LEFT,288,12,-1,MUTED)
	if w_id<5 and w_id<g.unlocked():
		var is_start=g.starter==w_id
		tab_btn(956,426,288,38,"AKTIVE STARTWAFFE" if is_start else "ALS STARTWAFFE WÄHLEN","ed_starter",is_start)

var map_scale=1.
var map_origin=Vector2.ZERO

func projected(q):
	return map_origin+q*map_scale

func draw_map(g):
	var yard=g.yard
	var plan=yard.layout
	var extent=plan.courts.bounds[0]
	for bounds in plan.courts.bounds: extent=extent.merge(bounds)
	map_scale=minf(510./extent.size.x,496./extent.size.y)
	map_origin=Vector2(367,370)-extent.get_center()*map_scale
	var here=g.last_room
	var floor_open=Color("2a575e")
	var floor_closed=Color("243442")
	rect(65,30,1150,660,Color("07141bf7"))
	txt(98,82,g.LOCATIONS[g.location],36,LIGHT,heading)
	txt(624,78,"FUNK   "+(g.code_text() if yard.power else "KEIN STROM"),15,ORANGE,mono,1)
	rect(96,96,1091,1,Color("405760"))
	rect(646,114,1,524,Color("324853"))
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
			draw_polyline(route,Color("83c2bf") if open else Color("50616b"),2,true)
			if key in plan.FORKS:
				draw_circle(route[route.size()/2],6,DARK)
		for i in 16:
			var p=projected(plan.POS[i])
			var col=floor_open if i in yard.opened else floor_closed
			var polygon=PackedVector2Array()
			for q in plan.courts.outlines[i]: polygon.append(projected(q))
			draw_colored_polygon(polygon,col)
			polygon.append(polygon[0])
			draw_polyline(polygon,MINT if i==here else Color("567381"),2 if i==here else 1,true)
			var actor_delta=projected(Vector2(g.body.position.x,g.body.position.z))-p
			var shift=Vector2.ZERO
			if actor_delta.length()<20:
				shift=Vector2(0,14 if actor_delta.y<0 else -14)
			txt(p.x,p.y+shift.y+5,"%02d"%(i+1),15,LIGHT if i in yard.opened else MUTED,mono,.5)
		for link in plan.LINKS:
			var a=link[0]
			var b=link[1]
			var key=Vector2i(a,b)
			var p=projected(plan.spans[key].points[0])
			if yard.gates.has(key):
				draw_circle(p,7,DARK)
				draw_circle(p,4.7,ORANGE if g.winter and key in yard.LIFTS else MUTED)
	var actor=projected(Vector2(g.body.position.x,g.body.position.z))
	var forward=Vector2(-sin(g.body.rotation.y),-cos(g.body.rotation.y))
	draw_circle(actor,9,DARK)
	draw_colored_polygon(PackedVector2Array([actor+forward*11,actor-forward*6+forward.orthogonal()*6,actor-forward*6-forward.orthogonal()*6]),MINT)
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
	txt(670,78,"GEBIET",15,MUTED,mono)
	txt(832,78,"WANDKAUF",15,MINT,mono)
	txt(1045,78,"STATIONEN",15,ORANGE,mono)
	for i in 16:
		var y=134+i*32
		if i==here: rect(660,y-21,529,29,Color("244651"))
		elif i%2==0: rect(660,y-21,529,29,Color("10232e"))
		txt(670,y,"%02d"%(i+1),15,MINT if i in yard.opened else MUTED,mono)
		txt(700,y,yard.NAMES[i] if g.winter or g.town else "Sektor %02d"%(i+1),15,LIGHT if i in yard.opened else MUTED)
		txt(832,y,"—" if gear[i].is_empty() else gear[i][0],14,MUTED if gear[i].is_empty() else MINT)
		txt(1045,y," · ".join(services[i]),13,ORANGE)
	rect(96,640,1091,1,Color("405760"))
	txt(100,668,"▲ Du    •    Gelb markiert Treppen" if g.town else "▲ Du    •    Helle Wege sind offen",15,MINT)
	txt(390,668,"● Kauftor",15,MUTED)
	if g.winter: txt(500,668,"● Netztor",15,ORANGE)
	txt(1186,668,g.controls.label("map").to_upper()+"   /   ZURÜCK      •      DIE ZEIT LÄUFT WEITER",15,MUTED,mono,1)

const GOLD=Color("f1c880")
const BLOOD=Color("e15148")
const ICE=Color("99dbe3")
const INK=Color("090e17")
var mist:GradientTexture2D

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
		mist.gradient.colors=PackedColorArray([Color("03070df2"),Color("050910bb"),Color("05091000")])
	draw_texture_rect(mist,Rect2(x-width/2,y-height/2,width,height),false)

func ink(x,y,s,sz,col=LIGHT,f=null,alignment=0):
	if not f: f=mono
	var w=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	var pos=Vector2(roundf(x-w*alignment),roundf(y))
	draw_string_outline(f,pos+Vector2(0,1),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,3,Color("080b11b9"))
	draw_string(f,pos,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func diamond(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func emblem(p,r,colour,winter):
	draw_circle(p,r+1.5,INK)
	draw_circle(p,r,Color("151d26"))
	draw_arc(p,r-1,0,TAU,64,colour,1.8,true)
	draw_arc(p,r-5,0,TAU,64,Color("907859"),1,true)
	for j in 8:
		var v=Vector2.RIGHT.rotated(j*PI/4)
		var d=v.orthogonal()
		var end=p+v*(r+(7 if j%2==0 else 3))
		draw_colored_polygon(PackedVector2Array([end,p+v*(r-3)+d*4,p+v*(r-7),p+v*(r-3)-d*4]),colour)
		if winter: draw_line(end,p+v*(r-6),INK,1,true)
	for j in 24:
		if j%3!=0:
			var v=Vector2.RIGHT.rotated(j*PI/12)
			draw_line(p+v*(r-2),p+v*(r-4),colour,1,true)

func gauge(x,y,w,h,amount,col):
	var step=clampf(amount,0.0,1.0)*w
	var shape=PackedVector2Array([Vector2(x,y),Vector2(x+w+5,y),Vector2(x+w,y+h),Vector2(x-5,y+h)])
	draw_colored_polygon(shape,Color("291b21"))
	draw_polyline(PackedVector2Array([shape[0],shape[1],shape[2],shape[3],shape[0]]),Color("b89b72"),1,true)
	if step>1:
		draw_colored_polygon(PackedVector2Array([Vector2(x+1,y+1),Vector2(x+step+3,y+1),Vector2(x+step-1,y+h-1),Vector2(x-3,y+h-1)]),col)
		draw_line(Vector2(x+1,y+1),Vector2(x+step+2,y+1),Color(1,1,1,0.32),1,true)

func ability_badge(x,key,label,delay,is_dash):
	var p=Vector2(x,687)
	var col=ICE if delay<=0 else MUTED
	diamond(p,15,Color("14232bea"))
	var edge=PackedVector2Array([p+Vector2(-15,0),p+Vector2(0,-15),p+Vector2(15,0),p+Vector2(0,15),p+Vector2(-15,0)])
	draw_polyline(edge,GOLD if delay<=0 else Color("697883"),1.4,true)
	if is_dash:
		for dx in [-5.,1.]:
			draw_polyline(PackedVector2Array([p+Vector2(dx,-5),p+Vector2(dx+5,0),p+Vector2(dx,5)]),col,2.,true)
	else:
		draw_circle(p,2.4,col)
		draw_arc(p,6.6,0,TAU,24,col,1.3,true)
	ink(x+20,692,key+"  "+(label if delay<=0 else "%.1f s"%maxf(.1,delay)),14,col)
	return x+56+mono.get_string_size(key+"  "+label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x

func counters(g,w):
	var c=g.controls
	var accent=GOLD if g.winter else Color("f5a061")
	shade(74,49,560,224)
	shade(1175,32,658,178)
	shade(86,694,714,316)
	shade(1220,690,668,296)
	# The round seal uses the same eight-point motif as the gate clock.
	var p=Vector2(72,69)
	emblem(p,35,accent,g.winter)
	ink(72,80,str(g.wave),32 if g.wave<100 else (23 if g.wave<1000 else 17),LIGHT,serif,0.5)
	var place=g.yard.NAMES[g.last_room] if g.winter or g.town else "Hafen"
	ink(124,48,"RUNDE",15,accent)
	ink(123,80,place,25,LIGHT,serif)
	var count=g.enemies.size()+g.spawn_list.size()
	var remaining="1 Infizierter" if count==1 else "%d Infizierte"%count
	ink(124,102,remaining,15,ICE)
	draw_line(Vector2(111,56),Vector2(249,56),Color("c49f65aa"),1)
	diamond(Vector2(251,56),3,accent)
	var task=g.objective()
	ink(1239,51,task,19,LIGHT,serif,1)
	ink(1240,76,("Strom an" if g.yard.power else "Kein Strom")+"   ·   "+c.label("map")+"  Karte",14,ICE,mono,1)
	diamond(Vector2(1253,45),5,accent)
	var gold=Vector2(49,595)
	draw_circle(gold,11,INK)
	draw_arc(gold,9,0,TAU,32,accent,2,true)
	diamond(gold,5,accent)
	ink(67,603,str(g.money),24,accent,serif)
	if g.info_time>0:
		ink(36,570,g.feedback,15,LIGHT)
	for i in g.perks.size():
		var a=Vector2(40,538-i*22)
		diamond(a,6,INK)
		diamond(a,4,Color(preload("res://dispenser.gd").GLOW[g.perks[i]]))
		ink(53,a.y+5,R.PERKS[g.perks[i]],15,ICE)
	var life=Vector2(64,656)
	emblem(life,25,accent,g.winter)
	rect(53,652,22,8,BLOOD)
	rect(60,645,8,22,BLOOD)
	ink(103,639,str(ceili(g.hp)),28,LIGHT,serif)
	ink(163,638,"/ "+str(g.max_hp),16,MUTED)
	gauge(105,649,207,12,g.hp/g.max_hp,BLOOD)
	var next_x=ability_badge(112,c.label("dash"),"Dash",g.dash_cooldown,true)
	ability_badge(next_x,c.label("pulse"),"Schockwelle",g.pulse_cooldown,false)
	for n in range(1,5):
		var x=105+207*n/5.0
		draw_line(Vector2(x+4,650),Vector2(x,660),Color("39161e9c"),2)
	var blade=g.knife_out or g.knife_time>0
	if not blade:
		var prog=Arsenal.xp_progress(int(g.weapon_xp.get(w.id,0)))
		var wlvl_txt="WAFFEN-LVL %d"%prog.level
		ink(1108,579,wlvl_txt,12,GOLD if prog.maxed else MINT,mono,1)
		rect(1118,572,122,4,Color("1a2a33cc"))
		var pr=1.0 if prog.maxed else clampf(float(prog.cur)/maxf(1.0,float(prog.need)),0.0,1.0)
		rect(1118,572,122*pr,4,GOLD if prog.maxed else accent)
	var nameplate="Messer" if blade else w.name
	var forged=not blade and w.level>0
	var tint=Color(R.TINT[w.infusion]) if forged else accent
	if forged:
		shade(1120,550,308,46)
		ink(1240,551,"%s   /   %s   %02d/20"%[R.NAMES[w.id].to_upper(),R.ELEMENTS[w.infusion].to_upper(),w.level],14,tint,mono,1)
	ink(1241,605,nameplate,24,tint,serif,1)
	if blade:
		var desc=c.label("fire")+"  Hieb    "+c.label("aim")+"  Stich" if g.knife_out else "Schnellhieb"
		ink(1241,650,desc,17,LIGHT,mono,1)
		gauge(1035,669,202,6,1.0-g.knife_time/g.knife_duration,accent)
	else:
		var low=w.ammo<=maxi(2,int(g.mag(w)*0.18))
		ink(1153,655,"%02d"%w.ammo,50,Color("ff8369") if low else LIGHT,heading,1)
		draw_line(Vector2(1164,653),Vector2(1175,622),accent,2,true)
		ink(1241,653,"%03d"%w.reserve,26,LIGHT,mono,1)
		var total=mini(24,g.mag(w))
		var filled=ceili(total*float(w.ammo)/g.mag(w))
		for n in total:
			var x=1239-n*8
			var col=(BLOOD if low else tint) if n<filled else Color("616573")
			draw_line(Vector2(x-3,680),Vector2(x,668),INK,6,true)
			draw_line(Vector2(x-3,680),Vector2(x,668),col,3,true)
		if g.reload_time>0 or w.ammo==0:
			var reload_hint="Nachladen …" if g.reload_time>0 else (c.label("reload")+" · Nachladen" if w.reserve else c.label("swap")+" · Wechseln")
			ink(1045 if g.mag(w)>99 else 1070,645,reload_hint,16,accent,mono,1)

func gameplay(g):
	if g.controls.held("map") or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK) or g.test_map:
		rect(0,0,1280,720,Color("020809aa"))
		draw_map(g)
		return
	if g.hurt_time>2.8:
		for i in 14:
			draw_rect(Rect2(i*5,i*5,1280-10*i,720-10*i),Color(0.8,0.08,0.02,(14-i)*0.041*(g.hurt_time-2.8)),false,5)
	var w=g.gun()
	counters(g,w)
	for h in g.yard.arrivals.hatches:
		if not h.reserved or h.room!=g.last_room: continue
		var local=g.body.to_local(h.p)
		var heading2d=Vector2(local.x,local.z).normalized()
		var marker=Vector2(640,360)+heading2d*162
		var tint=Color("ff993f")
		tint.a=0.78+0.22*sin(16*h.age)
		for j in 2:
			var point=marker-heading2d*j*8
			draw_polyline(PackedVector2Array([point-heading2d.rotated(0.74)*12,point,point-heading2d.rotated(-0.74)*12]),tint,3,true)
	for z in g.enemies:
		if z.rising>0: continue
		if z.boss:
			shade(640,62,490,102)
			gauge(475,76,330,7,z.hp/z.max,BLOOD)
			ink(640,64,z.kind.to_upper(),18,LIGHT,serif,0.5)
			if z.rush>0:
				txt(640,151,{"Taucher":"RAMMSTOSS   /   AUSWEICHEN","Lotsin":"PEILSTRAHL   /   SEITLICH LAUFEN","Echogeber":"SCHALLIMPULS   /   ABSTAND HALTEN"}[z.kind],16,ORANGE,mono,0.5)
		var delta=g.body.to_local(z.node.position)
		if delta.length()<5.5 and (delta.z>0 or absf(delta.x)>-delta.z):
			var d=Vector2(delta.x,delta.z).normalized()
			var tip=Vector2(640,360)+d*130
			draw_colored_polygon(PackedVector2Array([tip,tip-d.rotated(0.52)*14,tip-d.rotated(-0.52)*14]),ORANGE if delta.length()<2.6 else MUTED)
	if g.title_time>0 and (g.boss!="" or g.wave>=15 and g.wave%10==5): ink(640,188,g.banner,30,GOLD,serif,0.5)
	if g.weapon_toast_time>0:
		var alpha=clampf(g.weapon_toast_time/0.6,0.0,1.0)
		var tw=clampf(mono.get_string_size(g.weapon_toast,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+48.0,320.0,1100.0)
		var tx=640.0-tw*0.5
		rect(tx,108,tw,34,Color(0.03,0.08,0.11,0.88*alpha))
		rect(tx,108,tw,3,Color(0.95,0.78,0.50,alpha))
		txt(640,130,g.weapon_toast,15,Color(0.95,0.93,0.86,alpha),mono,0.5)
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
				0: pass # Bare iron sights: rely on the 3D iron sight posts!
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
			draw_line(center+dir*8,center+dir*17,ORANGE if g.hit_head else Color.WHITE,3)
	if g.interact!=null and g.interact.kind in ["power","radio","tower"]:
		ink(640,610,"["+g.controls.label("use")+"]  "+g.prompt(g.interact),18,GOLD,serif,.5)

func _draw():
	var g=game
	if not g or not g.yard: return
	buttons=[]
	if g.state=="menu": menu(g); return
	if g.state=="editor": draw_editor(g); return
	if g.state=="fight": gameplay(g); return
	rect(0,0,1280,720,Color("05141adf"))
	if g.state=="controls":
		bindings(g)
		return
	header(80,78)
	match g.state:
		"help":
			txt(80,161,"DIE NACHT ÜBERLEBEN",55,LIGHT,heading)
			var c=g.controls
			var rows=[[c.label("forward")+c.label("left")+c.label("back")+c.label("right")+"  /  "+c.label("sprint"),"Laufen und sprinten"],[c.label("slide")+"  /  "+c.label("slide2"),"Im Sprint einmal drücken, 1,15 s bis zum nächsten Slide"],[c.label("dash")+"  /  "+c.label("pulse"),"Dash in Laufrichtung, Schockwelle gegen nahe Gegner"],[c.label("jump"),"Slide-Jump im Rutschen, für Hops bei Landung neu drücken"],[c.label("fire")+"  /  "+c.label("aim"),"Feuern und zielen"],[c.label("reload")+" / "+c.label("strike")+" / "+c.label("swap"),"Nachladen, schneller Messerhieb, Waffe wechseln"],[c.label("blade"),"Messer ziehen oder wegstecken"],[c.label("use")+"  /  "+c.label("mod")+"  /  "+c.label("map"),"Direkt kaufen, Element an der Schmiede wählen, Karte halten"],["1  2  3","Karte wählen und direkt die nächste Runde starten"],["Esc   /   "+c.label("fullscreen"),"Pause und Optionen, Vollbild umschalten"]]
			for i in rows.size():
				txt(84,201+i*31,rows[i][0],18,MINT,mono)
				txt(426,201+i*31,rows[i][1],19,LIGHT)
			txt(84,522,"Mit Strom erhöht die Schmiede Schaden, Feuerrate und Munition in 20 Stufen.",20,LIGHT)
			txt(84,554,"Funkspur: Aktiviere die drei Empfänger in der angezeigten Reihenfolge, dann den Sendemast.",18,LIGHT)
			txt(84,583,"Waffen sammeln durch Abschüsse XP und schalten Aufsätze für den Waffen-Editor frei.",18,MINT)
			btn(84,605,275,51,"Zurück","menu")
		"draft":
			txt(80,182,"WÄHLE EINE VERBESSERUNG",53,LIGHT,heading)
			txt(82,226,"RUNDE  %02d    /    "%g.wave+R.ELEMENTS[g.element].to_upper(),18,MINT,mono)
			for i in 3:
				var p=Rect2(80+380*i,274,358,244)
				var hover=p.has_point(get_local_mouse_position()) if g.pad_index<0 else g.pad_index==i
				var col=MINT if hover else ORANGE
				var data=R.card(g.picks[i],g.element)
				rect(p.position.x,274,358,244,PANEL)
				rect(p.position.x,274,358,5,col)
				txt(p.position.x+25,334,"0"+str(i+1),24,col,mono)
				txt(p.position.x+25,395,data[0].to_upper(),31,LIGHT,heading)
				draw_multiline_string(font,Vector2(p.position.x+25,438),data[1],HORIZONTAL_ALIGNMENT_LEFT,305,18,-1,MUTED)
				buttons.append([p,i])
			txt(80,579,"1   2   3     /     AUSWÄHLEN UND SOFORT WEITERSPIELEN",16,MUTED,mono)
		"pause":
			txt(80,180,"PAUSE",60,LIGHT,heading)
			btn(80,222,400,54,"Weiterspielen","resume",true)
			btn(80,294,400,48,"Steuerung & Maus","controls")
			btn(80,358,400,48,"Ton    %d %%"%roundi(g.loudness*100),"laut")
			btn(80,422,400,48,"Grafik   "+("Hoch" if g.high_detail else "Leistung"),"detail")
			btn(80,493,400,48,"Partie beenden","menu")
			txt(80,576,"Esc    Weiterspielen",17,MUTED,mono)
		"dead","win":
			txt(80,224,"SIGNAL EMPFANGEN" if g.state=="win" else "SCHICHTENDE",73,LIGHT,heading)
			txt(81,287,"RUNDEN   %d        ABSCHÜSSE   %d        REKORD   %d"%[g.cleared,g.kills,maxi(g.high,g.cleared)],22,MINT,mono)
			var reply="„Signal aus dem Testgelände empfangen. Wir holen euch raus.“" if g.town else "„Hier Bergwacht. Wir haben euer Signal. Haltet die Stellung.“" if g.winter else "„Hier Küstenwache. Wir haben euch auf dem Schirm.“"
			var loss="Zwischen den Häusern verstummt der Funk." if g.town else "Über der Festung erlischt das letzte Licht." if g.winter else "Die Anlage verstummt. Morgen liegen die Wege anders."
			txt(81,345,reply if g.state=="win" else loss,22,LIGHT)
			btn(80,421,325,59,"Neue Partie","restart",true)
			btn(424,421,286,59,"Hauptmenü","menu")
