extends Control
const Party=preload("res://coop_ui.gd")
const PingUI=preload("res://ping_ui.gd")
const EditorUI=preload("res://hud_editor.gd")
const ScreensUI=preload("res://hud_screens.gd")
const R=preload("res://rules.gd")
const Aug=preload("res://augments.gd")
const Arsenal=preload("res://arsenal.gd")
const Dispenser=preload("res://dispenser.gd")
const LIGHT=Color("f3eddc")
const MUTED=Color("a7bbc1")
const DARK=Color("0b191f")
const INK=Color("090e17")
const AUG_PAGE_SIZE=9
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
var augment_page=0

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
	if FileAccess.file_exists(path):
		var bytes=FileAccess.get_file_as_bytes(path)
		if not bytes.is_empty():
			var ff=FontFile.new()
			ff.data=bytes
			ff.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
			ff.fallbacks=[fallback]
			return ff
	if ResourceLoader.exists(path):
		var res=load(path)
		if res is FontFile:
			var ff:FontFile=res.duplicate()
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

func closed_poly(poly):
	var out=poly.duplicate()
	out.append(poly[0])
	return out

func diamond(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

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
		if eff_step==1 and act in ["location","difficulty","element","window_size","render_scale"] and p.x<item[0].position.x+item[0].size.x*0.34:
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
			elif act=="buy_reroll":
				if g.career.buy_reroll():
					g.save()
					g.audio.play_sfx("buy",1.18)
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
			elif act in ["window_size","render_scale"]:
				g.display_options.cycle(g.get_window(),act,eff_step)
				g.save()
			elif act=="detail": g.set_graphics_detail(not g.high_detail); g.save()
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
		if g.state=="assets" and g.yard:
			if act=="aw_resume":
				g.yard.show_pause_bar=false
				Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if not g.testing else Input.MOUSE_MODE_VISIBLE
			elif act=="aw_menu":
				g.close_asset_world()
			elif act=="aw_tod":
				g.yard.cycle_tod(1)
			elif act=="aw_fly":
				g.yard.fly_mode=not g.yard.fly_mode
				g.yard.velocity_y=0.0
			elif act=="aw_grid":
				g.yard.toggle_grid()
			elif act=="aw_anim":
				g.yard.anim_paused=not g.yard.anim_paused
			elif act.begins_with("aw_zone/"):
				var zi=int(act.trim_prefix("aw_zone/"))
				g.yard.teleport_zone(zi)
				g.yard.sync_camera(g.body,g.cam)
				g.yard.show_pause_bar=false
				Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if not g.testing else Input.MOUSE_MODE_VISIBLE
			buttons=[]
			queue_redraw()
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
				g.editor_att_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.05)
			elif act=="ed_grp_cycle":
				var gstep=-1 if p.x<item[0].position.x+item[0].size.x*0.38 else 1
				g.editor_group=posmod(g.editor_group+gstep,7)
				g.editor_weapon=Arsenal.group_ids(g.editor_group)[0]
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.editor_att_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.0)
			elif act=="ed_wpn_cycle":
				var wstep=-1 if p.x<item[0].position.x+item[0].size.x*0.38 else 1
				g.editor_weapon=posmod(g.editor_weapon+wstep,R.NAMES.size())
				g.editor_group=R.gun(g.editor_weapon).group
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.editor_att_hover=-1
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
				g.editor_element2=-1
				g.editor_camo_hover=-1
				g.rebuild_editor_preview()
			elif act.begins_with("ed_camo_pick/"):
				var cidx=int(act.trim_prefix("ed_camo_pick/"))
				if g.select_weapon_camo(g.editor_weapon,cidx):
					g.editor_element=-1
					g.editor_element2=-1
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
			elif act=="ed_pap_dark":
				g.toggle_pap_dark()
				g.audio.play_sfx("buy",1.08)
			elif act=="ed_galaxy" or act=="ed_cracks":
				g.select_finish(act=="ed_cracks")
			elif act=="ed_element":
				g.editor_element=(g.editor_element+1)%R.ELEMENTS.size()
				if g.editor_element2==g.editor_element:
					g.editor_element2=(g.editor_element2+1)%R.ELEMENTS.size()
				g.rebuild_editor_preview()
			elif act=="ed_element2":
				if g.editor_element<0:
					g.editor_element=0
					g.editor_element2=1
				elif g.editor_element2<0:
					g.editor_element2=(g.editor_element+1)%R.ELEMENTS.size()
				else:
					var nxt=(g.editor_element2+1)%R.ELEMENTS.size()
					g.editor_element2=-1 if nxt==g.editor_element else nxt
				g.rebuild_editor_preview()
				g.audio.play_sfx("buy",1.06)
			elif act=="ed_plain":
				g.editor_element=-1
				g.editor_element2=-1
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
				g.editor_att_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.0)
			elif act.begins_with("ed_wpn/"):
				g.editor_weapon=int(act.trim_prefix("ed_wpn/"))
				if g.editor_slot in Arsenal.SLOTS and not Arsenal.slot_available(g.editor_weapon,g.editor_slot): g.editor_slot="optic"
				g.editor_hover=-1
				g.editor_att_hover=-1
				g.rebuild_editor_preview()
				g.audio.play_sfx("draw",1.05)
			elif act.begins_with("ed_slot/"):
				g.editor_slot=act.trim_prefix("ed_slot/")
				g.editor_hover=-1
				var need_rebuild=false
				if g.editor_camo_hover!=-1: g.editor_camo_hover=-1; need_rebuild=true
				if g.editor_att_hover!=-1: g.editor_att_hover=-1; need_rebuild=true
				if need_rebuild: g.rebuild_editor_preview()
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
			"asset_world": g.open_asset_world()
			"menu": g.menu()
			"help": g.change("help")
			"resume": g.change(g.previous)
			"restart": g.start()
			"quit": g.get_tree().quit()
			"difficulty": g.difficulty=posmod(g.difficulty+eff_step,3); g.save()
			"element": g.element=posmod(g.element+eff_step,5); g.save(); g.stage.sync(g,0.)
			"starter": g.starter=posmod(g.starter+eff_step,g.unlocked()); g.save(); g.stage.sync(g,0.)
			"detail": g.set_graphics_detail(not g.high_detail); g.save()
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
			"draft_reroll": g.reroll_draft()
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
	_tracked_txt(128.0,42.0,"NACHTSCHICHT  /  KONFIGURATION",11,Color("9fb2c0"),mono,1.6)
	ink(126.0,78.0,"EINSTELLUNGEN",42,Color("f4f1ea"),heading)
	rect(128.0,85.0,118.0,2.8,t.accent)
	var win=g.get_window()
	var size=win.size
	var mode="Fenster" if win.mode==Window.MODE_WINDOWED else ("Maximiert" if win.mode==Window.MODE_MAXIMIZED else "Vollbild")
	tab_btn(392,14,148,34,"Grafik  "+("Hoch" if g.high_detail else "Niedrig"),"detail",false,"",t)
	tab_btn(546,14,218,34,"‹  %s  %d × %d  ›"%[mode,size.x,size.y],"window_size",false,"",t)
	tab_btn(770,14,326,34,"‹  "+g.display_options.scale_label(size)+"  ›","render_scale",false,"",t)
	tab_btn(392,54,154,34,"Tag: "+g.TOD_NAMES[g.time_of_day],"tod",false,"",t)
	tab_btn(552,54,88,34,"FPS: "+("An" if g.show_fps else "Aus"),"fps",g.show_fps,"",t)
	tab_btn(646,54,96,34,"Test: "+("An" if g.sandbox_mode else "Aus"),"sandbox",g.sandbox_mode,"",t)
	tab_btn(748,54,126,34,"Test-Acc: "+("An" if g.test_account else "Aus"),"toggle_test_account",g.test_account,"",t)
	tab_btn(880,54,102,34,"SFX %d%%"%roundi(g.loudness*100),"laut",g.loudness>0.01,"",t)
	tab_btn(988,54,108,34,"Musik %d%%"%roundi(g.music_volume*100),"music_vol",g.music_volume>0.01,"",t)
	tab_btn(1102,54,98,34,"Hilfe","help",false,"",t)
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
	# Appended last so menu pad indices 0..10 remain unchanged for existing navigation tests.
	var aw_w=160.0
	var aw_x=acc_x-aw_w-14.0
	_menu_selector_col(aw_x,24.0,aw_w,62.0,"INSPEKTION","Asset-Welt","asset_world",t)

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

func _summary_sec_btn(x,y,w,h,label,act,t):
	var b=Rect2(x,y,w,h)
	var focus=b.has_point(mouse_pos()) if game.pad_index<0 else buttons.size()==game.pad_index
	var ht=hover_t("ssec:"+str(act),focus)
	rect(x,y,w,h,Color(0.042,0.068,0.096,0.84).lerp(Color(0.08,0.125,0.168,0.96),ht))
	draw_rect(b,Color(1,1,1,0.28).lerp(t.accent,ht),false,1.5 if focus else 1.2)
	if ht>0.02: rect(x,y,3.5,h,Color(t.accent.r,t.accent.g,t.accent.b,ht))
	txt(x+w*0.5,y+h*0.5+8.5,label,fit_size(label,w-24.0,24,16,heading),Color("eef2f5").lerp(t.accent,ht*0.65),heading,0.5)
	buttons.append([b,act])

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
	var underground=g.town and yard.bunker.active and yard.bunker.contains(g.body.position)
	var extent=yard.OUTLINE.grow(2) if g.fortress else Rect2()
	if not g.fortress:
		extent=plan.courts.bounds[0]
		for bounds in plan.courts.bounds: extent=extent.merge(bounds)
		if underground:
			extent=yard.bunker.EXTENT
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
	if underground:
		level_name="TEST-06 TITAN    /    "+("HOCHSPANNUNG" if yard.bunker.high_voltage else "UNTERGESCHOSS")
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
	if underground:
		yard.bunker.draw_plan(self)
	elif g.town or g.fortress:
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
	if underground:
		var x=div_x+24.
		var current=yard.bunker.area_name(g.body.position)
		_tracked_txt(x,58.,"BUNKER   /   UG 01",12,Color("a4b6c4"),mono,2.2)
		for i in yard.bunker.ZONES.size():
			var zone=yard.bunker.ZONES[i]
			var y=84.+i*44.
			rect(x,y,6.,32.,Color(zone[2]))
			txt(x+18.,y+22.,zone[1],18,t.accent if zone[1]==current else LIGHT,heading)
		var b_y=364.
		rect(x,b_y-10.,rx_end-x,1.0,Color(1,1,1,0.2))
		var hv_col=Color("69ffb3") if yard.bunker.high_voltage else Color("ffcb52")
		_tracked_txt(x,b_y+10.,"BUNKER-SYSTEME",12,t.accent2,mono,2.0)
		txt(x,b_y+36.,"Sicherungen:  %d / 3 gefunden  ·  %d / 3 eingesetzt"%[yard.bunker.fuses_found_count(),yard.bunker.fuses_installed],14,LIGHT,font)
		txt(x,b_y+58.,"Hochspannung:  "+("AKTIV" if yard.bunker.high_voltage else "INAKTIV"),14,hv_col,mono)
		var leg_rows=[
			[Color("ffcb52"),"G","Generator (Zone 03) · 3 Sicherungen"],
			[Color("32e9ff"),"O","Overclock-Schmiede (Zone 02) · XI–XX"],
			[Color("48b8ff"),"R","Rüstungsstation (Zone 06) · I–III"],
			[Color("ff9f56"),"W","Waffen-Werkbank (Zone 06) · Seltenheit"],
			[Color("ff5e46"),"S","Startpult (Zone 04) · Vorschau"]
		]
		for li in leg_rows.size():
			var ly=b_y+90.+li*27.
			draw_circle(Vector2(x+9.,ly-5.),7.5,leg_rows[li][0])
			txt(x+9.,ly-1.,leg_rows[li][1],10,INK,mono,.5)
			txt(x+26.,ly,leg_rows[li][2],13,t.muted,font)
		txt(x,612.,"Ausgang über die Ostschleuse · Notausgänge gesperrt",14,t.muted,font)
		_draw_editor_keycap(rx_end,688.,g.controls.label("map").to_upper(),"Schließen","",true,t)
		return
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
	var place=(g.yard.place(g.body.position) if g.fortress else g.yard.sector_title(g.body.position,g.last_room) if g.town else g.yard.NAMES[g.last_room] if g.winter else "Hafen").to_upper()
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

func perk_badge(p,id,tier=1):
	var col=Color(Dispenser.GLOW[id])
	var light=col.lerp(Color.WHITE,.35)
	draw_circle(p,15.,INK,true,-1.,true)
	draw_circle(p,12.,Color(Dispenser.ENAMEL[id]).darkened(.68),true,-1.,true)
	draw_arc(p,12.5,0,TAU,36,col,1.8,true)
	if tier>=2:
		draw_arc(p,14.8,0,TAU,36,Color("ffdf68") if tier>=3 else light,1.4,true)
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
	if tier>=2:
		var tag="III" if tier>=3 else "II"
		var pill=Rect2(p.x+2.,p.y+3.,15.,10.)
		draw_rect(pill,INK)
		txt(pill.position.x+7.5,pill.position.y+8.5,tag,8,Color("ffdf68") if tier>=3 else light,mono,.5)

func status_plate(g,t):
	var left_edge=-ui_offset.x
	var mx=left_edge+24.0
	var py=616.0
	var pw=244.0
	var ph=82.0
	var has_armor=g.armor_tier>0
	var lift=24.0 if has_armor else 0.0
	for i in g.perks.size():
		var pid=g.perks[i]
		perk_badge(Vector2(mx+15.0+i*33.0,py-20.0-lift),pid,g.perk_tier(pid))
	if g.info_time>0: ink(mx+2.0,py-46.0-lift,g.feedback,14,Color("f4f1ea"),mono)
	if has_armor:
		var ay=py-22.0
		var max_a=float(R.ARMOR_MAX[clampi(g.armor_tier,0,3)])
		var ar=clampf(g.armor/maxf(1.0,max_a),0.0,1.0)
		var acol=Color("48b8ff")
		rect(mx,ay,pw,19.0,Color(0.012,0.020,0.030,0.84))
		rect(mx,ay,3.5,19.0,acol)
		rect(mx+10.0,ay+12.0,pw-18.0,4.0,Color(1,1,1,0.14))
		if ar>0.0: rect(mx+10.0,ay+12.0,(pw-18.0)*ar,4.0,acol)
		var arom=["","I","II","III"][clampi(g.armor_tier,0,3)]
		txt(mx+10.0,ay+10.0,"PANZERUNG %s"%arom,9,acol,mono)
		txt(mx+pw-8.0,ay+10.0,"%d / %d"%[roundi(g.armor),roundi(max_a)],9,LIGHT,mono,1.0)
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
		var fill=1.0-timers[i]/maxf(0.01,delays[i])
		if i==1 and g.max_pulse_charges()>1:
			fill=1.0 if g.pulse_charges>=2 else (1.0-timers[i]/maxf(0.01,delays[i]))
		ability_bar(ax,py+65.0,63.0,fill,i,col,ability_flash[i],t)
		if i==1 and g.max_pulse_charges()>1:
			for ci in 2:
				draw_circle(Vector2(ax+53.0+ci*7.0,py+57.0),2.4,col if ci<g.pulse_charges else Color(1,1,1,0.22))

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
		var el2=int(w.get("infusion2",-1))
		var has_dual=el2>=0 and el2!=w.infusion
		ink(px+14.0,py+27.0,w.name.to_upper(),fit_size(w.name.to_upper(),152.0,20,11,heading),Color("f4f1ea"),heading)
		txt(rx-14.0,py+25.0,("OC %02d/20"%w.level) if has_dual else ("%02d/20"%w.level),13,tint,mono,1)
		txt(px+14.0,py+44.0,R.NAMES[w.id],fit_size(R.NAMES[w.id],76.0,11,9,mono),Color("8ea0ae"),mono)
		if has_dual:
			var el_txt=R.ELEMENTS[w.infusion].to_upper()+" + "+R.ELEMENTS[el2].to_upper()
			txt(px+14.0,py+58.0,el_txt,fit_size(el_txt,124.0,10,8,mono),tint,mono)
			rect(rx-3.5,py+ph*0.5,3.5,ph*0.5,Color(R.TINT[el2]))
		else:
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
	if g.max_weapon_slots()>=3 or g.weapons.size()>=3:
		for si in g.max_weapon_slots():
			var sx=px+pw-14.0-(g.max_weapon_slots()-1-si)*14.0
			var filled_s=si<g.weapons.size()
			txt(sx,py-26.0,str(si+1),10,t.accent if si==g.slot else (LIGHT if filled_s else Color("60707c")),mono,1.0)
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
	var extra=" · +%d %% KOPF"%Aug.WEAPON_HEAD_BONUS[index] if Aug.WEAPON_HEAD_BONUS[index]>0 else ""
	var label=Aug.NAMES[index].to_upper()+"   +%d %% SCHADEN%s"%[Aug.WEAPON_DAMAGE[index],extra]
	if extra!="": w=maxf(w,260.0)
	rect(x-w*0.5,y-14.0,w,22.0,Color(0.012,0.020,0.030,0.84))
	rect(x-w*0.5,y-14.0,w,1.0,Color(1,1,1,0.18))
	rect(x-w*0.5,y-14.0,3.5,22.0,col)
	txt(x,y+1.0,label,fit_size(label,w-14.0,11,9,mono),col,mono,0.5)

# Only one destination occupies the compass. The radio has a limited
# interaction window, so it takes precedence over an unused switch.
func objective_station(g):
	if g.exfil.active: return null
	if g.exfil.available and g.exfil.station!=null: return g.exfil.station
	return null if g.yard.power else g.yard.power_station

func objective_compass(g):
	var station=objective_station(g)
	if station==null or g.interact==station: return
	var radio=station.kind=="exfil"
	var color=Color("58e6b8") if radio else Color("ffbf4a")
	var label="EVAKUIERUNGSFUNK" if radio else "STROMSCHALTER"
	var offset=g.body.to_local(station.p)
	var direction=Vector2(offset.x,offset.z).normalized()
	var x=278.-ui_offset.x
	var center=Vector2(x+23.,51.)
	rect(x,28.,164.,46.,Color(.012,.020,.030,.84))
	draw_arc(center,15.,0.,TAU,32,Color(color,.48),1.6,true)
	if direction.length_squared()>.5:
		var side=direction.orthogonal()
		var base=center-direction*7.
		draw_colored_polygon(PackedVector2Array([center+direction*11.,base+side*7.,center-direction*3.,base-side*7.]),color)
	else:
		draw_circle(center,4.,color)
	txt(x+46.,47.,label,fit_size(label,112.,12,10,mono),color,mono)
	var floor_hint="  höher" if offset.y>2. else ("  tiefer" if offset.y< -2. else "")
	txt(x+46.,65.,"%d m%s"%[roundi(offset.length()),floor_hint],14,LIGHT,mono)

func gameplay(g):
	var t=theme(g)
	if g.controls.held("map") or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK) or g.test_map:
		fill_screen(Color("020809bb"))
		draw_map(g)
		return
	if g.hurt_flash>0:
		for i in 14:
			draw_rect(Rect2(-ui_offset.x+i*5,-ui_offset.y+i*5,vp_size.x-10*i,vp_size.y-10*i),Color(0.82,0.08,0.02,(14-i)*0.041*(g.hurt_time-2.8)),false,5)
	if g.powerups.nuke_flash>0.01:
		fill_screen(Color(1.0,0.92,0.72,clampf(g.powerups.nuke_flash*0.58,0.0,0.58)))
	var w=g.gun()
	counters(g,w)
	objective_compass(g)
	PingUI.draw(self,g)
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
		var bh=98.0 if g.hunt_wave else 82.0
		rect(380.0,148.0,520.0,bh,Color(0.010,0.016,0.024,0.80))
		rect(380.0,148.0,520.0,2.2,t.accent if g.hunt_wave else t.danger)
		rect(380.0,148.0+bh-1.0,520.0,1.0,Color(1,1,1,0.18))
		ink(640.0,186.0,g.banner.to_upper(),34,t.accent,heading,0.5)
		_tracked_txt(640.0,214.0,"ZOMBIES  ·  "+R.buff_label(added).to_upper()+" BIS SCHICHTENDE",13,t.danger.lightened(0.18),mono,1.6,0.5)
		if g.hunt_wave:
			_tracked_txt(640.0,236.0,"ABSCHLUSS: VOLLE MUNITION  +  AUGMENT-RARITÄTSBONUS",11,Color("54e88a"),mono,1.4,0.5)
	if g.powerups.toast_time>0.0:
		var pa=clampf(g.powerups.toast_time/0.55,0.0,1.0)
		var pc=g.powerups.toast_col
		var py=132.0 if g.title_time<=0.0 else 254.0
		rect(440.0,py,400.0,52.0,Color(0.010,0.016,0.024,0.86*pa))
		rect(440.0,py,400.0,2.2,Color(pc.r,pc.g,pc.b,pa))
		rect(440.0,py+51.0,400.0,1.0,Color(1,1,1,0.16*pa))
		ink(640.0,py+26.0,g.powerups.toast_text,24,Color(pc.r,pc.g,pc.b,pa),heading,0.5)
		txt(640.0,py+44.0,g.powerups.toast_sub,12,Color(0.92,0.95,0.97,pa),font,0.5)
	# Active Power-Up timer pills centered cleanly along the bottom edge.
	var active_pus=[]
	if g.powerups.double_time>0.0:
		active_pus.append(["2× PUNKTE",g.powerups.double_time,Color("ffd24c")])
	if g.powerups.insta_time>0.0:
		active_pus.append(["SOFORT-KILL",g.powerups.insta_time,Color("ff5a4a")])
	if not active_pus.is_empty():
		var pill_w=156.0
		var pill_gap=12.0
		var total_w=active_pus.size()*pill_w+(active_pus.size()-1)*pill_gap
		var px0=640.0-total_w*0.5
		for pi in active_pus.size():
			var item=active_pus[pi]
			var left_s=float(item[1])
			var pcol:Color=item[2]
			var blink=1.0 if left_s>4.0 else (0.45+0.55*absf(sin(g.visual_time*10.0)))
			var bx=px0+pi*(pill_w+pill_gap)
			rect(bx,656.0,pill_w,34.0,Color(0.012,0.020,0.030,0.88*blink))
			rect(bx,656.0,3.5,34.0,Color(pcol.r,pcol.g,pcol.b,blink))
			draw_rect(Rect2(bx,656.0,pill_w,34.0),Color(pcol.r,pcol.g,pcol.b,0.52*blink),false,1.2)
			txt(bx+12.0,678.0,item[0],13,Color(pcol.r,pcol.g,pcol.b,blink),mono)
			ink(bx+pill_w-10.0,679.0,"%ds"%ceili(left_s),18,Color(1.0,1.0,1.0,blink),heading,1.0)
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
	var reading=g.inspect_station>.55 and g.interact!=null and g.interact.kind in ["bench","overclock"] and not g.zoom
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
			var hm_col=Color("ff5a4a") if g.hit_kill else (t.accent if g.hit_head else Color.WHITE)
			var hm_out=19.0 if g.hit_kill else 17.0
			draw_line(center+dir*8,center+dir*hm_out,hm_col,3.4 if g.hit_kill else 3.0)
	if g.exfil.active:
		var has_boss_bar=g.enemies.any(func(z): return z.boss and z.rising<=0)
		var ey=96.0 if has_boss_bar else 20.0
		var ew=430.0 if g.exfil.nuke_mode else 380.0
		var ex=640.0-ew*0.5
		var rem=g.enemies.size()+(g.coop.remaining if (g.coop.playing and not g.coop.host) else g.spawn_list.size())
		var urgent=g.exfil.timer<15.0
		var ecol=(Color("ffb43a") if fmod(g.visual_time,0.6)<0.3 else Color("ff5636")) if (g.exfil.nuke_mode and urgent) else (Color("ff5636") if g.exfil.nuke_mode else (t.danger if urgent else Color("58e6b8")))
		rect(ex,ey,ew,44.0,Color(0.010,0.018,0.026,0.88))
		rect(ex,ey,ew,2.2,ecol)
		rect(ex,ey+43.0,ew,1.0,Color(1,1,1,0.18))
		_tracked_txt(ex+14.0,ey+18.0,"ATOMRAKETEN-START  ·  SILO" if g.exfil.nuke_mode else "EVAKUIERUNG AKTIV",10,ecol,mono,2.0)
		ink(ex+ew-14.0,ey+21.0,"%02d S  ·  %d GEGNER"%[ceili(g.exfil.timer),rem],17,Color("f4f1ea"),heading,1.0)
		gauge(ex+14.0,ey+29.0,ew-28.0,6.5,clampf(g.exfil.timer/maxf(1.0,g.exfil.duration_max),0.0,1.0),ecol,t)
	elif g.exfil.notice_time>0.0 and g.exfil.notice!="":
		var na=clampf(g.exfil.notice_time/0.55,0.0,1.0)
		var nw=clampf(mono.get_string_size(g.exfil.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+44.0,300.0,880.0)
		var nx=640.0-nw*0.5
		var nc=t.danger if g.exfil.failed else (Color("ff8c3a") if g.exfil.notice.begins_with("ATOMRAKETE") else Color("58e6b8"))
		rect(nx,66.0,nw,28.0,Color(0.010,0.018,0.026,0.86*na))
		rect(nx,66.0,3.5,28.0,Color(nc.r,nc.g,nc.b,na))
		txt(640.0+4.0,84.0,g.exfil.notice,12,Color(nc.r,nc.g,nc.b,na),mono,0.5)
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
	elif g.interact!=null and g.interact.kind=="exfil" and g.exfil.available:
		var pr_txt="Evakuierung anfordern (%d/%d)"%[g.exfil.vote_count,g.exfil.vote_needed] if g.coop.playing else "Evakuierung starten (60 s · +50 % Bonus)"
		var ukey=g.controls.label("use").to_upper()
		var kw=maxf(28.0,mono.get_string_size(ukey,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.0)
		var prw=kw+font.get_string_size(pr_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+34.0
		var px=640.0-prw*0.5
		var ecol=Color("58e6b8")
		rect(px,594.0,prw,32.0,Color(0.012,0.020,0.030,0.90))
		rect(px,594.0,prw,1.8,ecol)
		draw_rect(Rect2(px,594.0,prw,32.0),Color(1,1,1,0.20),false,1.0)
		draw_rect(Rect2(px+10.0,600.0,kw,20.0),ecol,false,1.4)
		txt(px+10.0+kw*0.5,614.5,ukey,12,ecol,mono,0.5)
		txt(px+20.0+kw,615.0,pr_txt,14,Color("f4f1ea"),font)
	elif g.interact!=null and g.interact.kind in ["fuse","bunker_gen","overclock","armor","rarity","perk","rocket_launch"]:
		var st_i=g.interact
		var p_txt=""
		var p_col=t.accent
		var ukey=g.controls.label("use").to_upper()
		var mkey=g.controls.label("mod").to_upper()
		match st_i.kind:
			"rocket_launch":
				if g.exfil.active:
					p_txt=""
				elif not g.is_high_voltage():
					p_txt="Raketenstartpult · Hochspannung benötigt"
					p_col=t.danger
				elif g.exfil.nuke_failed_wave==g.wave:
					p_txt="Startpult kühlt ab · ab nächster Runde wieder bereit"
					p_col=Color("ff9d5c")
				elif g.coop.playing:
					p_txt="Atomraketen-Start anfordern (%d/%d · +100 %% Bonus)"%[g.exfil.nuke_vote_count,g.exfil.vote_needed]
					p_col=Color("ff5636")
				else:
					p_txt="Finales Atomraketen-Exfil starten (75 s · +100 % Bonus)"
					p_col=Color("ff5636")
			"fuse":
				p_txt="Sicherung aufnehmen (%d / 3)"%[g.yard.bunker.fuses_found_count()+1]
				p_col=Color("ffc848")
			"bunker_gen":
				var carry=g.yard.bunker.fuses_carried()
				if g.yard.bunker.high_voltage:
					p_txt="Hochspannung aktiv"
					p_col=Color("69ffb3")
				elif carry>0:
					p_txt="%d Sicherung%s einsetzen (%d / 3)"%[carry,"en" if carry>1 else "",g.yard.bunker.fuses_installed]
					p_col=Color("ffcb52")
				else:
					p_txt="Sicherungen fehlen (%d / 3 eingesetzt)"%g.yard.bunker.fuses_installed
					p_col=t.danger
			"overclock":
				p_col=Color("32e9ff")
				if not g.is_high_voltage():
					p_txt="Overclock-Schmiede · Hochspannung benötigt"
					p_col=t.danger
				elif g.gun().level<R.NORMAL_FORGE_MAX:
					p_txt="Overclock-Schmiede · erst ab Stufe X (Ostgarage)"
					p_col=Color("ff9d5c")
				elif g.gun().level>=R.FORGE_MAX:
					p_txt="2. Element wechseln: %s · %d P   [%s] Element"%[R.ELEMENTS[g.overclock_index],g.cost(st_i),mkey]
				else:
					p_txt="Overclock Stufe %d (+35%% Sch.) · 2. El: %s · %d P   [%s] Element"%[g.gun().level+1,R.ELEMENTS[g.overclock_index],g.cost(st_i),mkey]
			"armor":
				p_col=Color("48b8ff")
				if g.armor_tier<3:
					var nxt_r=["","I","II","III"][g.armor_tier+1]
					var ref_hint="   [%s] Nachfüllen %d P"%[mkey,R.ARMOR_REFILL_PRICE] if (g.armor_tier>0 and g.armor<float(R.ARMOR_MAX[g.armor_tier])-.1) else ""
					p_txt="Panzerung %s · %d P%s"%[nxt_r,R.ARMOR_PRICES[g.armor_tier+1],ref_hint]
				elif g.armor<float(R.ARMOR_MAX[g.armor_tier])-.1:
					p_txt="Panzerplatten auffüllen · %d P"%R.ARMOR_REFILL_PRICE
				else:
					p_txt="Panzerung III · Voll"
					p_col=Color("69ffb3")
			"rarity":
				if int(g.gun().quality)>=Aug.MASTERWORK:
					p_txt="Meisterwerk · Maximum erreicht"
					p_col=Color(Aug.COLORS[Aug.MASTERWORK])
				else:
					var nq=int(g.gun().quality)+1
					p_col=Color(Aug.COLORS[nq])
					p_txt="Seltenheit → %s (+%d%% Sch.) · %d P"%[Aug.NAMES[nq],Aug.WEAPON_DAMAGE[nq],Aug.RARITY_UPGRADE_PRICES[nq-1]]
			"perk":
				if st_i.id in g.perks and g.is_high_voltage() and g.perk_tier(st_i.id)<3:
					var pt_next=g.perk_tier(st_i.id)+1
					p_col=Color(Dispenser.GLOW[st_i.id])
					p_txt="%s %s überladen · %d P"%[R.PERKS[st_i.id],["","","II","III"][pt_next],g.cost(st_i)]
		if p_txt!="":
			var kw=maxf(28.0,mono.get_string_size(ukey,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.0)
			var prw=kw+font.get_string_size(p_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+34.0
			var px=640.0-prw*0.5
			rect(px,594.0,prw,32.0,Color(0.012,0.020,0.030,0.90))
			rect(px,594.0,prw,1.8,p_col)
			draw_rect(Rect2(px,594.0,prw,32.0),Color(1,1,1,0.20),false,1.0)
			draw_rect(Rect2(px+10.0,600.0,kw,20.0),p_col,false,1.4)
			txt(px+10.0+kw*0.5,614.5,ukey,12,p_col,mono,0.5)
			txt(px+20.0+kw,615.0,p_txt,14,Color("f4f1ea"),font)
	# Dynamic In-Run Contract tracker card (top-right, cleanly below FPS/Test badges).
	var ct=g.contracts
	if ct.active:
		var right_edge=1280.0+ui_offset.x
		var cw=238.0
		var cx=right_edge-24.0-cw
		var cy=22.0
		if g.show_fps: cy+=34.0
		if g.sandbox_mode: cy+=30.0
		if g.test_account: cy+=30.0
		var ch=72.0
		var urgent=ct.timer<8.0
		var ccol=t.danger if urgent else ct.accent_color()
		rect(cx,cy,cw,ch,Color(0.012,0.020,0.030,0.86))
		rect(cx,cy,cw,1.2,Color(1,1,1,0.22))
		rect(cx,cy+ch-1.0,cw,1.0,Color(1,1,1,0.14))
		rect(cx+cw-3.5,cy,3.5,ch,ccol)
		_tracked_txt(cx+12.0,cy+15.0,"AUFTRAG · "+ct.title_text(),10,ccol,mono,1.4)
		ink(cx+cw-12.0,cy+17.0,"%02d S"%ceili(ct.timer),15,t.danger if urgent else Color("f4f1ea"),heading,1.0)
		txt(cx+12.0,cy+35.0,ct.objective_text(),fit_size(ct.objective_text(),cw-76.0,13,10,font),Color("eef2f5"),font)
		txt(cx+cw-12.0,cy+35.0,ct.progress_text(),12,ccol,mono,1.0)
		gauge(cx+12.0,cy+44.0,cw-24.0,5.5,ct.progress/maxf(1.0,float(ct.goal)),ccol,t)
		txt(cx+12.0,cy+64.0,"BELOHNUNG: "+ct.reward_text(),10,Color("9fb2c0"),mono)
	if ct.toast_time>0.0 and ct.toast_text!="":
		var ta=clampf(ct.toast_time/0.45,0.0,1.0)
		var tc=ct.toast_col
		var ty=192.0 if g.powerups.toast_time>0.0 else (132.0 if g.title_time<=0.0 else 254.0)
		rect(440.0,ty,400.0,48.0,Color(0.010,0.016,0.024,0.86*ta))
		rect(440.0,ty,400.0,2.0,Color(tc.r,tc.g,tc.b,ta))
		rect(440.0,ty+47.0,400.0,1.0,Color(1,1,1,0.16*ta))
		ink(640.0,ty+24.0,ct.toast_text,21,Color(tc.r,tc.g,tc.b,ta),heading,0.5)
		txt(640.0,ty+40.0,ct.toast_sub,11,Color(0.92,0.95,0.97,ta),font,0.5)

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
	if g.sandbox_mode and g.state!="controls":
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

func draw_assets_hud(g,t):
	var aw=g.yard
	if aw==null: return
	var left_edge=-ui_offset.x
	var right_edge=1280.0+ui_offset.x
	var mx=left_edge+28.0
	var rx_end=right_edge-28.0
	if aw.hud_visible:
		# Top-left status pill: Zone, lighting & movement mode.
		var zinfo=aw.zones[aw.active_zone] if aw.active_zone>=0 and aw.active_zone<aw.zones.size() else null
		var ztitle="%s  ·  %s"%[zinfo.code,zinfo.title.to_upper()] if zinfo else "ASSET-TESTWELT"
		var pill_w=minf(540.0,rx_end-mx-220.0)
		rect(mx,18.0,pill_w,54.0,Color(0.014,0.024,0.034,0.82))
		rect(mx,18.0,4.0,54.0,Color(zinfo.accent) if zinfo else t.accent)
		_tracked_txt(mx+16.0,38.0,"ASSET-TESTWELT  /  "+aw.tod_label().to_upper(),11,Color("a8c6d0"),mono,1.8)
		txt(mx+16.0,61.0,ztitle,fit_size(ztitle,pill_w-26.0,19,13,heading),Color("f4f1ea"),heading)
		# Top-right compact mode & FOV badge.
		var mode_txt="%s  ·  FOV %d°  ·  %s"%["FREIFLUG" if aw.fly_mode else "GEHEN",roundi(g.cam.fov),"RASTER AN" if aw.grid_visible else "RASTER AUS"]
		var mw=mono.get_string_size(mode_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+28.0
		rect(rx_end-mw,18.0,mw,32.0,Color(0.014,0.024,0.034,0.80))
		draw_rect(Rect2(rx_end-mw,18.0,mw,32.0),Color(1,1,1,0.22),false,1.0)
		txt(rx_end-mw+14.0,38.5,mode_txt,12,t.accent,mono)
		# Subtle center reticle + nearest exhibit inspector readout.
		if not aw.show_pause_bar:
			draw_circle(Vector2(640.0,360.0),2.4,Color(1,1,1,0.65))
			var ex=aw.nearest_exhibit()
			if not ex.is_empty():
				var ew=410.0
				var ex0=640.0-ew*0.5
				rect(ex0,602.0,ew,58.0,Color(0.012,0.020,0.030,0.82))
				rect(ex0,602.0,ew,2.0,t.accent)
				txt(640.0,624.0,ex.title,fit_size(ex.title,ew-24.0,17,12,heading),Color("ffe6b0"),heading,0.5)
				var sub_line=ex.subtitle+("  ·  "+ex.stats if ex.stats!="" else "")
				txt(640.0,646.0,sub_line,fit_size(sub_line,ew-24.0,12,9,mono),Color("b4cfd6"),mono,0.5)
		# Bottom compact control strip.
		var hint="[WASD] Bewegen  ·  [Shift/Alt] Tempo  ·  [F] Freiflug  ·  [T] Tageszeit  ·  [1–8 / Tab] Zone  ·  [G] Raster  ·  [P] Anim  ·  [Mausrad/RM] Zoom  ·  [H] HUD  ·  [Esc] Menü"
		rect(mx,674.0,rx_end-mx,28.0,Color(0.010,0.018,0.026,0.78))
		txt(640.0,692.5,hint,fit_size(hint,rx_end-mx-20.0,12,9,mono),Color("bfd0da"),mono,0.5)
	if aw.show_pause_bar:
		fill_screen(Color(0.006,0.012,0.020,0.76))
		var bw=minf(920.0,rx_end-mx-40.0)
		var bx=640.0-bw*0.5
		var by=148.0
		var bh=410.0
		rect(bx,by,bw,bh,Color(0.016,0.028,0.042,0.95))
		draw_rect(Rect2(bx,by,bw,bh),Color(1,1,1,0.24),false,1.3)
		rect(bx,by,bw,3.5,t.accent)
		_tracked_txt(bx+26.0,by+34.0,"NACHTSCHICHT  /  NUKETOWN ASSET-TESTWELT",12,Color("a8c6d0"),mono,2.4)
		ink(bx+24.0,by+74.0,"ZONEN & OPTIONEN",38,Color("f4f1ea"),heading)
		# 8 Zone teleport buttons in 2 clean rows of 4.
		var cols=4
		var gap=12.0
		var zw=(bw-52.0-gap*(cols-1))/float(cols)
		for i in aw.zones.size():
			var z=aw.zones[i]
			var cx=bx+26.0+(i%cols)*(zw+gap)
			var cy=by+98.0+floori(i/float(cols))*56.0
			tab_btn(cx,cy,zw,46.0,"%d · %s"%[i+1,z.title.to_upper()],"aw_zone/"+str(i),i==aw.active_zone,z.code,t)
		# 4 Live toggle buttons.
		var ty=by+228.0
		var tw=(bw-52.0-gap*3.0)/4.0
		tab_btn(bx+26.0,ty,tw,44.0,"LICHT: "+aw.tod_label().split(" ")[0].to_upper(),"aw_tod",false,"Taste T",t)
		tab_btn(bx+26.0+(tw+gap),ty,tw,44.0,"MODUS: "+("FREIFLUG" if aw.fly_mode else "GEHEN"),"aw_fly",aw.fly_mode,"Taste F",t)
		tab_btn(bx+26.0+(tw+gap)*2.0,ty,tw,44.0,"1-M-RASTER: "+("AN" if aw.grid_visible else "AUS"),"aw_grid",aw.grid_visible,"Taste G",t)
		tab_btn(bx+26.0+(tw+gap)*3.0,ty,tw,44.0,"ANIMATION: "+("PAUSE" if aw.anim_paused else "AKTIV"),"aw_anim",not aw.anim_paused,"Taste P",t)
		# Primary Resume + Return to Main Menu buttons.
		_menu_primary_cta(bx+26.0,by+318.0,260.0,46.0,"WEITER INSPEKTIEREN","aw_resume",t)
		_summary_sec_btn(bx+bw-286.0,by+318.0,260.0,46.0,"ZURÜCK ZUM MENÜ","aw_menu",t)

func _draw():
	var g=game
	if not g or not g.yard: return
	sync_viewport()
	draw_set_transform(ui_offset)
	buttons=[]
	var t=theme(g)
	if g.state=="menu": menu(g); draw_fps_badge(g,t); return
	if g.state=="assets": draw_assets_hud(g,t); draw_fps_badge(g,t); return
	if g.state=="editor": EditorUI.draw_editor(self,g); draw_fps_badge(g,t); return
	if g.state=="cutscene":
		var nc=g.nuke_cutscene
		var left_e=-ui_offset.x
		var span_e=1280.0+ui_offset.x*2.0
		var top_e=-ui_offset.y
		# Sleek 62px cinema letterbox bars.
		rect(left_e,top_e,span_e,62.0-top_e,Color(0.01,0.012,0.016,0.98))
		rect(left_e,658.0,span_e,62.0+ui_offset.y,Color(0.01,0.012,0.016,0.98))
		rect(left_e,62.0,span_e,1.0,Color(1.0,0.72,0.28,0.38))
		rect(left_e,658.0,span_e,1.0,Color(1.0,0.72,0.28,0.38))
		_tracked_txt(left_e+44.0,693.0,nc.caption(),14,Color("f4e8d2"),mono,2.4)
		if nc.elapsed>=0.8:
			_tracked_txt(1280.0+ui_offset.x-44.0,693.0,"[LEERTASTE]  ÜBERSPRINGEN",12,Color("a4b6c4"),mono,1.8,1.0)
		return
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
	if g.state=="career": ScreensUI.draw_career(self,g,t); draw_fps_badge(g,t); return
	if g.state=="controls":
		bindings(g)
		draw_fps_badge(g,t)
		return
	if g.state=="draft":
		ScreensUI.draw_draft(self,g,t)
		draw_fps_badge(g,t)
		return
	if g.state=="dead":
		ScreensUI.draw_summary(self,g,t)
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
			ScreensUI.draw_active_bonuses(self,g,t)
	draw_fps_badge(g,t)

func augment_lines(message):
	if font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=332.: return [message]
	var split=message.find(" ")
	for i in message.length():
		if message[i]==" " and absf(i-message.length()*.5)<absf(split-message.length()*.5): split=i
	if split<0: return [message]
	return [message.left(split),message.substr(split+1)]

