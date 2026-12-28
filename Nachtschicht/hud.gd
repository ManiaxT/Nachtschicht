extends Control
const Party=preload("res://coop_ui.gd")
const PingUI=preload("res://ping_ui.gd")
const R=preload("res://rules.gd")
const Aug=preload("res://augments.gd")
const Arsenal=preload("res://arsenal.gd")
const Dispenser=preload("res://dispenser.gd")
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
var dial=SystemFont.new()
var ability_was_ready=[true,true,true]
var ability_flash=[0.0,0.0,0.0]
var fps_ms=16.6
var theme_cache={}
var vp_size=Vector2(1280,720)
var ui_offset=Vector2.ZERO
var frame_dt=0.016
var hover_anim={}

func hover_t(key,active) -> float:
	var target=1.0 if active else 0.0
	if game and game.testing:
		hover_anim[key]=target
		return target
	var cur=float(hover_anim.get(key,0.0))
	cur=lerpf(cur,target,clampf(frame_dt*18.0,0.08,0.48))
	if absf(cur-target)<0.004: cur=target
	hover_anim[key]=cur
	return cur

func sync_viewport():
	var v=get_viewport_rect().size
	if v.x<1.0 or v.y<1.0: v=Vector2(1280,720)
	vp_size=v
	ui_offset=Vector2((v.x-1280.0)*0.5,(v.y-720.0)*0.5)
	if size!=v: size=v

func ui_pos(p):
	return p-ui_offset

func mouse_pos():
	return get_local_mouse_position()-ui_offset

func fill_screen(col):
	draw_rect(Rect2(-ui_offset,vp_size),col)

static func format_num(n):
	var s=str(absi(int(n)))
	var out=""
	for i in s.length():
		if i>0 and (s.length()-i)%3==0: out+="."
		out+=s[i]
	return ("-"+out) if int(n)<0 else out

func _load_font(path:String,fallback:Font) -> Font:
	var bytes=FileAccess.get_file_as_bytes(path)
	if not bytes.is_empty():
		var ff=FontFile.new()
		ff.data=bytes
		ff.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
		ff.fallbacks=[fallback]
		return ff
	return fallback

func _ready():
	var sys_sans=SystemFont.new()
	sys_sans.font_names=PackedStringArray(["Segoe UI","DejaVu Sans","Arial"])
	var sys_bold=SystemFont.new()
	sys_bold.font_names=PackedStringArray(["Bahnschrift","DejaVu Sans","Arial"])
	sys_bold.font_weight=700
	serif.font_names=PackedStringArray(["Cambria","Georgia","Times New Roman"])
	serif.font_weight=700
	heading=_load_font("res://fonts/BarlowCondensed-ExtraBold.ttf",sys_bold)
	mono=_load_font("res://fonts/ChakraPetch-Bold.ttf",sys_bold)
	dial=mono
	font=_load_font("res://fonts/ChakraPetch-Medium.ttf",sys_sans)
	size=Vector2(1280,720)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	theme_cache={
		"town":{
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
		},
		"winter":{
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
		},
		"harbor":{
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
	}

func _process(dt):
	frame_dt=clampf(dt,0.001,0.1)
	sync_viewport()
	fps_ms=lerpf(fps_ms,clampf(dt*1000.0,0.1,250.0),clampf(dt*6.0,0.05,0.35))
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
	if g and g.town: return theme_cache["town"]
	if g and g.winter: return theme_cache["winter"]
	return theme_cache["harbor"]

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
	var hover=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("btn:"+str(action),hover)
	var base_bg=Color(0.055,0.092,0.128,0.88)
	var hov_bg=Color(0.085,0.145,0.195,0.96)
	var bg=t.accent.lerp(t.accent2,ht) if selected else base_bg.lerp(hov_bg,ht)
	draw_rect(b,bg)
	if selected:
		rect(x,y,4,h,LIGHT if hover else Color(DARK.r,DARK.g,DARK.b,0.55))
		if ht>0.02: rect(x,y,w,1.5,Color(LIGHT.r,LIGHT.g,LIGHT.b,0.75*ht))
	else:
		var bar_w=lerpf(3.0,5.0,ht)
		rect(x,y,bar_w,h,t.border_dim.lerp(t.accent2,ht))
		if ht>0.02:
			rect(x,y,w,1.0,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.45*ht))
			rect(x,y+h-1.0,w,1.0,Color(t.accent2.r,t.accent2.g,t.accent2.b,0.28*ht))
	var fsz=fit_size(s,w-34,18,13,mono)
	var tx=x+16.0+roundf(5.0*ht)
	txt(tx,y+h*0.5+6,s,fsz,DARK if selected else t.text.lerp(LIGHT,ht),mono)
	buttons.append([b,action])

func cycle(p,step):
	for item in buttons:
		if item[0].has_point(p) and item[1] in ["location","difficulty","starter","element","tod"]:
			return click(p,step)
	return false

func click(p,step=1):
	var g=game
	for item in buttons:
		if not item[0].has_point(p): continue
		var act=item[1]
		var eff_step=step
		if eff_step==1 and act in ["location","difficulty","element"] and p.x<item[0].position.x+item[0].size.x*0.34:
			eff_step=-1
		if act is String and act.begins_with("net/"):
			Party.action(g.coop,act.trim_prefix("net/"))
			buttons=[]
			return true
		if g.state=="career":
			if act=="back":
				g.confirm_prestige=false
				g.change(g.career_from)
			elif act.begins_with("category/"):
				g.confirm_prestige=false
				g.career_tab=int(act.get_slice("/",1))
			elif act.begins_with("camo/"):
				var index=int(act.get_slice("/",1))
				if g.career.unlocked(index):
					g.career.camo=index
					g.save()
					g.audio.play_sfx("draw")
				else: g.audio.play_sfx("ui_deny")
			elif act=="prestige":
				g.confirm_prestige=true
			elif act=="cancel_prestige":
				g.confirm_prestige=false
			elif act=="confirm_prestige" and g.confirm_prestige:
				g.confirm_prestige=false
				if g.career.promote():
					g.save()
					g.audio.play_sfx("reward")
			elif act.begins_with("rank/"):
				if g.career.buy(int(act.get_slice("/",1))):
					g.save()
					g.audio.play_sfx("buy",1.15)
				else: g.audio.play_sfx("ui_deny")
			elif act=="toggle_test_account":
				g.switch_account(not g.test_account)
				g.audio.play_sfx("buy" if g.test_account else "draw",1.08)
			buttons=[]
			return true
		if g.state=="controls":
			var c=g.controls
			if act.begins_with("bind/"):
				c.capture=act.trim_prefix("bind/")
				c.note=""
			elif act=="return": g.close_controls()
			elif act=="reset": c.reset(); g.save()
			elif act=="tod":
				g.time_of_day=posmod(g.time_of_day+eff_step,g.tod_count(g.location))
				g.yard.apply_time_of_day(g.time_of_day)
				g.save()
				g.stage.sync(g,0.)
			elif act=="fps": g.show_fps=not g.show_fps; g.save()
			elif act=="sandbox": g.toggle_sandbox()
			elif act=="toggle_test_account":
				g.switch_account(not g.test_account)
				g.audio.play_sfx("buy" if g.test_account else "draw",1.08)
			elif act=="laut": g.loudness=fmod(snappedf(g.loudness+0.2,0.2),1.2); g.audio.volume=g.loudness; g.save()
			elif act=="music_vol": g.music_volume=fmod(snappedf(g.music_volume+0.2,0.2),1.2); g.audio.music_volume=0.0 if g.testing else g.music_volume; g.save()
			elif act=="music_dir": g.audio.open_music_folder()
			elif act=="music_reload": g.audio.reload_music()
			elif act=="music_next": g.audio.next_track()
			elif act=="help": g.change("help")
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
			elif act=="ed_reset":
				g.editor_yaw=-0.12
				g.editor_pitch=0.05
				g.editor_zoom=1.0
			elif act=="ed_prev" or act=="ed_next":
				g.editor_weapon=posmod(g.editor_weapon+(1 if act=="ed_next" else -1),R.NAMES.size())
				g.editor_group=R.gun(g.editor_weapon).group
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.05)
			elif act=="ed_grp_cycle":
				var gstep=-1 if p.x<item[0].position.x+item[0].size.x*0.38 else 1
				g.editor_group=posmod(g.editor_group+gstep,7)
				g.editor_weapon=Arsenal.group_ids(g.editor_group)[0]
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.0)
			elif act=="ed_wpn_cycle":
				var wstep=-1 if p.x<item[0].position.x+item[0].size.x*0.38 else 1
				g.editor_weapon=posmod(g.editor_weapon+wstep,R.NAMES.size())
				g.editor_group=R.gun(g.editor_weapon).group
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.05)
			elif act=="ed_camo":
				var cur_c=g.weapon_camo(g.editor_weapon)
				for i in range(1,Arsenal.CAMOS.size()+1):
					var index=(cur_c+i)%Arsenal.CAMOS.size()
					if g.camo_unlocked(g.editor_weapon,index):
						g.select_weapon_camo(g.editor_weapon,index)
						break
				g.editor_element=-1
				g.editor_camo_hover=-1
				g.rebuild_editor_preview()
			elif act.begins_with("ed_camo_pick/"):
				var cidx=int(act.trim_prefix("ed_camo_pick/"))
				if g.select_weapon_camo(g.editor_weapon,cidx):
					g.editor_element=-1
					g.editor_camo_hover=-1
					g.rebuild_editor_preview()
					g.audio.play_sfx("buy",1.08)
				else:
					g.audio.play_sfx("ui_deny")
			elif act=="ed_all_finishes":
				g.apply_finish_to_all()
			elif act.begins_with("ed_pap/"):
				g.select_pap_skin(int(act.trim_prefix("ed_pap/")))
				g.audio.play_sfx("buy",1.04)
			elif act=="ed_galaxy" or act=="ed_cracks":
				g.select_finish(act=="ed_cracks")
			elif act=="ed_element":
				g.editor_element=(g.editor_element+1)%R.ELEMENTS.size()
				g.rebuild_editor_preview()
			elif act=="ed_plain":
				g.editor_element=-1
				g.rebuild_editor_preview()
			elif act=="ed_test_account":
				g.switch_account(not g.test_account)
				g.audio.play_sfx("buy" if g.test_account else "draw",1.08)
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
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.0)
			elif act.begins_with("ed_wpn/"):
				g.editor_weapon=int(act.trim_prefix("ed_wpn/"))
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.05)
			elif act.begins_with("ed_slot/"):
				g.editor_slot=act.trim_prefix("ed_slot/")
				g.editor_hover=-1
				if g.editor_camo_hover!=-1:
					g.editor_camo_hover=-1
					g.rebuild_editor_preview()
				g.audio.play_sfx("draw",0.95)
			elif act.begins_with("ed_att/"):
				var att_id=int(act.trim_prefix("ed_att/"))
				if g.equip_attachment(g.editor_weapon,g.editor_slot,att_id):
					g.audio.play_sfx("buy",1.08)
					g.rebuild_editor_preview()
				else:
					g.audio.play_sfx("ui_deny")
			buttons=[]
			return true
		match act:
			"location":
				g.location=posmod(g.location+eff_step,g.LOCATIONS.size())
				g.time_of_day %= g.tod_count(g.location)
				g.save()
				g.menu()
			"endless": g.start()
			"career":
				g.career.refresh()
				g.confirm_prestige=false
				g.career_from=g.state
				g.change("career")
			"retire":
				if g.coop.playing: g.coop.leave()
				else: g.end_run()
			"editor": g.open_editor()
			"menu": g.menu()
			"help": g.change("help")
			"resume": g.change(g.previous)
			"restart": g.start()
			"quit": g.get_tree().quit()
			"difficulty": g.difficulty=posmod(g.difficulty+eff_step,3); g.save()
			"element": g.element=posmod(g.element+eff_step,5); g.save(); g.stage.sync(g,0.)
			"starter": g.starter=posmod(g.starter+eff_step,g.unlocked()); g.save(); g.stage.sync(g,0.)
			"detail": g.high_detail=not g.high_detail; g.yard.set_detail(g.high_detail); g.save()
			"tod": g.time_of_day=posmod(g.time_of_day+eff_step,g.tod_count(g.location)); g.yard.apply_time_of_day(g.time_of_day); g.save(); g.stage.sync(g,0.)
			"fps": g.show_fps=not g.show_fps; g.save()
			"sandbox": g.toggle_sandbox()
			"toggle_test_account": g.switch_account(not g.test_account); g.audio.play_sfx("buy" if g.test_account else "draw",1.08)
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
	_tracked_txt(x,125,label.to_upper(),12,Color("c8d6e0"),mono,2.0)
	txt(x+501,126,"%.2f ×"%value,18,t.accent,mono,1)
	var a=x+55
	var b=a+391
	var center=lerpf(a,b,(value-0.1)/(maximum-0.1))
	rect(a,y-2,391,4,Color(1,1,1,0.16))
	rect(a,y-2,center-a,4,t.accent)
	for i in 2:
		var r=Rect2(x+461*i,y-16,40,32)
		var focus=buttons.size()==game.pad_index if game.pad_index>=0 else r.has_point(mouse_pos())
		rect(r.position.x,r.position.y,40,32,t.accent if focus else Color(0.042,0.068,0.096,0.88))
		draw_rect(r,t.accent if focus else Color(1,1,1,0.24),false,1.2)
		txt(r.position.x+20,y+7,"+" if i else "−",21,DARK if focus else Color("edf2f6"),mono,0.5)
		buttons.append([r,id+("+" if i else "-")])
	draw_rect(Rect2(center-7.0,y-9.0,14.0,18.0),INK)
	draw_rect(Rect2(center-5.5,y-7.5,11.0,15.0),Color("f4f1ea") if drag==id else t.accent)
	buttons.append([Rect2(a-10,y-14,411,28),"drag"+id])

func bindings(g):
	var t=theme(g)
	var ctrl=g.controls
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	fill_screen(Color(0.006,0.011,0.018,0.92))
	# Top header matching Main Menu & Waffen-Editor (sliders stay at y=157 and keybinds at y=192 for check_controls).
	_draw_sector_badge(98.0,50.0,t)
	_tracked_txt(128.0,42.0,"NACHTSCHICHT  /  KONFIGURATION",11,Color("9fb2c0"),mono,2.2)
	ink(126.0,78.0,"EINSTELLUNGEN",42,Color("f4f1ea"),heading)
	rect(128.0,85.0,118.0,2.8,t.accent)
	# Compact general/audio settings strip along the top-right (keeps keybind rows at y=192 untouched).
	tab_btn(392,44,154,34,"Tag: "+g.TOD_NAMES[g.time_of_day],"tod",false,"",t)
	tab_btn(552,44,88,34,"FPS: "+("An" if g.show_fps else "Aus"),"fps",g.show_fps,"",t)
	tab_btn(646,44,96,34,"Test: "+("An" if g.sandbox_mode else "Aus"),"sandbox",g.sandbox_mode,"",t)
	tab_btn(748,44,126,34,"Test-Acc: "+("An" if g.test_account else "Aus"),"toggle_test_account",g.test_account,"",t)
	tab_btn(880,44,102,34,"SFX %d%%"%roundi(g.loudness*100),"laut",g.loudness>0.01,"",t)
	tab_btn(988,44,108,34,"Musik %d%%"%roundi(g.music_volume*100),"music_vol",g.music_volume>0.01,"",t)
	tab_btn(1102,44,98,34,"Hilfe","help",false,"",t)
	rect(80.0,98.0,1120.0,1.0,Color(1,1,1,0.22))
	slider(80,"sens","Empfindlichkeit",ctrl.sens,4.0,t)
	slider(663,"aim","Faktor beim Zielen",ctrl.aim,1.5,t)
	rect(80.0,183.0,1120.0,1.0,Color(1,1,1,0.18))
	rect(622.0,192.0,1.0,390.0,Color(1,1,1,0.18))
	for i in ctrl.DEFAULTS.size():
		var action=ctrl.DEFAULTS.keys()[i]
		var x=80+583*int(i>=13)
		var y=192+(i%13)*30
		var r=Rect2(x,y,501,29)
		var focus=buttons.size()==g.pad_index if g.pad_index>=0 else r.has_point(mouse_pos())
		var capture=ctrl.capture==action
		var row_bg=Color(t.accent2.r,t.accent2.g,t.accent2.b,0.16) if capture else (Color(1,1,1,0.09) if focus else Color(1,1,1,0.025 if (i%13)%2==0 else 0.01))
		rect(x,y,501,28,row_bg)
		if capture or focus:
			rect(x,y,3.0,28,t.accent2 if capture else t.accent)
		rect(x,y+28,501,1,Color(1,1,1,0.08))
		txt(x+12,y+20,ctrl.NAMES[action],15,Color("f4f1ea") if (focus or capture) else Color("d8e2ea"),font)
		var label="TASTE DRÜCKEN …" if capture else ctrl.label(action)
		if capture:
			txt(x+488,y+20,label,13,t.accent2,mono,1)
		else:
			var kw=maxf(32.0,mono.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.0)
			var kx=x+490.0-kw
			draw_rect(Rect2(kx,y+4.0,kw,20.0),Color(0.03,0.05,0.075,0.92))
			draw_rect(Rect2(kx,y+4.0,kw,20.0),t.accent if focus else Color(1,1,1,0.28),false,1.1)
			txt(kx+kw*0.5,y+18.5,label,12,t.accent if focus else Color("edf2f6"),mono,0.5)
		buttons.append([r,"bind/"+action])
	rect(80.0,594.0,1120.0,1.0,Color(1,1,1,0.22))
	var note_txt="Esc bricht die Eingabe ab" if ctrl.capture!="" else (ctrl.note if ctrl.note!="" else "Aktion anklicken und Taste drücken. Bereits belegte Tasten werden getauscht.")
	txt(80,616,note_txt,fit_size(note_txt,620.0,13,10,font),t.accent2 if ctrl.capture!="" else Color("8ea0ae"),font)
	_menu_primary_cta(80.0,632.0,214.0,44.0,"ZURÜCK","return",t)
	# Compact MP3 music controls centered in the bottom bar (track readout right-aligned so it never meets the hint).
	var has_next=g.audio.current_playlist.size()>1
	var mx_m=324.0
	var mlabel="♪  "+(g.audio.current_track if g.audio.current_track!="" else "Eigene MP3 in music/menu & music/game")
	txt(1200.0,616.0,mlabel,fit_size(mlabel,460.0,12,10,mono),t.accent2 if g.audio.current_track!="" else Color("7c8f9c"),mono,1)
	if has_next:
		tab_btn(mx_m,636,164,38,"Musik-Ordner","music_dir",false,"",t)
		tab_btn(mx_m+172,636,154,38,"Neu laden","music_reload",false,"",t)
		tab_btn(mx_m+334,636,150,38,"Nächster Titel","music_next",false,"",t)
	else:
		tab_btn(mx_m,636,236,38,"Musik-Ordner","music_dir",false,"",t)
		tab_btn(mx_m+244,636,240,38,"Musik neu laden","music_reload",false,"",t)
	_summary_sec_btn(858.0,632.0,342.0,44.0,"STANDARD WIEDERHERSTELLEN","reset",t)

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
	ink(x+54,y-2,t.tag,15,t.accent2,mono)

func menu_row(x,y,w,h,title,value,act,t,primary=false):
	var b=Rect2(x,y,w,h)
	var focus=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("row:"+str(act),focus)
	var fill=t.accent.lerp(t.accent2,ht) if primary else Color(0.055,0.092,0.128,0.88).lerp(Color(0.095,0.16,0.215,0.96),ht)
	var fg=DARK if primary else t.text.lerp(LIGHT,ht)
	draw_rect(b,fill)
	if primary:
		rect(x,y,4,h,LIGHT if focus else Color(DARK.r,DARK.g,DARK.b,0.45))
		txt(x+16+roundf(5.0*ht),y+31,title,24,fg,heading)
		txt(x+17+roundf(5.0*ht),y+51,value,14,fg,mono)
	else:
		rect(x,y,lerpf(3.0,5.0,ht),h,t.border_dim.lerp(t.accent2,ht))
		var tx=x+14.0+roundf(4.0*ht)
		txt(tx,y+18,title,12,t.accent2 if not focus else LIGHT,mono)
		txt(tx,y+41,value,fit_size(value,w-32,18,13,font),fg,font)
	buttons.append([b,act])

func _tracked_txt(x,y,s,sz,col,f,spacing=2.6,align=0.0):
	var total=0.0
	for i in s.length():
		total+=f.get_string_size(s.substr(i,1),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
		if i<s.length()-1: total+=spacing
	var cx=x-total*align
	for i in s.length():
		var ch=s.substr(i,1)
		draw_string(f,Vector2(cx+1.0,y+1.2),ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,Color(0,0,0,0.68))
		draw_string(f,Vector2(cx,y),ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
		cx+=f.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x+spacing

func _draw_sector_badge(cx,cy,t):
	var col=t.accent
	# Crisp tactical segmented circular badge frame matching the mockup emblem.
	draw_arc(Vector2(cx,cy),21.5,-PI*0.78,PI*0.32,28,col,2.2,true)
	draw_arc(Vector2(cx,cy),21.5,PI*0.48,PI*1.08,20,col,2.2,true)
	draw_arc(Vector2(cx,cy),17.0,0.0,TAU,28,Color(col.r,col.g,col.b,0.28),1.0,true)
	if t.style=="winter":
		# Watchtower silhouette inside the circular sector emblem.
		draw_polyline(PackedVector2Array([Vector2(cx-8,cy-4),Vector2(cx,cy-12),Vector2(cx+8,cy-4)]),col,1.8,true)
		draw_rect(Rect2(cx-6.5,cy-4,13.0,6.5),col,false,1.6)
		draw_line(Vector2(cx-6.5,cy+2.5),Vector2(cx-9.5,cy+13.0),col,1.8,true)
		draw_line(Vector2(cx+6.5,cy+2.5),Vector2(cx+9.5,cy+13.0),col,1.8,true)
		draw_line(Vector2(cx-7.5,cy+6.5),Vector2(cx+8.5,cy+11.5),col,1.3,true)
		draw_line(Vector2(cx+7.5,cy+6.5),Vector2(cx-8.5,cy+11.5),col,1.3,true)
	elif t.style=="town":
		for i in 4:
			var d=Vector2.RIGHT.rotated(i*PI*0.25)
			draw_line(Vector2(cx,cy)-d*11.0,Vector2(cx,cy)+d*11.0,col,2.0 if i%2==0 else 1.3,true)
		draw_circle(Vector2(cx,cy),3.8,col)
	else:
		# Harbor crane / beacon silhouette.
		draw_line(Vector2(cx-8,cy+12),Vector2(cx-5,cy-10),col,1.9,true)
		draw_line(Vector2(cx+2,cy+12),Vector2(cx-1,cy-10),col,1.9,true)
		draw_line(Vector2(cx-11,cy-7),Vector2(cx+11,cy-10),col,2.0,true)
		draw_line(Vector2(cx+8,cy-9),Vector2(cx+8,cy+1),col,1.4,true)
		draw_line(Vector2(cx-7,cy+3),Vector2(cx+1,cy-3),col,1.3,true)
		draw_line(Vector2(cx-11,cy+12),Vector2(cx+9,cy+12),col,1.6,true)

func _draw_menu_icon(kind,cx,cy,col):
	var c=Vector2(cx,cy)
	match kind:
		"coop":
			# Dual operator silhouette (front + secondary behind-right).
			draw_arc(c+Vector2(-4,-5.5),4.0,0.0,TAU,18,col,1.8,true)
			draw_arc(c+Vector2(-4,8.5),8.5,PI*1.12,PI*1.88,18,col,1.8,true)
			draw_line(c+Vector2(-11.8,6.5),c+Vector2(3.8,6.5),col,1.6,true)
			draw_arc(c+Vector2(6.5,-4.0),3.1,0.0,TAU,16,col,1.6,true)
			draw_arc(c+Vector2(6.5,7.5),6.5,PI*1.22,PI*1.86,14,col,1.6,true)
			draw_line(c+Vector2(4.0,5.8),c+Vector2(12.2,5.8),col,1.5,true)
		"gun":
			# Clean minimalist tactical assault rifle silhouette.
			draw_colored_polygon(PackedVector2Array([
				c+Vector2(-13,-2.5),c+Vector2(-8,-2.5),c+Vector2(-6,-4.0),c+Vector2(5,-4.0),
				c+Vector2(6.5,-2.2),c+Vector2(14,-2.2),c+Vector2(14,-0.2),c+Vector2(6.5,-0.2),
				c+Vector2(5,1.5),c+Vector2(2.2,1.5),c+Vector2(3.4,7.5),c+Vector2(0.8,7.8),
				c+Vector2(-0.5,1.8),c+Vector2(-3.2,1.8),c+Vector2(-4.5,6.8),c+Vector2(-7.0,6.8),
				c+Vector2(-6.0,1.5),c+Vector2(-8.5,1.5),c+Vector2(-13,4.2)
			]),col)
			draw_line(c+Vector2(-2.5,-5.8),c+Vector2(2.2,-5.8),col,1.6,true)
		"career":
			# Triple stacked rank chevrons.
			for ci in 3:
				var yo=-6.5+ci*6.0
				draw_polyline(PackedVector2Array([
					c+Vector2(-8.5,yo+4.2),c+Vector2(0.0,yo-1.5),c+Vector2(8.5,yo+4.2)
				]),col,2.1,true)
		"outfit":
			# Tactical plate-carrier / armor vest outline.
			draw_polyline(PackedVector2Array([
				c+Vector2(-5.5,-9.5),c+Vector2(-2.8,-9.5),c+Vector2(-2.0,-6.2),c+Vector2(2.0,-6.2),
				c+Vector2(2.8,-9.5),c+Vector2(5.5,-9.5),c+Vector2(6.5,-4.5),c+Vector2(9.2,-2.2),
				c+Vector2(8.8,9.2),c+Vector2(-8.8,9.2),c+Vector2(-9.2,-2.2),c+Vector2(-6.5,-4.5),
				c+Vector2(-5.5,-9.5)
			]),col,1.8,true)
			draw_rect(Rect2(cx-5.2,cy-1.5,10.4,3.4),col,false,1.4)
			draw_rect(Rect2(cx-5.2,cy+3.5,4.4,3.6),col,false,1.3)
			draw_rect(Rect2(cx+0.8,cy+3.5,4.4,3.6),col,false,1.3)
		"settings":
			# Precision 8-tooth mechanical gear icon.
			draw_arc(c,6.4,0.0,TAU,20,col,2.0,true)
			draw_arc(c,2.8,0.0,TAU,14,col,1.7,true)
			for gi in 8:
				var a=gi*(TAU/8.0)
				var d=Vector2(cos(a),sin(a))
				draw_line(c+d*6.8,c+d*10.2,col,2.8,true)
		"quit":
			# Clean power icon.
			draw_arc(c+Vector2(0,1.0),8.6,-PI*0.26,PI*1.26,24,col,2.1,true)
			draw_line(c+Vector2(0,-9.5),c+Vector2(0,-0.5),col,2.2,true)

func _menu_primary_cta(x,y,w,h,label,act,t):
	var prev_ht=float(hover_anim.get("mcta:"+str(act),0.0))
	var hit=Rect2(x,y,w+roundf(16.0*prev_ht),h)
	var focus=hit.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("mcta:"+str(act),focus)
	var draw_w=w+roundf(16.0*ht)
	var fill=t.accent.lerp(Color("ffd966"),ht*0.55)
	# Solid bold amber banner with crisp angled dark hazard slashes cutting the right edge.
	var sl=18.0
	var main_poly=PackedVector2Array([
		Vector2(x,y),
		Vector2(x+draw_w,y),
		Vector2(x+draw_w-sl,y+h),
		Vector2(x,y+h)
	])
	draw_colored_polygon(main_poly,fill)
	# Cut 3 sharp diagonal dark hazard stripes cleanly across the right tail of the gold bar.
	var stripe_col=Color(0.03,0.05,0.07,0.96)
	for si in 3:
		var sx=x+draw_w-16.0-si*20.0
		var cut=PackedVector2Array([
			Vector2(sx-8.0,y),
			Vector2(sx,y),
			Vector2(sx-sl,y+h),
			Vector2(sx-sl-8.0,y+h)
		])
		draw_colored_polygon(cut,stripe_col)
	# Crisp black play triangle & heavy condensed uppercase title (auto-fitted so hazard slashes never clip text).
	var py=y+h*0.5
	var px=x+18.0+roundf(4.0*ht)
	var txt_max=maxf(60.0,draw_w-116.0)
	var fsz=fit_size(label,txt_max,30,17,heading)
	draw_colored_polygon(PackedVector2Array([
		Vector2(px,py-7.5),Vector2(px+12.0,py),Vector2(px,py+7.5)
	]),DARK)
	txt(px+22.0,y+h*0.5+fsz*0.35,label,fsz,DARK,heading)
	buttons.append([Rect2(x,y,draw_w,h),act])

func _menu_nav_item(x,y,w,h,icon,label,sub,act,t):
	var b=Rect2(x,y,w,h)
	var focus=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("mnav:"+str(act),focus)
	if ht>0.01:
		rect(x-12.0,y,w+16.0,h,Color(1.0,1.0,1.0,0.09*ht))
		rect(x-12.0,y+4.0,3.5,h-8.0,Color(t.accent.r,t.accent.g,t.accent.b,ht))
	var shift=roundf(7.0*ht)
	var icon_col=Color("e8edf2").lerp(t.accent,ht)
	var txt_col=Color("f0ede6").lerp(Color.WHITE,ht)
	_draw_menu_icon(icon,x+14.0+shift,y+h*0.5,icon_col)
	ink(x+44.0+shift,y+h*0.5+9.5,label,28,txt_col,heading)
	if sub!="":
		var lw=heading.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,28).x
		ink(x+44.0+shift+lw+16.0,y+h*0.5+6.5,sub,16,Color("a4b4c0").lerp(t.accent,ht),mono)
	buttons.append([b,act])

func _menu_selector_col(x,y,w,h,label,value,act,t):
	var b=Rect2(x,y,w,h)
	var mp=mouse_pos()
	var focus=b.has_point(mp) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("msel:"+str(act),focus)
	if ht>0.01:
		rect(x+2.0,y+2.0,w-4.0,h-4.0,Color(1.0,1.0,1.0,0.06*ht))
		rect(x+14.0,y,w-28.0,2.0,Color(t.accent.r,t.accent.g,t.accent.b,0.9*ht))
	_tracked_txt(x+w*0.5,y+22.0,label,11,Color("a4b6c4").lerp(LIGHT,ht*0.5),mono,2.4,0.5)
	var vcol=Color("f4f1ea").lerp(t.accent,ht*0.7)
	var vsz=fit_size(value,w-44.0,27,18,heading)
	ink(x+w*0.5,y+56.0,value,vsz,vcol,heading,0.5)
	# Crisp left < and right > vector arrows flanking the value.
	var left_hi=focus and mp.x<x+w*0.34
	var right_hi=focus and mp.x>=x+w*0.34
	var acol_l=t.accent if left_hi else Color(1.0,1.0,1.0,0.55+0.35*ht)
	var acol_r=t.accent if right_hi else Color(1.0,1.0,1.0,0.55+0.35*ht)
	var ay=y+46.5
	draw_polyline(PackedVector2Array([Vector2(x+17.0,ay-5.5),Vector2(x+11.5,ay),Vector2(x+17.0,ay+5.5)]),acol_l,1.8,true)
	draw_polyline(PackedVector2Array([Vector2(x+w-17.0,ay-5.5),Vector2(x+w-11.5,ay),Vector2(x+w-17.0,ay+5.5)]),acol_r,1.8,true)
	buttons.append([b,act])

func menu(g):
	var t=theme(g)
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+46.0
	# Silky dark left gradient scrim + soft bottom vignette so open white typography & icons pop cleanly.
	for i in 68:
		rect(left_edge+i*8.0,-ui_offset.y,8.0,vp_size.y,Color(.006,.012,.020,.80*(1.0-smoothstep(8.,67.,float(i)))))
	for vi in 16:
		var va=0.58*(1.0-smoothstep(0.,15.,float(vi)))
		rect(left_edge,vp_size.y-ui_offset.y-(vi+1)*8.0,vp_size.x,8.0,Color(.006,.010,.018,va))
	# Top-left circular sector emblem & wide-tracked sector tag.
	_draw_sector_badge(mx+22.0,52.0,t)
	var sec_names=["FROSTWACHT  /  SEKTOR 12","NUKETOWN  /  NEVADA 1957","HAFEN  /  SEKTOR 07","FROSTWACHT V2  /  FESTUNG  ·  SOLO"]
	_tracked_txt(mx+56.0,58.0,sec_names[g.location],14,Color("c8d8e6"),mono,3.4)
	# Heavy condensed NACHTSCHICHT main title + short amber accent bar.
	ink(mx-3.0,174.0,"NACHTSCHICHT",112,Color("f4f1ea"),heading)
	rect(mx,192.0,192.0,3.5,t.accent)
	# Left navigation stack (exact clean mockup hierarchy; EINSTELLUNGEN at y=550..592 covers (133,582) for check_controls).
	_menu_primary_cta(mx,232.0,316.0,44.0,"SOLO STARTEN","endless",t)
	_menu_nav_item(mx,288.0,290.0,40.0,"coop","KOOP SPIELEN","2–4","net/party",t)
	rect(mx,346.0,276.0,1.2,Color(1.0,1.0,1.0,0.22))
	_menu_nav_item(mx,364.0,290.0,40.0,"gun","WAFFEN-EDITOR","","editor",t)
	_menu_nav_item(mx,414.0,290.0,40.0,"career","KARRIERE","","career",t)
	_menu_nav_item(mx,464.0,290.0,40.0,"outfit","MEIN OUTFIT","","net/outfit",t)
	rect(mx,526.0,276.0,1.2,Color(1.0,1.0,1.0,0.22))
	_menu_nav_item(mx,550.0,290.0,42.0,"settings","EINSTELLUNGEN","","controls",t)
	_menu_nav_item(mx,602.0,290.0,42.0,"quit","BEENDEN","","quit",t)
	if not g.testing and not g.profile_ready:
		ink(right_edge-44.0,96.0,"Profil nicht gesichert · Speichern deaktiviert",13,t.danger,mono,1)
	# Minimal frameless top-right Profile / Test-Account toggle matching bottom-right selector typography.
	var acc_w=194.0
	var acc_x=right_edge-44.0-acc_w
	_menu_selector_col(acc_x,24.0,acc_w,62.0,"PROFIL","Test-Account" if g.test_account else "Standard","toggle_test_account",t)
	if g.test_account:
		rect(acc_x+18.0,22.0,acc_w-36.0,2.5,t.accent)
	# Bottom-right floating match selector strip (no Startwaffe — chosen inside Waffen-Editor; no bottom-left hints).
	var col_w=166.0
	var total_w=col_w*3.0
	var sx0=right_edge-44.0-total_w
	var sy=620.0
	rect(sx0,sy,total_w,1.2,Color(1.0,1.0,1.0,0.36))
	rect(sx0+col_w,sy+14.0,1.0,50.0,Color(1.0,1.0,1.0,0.26))
	rect(sx0+col_w*2.0,sy+14.0,1.0,50.0,Color(1.0,1.0,1.0,0.26))
	var map_labels=["Frostwacht","Nuketown","Hafen","Frostwacht V2"]
	var diff_labels=["Leicht","Normal","Schwer"]
	_menu_selector_col(sx0,sy+4.0,col_w,68.0,"KARTE",map_labels[g.location],"location",t)
	_menu_selector_col(sx0+col_w,sy+4.0,col_w,68.0,"SCHWIERIGKEIT",diff_labels[clampi(g.difficulty,0,2)],"difficulty",t)
	_menu_selector_col(sx0+col_w*2.0,sy+4.0,col_w,68.0,"ELEMENT",R.ELEMENTS[clampi(g.element,0,R.ELEMENTS.size()-1)],"element",t)

func tab_btn(x,y,w,h,s,action,selected=false,sub="",t=null):
	if t==null: t=theme(game)
	var b=Rect2(x,y,w,h)
	var hover=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("tab:"+str(action),hover)
	var bg=t.accent if selected else Color(0.06,0.098,0.138,0.88).lerp(Color(0.11,0.18,0.24,0.96),ht)
	draw_rect(b,bg)
	rect(x,y+h-2,w,2,DARK if selected else t.border_dim.lerp(t.accent2,ht))
	if selected: rect(x,y,3,h,LIGHT)
	elif ht>0.02: rect(x,y,3,h,Color(t.accent2.r,t.accent2.g,t.accent2.b,ht))
	if sub=="":
		txt(x+w*.5,y+h*.5+5,s,fit_size(s,w-14,13,10,mono),DARK if selected else t.text.lerp(LIGHT,ht),mono,.5)
	else:
		txt(x+10,y+16,s,fit_size(s,w-18,12,10,mono),DARK if selected else t.accent,mono)
		txt(x+10,y+31,sub,fit_size(sub,w-18,11,9,font),DARK if selected else t.muted,font)
	buttons.append([b,action])

func _draw_slot_icon(slot,cx,cy,col):
	var c=Vector2(cx,cy)
	match slot:
		"optic":
			# Compact reflex/optic housing icon.
			draw_line(c+Vector2(-11,6.5),c+Vector2(11,6.5),col,2.0,true)
			draw_rect(Rect2(cx-8.5,cy+2.0,17.0,4.5),col,false,1.6)
			draw_polyline(PackedVector2Array([
				c+Vector2(-6.0,2.0),c+Vector2(-5.2,-6.5),c+Vector2(-2.0,-8.5),
				c+Vector2(2.0,-8.5),c+Vector2(5.2,-6.5),c+Vector2(6.0,2.0)
			]),col,1.8,true)
			draw_circle(c+Vector2(0,-2.5),1.7,col)
		"muzzle":
			# Threaded compensator / suppressor icon.
			draw_rect(Rect2(cx-12,cy-4.2,17.0,8.4),col,false,1.7)
			draw_rect(Rect2(cx+5,cy-2.6,7.0,5.2),col,false,1.6)
			draw_line(c+Vector2(-7.5,-1.5),c+Vector2(-3.5,-1.5),col,1.6,true)
			draw_line(c+Vector2(-7.5,1.5),c+Vector2(-3.5,1.5),col,1.6,true)
			draw_line(c+Vector2(0.0,-3.5),c+Vector2(0.0,3.5),col,1.5,true)
		"underbarrel":
			# Vertical foregrip icon.
			draw_rect(Rect2(cx-8.0,cy-9.5,16.0,4.2),col,false,1.7)
			draw_rect(Rect2(cx-3.8,cy-5.3,7.6,15.0),col,false,1.7)
			for gi in 3:
				draw_line(c+Vector2(-3.2,-1.5+gi*3.8),c+Vector2(3.2,-1.5+gi*3.8),col,1.2,true)
		"magazine":
			# Curved tactical rifle magazine icon.
			draw_polyline(PackedVector2Array([
				c+Vector2(-4.2,-10.0),c+Vector2(5.2,-10.0),c+Vector2(3.8,0.5),
				c+Vector2(1.0,10.2),c+Vector2(-7.2,8.5),c+Vector2(-4.8,-0.5),c+Vector2(-4.2,-10.0)
			]),col,1.8,true)
			draw_line(c+Vector2(-3.5,-3.2),c+Vector2(3.8,-2.8),col,1.3,true)
			draw_line(c+Vector2(-4.5,2.5),c+Vector2(2.4,3.2),col,1.3,true)
		"stock":
			# Pistol / ergonomic grip silhouette icon.
			draw_polyline(PackedVector2Array([
				c+Vector2(-11,-5.5),c+Vector2(10,-5.5),c+Vector2(10,0.0),c+Vector2(2.0,0.0),
				c+Vector2(0.5,3.5),c+Vector2(-3.0,3.5),c+Vector2(-4.5,9.5),c+Vector2(-10.0,9.5),
				c+Vector2(-8.0,0.5),c+Vector2(-11,-1.0),c+Vector2(-11,-5.5)
			]),col,1.8,true)
		"ammo":
			# Three rifle cartridges side by side.
			for ai in 3:
				var ax=cx-6.5+ai*6.5
				draw_polyline(PackedVector2Array([
					Vector2(ax-2.1,9.5+cy),Vector2(ax-2.1,-2.5+cy),Vector2(ax,-9.5+cy),
					Vector2(ax+2.1,-2.5+cy),Vector2(ax+2.1,9.5+cy),Vector2(ax-2.1,9.5+cy)
				]),col,1.5,true)
		"camo":
			# Tactical paint brush icon.
			draw_polyline(PackedVector2Array([
				c+Vector2(-9.5,9.5),c+Vector2(-2.5,2.5),c+Vector2(1.5,6.5),c+Vector2(-5.5,11.0),c+Vector2(-9.5,9.5)
			]),col,1.7,true)
			draw_polyline(PackedVector2Array([
				c+Vector2(-1.5,1.5),c+Vector2(6.5,-9.5),c+Vector2(10.5,-5.5),c+Vector2(2.5,5.5)
			]),col,1.8,true)
			draw_line(c+Vector2(1.5,-2.5),c+Vector2(5.5,1.5),col,1.5,true)
		"pap":
			_draw_menu_icon("settings",cx,cy,col)

func _draw_attachment_thumb(slot,opt_id,cx,cy,accent_col,locked):
	# Crisp mechanical 2.5D silhouette preview matching the workshop gunsmith style.
	var c=Vector2(cx,cy)
	var body_c=Color("3a444d") if not locked else Color("232a30")
	var hi_c=Color("6e7b86") if not locked else Color("3c454d")
	var dark_c=Color("151a20")
	var rim_c=Color("96a4b0") if not locked else Color("4a545c")
	var glass_c=Color("4288a0") if not locked else Color("283e48")
	var dot_c=Color("ff5a44") if not locked else Color("5c3230")
	match slot:
		"optic":
			if opt_id==0:
				# Iron sights (Kimme & Korn)
				rect(cx-24,cy+12,48,7,body_c)
				rect(cx-22,cy+10,44,3,hi_c)
				rect(cx-19,cy-12,7,23,hi_c)
				rect(cx-17,cy-10,3,16,dark_c)
				rect(cx+11,cy-10,8,21,body_c)
				draw_line(c+Vector2(15,-10),c+Vector2(15,-17),rim_c,2.6,true)
				draw_circle(c+Vector2(15,-15),1.6,accent_col if not locked else rim_c)
			elif opt_id==1:
				# Open reflex red-dot sight (Reflexvisier)
				rect(cx-21,cy+11,42,8,body_c)
				rect(cx-19,cy+9,38,3,hi_c)
				draw_polyline(PackedVector2Array([
					c+Vector2(-15,10),c+Vector2(-13,-14),c+Vector2(-7,-20),
					c+Vector2(7,-20),c+Vector2(13,-14),c+Vector2(15,10)
				]),hi_c,4.5,true)
				draw_polyline(PackedVector2Array([
					c+Vector2(-11,10),c+Vector2(-9.5,-12),c+Vector2(-5,-16),
					c+Vector2(5,-16),c+Vector2(9.5,-12),c+Vector2(11,10)
				]),Color(glass_c.r,glass_c.g,glass_c.b,0.55),2.0,true)
				draw_circle(c+Vector2(0,-4),2.6,dot_c)
				draw_circle(c+Vector2(10,14),2.0,dot_c)
			elif opt_id==2:
				# Boxy armored holographic sight (Holo-Visier)
				rect(cx-23,cy+12,46,7,dark_c)
				rect(cx-20,cy-16,40,29,body_c)
				draw_rect(Rect2(cx-20,cy-16,40,29),hi_c,false,2.2)
				rect(cx-14,cy-10,28,17,Color(glass_c.r,glass_c.g,glass_c.b,0.45))
				draw_arc(c+Vector2(0,-1.5),5.0,0,TAU,16,dot_c,1.4,true)
				draw_circle(c+Vector2(0,-1.5),1.5,dot_c)
			elif opt_id==3:
				# 2x tactical tube optic (Taktik-Optik 2x)
				rect(cx-20,cy+11,40,7,dark_c)
				rect(cx-26,cy-11,46,20,body_c)
				rect(cx-26,cy-11,46,4,hi_c)
				rect(cx-6,cy-18,12,7,hi_c)
				draw_circle(c+Vector2(19,-1),13.0,hi_c)
				draw_circle(c+Vector2(19,-1),9.5,dark_c)
				draw_circle(c+Vector2(19,-1),7.5,glass_c)
				draw_circle(c+Vector2(16,-4),2.0,Color(1,1,1,0.45))
			else:
				# 4x long sniper scope (Zielfernrohr 4x)
				rect(cx-22,cy+10,44,6,dark_c)
				rect(cx-14,cy+2,7,9,hi_c)
				rect(cx+7,cy+2,7,9,hi_c)
				rect(cx-34,cy-8,64,14,body_c)
				rect(cx-34,cy-11,16,20,hi_c)
				rect(cx+18,cy-13,17,24,hi_c)
				rect(cx-5,cy-16,10,8,rim_c)
				draw_circle(c+Vector2(30,-1),10.5,dark_c)
				draw_circle(c+Vector2(30,-1),8.0,glass_c)
				draw_line(c+Vector2(24,-1),c+Vector2(36,-1),dot_c,1.1,true)
				draw_line(c+Vector2(30,-7),c+Vector2(30,5),dot_c,1.1,true)
		"muzzle":
			if opt_id==0:
				rect(cx-26,cy-5,44,10,body_c)
				rect(cx-26,cy-5,44,3,hi_c)
				rect(cx+18,cy-6,8,12,rim_c)
			elif opt_id==1:
				# Ported compensator
				rect(cx-28,cy-7,52,14,body_c)
				rect(cx-28,cy-7,52,3,hi_c)
				for pi in 3: rect(cx-12+pi*12,cy-4,6,8,dark_c)
				rect(cx+24,cy-5,6,10,rim_c)
			elif opt_id==2:
				# Cylindrical suppressor
				rect(cx-32,cy-9,64,18,body_c)
				rect(cx-32,cy-9,64,4,hi_c)
				for si in 4: rect(cx-22+si*14,cy-9,3,18,dark_c)
				rect(cx+29,cy-6,5,12,dark_c)
			elif opt_id==3:
				# Heavy squared muzzle brake
				rect(cx-28,cy-11,54,22,body_c)
				draw_rect(Rect2(cx-28,cy-11,54,22),hi_c,false,2.0)
				for bi in 2: rect(cx-14+bi*20,cy-7,11,14,dark_c)
			else:
				# Vortex tactical suppressor Pro
				rect(cx-34,cy-10,68,20,body_c)
				rect(cx-34,cy-10,68,4,accent_col if not locked else hi_c)
				for vi in 5: draw_line(c+Vector2(-24+vi*11,-9),c+Vector2(-18+vi*11,9),dark_c,2.4,true)
		"underbarrel":
			if opt_id==0:
				rect(cx-28,cy-5,56,9,body_c)
				for ri in 6: rect(cx-24+ri*9,cy-8,5,4,hi_c)
			elif opt_id==1:
				# Angled foregrip / compact laser
				draw_colored_polygon(PackedVector2Array([
					c+Vector2(-26,-8),c+Vector2(24,-8),c+Vector2(18,12),c+Vector2(-10,12),c+Vector2(-26,1)
				]),body_c)
				draw_line(c+Vector2(-26,-8),c+Vector2(24,-8),hi_c,2.5,true)
			elif opt_id==2:
				# Vertical tactical grip
				rect(cx-18,cy-17,36,7,hi_c)
				rect(cx-8,cy-10,16,30,body_c)
				for gi in 4: rect(cx-8,cy-5+gi*6,16,2,dark_c)
			elif opt_id==3:
				# PEQ Tactical laser module
				rect(cx-22,cy-10,44,20,body_c)
				draw_rect(Rect2(cx-22,cy-10,44,20),hi_c,false,1.8)
				draw_circle(c+Vector2(12,0),4.5,dark_c)
				draw_circle(c+Vector2(12,0),2.4,dot_c)
				draw_line(c+Vector2(16,0),c+Vector2(34,0),Color(dot_c.r,dot_c.g,dot_c.b,0.65),1.6,true)
			else:
				# Bipod
				rect(cx-14,cy-16,28,7,hi_c)
				draw_line(c+Vector2(-6,-9),c+Vector2(-22,18),rim_c,4.0,true)
				draw_line(c+Vector2(6,-9),c+Vector2(22,18),rim_c,4.0,true)
				rect(cx-26,cy+15,9,5,dark_c)
				rect(cx+17,cy+15,9,5,dark_c)
		"magazine":
			if opt_id==0:
				draw_colored_polygon(PackedVector2Array([
					c+Vector2(-10,-18),c+Vector2(10,-18),c+Vector2(7,16),c+Vector2(-13,13)
				]),body_c)
				draw_line(c+Vector2(-10,-18),c+Vector2(10,-18),hi_c,2.5,true)
			elif opt_id==1:
				# Fast mag with pull tab
				draw_colored_polygon(PackedVector2Array([
					c+Vector2(-10,-18),c+Vector2(10,-18),c+Vector2(7,12),c+Vector2(-13,9)
				]),body_c)
				rect(cx-12,cy+2,20,4,accent_col if not locked else hi_c)
				draw_arc(c+Vector2(-3,13),7.0,0.0,PI,14,hi_c,2.4,true)
			elif opt_id==2:
				# Extended curved mag
				draw_colored_polygon(PackedVector2Array([
					c+Vector2(-10,-21),c+Vector2(10,-21),c+Vector2(6,2),c+Vector2(-2,21),c+Vector2(-19,16),c+Vector2(-12,-1)
				]),body_c)
				draw_line(c+Vector2(-10,-10),c+Vector2(7,-8),hi_c,2.0,true)
			else:
				# Drum magazine
				rect(cx-8,cy-20,16,12,hi_c)
				draw_circle(c+Vector2(0,4),18.0,body_c)
				draw_arc(c+Vector2(0,4),18.0,0,TAU,24,hi_c,2.2,true)
				draw_circle(c+Vector2(0,4),6.0,dark_c)
				draw_circle(c+Vector2(0,4),2.5,accent_col if not locked else rim_c)
		"stock":
			if opt_id==0:
				draw_colored_polygon(PackedVector2Array([
					c+Vector2(-26,-8),c+Vector2(24,-10),c+Vector2(24,14),c+Vector2(-10,4),c+Vector2(-26,4)
				]),body_c)
				draw_line(c+Vector2(-26,-8),c+Vector2(24,-10),hi_c,2.2,true)
			elif opt_id==1:
				# Lightweight skeleton stock
				draw_polyline(PackedVector2Array([
					c+Vector2(-26,-10),c+Vector2(24,-10),c+Vector2(24,15),c+Vector2(-10,2),c+Vector2(-26,-10)
				]),hi_c,4.0,true)
				draw_line(c+Vector2(8,-10),c+Vector2(8,9),body_c,3.0,true)
			elif opt_id==2:
				# Tactical adjustable stock
				rect(cx-26,cy-9,34,9,hi_c)
				draw_colored_polygon(PackedVector2Array([
					c+Vector2(-8,-11),c+Vector2(26,-11),c+Vector2(26,16),c+Vector2(8,16),c+Vector2(-8,0)
				]),body_c)
				rect(cx+23,cy-11,4,27,dark_c)
			else:
				# Heavy precision / Akimbo dual emblem
				rect(cx-26,cy-12,52,24,body_c)
				draw_rect(Rect2(cx-26,cy-12,52,24),accent_col if not locked else hi_c,false,2.2)
				rect(cx-12,cy-5,24,10,dark_c)
				draw_circle(c+Vector2(16,4),4.0,hi_c)
		"ammo":
			var n=3 if opt_id==0 else (4 if opt_id==1 else 3)
			var tip_c=hi_c if opt_id==0 else (accent_col if opt_id==1 else (Color("e85b4c") if opt_id==2 else Color("66e0d4")))
			if locked: tip_c=rim_c
			for ai in n:
				var ax=cx-(n-1)*7.5+ai*15.0
				rect(ax-4.0,cy-4.0,8.0,22.0,body_c)
				draw_colored_polygon(PackedVector2Array([
					Vector2(ax-4.0,cy-4.0),Vector2(ax,cy-19.0),Vector2(ax+4.0,cy-4.0)
				]),tip_c)
				rect(ax-4.5,cy+15.0,9.0,3.5,hi_c)

func _editor_slot_row(x,y,w,h,slot_key,title,sub,active,avail,t):
	var b=Rect2(x,y,w,h)
	var focus=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("eslot:"+slot_key,focus)
	if active:
		# Iconic amber-gold banner with 3 sharp black diagonal hazard cuts matching the mockup!
		var sl=16.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x,y),Vector2(x+w,y),Vector2(x+w-sl,y+h),Vector2(x,y+h)
		]),t.accent)
		var stripe_c=Color(0.03,0.05,0.07,0.96)
		for si in 3:
			var sx=x+w-14.0-si*17.0
			draw_colored_polygon(PackedVector2Array([
				Vector2(sx-7.0,y),Vector2(sx,y),Vector2(sx-sl,y+h),Vector2(sx-sl-7.0,y+h)
			]),stripe_c)
		_draw_slot_icon(slot_key,x+24.0,y+h*0.5,DARK)
		if sub!="":
			txt(x+54.0,y+21.0,title,22,DARK,heading)
			txt(x+54.0,y+37.0,sub,fit_size(sub,w-116.0,12,10,font),Color(DARK.r,DARK.g,DARK.b,0.86),font)
		else:
			txt(x+54.0,y+h*0.5+8.5,title,23,DARK,heading)
	else:
		if ht>0.01:
			rect(x-8.0,y,w+8.0,h,Color(1.0,1.0,1.0,0.08*ht))
			rect(x-8.0,y+4.0,3.0,h-8.0,Color(t.accent.r,t.accent.g,t.accent.b,ht))
		var alpha=1.0 if avail else 0.45
		var ic=Color(0.92,0.94,0.96,alpha).lerp(t.accent,ht if avail else 0.0)
		var tc=Color(0.94,0.93,0.90,alpha).lerp(Color.WHITE,ht)
		var sc=Color(0.62,0.70,0.76,alpha)
		var shift=roundf(5.0*ht)
		_draw_slot_icon(slot_key,x+24.0+shift,y+h*0.5,ic)
		if sub!="":
			ink(x+54.0+shift,y+21.0,title,22,tc,heading)
			txt(x+54.0+shift,y+37.0,sub,fit_size(sub,w-64.0,12,10,font),sc,font)
		else:
			ink(x+54.0+shift,y+h*0.5+8.5,title,23,tc,heading)
	buttons.append([b,"ed_slot/"+slot_key])

func _draw_editor_keycap(x,y,key_txt,label,act,align_right,t):
	var kw=maxf(32.0,mono.get_string_size(key_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.0)
	var lw=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	var total_w=kw+10.0+lw
	var bx=x-total_w if align_right else x
	var b=Rect2(bx-6.0,y-14.0,total_w+12.0,28.0)
	var focus=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("ekey:"+str(act),focus)
	if ht>0.01: rect(b.position.x,b.position.y,b.size.x,b.size.y,Color(1.0,1.0,1.0,0.08*ht))
	draw_rect(Rect2(bx,y-10.0,kw,20.0),Color(1.0,1.0,1.0,0.45).lerp(t.accent,ht),false,1.3)
	txt(bx+kw*0.5,y+4.5,key_txt,12,LIGHT.lerp(t.accent,ht),mono,0.5)
	txt(bx+kw+10.0,y+5.0,label,14,Color("c8d4de").lerp(Color.WHITE,ht),font)
	if act!="": buttons.append([b,act])

func _draw_camo_swatch(cid:int,sx:float,sy:float,sw:float,sh:float,locked:bool=false):
	var spec=Arsenal.camo_by_id(cid)
	var c0=Color(spec.colors[0])
	var c1=Color(spec.colors[1])
	var c2=Color(spec.colors[2])
	if locked:
		c0=c0.darkened(0.45)
		c1=c1.darkened(0.42)
		c2=c2.darkened(0.38)
	rect(sx,sy,sw,sh,c0)
	match cid:
		0:
			rect(sx,sy,sw,sh*0.48,c1)
			rect(sx,sy+sh-3.0,sw,3.0,c2)
		1:
			# Crisp geometric arctic ice shards.
			draw_colored_polygon(PackedVector2Array([Vector2(sx,sy+sh),Vector2(sx+sw*0.46,sy),Vector2(sx+sw*0.82,sy),Vector2(sx+sw*0.30,sy+sh)]),c1)
			draw_colored_polygon(PackedVector2Array([Vector2(sx+sw*0.56,sy+sh),Vector2(sx+sw*0.88,sy),Vector2(sx+sw,sy),Vector2(sx+sw,sy+sh)]),c2)
		2:
			# Volcanic basalt with molten veins.
			draw_polyline(PackedVector2Array([Vector2(sx+4,sy+sh-4),Vector2(sx+sw*0.36,sy+sh*0.46),Vector2(sx+sw*0.64,sy+sh*0.64),Vector2(sx+sw-4,sy+5)]),c1,4.0,true)
			draw_polyline(PackedVector2Array([Vector2(sx+4,sy+sh-4),Vector2(sx+sw*0.36,sy+sh*0.46),Vector2(sx+sw*0.64,sy+sh*0.64),Vector2(sx+sw-4,sy+5)]),c2,1.6,true)
		3:
			# Obsidian & Kintsugi gold seams.
			draw_polyline(PackedVector2Array([Vector2(sx+3,sy+sh*0.65),Vector2(sx+sw*0.40,sy+sh*0.34),Vector2(sx+sw-3,sy+sh*0.48)]),c2,2.0,true)
			draw_line(Vector2(sx+sw*0.40,sy+sh*0.34),Vector2(sx+sw*0.64,sy+sh-3),c2,1.4,true)
		4:
			# M90 Desert Splinter polygons.
			draw_colored_polygon(PackedVector2Array([Vector2(sx,sy),Vector2(sx+sw*0.58,sy),Vector2(sx+sw*0.26,sy+sh),Vector2(sx,sy+sh)]),c2)
			draw_colored_polygon(PackedVector2Array([Vector2(sx+sw*0.44,sy+sh),Vector2(sx+sw*0.72,sy+sh*0.22),Vector2(sx+sw,sy+sh*0.55),Vector2(sx+sw,sy+sh)]),c1)
		5:
			# 2x2 Carbon fiber weave grid.
			for ci in 6:
				for ri in 3:
					if (ci+ri)%2==0:
						rect(sx+ci*(sw/6.0),sy+ri*(sh/3.0),sw/6.0-1.0,sh/3.0-1.0,c1)
			rect(sx,sy+sh-2.5,sw,2.5,c2)
		6:
			# Topographic contour curves.
			for li in 3:
				var yo=sy+6.0+li*(sh-12.0)*0.48
				draw_polyline(PackedVector2Array([Vector2(sx+3,yo+3),Vector2(sx+sw*0.34,yo-3),Vector2(sx+sw*0.68,yo+4),Vector2(sx+sw-3,yo-2)]),c2 if li==1 else c1,1.6 if li==1 else 1.2,true)
		7:
			# Sharp diagonal crimson tiger stripes.
			for ti in 3:
				var x0=sx+ti*sw*0.34
				draw_colored_polygon(PackedVector2Array([Vector2(x0,sy+sh),Vector2(x0+sw*0.18,sy),Vector2(x0+sw*0.31,sy),Vector2(x0+sw*0.12,sy+sh)]),c1)
				draw_line(Vector2(x0+sw*0.08,sy+sh),Vector2(x0+sw*0.25,sy),c2,1.6,true)
		8:
			# Arctic hexagonal tiles.
			for hi in 4:
				var hx=sx+10.0+hi*(sw-20.0)/3.0
				var hy=sy+sh*(0.36 if hi%2==0 else 0.64)
				diamond(Vector2(hx,hy),minf(8.5,sh*0.34),c2 if hi==2 else c1)
				draw_arc(Vector2(hx,hy),minf(8.0,sh*0.32),0,TAU,6,c0,1.2,true)
		9:
			# Folded cobalt & crimson Damascus steel waves.
			for wi in 3:
				var yo=sy+5.0+wi*(sh-10.0)*0.48
				draw_polyline(PackedVector2Array([Vector2(sx+2,yo+2),Vector2(sx+sw*0.3,yo-4),Vector2(sx+sw*0.66,yo+4),Vector2(sx+sw-2,yo-3)]),c1,2.6,true)
			draw_polyline(PackedVector2Array([Vector2(sx+2,sy+sh*0.62),Vector2(sx+sw*0.45,sy+sh*0.36),Vector2(sx+sw-2,sy+sh*0.58)]),c2,1.6,true)
		10:
			# 24k Engraved Gold sheen bar.
			draw_colored_polygon(PackedVector2Array([Vector2(sx,sy+sh),Vector2(sx+sw*0.32,sy),Vector2(sx+sw*0.76,sy),Vector2(sx+sw*0.44,sy+sh)]),c1)
			draw_colored_polygon(PackedVector2Array([Vector2(sx+sw*0.48,sy+sh),Vector2(sx+sw*0.72,sy),Vector2(sx+sw*0.86,sy),Vector2(sx+sw*0.62,sy+sh)]),c2)
			draw_polyline(PackedVector2Array([Vector2(sx+4,sy+sh*0.68),Vector2(sx+sw*0.38,sy+sh*0.34),Vector2(sx+sw*0.72,sy+sh*0.64),Vector2(sx+sw-4,sy+sh*0.32)]),c0,1.2,true)
		11:
			# Faceted Diamond mosaic + 24k gold trim + sparkle star.
			rect(sx,sy,sw,sh,c1)
			for di in 4:
				var dx=sx+sw*(0.16+di*0.23)
				var dy=sy+sh*(0.42 if di%2==0 else 0.58)
				diamond(Vector2(dx,dy),minf(8.5,sh*0.36),Color("ffffff") if not locked else c1)
				draw_polyline(PackedVector2Array([Vector2(dx,dy-6),Vector2(dx+6,dy),Vector2(dx,dy+6),Vector2(dx-6,dy),Vector2(dx,dy-6)]),c0,1.0,true)
			rect(sx,sy+sh-4.0,sw,4.0,c2)
			if not locked:
				var sc=Vector2(sx+sw*0.76,sy+sh*0.28)
				draw_line(sc+Vector2(-5,0),sc+Vector2(5,0),Color.WHITE,1.4,true)
				draw_line(sc+Vector2(0,-5),sc+Vector2(0,5),Color.WHITE,1.4,true)
	draw_rect(Rect2(sx,sy,sw,sh),Color(1,1,1,0.22),false,1.0)

func draw_editor(g):
	var t=theme(g)
	var mouse=mouse_pos()
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+42.0
	var w_id=g.editor_weapon
	var w_spec=Arsenal.spec(w_id)
	var w_xp=int(g.weapon_xp.get(w_id,0))
	var w_prog=Arsenal.xp_progress(w_xp)
	var active_load=g.weapon_loadout(w_id)
	var eq_count=Arsenal.equipped_count(active_load)
	var avail_count=Arsenal.available_slots(w_id).size()
	# Open cinematic workshop framing scrims (left, top, bottom) leaving center 3D weapon showcase completely unobstructed!
	for i in 46:
		rect(left_edge+i*8.0,-ui_offset.y,8.0,vp_size.y,Color(.006,.010,.016,.84*(1.0-smoothstep(10.,45.,float(i)))))
	for ti in 14:
		var ta=0.72*(1.0-smoothstep(0.,13.,float(ti)))
		rect(left_edge,-ui_offset.y+ti*8.0,vp_size.x,8.0,Color(.006,.010,.016,ta))
	for bi in 30:
		var ba=0.90*(1.0-smoothstep(2.,29.,float(bi)))
		rect(left_edge,vp_size.y-ui_offset.y-(bi+1)*8.0,vp_size.x,8.0,Color(.006,.010,.016,ba))
	# Top-left header matching Main Menu visual identity.
	_draw_sector_badge(mx+20.0,44.0,t)
	_tracked_txt(mx+52.0,50.0,"NACHTSCHICHT  /  ZEUGHAUS",13,Color("c4d4e2"),mono,3.0)
	ink(mx-2.0,126.0,"WAFFEN-EDITOR",68,Color("f4f1ea"),heading)
	rect(mx,138.0,126.0,3.0,t.accent)
	# Top-right Weapon Switcher & Level/XP strip.
	var lvl_w=176.0
	var lvl_x=right_edge-42.0-lvl_w
	_tracked_txt(lvl_x,50.0,"LEVEL %d / %d"%[w_prog.level,Arsenal.MAX_LEVEL],13,Color("d4dfe8"),mono,2.0)
	rect(lvl_x,64.0,lvl_w,5.0,Color(1.0,1.0,1.0,0.16))
	var xp_ratio=1.0 if w_prog.maxed else clampf(float(w_prog.cur)/maxf(1.0,float(w_prog.need)),0.0,1.0)
	rect(lvl_x,64.0,lvl_w*xp_ratio,5.0,t.accent)
	var xp_sub="MAX LEVEL" if w_prog.maxed else ("%d / %d XP"%[w_prog.cur,w_prog.need])
	txt(lvl_x+lvl_w,84.0,xp_sub,11,t.muted,mono,1)
	var div_x=lvl_x-24.0
	rect(div_x,34.0,1.0,54.0,Color(1.0,1.0,1.0,0.28))
	var wsel_w=246.0
	var wsel_x=div_x-18.0-wsel_w
	# Clickable weapon class label above weapon name.
	var cls_r=Rect2(wsel_x+24.0,24.0,wsel_w-48.0,22.0)
	var cls_hov=cls_r.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
	var cls_name=R.CLASS_NAMES[R.gun(w_id).group].to_upper()
	_tracked_txt(wsel_x+wsel_w*0.5,41.0,cls_name,12,t.accent if cls_hov else Color("b4c4d0"),mono,2.4,0.5)
	buttons.append([cls_r,"ed_grp_cycle"])
	# Big bold weapon name flanked by clickable < and > arrows.
	var wpn_r=Rect2(wsel_x,46.0,wsel_w,44.0)
	var wpn_hov=wpn_r.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
	var w_title=R.NAMES[w_id].to_upper()
	var w_fsz=fit_size(w_title,wsel_w-44.0,42,24,heading)
	ink(wsel_x+wsel_w*0.5,82.0,w_title,w_fsz,Color("f4f1ea").lerp(t.accent,0.35 if wpn_hov else 0.0),heading,0.5)
	var al_c=t.accent if (wpn_hov and mouse.x<wsel_x+wsel_w*0.38) else Color(1,1,1,0.72)
	var ar_c=t.accent if (wpn_hov and mouse.x>=wsel_x+wsel_w*0.38) else Color(1,1,1,0.72)
	draw_polyline(PackedVector2Array([Vector2(wsel_x+14,61),Vector2(wsel_x+8,67),Vector2(wsel_x+14,73)]),al_c,2.0,true)
	draw_polyline(PackedVector2Array([Vector2(wsel_x+wsel_w-14,61),Vector2(wsel_x+wsel_w-8,67),Vector2(wsel_x+wsel_w-14,73)]),ar_c,2.0,true)
	buttons.append([wpn_r,"ed_wpn_cycle"])
	# Starter pistol selection pill right below top-right header when viewing a starter pistol (0..4).
	if w_id<5:
		var unlocked_start=w_id<g.unlocked()
		var is_start=g.starter==w_id
		var sp_x=wsel_x+16.0
		var sp_y=94.0
		var sp_w=wsel_w-32.0
		if unlocked_start:
			tab_btn(sp_x,sp_y,sp_w,28,"★ AKTIVE STARTWAFFE" if is_start else "ALS STARTWAFFE WÄHLEN","ed_starter",is_start,"",t)
		else:
			rect(sp_x,sp_y,sp_w,26,Color(0.06,0.09,0.12,0.76))
			txt(sp_x+sp_w*0.5,sp_y+17,"STARTWAFFE AB WELLE %d"%(w_id*5),11,t.muted,mono,0.5)
	# Left Sidebar: AUFSÄTZE 3/6 + 6 attachment slots + TARNUNG + PACK-A-PUNCH.
	var sw_col=244.0
	_tracked_txt(mx,172.0,"AUFSÄTZE",13,Color("d4dfe8"),mono,2.4)
	txt(mx+sw_col,172.0,"%d/%d"%[eq_count,avail_count],14,Color("c8d6e0"),mono,1)
	rect(mx,182.0,sw_col,1.0,Color(1.0,1.0,1.0,0.28))
	for s_idx in Arsenal.SLOTS.size():
		var sl=Arsenal.SLOTS[s_idx]
		var sl_avail=Arsenal.slot_available(w_id,sl)
		var eq_opt=Arsenal.option_by_id(w_id,sl,active_load[sl])
		var sub_lbl=eq_opt.name if sl_avail else "Nicht verfügbar"
		var sy=192.0+s_idx*50.0
		_editor_slot_row(mx,sy,sw_col,44.0,sl,Arsenal.SLOT_NAMES[sl].to_upper(),sub_lbl,g.editor_slot==sl,sl_avail,t)
		if s_idx<Arsenal.SLOTS.size()-1 and g.editor_slot!=sl and g.editor_slot!=Arsenal.SLOTS[s_idx+1]:
			rect(mx,sy+47.0,sw_col,1.0,Color(1.0,1.0,1.0,0.14))
	rect(mx,494.0,sw_col,1.0,Color(1.0,1.0,1.0,0.26))
	var active_camo_id=g.weapon_camo(w_id)
	var active_pap=clampi(int(active_load.get("pap_skin",2 if active_load.fracture else 1)),0,2)
	_editor_slot_row(mx,504.0,sw_col,42.0,"camo","TARNUNG",Arsenal.camo_by_id(active_camo_id).name,g.editor_slot=="camo",true,t)
	_editor_slot_row(mx,552.0,sw_col,42.0,"pap","PACK-A-PUNCH",Arsenal.PAP_SKIN_NAMES[active_pap],g.editor_slot=="pap",true,t)
	# Live 3D callout pointer on the weapon for the selected attachment slot.
	if g.editor_slot in Arsenal.SLOTS and Arsenal.slot_available(w_id,g.editor_slot):
		var anchor_pt=g.editor_slot_screen_pos(g.editor_slot)
		var active_opt=Arsenal.option_by_id(w_id,g.editor_slot,active_load[g.editor_slot])
		if anchor_pt.x>mx+sw_col+20.0 and anchor_pt.x<right_edge-110.0 and anchor_pt.y>118.0 and anchor_pt.y<478.0:
			var call_lbl=active_opt.name.to_upper()
			var clw=maxf(88.0,mono.get_string_size(call_lbl,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+22.0)
			var dir_x=1.0 if anchor_pt.x<right_edge-clw-70.0 else -1.0
			var elbow=anchor_pt+Vector2(26.0*dir_x,-28.0)
			var tail=elbow+Vector2(clw*dir_x,0.0)
			draw_circle(anchor_pt,4.2,t.accent)
			draw_circle(anchor_pt,2.0,DARK)
			draw_polyline(PackedVector2Array([anchor_pt,elbow,tail]),t.accent,1.6,true)
			var tx0=minf(elbow.x,tail.x)+4.0
			_tracked_txt(tx0,elbow.y-6.0,call_lbl,12,t.accent,mono,1.8)
	# Bottom-Right WAFFENWERTE panel (anchored to right_edge) + Bottom-Center Option Card Tray.
	var stats_w=274.0
	var stats_x=right_edge-42.0-stats_w
	var tray_x=mx+sw_col+32.0
	var tray_w=maxf(380.0,stats_x-28.0-tray_x)
	var tray_y=528.0
	var card_h=114.0
	var hovered_opt=null
	g.editor_hover=-1
	if g.editor_slot=="camo":
		var n_c=Arsenal.CAMOS.size()
		var cols=6
		var gap_x=8.0
		var gap_y=8.0
		var cw=minf(124.0,(tray_w-(cols-1)*gap_x)/float(cols))
		var ch=58.0
		var c_tray_y=524.0
		var hover_cid=-1
		for ci in n_c:
			var col_i=ci%cols
			var row_i=ci/cols
			var cx=tray_x+col_i*(cw+gap_x)
			var cy=c_tray_y+row_i*(ch+gap_y)
			var r=Rect2(cx,cy,cw,ch)
			var hover=r.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
			if hover: hover_cid=ci
			var prog=g.camo_progress(w_id,ci)
			var unl=prog.unlocked
			var eq=active_camo_id==ci
			var is_mastery=(ci>=Arsenal.CAMO_GOLD)
			var bg_a=0.92 if (hover or eq) else 0.78
			rect(cx,cy,cw,ch,Color(0.055,0.048,0.028,bg_a) if is_mastery and unl else Color(0.036,0.058,0.084,bg_a))
			var bcol=t.accent if eq else (Color("8cf0ff") if (ci==Arsenal.CAMO_DIAMOND and hover) else (Color(1,1,1,0.62) if hover else (Color(t.accent.r,t.accent.g,t.accent.b,0.52) if (is_mastery and unl) else Color(1,1,1,0.20 if unl else 0.11))))
			draw_rect(r,bcol,false,2.3 if eq else 1.2)
			_draw_camo_swatch(ci,cx+6.0,cy+6.0,cw-12.0,30.0,not unl)
			if eq:
				draw_polyline(PackedVector2Array([Vector2(cx+cw-16,cy+12),Vector2(cx+cw-12,cy+16),Vector2(cx+cw-7,cy+9)]),t.accent,2.2,true)
			elif not unl:
				var lock_txt="%d/%d"%[prog.cur,prog.goal] if prog.goal>1 else "LOCK"
				var lw_p=mono.get_string_size(lock_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x+8.0
				rect(cx+cw-6.0-lw_p,cy+8.0,lw_p,13.0,Color(0.02,0.03,0.04,0.88))
				txt(cx+cw-6.0-lw_p*0.5,cy+17.5,lock_txt,9,Color("ff8c6a") if ci<Arsenal.CAMO_GOLD else t.accent,mono,0.5)
			var cname=Arsenal.CAMOS[ci].name
			var ncol=t.accent if eq else ((Color("ffe074") if ci==Arsenal.CAMO_GOLD else Color("b8f0ff")) if (is_mastery and unl) else (Color("edf2f6") if unl else Color("6f818e")))
			txt(cx+cw*0.5,cy+ch-7.0,cname,fit_size(cname,cw-8.0,11,9,font),ncol,font,0.5)
			buttons.append([r,"ed_camo_pick/"+str(ci)])
		if hover_cid!=g.editor_camo_hover:
			g.call_deferred("set_editor_camo_hover",hover_cid)
		# Header readout: inspected camo name + challenge requirement & progress + Test-Account toggle.
		var inspect_cid=hover_cid if hover_cid>=0 else active_camo_id
		var iprog=g.camo_progress(w_id,inspect_cid)
		var ispec=Arsenal.camo_by_id(inspect_cid)
		var head_l=ispec.name.to_upper()+"  ·  "+("FREIGESCHALTET" if iprog.unlocked else iprog.text)
		var acc_btn_w=138.0
		_tracked_txt(tray_x,512.0,head_l,fit_size(head_l,tray_w-acc_btn_w-16.0,11,9,mono),Color("52e596") if iprog.unlocked else t.accent,mono,1.4)
		var ta_r=Rect2(tray_x+tray_w-acc_btn_w,496.0,acc_btn_w,22.0)
		var ta_hov=ta_r.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
		rect(ta_r.position.x,ta_r.position.y,ta_r.size.x,ta_r.size.y,t.accent if g.test_account else Color(0.04,0.065,0.09,0.88))
		draw_rect(ta_r,t.accent if (g.test_account or ta_hov) else Color(1,1,1,0.24),false,1.1)
		txt(ta_r.get_center().x,511.0,"TEST-ACCOUNT: AN" if g.test_account else "TEST-ACCOUNT",10,DARK if g.test_account else (t.accent if ta_hov else Color("9fb2c0")),mono,0.5)
		buttons.append([ta_r,"ed_test_account"])
	elif g.editor_slot=="pap":
		_tracked_txt(tray_x,514.0,"PACK-A-PUNCH   ·   FINISH & VORSCHAU",13,Color("d4dfe8"),mono,2.4)
		var applied=Time.get_ticks_msec()<g.finish_applied_until
		var pv=g.editor_element
		var el_lbl=(R.ELEMENTS[pv] if pv>=0 else "Aus")
		var pap_cards=[
			["Galaxy","PaP-Tarnung","ed_pap/1",active_pap==1,Color("6e52d8")],
			["Energierisse","PaP-Tarnung","ed_pap/2",active_pap==2,Color("ff8538")],
			["Ohne PaP-Skin","Eigene Tarnung","ed_pap/0",active_pap==0,Color("52e596")],
			["Für alle ("+str(R.NAMES.size())+")","Aktualisiert" if applied else "Übernehmen","ed_all_finishes",applied,t.accent],
			["Element",el_lbl,"ed_element",pv>=0,Color(R.TINT[maxi(0,pv)]) if pv>=0 else Color("5aa8c8")],
			["Basis","Ungeschmiedet","ed_plain",pv<0,Color("7a8b96")]
		]
		var gap=8.0
		var cw=(tray_w-(pap_cards.size()-1)*gap)/float(pap_cards.size())
		for pi in pap_cards.size():
			var pc=pap_cards[pi]
			var cx=tray_x+pi*(cw+gap)
			var r=Rect2(cx,tray_y,cw,card_h)
			var hover=r.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
			var sel=bool(pc[3])
			rect(cx,tray_y,cw,card_h,Color(0.04,0.065,0.092,0.82 if not hover else 0.92))
			draw_rect(r,t.accent if sel else (Color(1,1,1,0.55) if hover else Color(1,1,1,0.22)),false,2.4 if sel else 1.2)
			var ac:Color=pc[4]
			rect(cx+12,tray_y+24,cw-24,36,Color(ac.r*0.28,ac.g*0.28,ac.b*0.28,0.9))
			draw_rect(Rect2(cx+12,tray_y+24,cw-24,36),ac,false,1.5)
			if pi==0:
				for si in 5: draw_circle(Vector2(cx+20+si*(cw-40)*0.24,tray_y+36+((si*13)%16)),1.8,Color("b8a8ff"))
			elif pi==1:
				draw_polyline(PackedVector2Array([Vector2(cx+18,tray_y+54),Vector2(cx+cw*0.45,tray_y+38),Vector2(cx+cw*0.62,tray_y+46),Vector2(cx+cw-18,tray_y+30)]),ac,2.2,true)
			elif pi==2:
				_draw_camo_swatch(active_camo_id,cx+16,tray_y+28,cw-32,28,false)
			elif pi==3:
				_draw_menu_icon("career",cx+cw*0.5,tray_y+42,ac)
			elif pi==4:
				diamond(Vector2(cx+cw*0.5,tray_y+42),9.0,ac)
			else:
				_draw_menu_icon("gun",cx+cw*0.5,tray_y+42,ac)
			if sel:
				draw_polyline(PackedVector2Array([Vector2(cx+cw-17,tray_y+13),Vector2(cx+cw-12,tray_y+18),Vector2(cx+cw-6,tray_y+9)]),t.accent,2.2,true)
			txt(cx+cw*0.5,tray_y+card_h-28,pc[0],fit_size(pc[0],cw-10,13,9,font),t.accent if sel else LIGHT,font,0.5)
			txt(cx+cw*0.5,tray_y+card_h-11,pc[1],fit_size(pc[1],cw-10,10,8,font),t.muted,font,0.5)
			buttons.append([r,pc[2]])
	else:
		var slot_title=Arsenal.SLOT_NAMES[g.editor_slot].to_upper()+" AUSWÄHLEN"
		_tracked_txt(tray_x,514.0,slot_title,13,Color("d4dfe8"),mono,2.4)
		var opts=Arsenal.options_for(w_id,g.editor_slot)
		var slot_usable=Arsenal.slot_available(w_id,g.editor_slot)
		if not slot_usable:
			rect(tray_x,tray_y,tray_w,card_h,Color(0.04,0.065,0.092,0.78))
			draw_rect(Rect2(tray_x,tray_y,tray_w,card_h),Color(1,1,1,0.20),false,1.2)
			txt(tray_x+20,tray_y+38,Arsenal.SLOT_NAMES[g.editor_slot].to_upper()+"  ·  NICHT VERFÜGBAR",20,t.muted,heading)
			draw_multiline_string(font,Vector2(tray_x+20,tray_y+64),Arsenal.slot_lock_reason(w_id,g.editor_slot),HORIZONTAL_ALIGNMENT_LEFT,tray_w-40,14,-1,t.text)
		else:
			var n_opts=opts.size()
			var gap=10.0
			var cw=minf(138.0,(tray_w-(n_opts-1)*gap)/float(maxi(1,n_opts)))
			for o_idx in n_opts:
				var opt=opts[o_idx]
				var cx=tray_x+o_idx*(cw+gap)
				var r=Rect2(cx,tray_y,cw,card_h)
				var hover=r.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
				if hover:
					g.editor_hover=opt.id
					hovered_opt=opt
				var unl=opt.req<=w_prog.level
				var eq=active_load[g.editor_slot]==opt.id
				rect(cx,tray_y,cw,card_h,Color(0.04,0.065,0.092,0.86 if (eq or hover) else 0.72))
				var bcol=t.accent if eq else (Color(1,1,1,0.62) if (hover and unl) else Color(1,1,1,0.22 if unl else 0.12))
				draw_rect(r,bcol,false,2.5 if eq else 1.2)
				_draw_attachment_thumb(g.editor_slot,opt.id,cx+cw*0.5,tray_y+46.0,t.accent,not unl)
				if eq:
					draw_polyline(PackedVector2Array([Vector2(cx+cw-19,tray_y+14),Vector2(cx+cw-14,tray_y+19),Vector2(cx+cw-7,tray_y+10)]),t.accent,2.3,true)
				elif not unl:
					txt(cx+cw-8,tray_y+18,"LVL %d"%opt.req,10,t.danger,mono,1)
				txt(cx+cw*0.5,tray_y+card_h-13,opt.name,fit_size(opt.name,cw-12,14,10,font),t.accent if eq else (LIGHT if unl else t.muted),font,0.5)
				buttons.append([r,"ed_att/"+str(opt.id)])
			# Subtle hovered attachment effect readout & strip button along the tray header line.
			var show_opt=hovered_opt if hovered_opt!=null else Arsenal.option_by_id(w_id,g.editor_slot,active_load[g.editor_slot])
			var desc_one=show_opt.desc.replace("\n"," · ")
			var strip_w=112.0 if eq_count>0 else 0.0
			var title_end=tray_x+mono.get_string_size(slot_title,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+slot_title.length()*2.4+18.0
			var desc_space=(tray_x+tray_w-strip_w-10.0)-title_end
			if desc_space>90.0:
				txt(title_end,514.0,desc_one,fit_size(desc_one,desc_space,12,9,font),t.accent2 if hovered_opt!=null else t.muted,font)
			if eq_count>0:
				var sr=Rect2(tray_x+tray_w-strip_w,498.0,strip_w,22.0)
				var shov=sr.has_point(mouse) if g.pad_index<0 else buttons.size()==g.pad_index
				txt(tray_x+tray_w,514.0,"ALLE ENTFERNEN",11,t.danger if shov else Color("8ea0ae"),mono,1)
				buttons.append([sr,"ed_strip"])
	# Bottom-Right WAFFENWERTE panel (5 clean bars + compact magazine readout matching mockup!).
	var preview_load=active_load.duplicate()
	if hovered_opt!=null and g.editor_slot in Arsenal.SLOTS:
		preview_load[g.editor_slot]=hovered_opt.id
	var base_gun=R.gun(w_id)
	var bars=Arsenal.stat_bars(base_gun,preview_load,g.career.damage_multiplier(base_gun.group))
	rect(stats_x-16.0,502.0,1.0,142.0,Color(1.0,1.0,1.0,0.26))
	_tracked_txt(stats_x,514.0,"WAFFENWERTE",13,Color("d4dfe8"),mono,2.4)
	if bars.size()>=6:
		txt(stats_x+stats_w,514.0,"MAG "+bars[5].text,11,Color("9fb2c0"),mono,1)
	var stat_labels=["Schaden","Feuerrate","Präzision","Kontrolle","Mobilität"]
	var bar_x=stats_x+86.0
	var bar_w=stats_w-86.0
	for b_idx in mini(5,bars.size()):
		var st=bars[b_idx]
		var by=538.0+b_idx*23.5
		txt(stats_x,by+4.0,stat_labels[b_idx],14,Color("dce4ea"),font)
		rect(bar_x,by-3.5,bar_w,6.5,Color(1.0,1.0,1.0,0.14))
		var bw=bar_w*st.base
		var cw2=bar_w*st.cur
		rect(bar_x,by-3.5,minf(bw,cw2),6.5,Color("eae6dc"))
		if cw2>bw+0.5: rect(bar_x+bw,by-3.5,cw2-bw,6.5,Color("7ce8c8"))
		elif cw2<bw-0.5: rect(bar_x+cw2,by-3.5,bw-cw2,6.5,t.danger)
	# Sleek bottom control bar matching mockup footer (Esc Zurück | Drehen | Zoom | R Ansicht zurücksetzen).
	rect(mx,666.0,right_edge-42.0-mx,1.0,Color(1.0,1.0,1.0,0.22))
	_draw_editor_keycap(mx,692.0,"Esc","Zurück","ed_close",false,t)
	# Center mouse hints (purely informational, clean minimalist mouse icons).
	var mid_x=640.0
	draw_rect(Rect2(mid_x-96,681,12,18),Color("c8d4de"),false,1.4)
	draw_line(Vector2(mid_x-90,681),Vector2(mid_x-90,688),Color("c8d4de"),1.3,true)
	txt(mid_x-76,696,"Drehen",14,Color("c8d4de"),font)
	rect(mid_x-12,683,1.0,16.0,Color(1.0,1.0,1.0,0.32))
	draw_rect(Rect2(mid_x+6,681,12,18),Color("c8d4de"),false,1.4)
	rect(mid_x+11,684,2.5,5.0,t.accent)
	txt(mid_x+26,696,"Zoom",14,Color("c8d4de"),font)
	_draw_editor_keycap(right_edge-42.0,692.0,"R","Ansicht zurücksetzen","ed_reset",true,t)

func projected(q):
	return map_origin+q*map_scale

func draw_map(g):
	var t=theme(g)
	var yard=g.yard
	var plan=yard.layout
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+44.0
	var rx_end=right_edge-44.0
	fill_screen(Color(0.007,0.012,0.020,0.90))
	var extent=yard.OUTLINE.grow(2) if g.fortress else Rect2()
	if not g.fortress:
		extent=plan.courts.bounds[0]
		for bounds in plan.courts.bounds: extent=extent.merge(bounds)
	var div_x=lerpf(mx,rx_end,0.505)
	var map_box_w=maxf(460.0,(div_x-24.0)-mx)
	var map_box_h=496.0
	map_scale=minf((map_box_w-26.0)/extent.size.x,(map_box_h-24.0)/extent.size.y)
	map_origin=Vector2(mx+map_box_w*0.5,126.0+map_box_h*0.5)-extent.get_center()*map_scale
	var here=g.last_room
	var floor_open=Color("26585c") if t.style=="town" else (Color("213c58") if t.style=="winter" else Color("234d55"))
	var floor_closed=Color("15212c")
	# Top header matching Main Menu & Waffen-Editor visual identity.
	_draw_sector_badge(mx+20.0,46.0,t)
	var level_name="SEKTORÜBERSICHT"
	if g.fortress:
		level_name="UNTERGRUND" if here in [12,13] else "OBERBURG" if g.body.position.y>3 else ("ZUGBRÜCKE & BRÜCKENKOPF" if here==15 else "BURGHOF UND MAUERN")
	_tracked_txt(mx+52.0,51.0,"TAKTIKKARTE  /  "+level_name,13,Color("b8cad8"),mono,2.8)
	ink(mx-2.0,106.0,g.LOCATIONS[g.location].to_upper(),46,Color("f4f1ea"),heading)
	rect(mx,114.0,116.0,3.0,t.accent)
	# Crisp power status badge on the map column's right edge.
	var pwr_col=Color("52e596") if yard.power else t.danger
	var pwr_txt="STROM AKTIV" if yard.power else "KEIN STROM"
	var pw=mono.get_string_size(pwr_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+30.0
	var px=div_x-22.0-pw
	rect(px,74.0,pw,28.0,Color(pwr_col.r,pwr_col.g,pwr_col.b,0.14))
	draw_rect(Rect2(px,74.0,pw,28.0),Color(pwr_col.r,pwr_col.g,pwr_col.b,0.65),false,1.2)
	draw_circle(Vector2(px+12.0,88.0),3.5,pwr_col)
	txt(px+22.0,92.5,pwr_txt,12,pwr_col,mono)
	# Subtle blueprint frame ticks around the map area + crisp vertical divider to sector list.
	var fy0=126.0; var fy1=624.0; var fx0=mx; var fx1=div_x-22.0
	for c in [[fx0,fy0,1,1],[fx1,fy0,-1,1],[fx0,fy1,1,-1],[fx1,fy1,-1,-1]]:
		rect(c[0]+(0 if c[2]>0 else -18),c[1],18,1.5,Color(1,1,1,0.28))
		rect(c[0]+(0 if c[2]>0 else -1.5),c[1]+(0 if c[3]>0 else -18),1.5,18,Color(1,1,1,0.28))
	rect(div_x,40.0,1.0,596.0,Color(1,1,1,0.22))
	if g.town or g.fortress:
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
			draw_polyline(route,t.accent2 if open else Color("485964"),2,true)
			if key in plan.FORKS: draw_circle(route[route.size()/2],6,INK)
		for i in 16:
			var p=projected(plan.POS[i])
			var col=floor_open if i in yard.opened else floor_closed
			var polygon=PackedVector2Array()
			for q in plan.courts.outlines[i]: polygon.append(projected(q))
			draw_colored_polygon(polygon,col)
			polygon.append(polygon[0])
			draw_polyline(polygon,t.accent if i==here else Color("567381"),2.4 if i==here else 1.0,true)
			var actor_delta=projected(Vector2(g.body.position.x,g.body.position.z))-p
			var shift=Vector2.ZERO
			if actor_delta.length()<20: shift=Vector2(0,14 if actor_delta.y<0 else -14)
			txt(p.x,p.y+shift.y+5,"%02d"%(i+1),14,Color("f4f1ea") if i in yard.opened else t.muted,mono,.5)
		for link in plan.LINKS:
			var key=Vector2i(link[0],link[1])
			var p=projected(plan.spans[key].points[0])
			if yard.gates.has(key):
				draw_circle(p,7,INK)
				draw_circle(p,4.7,t.accent if g.winter and key in yard.LIFTS else t.muted)
	PingUI.draw(self,g,true)
	var actor=projected(Vector2(g.body.position.x,g.body.position.z))
	var forward=Vector2(-sin(g.body.rotation.y),-cos(g.body.rotation.y))
	draw_circle(actor,9,INK)
	draw_colored_polygon(PackedVector2Array([actor+forward*11,actor-forward*6+forward.orthogonal()*6,actor-forward*6-forward.orthogonal()*6]),t.accent)
	# Right sector & station directory table.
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
		else: services[i].append({"mystery":"Mystery Box","power":"Strom","ammo":"Munition","bench":"Schmiede"}[st.kind])
	var tx0=div_x+24.0
	var tw=rx_end-tx0
	var col_gun=tx0+tw*0.33
	var col_srv=tx0+tw*0.66
	_tracked_txt(tx0,58.0,"SEKTOR",12,Color("a4b6c4"),mono,2.2)
	_tracked_txt(col_gun,58.0,"WANDKAUF",12,Color("a4b6c4"),mono,2.2)
	_tracked_txt(col_srv,58.0,"STATIONEN",12,Color("a4b6c4"),mono,2.2)
	rect(tx0,68.0,tw,1.2,Color(1,1,1,0.28))
	for i in 16:
		var ry=84.0+i*34.5
		if i==here:
			rect(tx0,ry-6.0,tw,31.0,Color(t.accent.r,t.accent.g,t.accent.b,0.14))
			rect(tx0,ry-6.0,3.5,31.0,t.accent)
		elif i%2==0:
			rect(tx0,ry-6.0,tw,31.0,Color(1,1,1,0.035))
		txt(tx0+10.0,ry+14.0,"%02d"%(i+1),13,t.accent if i==here else (t.accent2 if i in yard.opened else Color("6e808c")),mono)
		var rname=yard.ZONES[i] if g.fortress else yard.NAMES[i] if g.winter or g.town else "Sektor %02d"%(i+1)
		txt(tx0+38.0,ry+14.0,rname,fit_size(rname,col_gun-tx0-46.0,14,11,font),Color("f4f1ea") if (i in yard.opened or i==here) else Color("788a96"),font)
		var gtxt="—" if gear[i].is_empty() else gear[i][0]
		txt(col_gun,ry+14.0,gtxt,fit_size(gtxt,col_srv-col_gun-12.0,13,10,font),Color("6e808c") if gear[i].is_empty() else t.accent2,font)
		var stxt=" · ".join(services[i])
		txt(col_srv,ry+14.0,stxt,fit_size(stxt,rx_end-col_srv-6.0,13,10,font),t.accent,font)
	# Sleek footer bar matching Waffen-Editor with true color-coded map legend.
	rect(mx,664.0,rx_end-mx,1.0,Color(1,1,1,0.22))
	var lx=mx
	var ly=688.0
	draw_colored_polygon(PackedVector2Array([Vector2(lx+5.0,ly-6.0),Vector2(lx+10.0,ly+4.0),Vector2(lx,ly+4.0)]),t.accent)
	txt(lx+16.0,ly+4.0,"Du",13,Color("c8d6e0"),font)
	lx+=52.0
	var path_col=Color("f0c44c") if g.town or g.fortress else t.accent2
	rect(lx,ly-1.5,14.0,3.0,path_col)
	var path_lbl="Treppen" if g.fortress else "Gelb: Treppen" if g.town else "Helle Wege: Offen"
	txt(lx+20.0,ly+4.0,path_lbl,13,Color("b4c4d0"),font)
	lx+=20.0+font.get_string_size(path_lbl,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+22.0
	if not g.fortress or (here not in [12,13] and not yard.gates.is_empty()):
		draw_circle(Vector2(lx+4.0,ly),5.5,INK)
		draw_circle(Vector2(lx+4.0,ly),3.8,Color("cf6550") if g.fortress else t.muted)
		txt(lx+15.0,ly+4.0,"Kauftor",13,Color("b4c4d0"),font)
	if g.winter and not g.fortress:
		lx+=84.0
		draw_circle(Vector2(lx+4.0,ly),5.5,INK)
		draw_circle(Vector2(lx+4.0,ly),3.8,t.accent)
		txt(lx+15.0,ly+4.0,"Netztor",13,Color("b4c4d0"),font)
	_draw_editor_keycap(rx_end,688.0,g.controls.label("map").to_upper(),"Schließen   ·   Zeit läuft weiter","",true,t)

# Opaque enamel face, a recessed keyline and a cut metal edge.
func instrument(x,y,w,h,t,accent):
	var cut=9 if t.style=="winter" else (5 if t.style=="town" else 7)
	var rim=t.border
	var face=Color(t.bg,1.)
	var edge=chamfer_poly(x,y,w,h,cut)
	draw_colored_polygon(chamfer_poly(x-1,y,w+2,h+2,cut+1),Color("050910"))
	draw_colored_polygon(edge,face)
	draw_polyline(closed_poly(edge),rim,1.35,true)
	draw_polyline(closed_poly(chamfer_poly(x+3,y+3,w-6,h-6,cut-2)),t.border_dim,1.,true)
	# Top and bottom clasps follow the three map motifs.
	for side in [-1,1]:
		var p=Vector2(x+w*.5,y if side<0 else y+h)
		draw_line(p-Vector2(19,0),p+Vector2(19,0),face,3.)
		if t.style=="winter":
			for i in [-1,0,1]:
				diamond(p+Vector2(i*9,0),3 if i==0 else 1.65,accent)
		elif t.style=="town":
			draw_circle(p,2.4,accent)
			for d in [-1,1]:
				draw_line(p+Vector2(d*5,0),p+Vector2(d*16,0),accent,1.6,true)
		else:
			for i in [-1,0,1]:
				var q=p+Vector2(i*7,0)
				draw_line(q+Vector2(-1,1.5),q+Vector2(1,-1.5),accent,2.5,true)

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

# The round number sits inside a different badge on each map.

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

func ability_bar(x,y,w,fill,kind,col,flash,t):
	var f=clampf(fill,0.,1.)
	var ready=f>=.999
	var light=col.lerp(Color.WHITE,flash*.8)
	var icon=light if ready else t.muted
	var p=Vector2(x+7,y)
	if kind==0:
		for dx in [-5.,.5]:
			draw_polyline(PackedVector2Array([p+Vector2(dx,-4.5),p+Vector2(dx+4.5,0),p+Vector2(dx,4.5)]),icon,2.,true)
	elif kind==1:
		draw_circle(p,2.,icon)
		draw_arc(p,5.5,0,TAU,24,icon,1.5,true)
		for a in [0.,PI]:
			draw_arc(p,8.,a-.6,a+.6,10,icon,1.,true)
	else:
		# A descending arrow skimming the ground, distinct from the dash chevrons.
		draw_polyline(PackedVector2Array([p+Vector2(-7,-5),p+Vector2(-2,1),p+Vector2(5,1)]),icon,2.1,true)
		draw_colored_polygon(PackedVector2Array([p+Vector2(2,-3),p+Vector2(8,1),p+Vector2(2,5)]),icon)
		draw_line(p+Vector2(-8,1),p+Vector2(-5,1),icon,1.4,true)
		draw_line(p+Vector2(-7,5),p+Vector2(0,5),icon,1.5,true)
	var bx=x+19
	var span=w-19
	rect(bx-1,y-3,span+2,6,INK)
	rect(bx,y-2,span,4,t.border_dim)
	if f>0.:
		rect(bx,y-2,span*f,4,light if ready else col.darkened(.3))
		if not ready: rect(bx+maxf(0,span*f-2),y-2,2,4,t.text)

func wave_plate(g,t):
	var left_edge=-ui_offset.x
	var mx=left_edge+24.0
	var place=(g.yard.place(g.body.position) if g.fortress else g.yard.NAMES[g.last_room] if g.winter or g.town else "Hafen").to_upper()
	var count=g.enemies.size()+(g.coop.remaining if g.coop.playing and not g.coop.host else g.spawn_list.size())
	# Sleek dark frosted tactical ribbon anchored top-left with circular wave emblem.
	var bx=mx+44.0
	var by=22.0
	var bw=198.0
	var bh=58.0
	rect(bx,by,bw,bh,Color(0.012,0.020,0.030,0.82))
	rect(bx,by,bw,1.2,Color(1,1,1,0.26))
	rect(bx,by+bh-1.0,bw,1.0,Color(1,1,1,0.16))
	var p=Vector2(mx+30.0,51.0)
	draw_circle(p,30.0,Color(0.010,0.018,0.028,0.94))
	draw_arc(p,29.0,-PI*0.78,PI*0.32,28,t.accent,2.2,true)
	draw_arc(p,29.0,PI*0.48,PI*1.08,20,t.accent,2.2,true)
	draw_arc(p,24.5,0.0,TAU,32,Color(t.accent.r,t.accent.g,t.accent.b,0.26),1.0,true)
	var number=str(g.wave)
	var sz=fit_size(number,42.0,32,14,heading)
	ink(p.x,p.y+sz*0.34,number,sz,Color("f4f1ea"),heading,0.5)
	_tracked_txt(bx+26.0,by+14.0,"RUNDE",10,t.accent,mono,2.0)
	rect(bx+78.0,by+10.0,bw-90.0,1.0,Color(1,1,1,0.16))
	ink(bx+26.0,by+36.0,place,fit_size(place,bw-34.0,19,12,heading),Color("f4f1ea"),heading)
	var status_col=t.accent if g.sandbox_mode else t.accent2
	draw_circle(Vector2(bx+30.0,by+48.5),2.6,status_col)
	txt(bx+39.0,by+52.5,"TESTMODUS" if g.sandbox_mode else ("1 Infizierter" if count==1 else "%d Infizierte"%count),11,status_col,mono)
	var active_buffs=[]
	for i in g.buffs.size():
		if g.buffs[i]: active_buffs.append([i,g.buffs[i]])
	if g.wave>=5 and not g.sandbox_mode and not active_buffs.is_empty():
		# Stack cleanly below the wave plate so the centered boss bar (x=462..818) never overlaps at any aspect ratio.
		var zx=mx
		var zy=by+bh+8.0
		var zw=242.0
		var rows=ceili(active_buffs.size()/2.0)
		var zh=32.0 if rows<=1 else 52.0
		rect(zx,zy,zw,zh,Color(0.024,0.014,0.018,0.86))
		rect(zx,zy,zw,1.0,Color(t.danger.r,t.danger.g,t.danger.b,0.48))
		rect(zx,zy+zh-1.0,zw,1.0,Color(1,1,1,0.12))
		rect(zx,zy,3.5,zh,t.danger)
		for bi in active_buffs.size():
			var label=R.buff_label(active_buffs[bi][0],active_buffs[bi][1])
			var tx=zx+12.0+(bi%2)*114.0
			var ty=zy+20.5+floori(bi/2.0)*20.0
			txt(tx,ty,label,fit_size(label,108.0,11,9,mono),t.danger.lightened(0.24),mono)
		if active_buffs.size()==1: txt(zx+zw-10.0,zy+20.5,"BIS SCHICHTENDE",9,Color("8ea0ae"),mono,1.0)

func perk_badge(p,id):
	var col=Color(Dispenser.GLOW[id])
	var light=col.lerp(Color.WHITE,.35)
	draw_circle(p,15.,INK,true,-1.,true)
	draw_circle(p,12.,Color(Dispenser.ENAMEL[id]).darkened(.68),true,-1.,true)
	draw_arc(p,12.5,0,TAU,36,col,1.8,true)
	draw_arc(p,10.5,PI*1.15,PI*1.85,20,light.darkened(.4),.9,true)
	# Project the dispenser's neon tubes onto the face of the miniature badge.
	for line in Dispenser.SYMBOLS[id]:
		var points=PackedVector2Array()
		for j in range(0,line.size(),2):
			points.append(p+Vector2(line[j],-line[j+1])*46.)
		if id==2 or (id==6 and line==Dispenser.SYMBOLS[6][0]):
			# Fill the lightning bolt / central volt spark so narrow strokes survive downscaling.
			points.resize(points.size()-1)
			draw_colored_polygon(points,light)
			draw_polyline(closed_poly(points),light,1.1,true)
		else:
			draw_polyline(points,light,3.8 if id==4 else (1.7 if id==6 else 2.),true)

func status_plate(g,t):
	var left_edge=-ui_offset.x
	var mx=left_edge+24.0
	var py=616.0
	var pw=244.0
	var ph=82.0
	for i in g.perks.size():
		perk_badge(Vector2(mx+15.0+i*33.0,py-20.0),g.perks[i])
	if g.info_time>0: ink(mx+2.0,py-46.0,g.feedback,14,Color("f4f1ea"),mono)
	var ratio=clampf(float(g.hp)/g.max_hp,0.,1.)
	var low=ratio<.35
	var pulse_low=low and (0.5+0.5*sin(Time.get_ticks_msec()*0.01))>0.35
	var bar_accent=t.danger if low else t.accent
	rect(mx,py,pw,ph,Color(0.012,0.020,0.030,0.84))
	rect(mx,py,pw,1.2,Color(1,1,1,0.26))
	rect(mx,py+ph-1.0,pw,1.0,Color(1,1,1,0.16))
	rect(mx,py,3.5,ph,t.danger.lightened(0.18) if pulse_low else bar_accent)
	var health=t.danger.lightened(0.20) if low else Color("f4f1ea")
	rect(mx+14.0,py+21.0,13.0,3.5,health)
	rect(mx+18.75,py+16.25,3.5,13.0,health)
	var hp=str(ceili(g.hp))
	var hsz=fit_size(hp,58.0,28,16,heading)
	ink(mx+34.0,py+32.0,hp,hsz,health,heading)
	var end=mx+34.0+heading.get_string_size(hp,HORIZONTAL_ALIGNMENT_LEFT,-1,hsz).x
	txt(end+5.0,py+30.0,"/ "+str(g.max_hp),12,Color("8ea0ae"),mono)
	var cash="∞" if g.sandbox_mode else format_num(g.money)
	var sz=fit_size(cash,82.0,24,13,heading)
	var coin=Vector2(mx+pw-24.0-heading.get_string_size(cash,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x,py+22.5)
	draw_arc(coin,6.0,0,TAU,20,t.accent,1.4,true)
	diamond(coin,2.8,t.accent)
	ink(mx+pw-12.0,py+31.0,cash,sz,t.accent,heading,1.0)
	var red=t.danger.lerp(Color("f4f1ea"),0.18+0.18*sin(Time.get_ticks_msec()*0.01)) if low else t.danger
	var seg_w=21.6
	for i in 10:
		var sx=mx+14.0+i*seg_w
		rect(sx,py+41.0,seg_w-2.4,7.5,Color(1,1,1,0.12))
		var amount=(seg_w-2.4)*clampf(ratio*10.0-i,0.0,1.0)
		if amount>0.0:
			rect(sx,py+41.0,amount,7.5,red)
			rect(sx,py+41.0,amount,1.2,red.lightened(0.35))
	var timers=[g.dash_cooldown,g.pulse_cooldown,g.slide_cooldown]
	var delays=[g.ability_delay(2.4),g.ability_delay(9.),g.SLIDE_INTERVAL]
	for i in 3:
		var col=[t.accent2,t.accent,t.accent2.lerp(Color.WHITE,0.35)][i]
		var ax=mx+14.0+i*74.0
		if i>0: rect(ax-6.0,py+58.0,1.0,14.0,Color(1,1,1,0.16))
		ability_bar(ax,py+65.0,63.0,1.0-timers[i]/maxf(0.01,delays[i]),i,col,ability_flash[i],t)

func weapon_plate(g,w,t):
	var right_edge=1280.0+ui_offset.x
	var rx=right_edge-24.0
	var pw=244.0
	var px=rx-pw
	var py=616.0
	var ph=82.0
	var c=g.controls
	var blade=g.knife_out or g.knife_time>0
	var forged=not blade and w.level>0
	var tint=Color(R.TINT[w.infusion]) if forged else t.accent
	rect(px,py,pw,ph,Color(0.012,0.020,0.030,0.84))
	rect(px,py,pw,1.2,Color(1,1,1,0.26))
	rect(px,py+ph-1.0,pw,1.0,Color(1,1,1,0.16))
	rect(rx-3.5,py,3.5,ph,tint)
	if blade:
		ink(px+14.0,py+29.0,"MESSER",24,Color("f4f1ea"),heading)
		_tracked_txt(rx-14.0,py+26.0,"NAHKAMPF",11,tint,mono,1.8,1.0)
		var desc=c.label("fire")+" Hieb   ·   "+c.label("aim")+" Stich" if g.knife_out else "Schnellhieb"
		txt(rx-14.0,py+54.0,desc,fit_size(desc,pw-28.0,14,10,font),Color("d8e2ea"),font,1)
		rect(px+14.0,py+66.0,pw-28.0,4.5,Color(1,1,1,0.14))
		rect(px+14.0,py+66.0,(pw-28.0)*clampf(1.0-g.knife_time/g.knife_duration,0.0,1.0),4.5,tint)
		return
	if forged:
		ink(px+14.0,py+27.0,w.name.to_upper(),fit_size(w.name.to_upper(),152.0,20,11,heading),Color("f4f1ea"),heading)
		txt(rx-14.0,py+25.0,"%02d/20"%w.level,13,tint,mono,1)
		txt(px+14.0,py+44.0,R.NAMES[w.id],fit_size(R.NAMES[w.id],76.0,11,9,mono),Color("8ea0ae"),mono)
		txt(px+14.0,py+58.0,R.ELEMENTS[w.infusion].to_upper(),11,tint,mono)
		var delay=g.elemental_delay(preload("res://element_effects.gd").COOLDOWN[w.infusion],w,g.element,g.levels,g.augments,6 in g.perks,g.career.perk(6))
		var ready=clampf(1.0-g.flux_wait/delay,0.0,1.0)
		rect(px+14.0,py+62.0,58.0,2.5,Color(1,1,1,0.16))
		rect(px+14.0,py+62.0,58.0*ready,2.5,tint)
	else:
		var prog=Arsenal.xp_progress(int(g.weapon_xp.get(w.id,0)))
		var xp_col=t.accent if prog.maxed else t.accent2
		var nameplate=(w.name+(" · Akimbo" if w.akimbo else "")).to_upper()
		ink(px+14.0,py+28.0,nameplate,fit_size(nameplate,142.0,21,12,heading),Color("f4f1ea"),heading)
		txt(rx-14.0,py+20.0,"LVL %d"%prog.level,11,xp_col,mono,1)
		rect(rx-74.0,py+25.0,60.0,3.0,Color(1,1,1,0.14))
		var pr=1.0 if prog.maxed else clampf(float(prog.cur)/maxf(1.0,float(prog.need)),0.0,1.0)
		if pr>0.0: rect(rx-74.0,py+25.0,60.0*pr,3.0,xp_col)
		for j in 3:
			var x=px+16.0+j*9.0
			draw_colored_polygon(PackedVector2Array([Vector2(x,py+58),Vector2(x,py+46),Vector2(x+3,py+41),Vector2(x+6,py+46),Vector2(x+6,py+58)]),tint)
			rect(x,py+59,6,2,tint)
	var low=w.ammo<=maxi(2,int(g.mag(w)*0.18))
	var ammo_col=t.danger.lightened(0.18) if low else Color("f4f1ea")
	var slash_x=rx-78.0
	if w.akimbo:
		g.sync_akimbo_ammo(w)
		var cap_l=g.side_mag(w,true)
		var cap_r=g.side_mag(w,false)
		var low_l=w.ammo_l<=maxi(1,int(cap_l*0.2))
		var low_r=w.ammo_r<=maxi(1,int(cap_r*0.2))
		var col_l=t.danger.lightened(0.18) if low_l else Color("f4f1ea")
		var col_r=t.danger.lightened(0.18) if low_r else Color("f4f1ea")
		var txt_l="%02d"%w.ammo_l
		var txt_r="%02d"%w.ammo_r
		ink(slash_x-50.0,py+61.0,txt_l,fit_size(txt_l,38.0,26,16,heading),col_l,heading,1.0)
		draw_line(Vector2(slash_x-44.0,py+60.0),Vector2(slash_x-44.0,py+38.0),Color(1,1,1,0.22),1.4,true)
		ink(slash_x-8.0,py+61.0,txt_r,fit_size(txt_r,38.0,26,16,heading),col_r,heading,1.0)
	else:
		var magazine="%02d"%w.ammo
		ink(slash_x-8.0,py+62.0,magazine,fit_size(magazine,68.0,36,20,heading),ammo_col,heading,1.0)
	draw_line(Vector2(slash_x,py+61.0),Vector2(slash_x+8.0,py+38.0),tint,2.0,true)
	var reserve=str(w.reserve)
	txt(rx-14.0,py+59.0,reserve,fit_size(reserve,54.0,19,12,mono),Color("9fb2c0"),mono,1)
	if w.akimbo:
		for s in 2:
			var scap=g.side_mag(w,s==0)
			var half=mini(12,scap)
			var hpitch=102.0/half
			var cur_a=w.ammo_l if s==0 else w.ammo_r
			var is_low=cur_a<=maxi(1,int(scap*0.2))
			var filled_h=ceili(half*float(cur_a)/scap)
			var base_x=(px+14.0) if s==0 else (px+124.0)
			for i in half:
				var x=base_x+i*hpitch
				var col=(t.danger.lightened(0.18) if is_low else tint) if i<filled_h else Color(1,1,1,0.14)
				draw_colored_polygon(PackedVector2Array([Vector2(x,py+74),Vector2(x+2.5,py+69),Vector2(x+hpitch+0.2,py+69),Vector2(x+hpitch-2.3,py+74)]),col)
	else:
		var total=mini(24,g.mag(w))
		var filled=ceili(total*float(w.ammo)/g.mag(w))
		var pitch=212.0/total
		for i in total:
			var x=px+14.0+i*pitch
			var col=(ammo_col if low else tint) if i<filled else Color(1,1,1,0.14)
			draw_colored_polygon(PackedVector2Array([Vector2(x,py+74),Vector2(x+2.8,py+69),Vector2(x+pitch+0.6,py+69),Vector2(x+pitch-2.2,py+74)]),col)
	var any_empty=w.ammo==0 or (w.akimbo and (w.ammo_l==0 or w.ammo_r==0))
	if g.reload_time>0 or any_empty or w.needs_cycle:
		var hint="NACHLADEN …" if g.reload_time>0 else ("["+c.label("reload").to_upper()+"] NACHLADEN" if w.reserve else "["+c.label("swap").to_upper()+"] WECHSELN")
		if w.akimbo and g.reload_time>0:
			var rl=g.hand_reloading(1)
			var rr=g.hand_reloading(0)
			if rl and not rr: hint="LINKS NACHLADEN …"
			elif rr and not rl: hint="RECHTS NACHLADEN …"
		elif w.needs_cycle and (g.reload_time<=0 or g.reload_step>=g.reload_count):
			hint="DURCHLADEN …" if g.reload_time>0 else "["+c.label("reload").to_upper()+"] DURCHLADEN"
		ink(rx-2.0,py-34.0,hint,13,ammo_col if low else tint,mono,1)

func counters(g,w):
	var t=theme(g)
	wave_plate(g,t)
	status_plate(g,t)
	weapon_plate(g,w,t)
	if not g.knife_out and g.knife_time<=0:
		quality_label(w.quality,1280.0+ui_offset.x-24.0-122.0,602.0,244.0)

func quality_label(index,x,y,w=206.0):
	var col=Color(Aug.COLORS[index])
	var label=Aug.NAMES[index].to_upper()+"   +%d %% SCHADEN"%Aug.WEAPON_DAMAGE[index]
	rect(x-w*0.5,y-14.0,w,22.0,Color(0.012,0.020,0.030,0.84))
	rect(x-w*0.5,y-14.0,w,1.0,Color(1,1,1,0.18))
	rect(x-w*0.5,y-14.0,3.5,22.0,col)
	txt(x,y+1.0,label,11,col,mono,0.5)

func gameplay(g):
	var t=theme(g)
	if g.controls.held("map") or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK) or g.test_map:
		fill_screen(Color("020809bb"))
		draw_map(g)
		return
	if g.hurt_flash>0:
		for i in 14:
			draw_rect(Rect2(-ui_offset.x+i*5,-ui_offset.y+i*5,vp_size.x-10*i,vp_size.y-10*i),Color(0.82,0.08,0.02,(14-i)*0.041*(g.hurt_time-2.8)),false,5)
	var w=g.gun()
	counters(g,w)
	PingUI.draw(self,g)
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
			var bx=462.0
			var bw=356.0
			rect(bx,20.0,bw,44.0,Color(0.012,0.020,0.030,0.86))
			rect(bx,20.0,bw,2.2,t.danger)
			rect(bx,63.0,bw,1.0,Color(1,1,1,0.16))
			_tracked_txt(bx+14.0,38.0,"BOSS-EINHEIT",10,t.danger,mono,2.0)
			ink(bx+bw-14.0,40.0,z.kind.to_upper(),19,Color("f4f1ea"),heading,1.0)
			gauge(bx+14.0,49.0,bw-28.0,6.5,z.hp/z.max,t.danger,t)
			if z.rush>0:
				var warn={"Taucher":"RAMMSTOSS   /   AUSWEICHEN","Lotsin":"PEILSTRAHL   /   SEITLICH LAUFEN","Echogeber":"SCHALLIMPULS   /   ABSTAND HALTEN"}[z.kind]
				rect(bx+18.0,70.0,bw-36.0,22.0,Color(0.022,0.032,0.044,0.88))
				rect(bx+18.0,70.0,3.0,22.0,t.accent)
				draw_rect(Rect2(bx+18.0,70.0,bw-36.0,22.0),Color(t.accent.r,t.accent.g,t.accent.b,0.55),false,1.0)
				_tracked_txt(640.0,85.0,warn,10,t.accent,mono,1.6,0.5)
		var delta=g.body.to_local(z.node.position)
		if delta.length()<5.5 and (delta.z>0 or absf(delta.x)>-delta.z):
			var d=Vector2(delta.x,delta.z).normalized()
			var tip=Vector2(640,360)+d*134
			var near=delta.length()<2.6
			var pcol=t.danger if near else Color(t.accent.r,t.accent.g,t.accent.b,0.72)
			draw_polyline(PackedVector2Array([tip-d.rotated(0.58)*11,tip,tip-d.rotated(-0.58)*11]),INK,4.5,true)
			draw_polyline(PackedVector2Array([tip-d.rotated(0.58)*11,tip,tip-d.rotated(-0.58)*11]),pcol,2.4,true)
	if g.title_time>0 and g.wave>=5 and g.wave%5==0 and not g.sandbox_mode:
		var added=R.threat(g.wave,g.game_seed)
		rect(390.0,148.0,500.0,82.0,Color(0.010,0.016,0.024,0.78))
		rect(390.0,148.0,500.0,2.0,t.danger)
		rect(390.0,229.0,500.0,1.0,Color(1,1,1,0.18))
		ink(640.0,186.0,g.banner.to_upper(),34,t.accent,heading,0.5)
		_tracked_txt(640.0,214.0,"ZOMBIES  ·  "+R.buff_label(added).to_upper()+" BIS SCHICHTENDE",13,t.danger.lightened(0.18),mono,1.6,0.5)
	if g.interact!=null and g.interact.kind=="gun" and g.cost(g.interact)!=200:
		quality_label(Aug.wall_quality(g.game_seed,g.interact.id),640,611)
	if g.interact!=null and g.interact.kind=="mystery" and g.interact.box.phase==g.interact.box.READY:
		quality_label(g.interact.box.quality,640,611)
	if g.weapon_toast_time>0:
		var alpha=clampf(g.weapon_toast_time/0.6,0.0,1.0)
		var tw=clampf(mono.get_string_size(g.weapon_toast,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+44.0,260.0,1000.0)
		var tx=640.0-tw*0.5
		rect(tx,96.0,tw,30.0,Color(0.012,0.020,0.030,0.86*alpha))
		rect(tx,96.0,3.5,30.0,Color(t.accent.r,t.accent.g,t.accent.b,alpha))
		draw_rect(Rect2(tx,96.0,tw,30.0),Color(1,1,1,0.20*alpha),false,1.0)
		txt(640.0+4.0,115.0,g.weapon_toast,12,Color(0.95,0.95,0.93,alpha),mono,0.5)
	var optic_id=int(w.get("atts",{}).get("optic",0))
	var reading=g.inspect_station>.55 and g.interact!=null and g.interact.kind=="bench" and not g.zoom
	for i in 4:
		var dir=Vector2.RIGHT.rotated(i*PI/2)
		var center=Vector2(640,360)
		if reading or g.weapon_motion.inspect_time>0: continue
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
	if g.interact!=null and g.interact.kind=="power" and not g.yard.power:
		var pr_txt="Strom einschalten"
		var ukey=g.controls.label("use").to_upper()
		var kw=maxf(28.0,mono.get_string_size(ukey,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.0)
		var prw=kw+font.get_string_size(pr_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+34.0
		var px=640.0-prw*0.5
		rect(px,594.0,prw,32.0,Color(0.012,0.020,0.030,0.88))
		rect(px,594.0,prw,1.8,t.accent)
		draw_rect(Rect2(px,594.0,prw,32.0),Color(1,1,1,0.18),false,1.0)
		draw_rect(Rect2(px+10.0,600.0,kw,20.0),t.accent,false,1.4)
		txt(px+10.0+kw*0.5,614.5,ukey,12,t.accent,mono,0.5)
		txt(px+20.0+kw,615.0,pr_txt,14,Color("f4f1ea"),font)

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
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+44.0
	var rx_end=right_edge-44.0
	fill_screen(Color(0.006,0.011,0.018,0.88))
	var el_col=Color(R.TINT[g.element])
	# Top header matching Main Menu & Waffen-Editor.
	_draw_sector_badge(mx+20.0,46.0,t)
	_tracked_txt(mx+52.0,51.0,"RUNDE %02d  /  ELEMENT %s"%[g.wave,R.ELEMENTS[g.element].to_upper()],13,Color("c0d0dc"),mono,2.8)
	ink(mx-2.0,118.0,"WÄHLE EIN AUGMENT",58,Color("f4f1ea"),heading)
	rect(mx,128.0,156.0,3.0,t.accent)
	# Upcoming zombie buff warning on the top-right (clean frameless bar with left red accent).
	var next_buff=5*(floori(g.wave/5.)+1)
	var upcoming=R.threat(next_buff,g.game_seed)
	if g.wave>=4:
		var danger=R.THREATS[upcoming]
		var dw=minf(540.0,rx_end-(mx+410.0))
		if dw>220.0:
			var dx=rx_end-dw
			rect(dx,52.0,dw,56.0,Color(t.danger.r,t.danger.g,t.danger.b,0.12))
			rect(dx,52.0,4.0,56.0,t.danger)
			_tracked_txt(dx+16.0,73.0,"AB RUNDE %02d  ·  %s"%[next_buff,danger[0].to_upper()],12,t.danger,mono,2.0)
			txt(dx+16.0,96.0,"Zombies "+R.buff_label(upcoming)+" bis Schichtende",fit_size("Zombies "+R.buff_label(upcoming)+" bis Schichtende",dw-28.0,14,11,font),Color("e8eef2"),font)
	var pulse=0.55+0.45*sin(Time.get_ticks_msec()*0.007)
	var mouse=mouse_pos()
	var card_w=368.0
	var card_gap=24.0
	var strip_x=640.0-(card_w*3.0+card_gap*2.0)*0.5
	for i in 3:
		var bx=strip_x+(card_w+card_gap)*i
		var by=178.0
		var bw=card_w
		var bh=418.0
		var hit=Rect2(bx,by,bw,bh)
		var hover=hit.has_point(mouse) if g.pad_index<0 else g.pad_index==i
		var ht=hover_t("draft:"+str(i),hover)
		var cy=by-8.0*ht
		var card_id=g.picks[i]
		var data=R.card(card_id,g.element,g.qualities[i])
		var meta=card_meta(card_id,g.element,t)
		var tier=g.qualities[i]
		var col=Color(Aug.COLORS[tier])
		# Clean dark framed card matching Waffen-Editor cards (no chamfered polygons).
		rect(bx,cy,bw,bh,Color(0.032,0.052,0.074,0.88).lerp(Color(0.048,0.076,0.106,0.96),ht))
		draw_rect(Rect2(bx,cy,bw,bh),Color(col.r,col.g,col.b,0.45+0.55*ht),false,2.4 if hover else 1.3)
		rect(bx,cy,bw,4.0,col)
		# Top bar: Crisp outlined keycap [1]/[2]/[3] + rarity + category tag.
		if hover: draw_rect(Rect2(bx+18,cy+18,28,24),col)
		else: draw_rect(Rect2(bx+18,cy+18,28,24),Color(1,1,1,0.38),false,1.4)
		txt(bx+32,cy+35,str(i+1),13,DARK if hover else LIGHT,mono,0.5)
		_tracked_txt(bx+56,cy+35,Aug.NAMES[tier].to_upper(),12,col,mono,1.8)
		txt(bx+bw-18,cy+35,meta.cat,11,Color("9fb2c0"),mono,1)
		rect(bx+18,cy+52,bw-36,1.0,Color(1,1,1,0.14))
		# Centerpiece vector icon medallion.
		draw_card_icon(Vector2(bx+bw*0.5,cy+132),meta.icon,col,t)
		# Card title + thin accent rule + effect description.
		var family=R.card(card_id,g.element)[0].to_upper()
		var tag="EINZIGARTIG" if tier>0 else "STAPELBAR"
		if card_id>=24: tag=family if tier>0 else "SOFORT"
		_tracked_txt(bx+bw*.5,cy+189,tag,11,col,mono,1.8,.5)
		var title_s=data[0].to_upper()
		ink(bx+bw*0.5,cy+222,title_s,fit_size(title_s,bw-36,30,20,heading),Color("f4f1ea"),heading,0.5)
		rect(bx+bw*0.5-46,cy+234,92,2.0,Color(col.r,col.g,col.b,0.72))
		var lines=augment_lines(data[1])
		for line in lines.size():
			var message=lines[line]
			txt(bx+bw*.5,cy+(277 if lines.size()==1 else 266)+line*22,message,fit_size(message,bw-36,17,13,font),Color("dde6ec"),font,.5)
		# Clean flat 5-segment rank progression bar.
		if card_id<24:
			var cur=g.augments.rank(g.levels,card_id)
			var pip_w=46.0
			var pip_gap=8.0
			var start_px=bx+bw*0.5-(5*pip_w+4*pip_gap)*0.5
			for k in 5:
				var ppx=start_px+k*(pip_w+pip_gap)
				if k<cur:
					rect(ppx,cy+322,pip_w,6.0,col)
				elif k==cur:
					rect(ppx,cy+322,pip_w,6.0,Color(col.r,col.g,col.b,0.42+0.55*pulse))
				else:
					rect(ppx,cy+322,pip_w,6.0,Color(1,1,1,0.14))
			txt(bx+bw*0.5,cy+346,"%s  ·  %d → %d / 5"%[family,cur,cur+1],12,col if hover else Color("8ea2b0"),mono,0.5)
		else:
			txt(bx+bw*0.5,cy+336,"SOFORT-BONUS",12,col,mono,0.5)
		# Bottom clean CTA footer bar (fills solid rarity color on hover!).
		rect(bx+1,cy+bh-44,bw-2,43,col if hover else Color(col.r,col.g,col.b,0.10))
		rect(bx+1,cy+bh-44,bw-2,1.0,Color(col.r,col.g,col.b,0.38))
		txt(bx+bw*0.5,cy+bh-17,"AUSWÄHLEN   ·   TASTE %d"%(i+1),13,DARK if hover else Color("eef2f5"),mono,0.5)
		buttons.append([hit,i])
	if g.picks.any(func(id): return id>=20 and id<24) or g.augments.element_rank(g.levels)>0:
		var effect=["Frost macht verwundbar","Feuer entzündet Gegner","Blitz trifft die Gruppe","Druck stößt stärker zurück","Metall trifft Bosse härter"][g.element]
		txt(640,636,"Schockwelle · "+effect+"   ·   Passende Infusion lädt 15 % schneller",14,el_col,font,0.5)
	rect(mx,664.0,rx_end-mx,1.0,Color(1,1,1,0.22))
	var foot_msg="TASTE 1  2  3   ·   NOCH %d s   ·   SONST KARTE 1"%maxi(0,ceili(g.coop.draft_left)) if g.coop.playing else "TASTE 1  2  3   ·   AUGMENT WÄHLEN UND SOFORT WEITERSPIELEN"
	_tracked_txt(640.0,692.0,foot_msg,12,Color("a4b6c4"),mono,2.0,0.5)

func draw_career(g,t):
	var book=g.career
	var tab=g.career_tab
	var coins=book.balance
	var tips=["Gilt auch für Startwaffen und Funde. Seltenheit und Aufsätze wirken zusätzlich.","Verstärkt das jeweilige Getränk, sobald du es im Spiel am Automaten kaufst.","Verstärkt die Wirkung an der Schmiede. Die Abklingzeit bleibt gleich.","Gilt ab der nächsten Partie in Solo und Koop."]
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+46.0
	var rx_end=right_edge-46.0
	var span_w=rx_end-mx
	fill_screen(Color(0.006,0.011,0.018,0.92))
	# Top header matching Main Menu & Waffen-Editor visual language.
	_draw_sector_badge(mx+20.0,46.0,t)
	var sub_txt="NACHTSCHICHT  /  OPERATOR-LAUFBAHN"+("  /  PRESTIGE I" if book.prestige else "")
	_tracked_txt(mx+52.0,51.0,sub_txt,13,t.accent if book.prestige else Color("c0d0dc"),mono,2.4)
	ink(mx-2.0,118.0,"KARRIERE",64,Color("f4f1ea"),heading)
	rect(mx,128.0,148.0,3.2,t.accent)
	_tracked_txt(rx_end,46.0,"TEST-ACCOUNT" if g.test_account else "GUTHABEN",12,t.accent if g.test_account else Color("a4b6c4"),mono,2.2,1.0)
	ink(rx_end,86.0,"∞ MARKEN" if book.infinite_marks else "%d MARKEN"%coins,40,t.accent,heading,1.0)
	txt(rx_end,110.0,"UNENDLICH MARKEN   ·   ALLE TARNUNGEN FREI" if g.test_account else "+2 JE ÜBERLEBTER RUNDE   ·   +1 JE 10 ABSCHÜSSE",11,Color("8ea0ae"),mono,1)
	# Sleek horizontal tab bar + Test-Account toggle + right-aligned Zurück action.
	rect(mx,144.0,span_w,1.0,Color(1,1,1,0.22))
	var n_tabs=book.CATEGORIES.size()
	var back_w=122.0
	var acc_w=156.0
	var tab_gap=7.0
	var tab_w=minf(142.0,(span_w-back_w-acc_w-26.0-(n_tabs-1)*tab_gap)/float(n_tabs))
	for i in n_tabs:
		tab_btn(mx+i*(tab_w+tab_gap),154.0,tab_w,38.0,book.CATEGORIES[i].to_upper(),"category/"+str(i),tab==i,"",t)
	tab_btn(rx_end-back_w-acc_w-10.0,154.0,acc_w,38.0,"TEST-ACC: AN" if g.test_account else "TEST-ACCOUNT","toggle_test_account",g.test_account,"",t)
	_summary_sec_btn(rx_end-back_w,154.0,back_w,38.0,"ZURÜCK","back",t)
	rect(mx,202.0,span_w,1.0,Color(1,1,1,0.20))
	if tab==4:
		draw_tasks(book,t,mx,rx_end)
		return
	if tab==5:
		draw_prestige(g,book,t,mx,rx_end)
		return
	txt(mx,226.0,tips[tab],14,t.accent2,font)
	var col_eff=mx+span_w*0.215
	var col_rank=mx+span_w*0.515
	var col_cur=mx+span_w*0.640
	var col_price=rx_end-176.0
	_tracked_txt(mx+16.0,254.0,"BEREICH",11,Color("9fb2c0"),mono,2.0)
	_tracked_txt(col_eff,254.0,"WIRKUNG",11,Color("9fb2c0"),mono,2.0)
	_tracked_txt(col_rank,254.0,"RANG",11,Color("9fb2c0"),mono,2.0)
	_tracked_txt(col_cur,254.0,"AKTIV  /  NÄCHSTER",11,Color("9fb2c0"),mono,2.0)
	_tracked_txt(col_price,254.0,"PREIS",11,Color("9fb2c0"),mono,2.0)
	rect(mx,262.0,span_w,1.0,Color(1,1,1,0.18))
	var tab_rows=book.tab_ids(tab)
	for i in tab_rows.size():
		var id=tab_rows[i]
		var y=272.0+i*54.0
		var rank=book.ranks[id]
		var price=book.cost(id)
		var enough=(book.infinite_marks or coins>=price) and price>0
		var b=Rect2(col_price,y+5.0,176.0,36.0)
		var focus=b.has_point(mouse_pos()) if g.pad_index<0 else buttons.size()==g.pad_index
		var col=t.accent2
		var title=""
		rect(mx,y,span_w,46.0,Color(1,1,1,0.08 if focus else (0.04 if i%2==0 else 0.018)))
		match tab:
			0: title=R.CLASS_NAMES[i]
			3: title=book.FIELD_NAMES[i]
			1:
				title=R.PERKS[i]
				col=Color(Dispenser.GLOW[i])
				perk_badge(Vector2(mx+26.0,y+23.0),i)
			2:
				title=R.ELEMENTS[i]
				col=Color(R.TINT[i])
				diamond(Vector2(mx+26.0,y+23.0),9.0,col)
				diamond(Vector2(mx+26.0,y+23.0),4.5,DARK)
		rect(mx,y,3.5,46.0,col)
		var tx_name=mx+(16.0 if tab in [0,3] else 50.0)
		txt(tx_name,y+29.0,title,fit_size(title,col_eff-tx_name-12.0,18,13,font),Color("f4f1ea"),font)
		txt(col_eff,y+28.0,book.description(id),fit_size(book.description(id),col_rank-col_eff-14.0,15,11,font),Color("cdd8e0"),font)
		for j in book.COSTS.size():
			rect(col_rank+j*20.0,y+19.0,15.0,8.0,col if j<rank else Color(1,1,1,0.14))
		txt(col_cur,y+28.0,book.bonus(id,rank) if rank or id==book.VOLT_PERK else "—",14,col if rank else Color("788a96"),mono)
		if price>0:
			txt(col_cur+78.0,y+28.0,"→  "+book.bonus(id,rank+1),14,Color("f4f1ea"),mono)
		var label="MAXIMUM" if price==0 else ("FREISCHALTEN" if book.infinite_marks else "%d MARKEN"%price)
		var lit=enough and focus
		var rim=t.accent if enough else (col if price==0 else Color(1,1,1,0.20))
		rect(b.position.x,b.position.y,b.size.x,b.size.y,rim if lit else Color(0.032,0.052,0.075,0.92))
		draw_rect(b,Color.WHITE if focus else rim,false,1.5 if focus else 1.2)
		txt(b.position.x+b.size.x*0.5,y+28.0,label,13,DARK if lit else (rim if (enough or price==0) else Color("7c8f9c")),mono,0.5)
		buttons.append([b,"rank/"+str(id)])
	rect(mx,664.0,span_w,1.0,Color(1,1,1,0.22))
	var tip="Preis auswählen, um den nächsten Rang sofort zu kaufen. Alle Ränge bleiben im Profil gespeichert."
	if tab==1:
		tip="Funkenschlag pro Rang bei leerem Magazin  +12 Schaden · +0,25 m Radius · −0,3 s Abklingzeit. Elementchance je Einzelschuss +2,5 Prozentpunkte."
	txt(mx,692.0,tip,fit_size(tip,span_w-170.,13,10,font),Color("8ea0ae"),font)
	_draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)

func draw_tasks(book,t,mx,rx_end):
	var span_w=rx_end-mx
	var gap=40.0
	var lw=(span_w-gap)*0.5
	var rx=mx+lw+gap
	rect(mx+lw+gap*0.5,218.0,1.0,322.0,Color(1,1,1,0.18))
	_tracked_txt(mx,232.0,"AUFTRÄGE",13,t.accent,mono,2.4)
	_tracked_txt(rx,232.0,"ERFOLGE & TARNUNGEN",13,t.accent2,mono,2.4)
	rect(mx,240.0,lw,1.0,Color(1,1,1,0.18))
	rect(rx,240.0,lw,1.0,Color(1,1,1,0.18))
	for i in book.TASKS.size():
		var y=254.0+i*70.0
		var task=book.TASKS[i]
		var done=book.progress[i]>=task[1]
		rect(mx,y,lw,60.0,Color(1,1,1,0.045 if i%2==0 else 0.02))
		rect(mx,y,3.5,60.0,Color("52e596") if done else t.accent)
		_tracked_txt(mx+14.0,y+19.0,"TÄGLICH" if i<2 else "WÖCHENTLICH",10,t.accent,mono,1.8)
		txt(mx+14.0,y+42.0,task[0],17,Color("f4f1ea"),font)
		txt(mx+lw-148.0,y+41.0,"%d / %d"%[book.progress[i],task[1]],14,Color("e4ecf0"),mono,1)
		txt(mx+lw-14.0,y+41.0,"AUSGEZAHLT" if done else "+%d MARKEN"%task[2],12,Color("52e596") if done else t.accent2,mono,1)
		rect(mx+3.5,y+56.0,lw-3.5,4.0,Color(1,1,1,0.12))
		rect(mx+3.5,y+56.0,(lw-3.5)*minf(1.0,float(book.progress[i])/task[1]),4.0,Color("52e596") if done else t.accent)
		# Right column: Feats & Camo unlocks with mini swatch.
		rect(rx,y,lw,60.0,Color(1,1,1,0.045 if i%2==0 else 0.02))
		var unl=book.unlocked(i)
		var eq=book.camo==i
		rect(rx,y,3.5,60.0,t.accent if eq else (t.accent2 if unl else Color(1,1,1,0.18)))
		_draw_camo_swatch(i,rx+14.0,y+13.0,44.0,34.0,not unl)
		var feat_lbl=book.FEATS[i-1] if i>0 else "Standardausrüstung"
		txt(rx+70.0,y+26.0,book.CAMOS[i],16,t.accent if eq else (Color("f4f1ea") if unl else Color("7c8f9c")),font)
		txt(rx+70.0,y+46.0,feat_lbl,fit_size(feat_lbl,lw-256.0,12,10,font),Color("9fb2c0"),font)
		var cname="AKTIV" if eq else ("WÄHLEN" if unl else "GESPERRT")
		tab_btn(rx+lw-164.0,y+11.0,152.0,38.0,cname,"camo/"+str(i),eq,"",t)
	# Bottom KPI Record strip matching Endscreen.
	var rec_y=556.0
	rect(mx,rec_y,span_w,1.0,Color(1,1,1,0.26))
	rect(mx,rec_y+92.0,span_w,1.0,Color(1,1,1,0.18))
	_tracked_txt(mx,rec_y+20.0,"REKORDE PRO PARTIE",11,t.accent2,mono,2.2)
	var labels=["ABSCHÜSSE","KOPF-KILLS","RUNDEN","BOSSE"]
	var kw=span_w/4.0
	for i in 4:
		var kx=mx+i*kw
		if i>0: rect(kx,rec_y+30.0,1.0,50.0,Color(1,1,1,0.18))
		_tracked_txt(kx+16.0,rec_y+42.0,labels[i],10,Color("8ea0ae"),mono,1.8)
		ink(kx+16.0,rec_y+76.0,format_num(book.best[i]),32,t.accent if i==2 else Color("f4f1ea"),heading)
	txt(mx,692.0,"Auszahlung bei Schichtende. Neue Aufträge 00 Uhr UTC, Wochenwechsel Montag. Tarnungen gelten bis zum Schmieden.",12,Color("8ea0ae"),font)
	_draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)

func draw_prestige(g,book,t,mx,rx_end):
	var span_w=rx_end-mx
	var count=book.rank_count()
	_tracked_txt(mx,238.0,"PRESTIGE I   /   GOLDADER",14,t.accent,mono,2.6)
	ink(mx-2.0,286.0,"PRESTIGE-RESET",44,Color("f4f1ea"),heading)
	rect(mx,295.0,132.0,3.0,t.accent)
	if book.prestige:
		txt(mx,342.0,"Prestige I erreicht. Die Waffentarnung Goldader ist unter Aufgaben und im Waffen-Editor freigeschaltet.",18,Color("e6eef2"),font)
		rect(mx,664.0,span_w,1.0,Color(1,1,1,0.22))
		_draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)
		return
	var prog_ratio=clampf(float(count)/float(maxi(1,book.PRESTIGE_RANKS)),0.0,1.0)
	txt(rx_end,282.0,"Einmalig ab %d gekauften Rängen   ·   Aktuell %d / %d"%[book.PRESTIGE_RANKS,count,book.PRESTIGE_RANKS],15,t.accent2 if count>=book.PRESTIGE_RANKS else Color("a4b6c4"),mono,1.0)
	rect(mx,312.0,span_w,5.0,Color(1,1,1,0.12))
	rect(mx,312.0,span_w*prog_ratio,5.0,t.accent)
	var rows=[
		["DU ERHÄLTST","Prestige I im Profil und die exklusive Waffentarnung Goldader",t.accent],
		["ZURÜCKGESETZT","Alle %d gekauften Karriere-Ränge auf 0, ohne Marken-Rückzahlung"%count,t.danger],
		["DU BEHÄLTST","%d Marken, Waffen-EP, Aufsätze, Startwaffen und Einstellungen"%book.balance,t.accent2],
		["EBENFALLS ERHALTEN","Aufträge, Erfolge, Tarnungen und alle persönlichen Rekorde",Color("7ce8c8")]
	]
	for i in rows.size():
		var ry=338.0+i*52.0
		rect(mx,ry,span_w,44.0,Color(1,1,1,0.045 if i%2==0 else 0.02))
		rect(mx,ry,3.5,44.0,rows[i][2])
		_tracked_txt(mx+16.0,ry+27.0,rows[i][0],12,rows[i][2],mono,1.8)
		txt(mx+268.0,ry+28.0,rows[i][1],fit_size(rows[i][1],span_w-286.0,16,12,font),Color("eef2f5"),font)
	if count<book.PRESTIGE_RANKS or (not g.testing and not g.profile_ready):
		var lock_msg="Noch %d Ränge bis Prestige I"%(book.PRESTIGE_RANKS-count) if count<book.PRESTIGE_RANKS else "Speichern derzeit nicht möglich"
		txt(mx,586.0,lock_msg,16,Color("8ea0ae"),mono)
	elif g.confirm_prestige:
		txt(mx,562.0,"ACHTUNG: Das Zurücksetzen der Ränge ist endgültig.",15,t.danger,mono)
		_summary_sec_btn(mx,580.0,224.0,46.0,"ABBRECHEN","cancel_prestige",t)
		_menu_primary_cta(mx+244.0,580.0,420.0,46.0,"PRESTIGE I AUSLÖSEN","confirm_prestige",t)
	else:
		_menu_primary_cta(mx,580.0,320.0,46.0,"PRESTIGE VORBEREITEN","prestige",t)
	rect(mx,664.0,span_w,1.0,Color(1,1,1,0.22))
	_draw_editor_keycap(rx_end,688.0,"Esc","Zurück","",true,t)

func draw_fps_badge(g,t):
	if not g: return
	var right_edge=1280.0+ui_offset.x
	var next_y=18.0
	if g.show_fps:
		var fps=roundi(Engine.get_frames_per_second())
		var col=Color("52e596") if fps>=60 else (Color("ffb946") if fps>=35 else Color("ff5c5c"))
		var w=134.0
		var x=right_edge-24.0-w
		var y=next_y
		var h=26.0
		rect(x,y,w,h,Color(0.012,0.020,0.030,0.84))
		draw_rect(Rect2(x,y,w,h),Color(1,1,1,0.18),false,1.0)
		rect(x,y,3.0,h,col)
		draw_circle(Vector2(x+13.0,y+h*0.5),3.0,col)
		var label="%3d FPS · %4.1fms"%[fps,fps_ms]
		txt(x+22.0,y+17.0,label,11,Color("edf2f6"),mono)
		next_y=50.0
	if g.sandbox_mode:
		var sw=134.0
		var sx=right_edge-24.0-sw
		var sy=next_y
		var sh=24.0
		rect(sx,sy,sw,sh,Color(0.012,0.020,0.030,0.86))
		draw_rect(Rect2(sx,sy,sw,sh),Color(t.accent.r,t.accent.g,t.accent.b,0.55),false,1.0)
		rect(sx,sy,3.0,sh,t.accent)
		txt(sx+sw*0.5+2.0,sy+16.0,"TESTMODUS (F4)",10,t.accent,mono,0.5)
		next_y+=30.0
	if g.test_account and g.state in ["fight","pause"]:
		var tw=134.0
		var tx=right_edge-24.0-tw
		var ty=next_y
		var th=24.0
		rect(tx,ty,tw,th,Color(0.012,0.020,0.030,0.86))
		draw_rect(Rect2(tx,ty,tw,th),Color(t.accent.r,t.accent.g,t.accent.b,0.65),false,1.0)
		rect(tx,ty,3.0,th,t.accent)
		txt(tx+tw*0.5+2.0,ty+16.0,"TEST-ACCOUNT",10,t.accent,mono,0.5)

func _draw():
	var g=game
	if not g or not g.yard: return
	sync_viewport()
	draw_set_transform(ui_offset)
	buttons=[]
	var t=theme(g)
	if g.state=="menu": menu(g); draw_fps_badge(g,t); return
	if g.state=="editor": draw_editor(g); draw_fps_badge(g,t); return
	if g.state=="lobby":
		if g.coop.phase=="setup" and not g.coop.preview: g.coop.layout_fields()
		Party.lobby(self,g.coop,t)
		draw_fps_badge(g,t)
		return
	if g.state=="fight":
		if g.coop.playing and (g.controls.held("team") or g.coop.test_board):
			Party.scoreboard(self,g.coop,t)
			return
		if not g.coop.playing or g.coop.alive(g.coop.me):
			gameplay(g)
			if g.controls.held("map") or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK) or g.test_map: return
		if g.coop.playing: Party.overlay(self,g.coop,t)
		draw_fps_badge(g,t)
		return
	fill_screen(Color(0.006,0.011,0.018,0.90))
	if g.state=="reconnect":
		var bx=330.0
		var bw=620.0
		rect(bx,264.0,bw,192.0,Color(0.018,0.030,0.046,0.92))
		rect(bx,264.0,bw,1.4,Color(1,1,1,0.28))
		rect(bx,264.0,140.0,3.0,t.danger)
		rect(bx,455.0,bw,1.0,Color(1,1,1,0.18))
		_draw_sector_badge(640.0,304.0,t)
		ink(640.0,362.0,"VERBINDUNG UNTERBROCHEN",42,Color("f4f1ea"),heading,0.5)
		_tracked_txt(640.0,396.0,"ERNEUTER VERBINDUNGSVERSUCH  ·  %d S"%maxi(0,ceili(g.coop.recovery.until-g.coop.clock)),14,t.accent,mono,1.8,0.5)
		_draw_editor_keycap(756.0,432.0,"Esc","Abbrechen & abrechnen","",true,t)
		return
	if g.state in ["waiting","loading"]:
		var bx=350.0
		var bw=580.0
		rect(bx,274.0,bw,172.0,Color(0.018,0.030,0.046,0.92))
		rect(bx,274.0,bw,1.4,Color(1,1,1,0.28))
		rect(bx,274.0,140.0,3.0,t.accent)
		rect(bx,445.0,bw,1.0,Color(1,1,1,0.18))
		_draw_sector_badge(640.0,312.0,t)
		var title="WARTE AUF DAS TEAM  ·  %d S"%maxi(0,ceili(g.coop.draft_left)) if g.state=="waiting" else "EINSATZ WIRD VORBEREITET …"
		ink(640.0,374.0,title,38,Color("f4f1ea"),heading,0.5)
		_draw_editor_keycap(724.0,418.0,"Esc","Partie verlassen","",true,t)
		return
	if g.state=="career": draw_career(g,t); draw_fps_badge(g,t); return
	if g.state=="controls":
		bindings(g)
		draw_fps_badge(g,t)
		return
	if g.state=="draft":
		draw_draft(g,t)
		draw_fps_badge(g,t)
		return
	if g.state=="dead":
		draw_summary(g,t)
		draw_fps_badge(g,t)
		return
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+46.0
	var rx_end=right_edge-46.0
	match g.state:
		"help":
			fill_screen(Color(0.006,0.011,0.018,0.92))
			_draw_sector_badge(mx+20.0,46.0,t)
			_tracked_txt(mx+52.0,51.0,"NACHTSCHICHT  /  EINSATZHANDBUCH",13,Color("c0d0dc"),mono,2.8)
			ink(mx-2.0,118.0,"DIE NACHT ÜBERLEBEN",58,Color("f4f1ea"),heading)
			rect(mx,128.0,164.0,3.0,t.accent)
			var c=g.controls
			var rows=[
				[c.label("forward")+c.label("left")+c.label("back")+c.label("right")+" / "+c.label("sprint"),"Laufen und sprinten"],
				[c.label("slide")+" / "+c.label("slide2"),"Im Sprint drücken · 1,15 s bis zum nächsten Slide"],
				[c.label("dash")+" / "+c.label("pulse"),"Dash in Laufrichtung · Schockwelle gegen nahe Gegner"],
				[c.label("jump"),"Slide-Jump im Rutschen · Hops bei Landung neu drücken"],
				[c.label("fire")+" / "+c.label("aim"),"Feuern und zielen"],
				[c.label("reload")+" / "+c.label("strike")+" / "+c.label("swap"),"Nachladen · schneller Messerhieb · Waffe wechseln"],
				[c.label("blade"),"Messer ziehen oder wegstecken"],
				[c.label("use")+" / "+c.label("mod")+" / "+c.label("map"),"Kaufen · Element an Schmiede · Karte halten"],
				[c.label("ping")+" / Steuerkreuz rechts","Ziel markieren · erneut zum Entfernen"],
				[c.label("team"),"Im Koop für Einsatzgruppen-Scoreboard halten"],
				["1  2  3","Augment wählen und sofort die nächste Welle starten"],
				["Esc / "+c.label("fullscreen")+" / F3 / F4","Pause · Vollbild · FPS-Anzeige · Testmodus"]
			]
			var half=6
			var col_w=(rx_end-mx-36.0)*0.5
			rect(mx+col_w+18.0,152.0,1.0,340.0,Color(1,1,1,0.18))
			for i in rows.size():
				var col_i=int(i>=half)
				var row_i=i%half
				var bx=mx+col_i*(col_w+36.0)
				var by=164.0+row_i*54.0
				rect(bx,by,col_w,44.0,Color(1,1,1,0.035 if row_i%2==0 else 0.018))
				rect(bx,by,3.0,44.0,t.accent2 if col_i==0 else t.accent)
				txt(bx+14.0,by+18.0,rows[i][0],13,t.accent if col_i==1 else t.accent2,mono)
				txt(bx+14.0,by+36.0,rows[i][1],fit_size(rows[i][1],col_w-24.0,14,11,font),Color("e4ecf0"),font)
			rect(mx,504.0,rx_end-mx,1.0,Color(1,1,1,0.22))
			txt(mx,534.0,"·  Mit Strom erhöht die Schmiede Schaden, Feuerrate und Munition in 20 Stufen.",15,Color("e6eef2"),font)
			txt(mx,562.0,"·  Alle fünf Runden erhalten Zombies einen weiteren Bonus. Alle Boni bleiben bis Schichtende aktiv.",15,Color("a8bac6"),font)
			txt(mx,590.0,"·  Pistolen erhalten Akimbo ab Level 12. Mit verdienten Marken schaltest du in der Karriere dauerhafte Upgrades frei.",15,t.accent2,font)
			rect(mx,646.0,rx_end-mx,1.0,Color(1,1,1,0.22))
			_menu_primary_cta(mx,660.0,236.0,42.0,"ZURÜCK","menu",t)
		"pause":
			# Silky left dark scrim matching Main Menu (leaves right battlefield/bonuses clean!).
			for i in 76:
				rect(left_edge+i*8.0,-ui_offset.y,8.0,vp_size.y,Color(.006,.011,.018,.86*(1.0-smoothstep(24.,75.,float(i)))))
			_draw_sector_badge(mx+20.0,48.0,t)
			var psub="KOOP LÄUFT  /  VERWUNDBAR" if g.coop.playing else "NACHTSCHICHT  /  RUNDE %02d"%g.wave
			_tracked_txt(mx+52.0,53.0,psub,13,t.danger if g.coop.playing else Color("c0d0dc"),mono,2.8)
			ink(mx-2.0,136.0,"KOOP LÄUFT" if g.coop.playing else "PAUSE",74,Color("f4f1ea"),heading)
			rect(mx,150.0,154.0,3.5,t.danger if g.coop.playing else t.accent)
			# Primary CTA + open icon nav matching Main Menu!
			_menu_primary_cta(mx,184.0,316.0,44.0,"WEITERSPIELEN","resume",t)
			_menu_nav_item(mx,242.0,310.0,40.0,"settings","EINSTELLUNGEN","","controls",t)
			rect(mx,298.0,310.0,1.0,Color(1,1,1,0.22))
			# Compact inline audio & display quick-toggles for 1-click mid-run adjustment.
			_tracked_txt(mx,322.0,"SCHNELLZUGRIFF",11,Color("9fb2c0"),mono,2.2)
			tab_btn(mx,334.0,150.0,34.0,"SFX  %d%%"%roundi(g.loudness*100),"laut",g.loudness>0.01,"",t)
			tab_btn(mx+160.0,334.0,150.0,34.0,"Musik  %d%%"%roundi(g.music_volume*100),"music_vol",g.music_volume>0.01,"",t)
			tab_btn(mx,376.0,98.0,34.0,"Grafik "+("Hi" if g.high_detail else "Lo"),"detail",g.high_detail,"",t)
			if not g.coop.playing:
				tab_btn(mx+106.0,376.0,98.0,34.0,g.TOD_NAMES[g.time_of_day],"tod",false,"",t)
			tab_btn(mx+212.0,376.0,98.0,34.0,"FPS "+("An" if g.show_fps else "Aus"),"fps",g.show_fps,"",t)
			tab_btn(mx,418.0,150.0,32.0,"Musik-Ordner","music_dir",false,"",t)
			tab_btn(mx+160.0,418.0,150.0,32.0,"Neu laden","music_reload",false,"",t)
			if not g.coop.playing:
				tab_btn(mx,458.0,310.0,32.0,"Testmodus: "+("An" if g.sandbox_mode else "Aus"),"sandbox",g.sandbox_mode,"",t)
			rect(mx,510.0,310.0,1.0,Color(1,1,1,0.22))
			var exit_lbl="FÜR ALLE BEENDEN" if (g.coop.playing and g.coop.host) else ("PARTIE VERLASSEN" if g.coop.playing else "RUNDE ABRECHNEN")
			_menu_nav_item(mx,526.0,310.0,42.0,"quit",exit_lbl,"","retire",t)
			var pt="♪  "+(g.audio.current_track if g.audio.current_track!="" else "Keine MP3 geladen")
			txt(mx,604.0,pt,fit_size(pt,320.0,12,10,mono),t.accent2 if g.audio.current_track!="" else Color("7c8f9c"),mono)
			txt(mx,630.0,"Das Spiel läuft weiter — du bist verwundbar." if g.coop.playing else "Esc  Weiter   ·   F3  FPS   ·   F4  Testmodus",12,t.danger if g.coop.playing else Color("8ea0ae"),mono)
			draw_active_bonuses(g,t)
	draw_fps_badge(g,t)

func _summary_sec_btn(x,y,w,h,label,act,t):
	var b=Rect2(x,y,w,h)
	var focus=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("ssec:"+str(act),focus)
	rect(x,y,w,h,Color(0.042,0.068,0.096,0.84).lerp(Color(0.08,0.125,0.168,0.96),ht))
	draw_rect(b,Color(1,1,1,0.28).lerp(t.accent,ht),false,1.5 if focus else 1.2)
	if ht>0.02: rect(x,y,3.5,h,Color(t.accent.r,t.accent.g,t.accent.b,ht))
	txt(x+w*0.5,y+h*0.5+8.5,label,fit_size(label,w-24.0,24,16,heading),Color("eef2f5").lerp(t.accent,ht*0.65),heading,0.5)
	buttons.append([b,act])

func draw_summary(g,t):
	var s=g.run_summary
	if s.is_empty():
		s={"location":g.LOCATIONS[g.location],"difficulty":["Leicht","Normal","Schwer"][g.difficulty],"coop":g.coop.last_result,"cleared":g.cleared,"record":maxi(g.high,g.cleared),"new_record":g.cleared>g.high and g.cleared>0,"kills":g.kills,"head_kills":g.head_kills,"boss_kills":g.boss_kills,"damage":roundi(g.run_damage),"revives":g.run_revives,"assists":g.coop.assists if g.coop.last_result else 0,"marks_total":g.career.reward,"marks_rounds":2*g.cleared,"marks_kills":floori(g.kills/10.),"marks_tasks":g.career.extra,"balance_after":g.career.balance,"weapons":[],"unlocks":[],"team":[]}
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+46.0
	var rx_end=right_edge-46.0
	var span_w=rx_end-mx
	fill_screen(Color(0.006,0.011,0.018,0.91))
	# Top header matching Main Menu & Waffen-Editor visual language.
	_draw_sector_badge(mx+20.0,46.0,t)
	var mode_tag=("%s  /  %s  /  %s"%["KOOP-BERICHT" if s.coop else "EINSATZBERICHT",s.location,s.difficulty.to_upper()])
	_tracked_txt(mx+52.0,51.0,mode_tag,13,Color("c0d0dc"),mono,2.4)
	ink(mx-2.0,122.0,"SCHICHTENDE",68,Color("f4f1ea"),heading)
	rect(mx,132.0,164.0,3.5,t.accent if s.new_record else t.danger)
	if s.new_record:
		var tw_title=heading.get_string_size("SCHICHTENDE",HORIZONTAL_ALIGNMENT_LEFT,-1,68).x
		var bx=minf(mx+tw_title+22.0,rx_end-500.0)
		draw_colored_polygon(PackedVector2Array([Vector2(bx,82),Vector2(bx+152,82),Vector2(bx+142,112),Vector2(bx,112)]),t.accent)
		txt(bx+72.0,103.0,"NEUER REKORD",15,DARK,heading,0.5)
	if s.coop and g.coop.note!="":
		txt(mx+182.0,141.0,g.coop.note,fit_size(g.coop.note,520.0,13,10,mono),t.accent2,mono)
	# Top-right balance & record telemetry.
	_tracked_txt(rx_end,48.0,"TEST-ACCOUNT" if g.test_account else "GUTHABEN",12,t.accent if g.test_account else Color("a4b6c4"),mono,2.2,1.0)
	ink(rx_end,86.0,"∞ MARKEN" if g.career.infinite_marks else "%d MARKEN"%g.career.balance,38,t.accent,heading,1.0)
	txt(rx_end,112.0,"REKORD RUNDE %02d   ·   +%d MARKEN VERDIENT"%[s.record,s.marks_total],12,Color("9fb2c0"),mono,1)
	# Clean open 5-column KPI bar (floating typography separated by crisp 1px hairlines).
	var kpi_y=156.0
	var kpi_h=88.0
	rect(mx,kpi_y,span_w,1.2,Color(1,1,1,0.30))
	rect(mx,kpi_y+kpi_h,span_w,1.2,Color(1,1,1,0.22))
	var boss_lbl="%d Boss" if s.boss_kills==1 else "%d Bosse"
	var kpis=[
		["RUNDEN",str(s.cleared),"Neuer Rekord!" if s.new_record else "Rekord %d"%s.record,t.accent2],
		["ABSCHÜSSE",format_num(s.kills),"%d Kopf · "%s.head_kills+(boss_lbl%s.boss_kills),Color("f4f1ea")],
		["SCHADEN",format_num(s.damage),("%d Vorlagen"%s.assists if s.coop else "Verursacht"),Color("f4f1ea")],
		["WIEDERBELEBUNGEN",str(s.revives),"Team-Rettungen" if s.coop else "Selbstrettungen",t.accent2 if s.revives>0 else Color("8fa2b0")],
		["MARKEN","+%d"%s.marks_total,"%d R · %d K · %d A"%[s.marks_rounds,s.marks_kills,s.marks_tasks],t.accent],
	]
	var kw=span_w/float(kpis.size())
	for i in kpis.size():
		var kx=mx+i*kw
		var k=kpis[i]
		if i>0: rect(kx,kpi_y+14.0,1.0,kpi_h-28.0,Color(1,1,1,0.22))
		_tracked_txt(kx+18.0,kpi_y+24.0,k[0],11,Color("9fb2c0"),mono,2.0)
		ink(kx+18.0,kpi_y+60.0,k[1],fit_size(k[1],kw-32.0,36,22,heading),k[3],heading)
		txt(kx+18.0,kpi_y+78.0,k[2],fit_size(k[2],kw-30.0,12,10,font),Color("8ea0ae"),font)
	# Two clean open detail columns below KPI bar.
	var col_gap=44.0
	var lw=(span_w-col_gap)*0.5
	var lx=mx
	var rx=mx+lw+col_gap
	var body_y=266.0
	var body_h=316.0
	rect(mx+lw+col_gap*0.5,body_y,1.0,body_h,Color(1,1,1,0.20))
	# Left Column: Team Breakdown (in Co-op) + Weapon XP Progress.
	var cur_y=body_y+16.0
	var max_weapons=4
	if s.coop and not s.team.is_empty():
		_tracked_txt(lx,cur_y,"TEAM-ABRECHNUNG",13,t.accent,mono,2.2)
		txt(lx+lw*0.58,cur_y,"KILLS",11,Color("8ea0ae"),mono,1)
		txt(lx+lw*0.80,cur_y,"SCHADEN",11,Color("8ea0ae"),mono,1)
		txt(lx+lw,cur_y,"RETT.",11,Color("8ea0ae"),mono,1)
		rect(lx,cur_y+8.0,lw,1.0,Color(1,1,1,0.20))
		cur_y+=16.0
		for row_i in mini(4,s.team.size()):
			var m=s.team[row_i]
			rect(lx,cur_y,lw,26.0,Color(1,1,1,0.08 if m.me else (0.03 if row_i%2==0 else 0.015)))
			rect(lx,cur_y,3.5,26.0,Color(g.coop.Avatar.COLORS[clampi(int(m.slot),0,3)]))
			var nlabel=m.nick+(" (Du)" if m.me else "")
			txt(lx+12.0,cur_y+18.0,nlabel,fit_size(nlabel,lw*0.46,14,11,font),Color("f4f1ea"),font)
			txt(lx+lw*0.58,cur_y+18.0,str(m.kills),14,Color("f4f1ea"),mono,1)
			txt(lx+lw*0.80,cur_y+18.0,format_num(m.damage),14,Color("f4f1ea"),mono,1)
			txt(lx+lw-6.0,cur_y+18.0,str(m.revives),14,t.accent2 if m.revives>0 else Color("8ea0ae"),mono,1)
			cur_y+=29.0
		cur_y+=14.0
		max_weapons=2
	_tracked_txt(lx,cur_y,"WAFFENFORTSCHRITT",13,Color("d4dfe8"),mono,2.2)
	txt(lx+lw,cur_y,"GESPEICHERT IM PROFIL",11,Color("7f92a0"),mono,1)
	rect(lx,cur_y+8.0,lw,1.0,Color(1,1,1,0.20))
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
		rect(lx,cur_y,lw,rh,Color(1,1,1,0.045 if wi%2==0 else 0.02))
		rect(lx,cur_y,3.5,rh,t.accent if leveled else t.accent2)
		txt(lx+14.0,cur_y+18.0,w.name,fit_size(w.name,lw*0.44,16,12,font),Color("f4f1ea"),font)
		var lvl_txt=("LVL %d → %d"%[w.old_level,w.new_level]) if leveled else ("LVL %d / %d"%[w.new_level,Arsenal.MAX_LEVEL])
		txt(lx+lw-96.0,cur_y+18.0,lvl_txt,13,t.accent if leveled else t.accent2,mono,1)
		var xp_txt="+%d XP"%w.gained if w.gained>0 else "0 XP"
		txt(lx+lw-10.0,cur_y+18.0,xp_txt,13,t.accent if w.gained>0 else Color("8ea0ae"),mono,1)
		var ratio=1.0 if w.maxed else clampf(float(w.cur)/maxf(1.0,float(w.need)),0.0,1.0)
		rect(lx+14.0,cur_y+26.0,lw-26.0,4.5,Color(1,1,1,0.14))
		rect(lx+14.0,cur_y+26.0,(lw-26.0)*ratio,4.5,t.accent if (w.maxed or leveled) else Color("7ce8c8"))
		var bar_lbl="MAXIMALLEVEL ERREICHT" if w.maxed else ("%d / %d XP bis Level %d"%[w.cur,w.need,w.new_level+1])
		txt(lx+14.0,cur_y+rh-6.0,bar_lbl,11,Color("8ea0ae"),mono)
		cur_y+=rh+8.0
	if wlist.size()>max_weapons:
		txt(lx,body_y+body_h-4.0,"+%d weitere Waffen mit XP-Zuwachs"%[wlist.size()-max_weapons],11,Color("8ea0ae"),mono)
	# Right Column: New Unlocks & Milestones.
	_tracked_txt(rx,body_y+16.0,"FREISCHALTUNGEN & AUFTRÄGE",13,t.accent if not s.unlocks.is_empty() else Color("d4dfe8"),mono,2.2)
	txt(rx+lw,body_y+16.0,"%d NEU"%s.unlocks.size(),12,t.accent if not s.unlocks.is_empty() else Color("7f92a0"),mono,1)
	rect(rx,body_y+24.0,lw,1.0,Color(1,1,1,0.20))
	if s.unlocks.is_empty():
		txt(rx,body_y+56.0,"Keine neuen Freischaltungen in dieser Partie.",15,Color("8ea0ae"),font)
		_tracked_txt(rx,body_y+98.0,"NÄCHSTE MEILENSTEINE",12,t.accent2,mono,2.0)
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
			rect(rx,ny-12.0,3.0,24.0,Color(1,1,1,0.26))
			txt(rx+14.0,ny+4.0,next_lines[ni],fit_size(next_lines[ni],lw-20.0,14,11,font),Color("dde6ec"),font)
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
			rect(rx,uy,lw,38.0,Color(1,1,1,0.045 if ui%2==0 else 0.02))
			rect(rx,uy,3.5,38.0,ucol)
			rect(rx+12.0,uy+9.0,90.0,20.0,Color(ucol.r,ucol.g,ucol.b,0.16))
			txt(rx+57.0,uy+23.0,tag,10,ucol,mono,0.5)
			txt(rx+114.0,uy+17.0,u.title,fit_size(u.title,lw-124.0,14,11,font),Color("f4f1ea"),font)
			txt(rx+114.0,uy+33.0,u.detail,fit_size(u.detail,lw-124.0,11,9,mono),Color("8ea0ae"),mono)
			uy+=43.0
		if s.unlocks.size()>max_u:
			txt(rx,body_y+body_h-4.0,"+%d weitere Freischaltungen im Profil gespeichert"%[s.unlocks.size()-max_u],11,t.accent2,mono)
	# Bottom Action Bar (strict 3-button order preserved for phase6 keyboard flow: restart/party, menu, career!).
	rect(mx,598.0,span_w,1.0,Color(1,1,1,0.22))
	var act_y=616.0
	var btn_h=46.0
	var primary_w=318.0
	var sec_w=minf(280.0,(span_w-primary_w-48.0)*0.5)
	_menu_primary_cta(mx,act_y,primary_w,btn_h,"NEUE LOBBY" if s.coop else "NEUE PARTIE","net/party" if s.coop else "restart",t)
	_summary_sec_btn(mx+primary_w+24.0,act_y,sec_w,btn_h,"HAUPTMENÜ","menu",t)
	_summary_sec_btn(rx_end-sec_w,act_y,sec_w,btn_h,"KARRIERE  ·  "+("∞ M" if g.career.infinite_marks else "%d M"%g.career.balance),"career",t)
	txt(mx,692.0,"↑ ↓ / Tab  Wählen   ·   Enter  Bestätigen   ·   Esc  Hauptmenü",12,Color("7f92a0"),mono)

func augment_lines(message):
	if font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=332.: return [message]
	var split=message.find(" ")
	for i in message.length():
		if message[i]==" " and absf(i-message.length()*.5)<absf(split-message.length()*.5): split=i
	if split<0: return [message]
	return [message.left(split),message.substr(split+1)]

const AUG_PAGE_SIZE=9
var augment_page=0

func draw_active_bonuses(g,t):
	var list=[]
	for id in 24:
		for tier in 4:
			var copies=g.levels[id] if tier==0 else g.augments.counts[id*3+tier-1]
			if copies: list.append([id,tier,copies])
	var rows=list.size()
	var pages=maxi(1,ceili(rows/float(AUG_PAGE_SIZE)))
	augment_page=posmod(augment_page,pages)
	var active_buffs=[]
	for id in g.buffs.size():
		if g.buffs[id]: active_buffs.append([id,g.buffs[id]])
	if rows==0 and g.wave<5 and active_buffs.is_empty(): return
	var right_edge=1280.0+ui_offset.x
	var bx=maxf(440.0,right_edge-640.0)
	var bw=right_edge-46.0-bx
	var buff_rows=maxi(1,ceili(active_buffs.size()/2.0))
	var aug_y=214.0+buff_rows*24.0
	var panel_h=minf(510.0,(aug_y-146.0)+74.0+clampi(rows,1,AUG_PAGE_SIZE)*34.0)
	rect(bx-22.0,146.0,bw+40.0,panel_h,Color(0.008,0.014,0.022,0.74))
	rect(bx-22.0,146.0,bw+40.0,1.0,Color(1,1,1,0.18))
	rect(bx-22.0,146.0+panel_h,bw+40.0,1.0,Color(1,1,1,0.14))
	rect(bx-22.0,146.0,2.5,panel_h,Color(t.accent.r,t.accent.g,t.accent.b,0.55))
	_tracked_txt(bx,172.0,"ZOMBIE-BONI  /  BIS SCHICHTENDE",13,t.danger,mono,2.2)
	rect(bx,182.0,bw,1.0,Color(t.danger.r,t.danger.g,t.danger.b,0.45))
	if active_buffs.is_empty():
		txt(bx,208.0,"Der erste Zombie-Bonus startet ab Runde 5.",14,Color("a4b6c4"),font)
	else:
		for bi in active_buffs.size():
			var id=active_buffs[bi][0]
			var label=R.THREATS[id][0]+"  "+R.buff_label(id,active_buffs[bi][1])
			txt(bx+(bi%2)*(bw*0.5),208.0+floori(bi/2.)*24.0,label,14,Color("edf2f6"),font)
	_tracked_txt(bx,aug_y,"AKTIVE AUGMENTS",13,t.accent,mono,2.2)
	if pages>1:
		txt(bx+bw,aug_y,"Mausrad  ·  Bild ↑ ↓  ·  LB/RB     %d / %d"%[augment_page+1,pages],12,t.accent2,mono,1)
	rect(bx,aug_y+10.0,bw,1.0,Color(1,1,1,0.20))
	var y=aug_y+34.0
	if rows==0:
		txt(bx,y,"Noch keine Augments gewählt.",14,Color("8ea0ae"),font)
		y+=24.0
	else:
		for entry in list.slice(augment_page*AUG_PAGE_SIZE,(augment_page+1)*AUG_PAGE_SIZE):
			var id=entry[0]
			var tier=entry[1]
			var data=R.card(id,g.element,tier)
			var col=Color(Aug.COLORS[tier])
			var title=data[0]+(" ×%d"%entry[2] if entry[2]>1 else "")
			rect(bx,y-12,3,28,col)
			txt(bx+12,y,title,15,col,font)
			var label=Aug.NAMES[tier] if tier==0 else R.card(id,g.element)[0]+"  ·  "+Aug.NAMES[tier]
			txt(bx+bw,y,label,12,col,mono,1)
			txt(bx+12,y+15,data[1],fit_size(data[1],bw-18,13,10,font),Color("edf2f6"),font)
			y+=34
	txt(bx,y+10.0,"Abschüsse heilen zusammen höchstens %d LP pro Sekunde."%Aug.KILL_HEAL_LIMIT,12,Color("8ea0ae"),font)
