extends Control
const R=preload("res://rules.gd")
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
			return
		match act:
			"location":
				g.winter=not g.winter
				g.save()
				g.menu()
			"endless": g.start(true)
			"story": g.start(false)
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
		return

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
		var x=80+583*int(i>=10)
		var y=201+(i%10)*37
		var r=Rect2(x,y,501,34)
		var focus=buttons.size()==g.pad_index if g.pad_index>=0 else r.has_point(get_local_mouse_position())
		var capture=ctrl.capture==action
		if capture or focus: rect(x,y,501,34,Color("36444a"))
		rect(x,y+34,501,1,Color("48525b"))
		txt(x+10,y+23,ctrl.NAMES[action],17,LIGHT)
		var label="Taste drücken …" if capture else ctrl.label(action)
		txt(x+485,y+23,label,16,MINT if capture else ORANGE,mono,1)
		buttons.append([r,"bind/"+action])
	txt(80,599,"Esc bricht die Eingabe ab" if ctrl.capture!="" else (ctrl.note if ctrl.note!="" else "Aktion anklicken und Taste drücken. Bereits belegte Tasten werden getauscht."),17,MUTED)
	btn(80,622,237,48,"Zurück","return",true)
	btn(832,622,332,48,"Standard wiederherstellen","reset")

func header(x,y):
	for i in 4:
		draw_line(Vector2(x+i*10,y),Vector2(x+i*10+8,y-18),ORANGE,5)
	txt(x+62,y-2,"BERGWACHT    /    SEKTOR 12" if game.winter else "KÜSTENSCHUTZ    /    SEKTOR 07",16,MINT,mono)

func menu(g):
	for i in range(80):
		rect(i*12,0,12,720,Color(0.018,0.053,0.071,clampf(1.14-i/78.0,0,0.98)))
	header(71,82)
	txt(65,191,"NACHTSCHICHT",92,LIGHT,heading)
	btn(73,209,394,45,"Karte   /   "+("FROSTWACHT" if g.winter else "HAFEN"),"location")
	btn(73,266,394,53,"ENDLOS","endless",true)
	txt(74,344,"Überlebe so viele Runden wie möglich.",17,LIGHT)
	btn(73,361,394,49,"FUNKSPUR","story")
	txt(74,435,"Entschlüssle das Signal und besiege seinen Ursprung.",17,LIGHT)
	btn(73,460,190,43,["Leicht","Normal","Schwer"][g.difficulty],"difficulty")
	btn(275,460,192,43,R.ELEMENTS[g.element],"element")
	btn(73,511,394,43,"Start   /   "+R.NAMES[g.starter]+"     "+str(g.unlocked())+"/5","starter")
	btn(73,562,394,43,"Steuerung & Maus","controls")
	btn(73,614,190,43,"Anleitung","help")
	btn(275,614,192,43,"Beenden","quit")
	txt(74,694,"BESTE RUNDE   /   ENDLOS  %02d    FUNKSPUR  %02d"%[g.records.get(g.key_id(true),0),g.records.get(g.key_id(false),0)],15,MINT,mono)

func draw_map(g):
	rect(255,56,770,602,Color("061419f8"))
	txt(304,108,"FROSTWACHT" if g.winter else "ANLAGENPLAN",35,LIGHT,heading)
	txt(970,103,g.yard.NAMES[g.last_room].to_upper() if g.winter else "KARTE   "+str(g.game_seed),17,MUTED,mono,1)
	for i in 16:
		var p=Vector2(353+(i%4)*113,181+floori(i/4.0)*113)
		var fill=Color("2d5057") if i in g.yard.opened else Color("1b2b35")
		if g.winter:
			if i in g.yard.BAYS:
				var sign_x=-1 if i%4==0 else 1
				draw_circle(p+Vector2(sign_x*48,0),35,fill)
			for j in [i+1,i+4]:
				var key=Vector2i(i,j)
				if not g.yard.gates.has(key): continue
				var midpoint=p+Vector2(56.5,0) if j==i+1 else p+Vector2(0,56.5)
				var locked=key in g.yard.LIFTS
				draw_circle(midpoint,5,ORANGE if locked else MUTED)
		for j in g.yard.linked[i]:
			var q=Vector2(353+(j%4)*113,181+floori(j/4.0)*113)
			var axis=(q-p).normalized()
			if g.winter and abs(i-j)==1 and mini(i,j) in g.yard.COURTS:
				draw_line(p+axis*49,q-axis*49,fill,74)
				draw_circle((p+q)*0.5,6,DARK)
				for s in [-1,1]: draw_line(p+axis*49+Vector2(0,s*21),q-axis*49+Vector2(0,s*21),MINT,4)
			else: draw_line(p+axis*49,q-axis*49,MINT,12)
		rect(p.x-49,p.y-49,98,98,fill)
		txt(p.x,p.y-26,("%02d "%(i+1)+g.yard.NAMES[i]) if g.winter else "%02d"%(i+1),11 if g.winter else 14,MUTED,mono,0.5)
		var k=0
		for st in g.yard.stations:
			if st.kind=="door" or g.yard.room(st.p)!=i: continue
			var t=R.CLASS_NAMES[R.gun(st.id).group] if st.kind=="gun" else {"power":"STROM","radio":"Funk "+"ABC"[mini(2,st.id)],"tower":"Sender","ammo":"Munition","bench":"Werkbank","perk":"Perk"}[st.kind]
			txt(p.x,p.y-10+k*13,t,12,ORANGE if st.kind in ["power","tower","radio","ammo"] else (MINT if st.kind=="gun" else LIGHT),mono,0.5)
			k+=1
	var u=Vector2(353+(g.last_room%4)*113,181+floori(g.last_room/4.0)*113)
	var forward=Vector2(-sin(g.body.rotation.y),-cos(g.body.rotation.y))
	draw_arc(u,47,0,TAU,48,MINT,1.5,true)
	draw_circle(u+forward*46,5,MINT)
	draw_line(u+forward*46,u+forward*55,MINT,3)
	txt(810,201,"●  Du",17,MINT,mono)
	if g.winter:
		txt(810,536,"●  Kauftor",15,MUTED,mono)
		txt(810,563,"●  Netztor" if not g.yard.power else "Netztore offen",15,ORANGE,mono)
	txt(810,243,"Helle Räume",16,LIGHT)
	txt(810,267,"sind erreichbar.",16,LIGHT)
	txt(810,322,"Dunkle Räume",16,MUTED)
	txt(810,346,"liegen hinter",16,MUTED)
	txt(810,370,"Toren." if g.winter else "Schotts.",16,MUTED)
	txt(810,403,"Wandkauf",15,MINT,mono)
	txt(810,424,"Munition  08 / 09",14,ORANGE,mono)
	txt(810,453,"FUNKFOLGE",15,ORANGE,mono)
	txt(810,489,g.code_text() if g.yard.power else "Kein Strom",20,LIGHT,mono)
	txt(304,619,g.controls.label("map").to_upper()+"   /   ZURÜCK      •      DIE ZEIT LÄUFT WEITER",16,MUTED,mono)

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
	var place=g.yard.NAMES[g.last_room] if g.winter else "Hafen"
	ink(124,48,"RUNDE",15,accent)
	ink(123,80,place,25,LIGHT,serif)
	var count=g.enemies.size()+g.spawn_list.size()
	var remaining="1 Infizierter" if count==1 else "%d Infizierte"%count
	ink(124,102,remaining if g.state=="fight" else ("Pause · %d s"%ceili(g.shopping)),15,ICE)
	draw_line(Vector2(111,56),Vector2(249,56),Color("c49f65aa"),1)
	diamond(Vector2(251,56),3,accent)
	var task=g.objective()
	if g.state=="shop": task=c.label("next")+"  ·  Nächste Runde"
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
		diamond(a,4,ICE)
		ink(53,a.y+5,R.PERKS[g.perks[i]],15,ICE)
	var life=Vector2(64,656)
	emblem(life,25,accent,g.winter)
	rect(53,652,22,8,BLOOD)
	rect(60,645,8,22,BLOOD)
	ink(103,639,str(ceili(g.hp)),28,LIGHT,serif)
	ink(163,638,"/ "+str(g.max_hp),16,MUTED)
	gauge(105,649,207,12,g.hp/g.max_hp,BLOOD)
	gauge(105,669,177,6,g.stamina/100,ICE if g.slide_cooldown<=0 else MUTED)
	for n in range(1,5):
		var x=105+207*n/5.0
		draw_line(Vector2(x+4,650),Vector2(x,660),Color("39161e9c"),2)
	if g.sprinting or g.slide_time>0:
		ink(315,637,"Rutschen" if g.slide_time>0 else c.label("slide")+" · Rutschen",14,ICE if g.stamina>=g.SLIDE_COST else MUTED,mono,1)
	var blade=g.knife_out or g.knife_time>0
	var nameplate="Messer" if blade else w.name+("  +"+str(w.level) if w.level else "")
	ink(1241,605,nameplate,24,accent,serif,1)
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
			var col=(BLOOD if low else accent) if n<filled else Color("616573")
			draw_line(Vector2(x-3,680),Vector2(x,668),INK,6,true)
			draw_line(Vector2(x-3,680),Vector2(x,668),col,3,true)
		if g.reload_time>0 or w.ammo==0:
			var reload_hint="Nachladen …" if g.reload_time>0 else (c.label("reload")+" · Nachladen" if w.reserve else c.label("swap")+" · Wechseln")
			ink(1070,645,reload_hint,16,accent,mono,1)

func interaction(g):
	var st=g.interact
	var c=g.controls
	var price=g.cost(st)
	var label=g.prompt(st)
	var sub=""
	var usable=true
	if st.kind=="gun" and price!=200:
		var model=R.gun(st.id)
		sub=("%s  ·  %d Schuss/min  ·  Magazin %d"%[R.CLASS_NAMES[model.group],R.RPM[st.id],g.mag(model)])
		if g.weapons.size()>1: label=R.NAMES[st.id]+" statt "+g.gun().name
	elif st.kind=="bench":
		label=g.MODS[g.bench_index]
		sub=c.label("mod")+"  Umbau wechseln   ·   +20 % Schaden"
	elif st.kind=="power" and g.yard.power or st.kind=="perk" and st.id in g.perks:
		usable=false
		price=0
	if not g.yard.power and st.kind in ["bench","perk","radio","tower"]:
		usable=false
		sub="Strom erforderlich"
	if usable: label="["+c.label("use")+"]  "+label
	if price>0: label+="   ·   "+str(price)+" P"
	shade(640,610,619,121)
	ink(640,610,label,20,GOLD if price<=g.money else Color("ff977c"),serif,0.5)
	if sub!="": ink(640,635,sub,14,LIGHT,mono,0.5)

func gameplay(g):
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
	for i in 4:
		var dir=Vector2.RIGHT.rotated(i*PI/2)
		var center=Vector2(640,360)
		if g.aim_fraction<0.92 or g.knife_out or g.knife_time>0:
			var gap=6+(9 if w.pellets>1 else 0)+g.kick*6
			draw_line(center+dir*gap,center+dir*(gap+7),Color.BLACK,4)
			draw_line(center+dir*gap,center+dir*(gap+7),LIGHT,2)
		elif i==0:
			draw_circle(center,3.8,Color("3a1614"))
			draw_circle(center,2.4,Color("ff5f43"))
		if g.hit_time>0:
			dir=dir.rotated(PI/4)
			draw_line(center+dir*8,center+dir*17,ORANGE if g.hit_head else Color.WHITE,3)
	if g.interact!=null: interaction(g)
	if g.controls.held("map") or Input.is_joy_button_pressed(0,JOY_BUTTON_BACK) or g.test_map: draw_map(g)

func _draw():
	var g=game
	if not g or not g.yard: return
	buttons=[]
	if g.state=="menu": menu(g); return
	if g.state in ["fight","shop"]: gameplay(g); return
	rect(0,0,1280,720,Color("05141adf"))
	if g.state=="controls":
		bindings(g)
		return
	header(80,78)
	match g.state:
		"help":
			txt(80,161,"DIE NACHT ÜBERLEBEN",55,LIGHT,heading)
			var c=g.controls
			var rows=[[c.label("forward")+c.label("left")+c.label("back")+c.label("right")+"  /  "+c.label("sprint"),"Laufen und sprinten"],[c.label("slide")+"  /  "+c.label("slide2"),"Im Sprint rutschen"],[c.label("fire")+"  /  "+c.label("aim"),"Feuern und zielen"],[c.label("reload")+" / "+c.label("strike")+" / "+c.label("swap"),"Nachladen, schneller Messerhieb, Waffe wechseln"],[c.label("blade"),"Messer ziehen oder wegstecken"],[c.label("use")+"  /  "+c.label("mod")+"  /  "+c.label("map"),"Direkt kaufen, Umbau wechseln, Karte halten"],["1  2  3   /   "+c.label("next"),"Karte wählen, nächste Runde vorziehen"],["Esc   /   "+c.label("fullscreen"),"Pause und Optionen, Vollbild umschalten"]]
			for i in rows.size():
				txt(84,209+i*38,rows[i][0],18,MINT,mono)
				txt(426,209+i*38,rows[i][1],19,LIGHT)
			txt(84,522,"Öffne Wege, schalte den Strom ein und verbessere Waffen an der Werkbank.",20,LIGHT)
			txt(84,557,"Funkspur: Aktiviere die drei Empfänger in der angezeigten Reihenfolge, dann den Sendemast.",19,LIGHT)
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
			txt(80,579,"1   2   3     /     AUSWÄHLEN",16,MUTED,mono)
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
			var reply="„Hier Bergwacht. Wir haben euer Signal. Haltet die Stellung.“" if g.winter else "„Hier Küstenwache. Wir haben euch auf dem Schirm.“"
			var loss="Über der Festung erlischt das letzte Licht." if g.winter else "Die Anlage verstummt. Morgen liegen die Wege anders."
			txt(81,345,reply if g.state=="win" else loss,22,LIGHT)
			btn(80,421,325,59,"Neue Partie","restart",true)
			btn(424,421,286,59,"Hauptmenü","menu")
