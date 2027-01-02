extends RefCounted
const R=preload("res://rules.gd")
const Arsenal=preload("res://arsenal.gd")
const LIGHT=Color("f3eddc")
const DARK=Color("0b191f")

static func _draw_slot_icon(h,slot,cx,cy,col):
	var c=Vector2(cx,cy)
	match slot:
		"optic":
			# Compact reflex/optic housing icon.
			h.draw_line(c+Vector2(-11,6.5),c+Vector2(11,6.5),col,2.0,true)
			h.draw_rect(Rect2(cx-8.5,cy+2.0,17.0,4.5),col,false,1.6)
			h.draw_polyline(PackedVector2Array([
				c+Vector2(-6.0,2.0),c+Vector2(-5.2,-6.5),c+Vector2(-2.0,-8.5),
				c+Vector2(2.0,-8.5),c+Vector2(5.2,-6.5),c+Vector2(6.0,2.0)
			]),col,1.8,true)
			h.draw_circle(c+Vector2(0,-2.5),1.7,col)
		"muzzle":
			# Threaded compensator / suppressor icon.
			h.draw_rect(Rect2(cx-12,cy-4.2,17.0,8.4),col,false,1.7)
			h.draw_rect(Rect2(cx+5,cy-2.6,7.0,5.2),col,false,1.6)
			h.draw_line(c+Vector2(-7.5,-1.5),c+Vector2(-3.5,-1.5),col,1.6,true)
			h.draw_line(c+Vector2(-7.5,1.5),c+Vector2(-3.5,1.5),col,1.6,true)
			h.draw_line(c+Vector2(0.0,-3.5),c+Vector2(0.0,3.5),col,1.5,true)
		"underbarrel":
			# Vertical foregrip icon.
			h.draw_rect(Rect2(cx-8.0,cy-9.5,16.0,4.2),col,false,1.7)
			h.draw_rect(Rect2(cx-3.8,cy-5.3,7.6,15.0),col,false,1.7)
			for gi in 3:
				h.draw_line(c+Vector2(-3.2,-1.5+gi*3.8),c+Vector2(3.2,-1.5+gi*3.8),col,1.2,true)
		"magazine":
			# Curved tactical rifle magazine icon.
			h.draw_polyline(PackedVector2Array([
				c+Vector2(-4.2,-10.0),c+Vector2(5.2,-10.0),c+Vector2(3.8,0.5),
				c+Vector2(1.0,10.2),c+Vector2(-7.2,8.5),c+Vector2(-4.8,-0.5),c+Vector2(-4.2,-10.0)
			]),col,1.8,true)
			h.draw_line(c+Vector2(-3.5,-3.2),c+Vector2(3.8,-2.8),col,1.3,true)
			h.draw_line(c+Vector2(-4.5,2.5),c+Vector2(2.4,3.2),col,1.3,true)
		"stock":
			# Pistol / ergonomic grip silhouette icon.
			h.draw_polyline(PackedVector2Array([
				c+Vector2(-11,-5.5),c+Vector2(10,-5.5),c+Vector2(10,0.0),c+Vector2(2.0,0.0),
				c+Vector2(0.5,3.5),c+Vector2(-3.0,3.5),c+Vector2(-4.5,9.5),c+Vector2(-10.0,9.5),
				c+Vector2(-8.0,0.5),c+Vector2(-11,-1.0),c+Vector2(-11,-5.5)
			]),col,1.8,true)
		"ammo":
			# Three rifle cartridges side by side.
			for ai in 3:
				var ax=cx-6.5+ai*6.5
				h.draw_polyline(PackedVector2Array([
					Vector2(ax-2.1,9.5+cy),Vector2(ax-2.1,-2.5+cy),Vector2(ax,-9.5+cy),
					Vector2(ax+2.1,-2.5+cy),Vector2(ax+2.1,9.5+cy),Vector2(ax-2.1,9.5+cy)
				]),col,1.5,true)
		"camo":
			# Tactical paint brush icon.
			h.draw_polyline(PackedVector2Array([
				c+Vector2(-9.5,9.5),c+Vector2(-2.5,2.5),c+Vector2(1.5,6.5),c+Vector2(-5.5,11.0),c+Vector2(-9.5,9.5)
			]),col,1.7,true)
			h.draw_polyline(PackedVector2Array([
				c+Vector2(-1.5,1.5),c+Vector2(6.5,-9.5),c+Vector2(10.5,-5.5),c+Vector2(2.5,5.5)
			]),col,1.8,true)
			h.draw_line(c+Vector2(1.5,-2.5),c+Vector2(5.5,1.5),col,1.5,true)
		"pap":
			h._draw_menu_icon("settings",cx,cy,col)

static func _draw_attachment_thumb(h,slot,opt_id,cx,cy,accent_col,locked):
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
				h.rect(cx-24,cy+12,48,7,body_c)
				h.rect(cx-22,cy+10,44,3,hi_c)
				h.rect(cx-19,cy-12,7,23,hi_c)
				h.rect(cx-17,cy-10,3,16,dark_c)
				h.rect(cx+11,cy-10,8,21,body_c)
				h.draw_line(c+Vector2(15,-10),c+Vector2(15,-17),rim_c,2.6,true)
				h.draw_circle(c+Vector2(15,-15),1.6,accent_col if not locked else rim_c)
			elif opt_id==1:
				# Open reflex red-dot sight (Reflexvisier)
				h.rect(cx-21,cy+11,42,8,body_c)
				h.rect(cx-19,cy+9,38,3,hi_c)
				h.draw_polyline(PackedVector2Array([
					c+Vector2(-15,10),c+Vector2(-13,-14),c+Vector2(-7,-20),
					c+Vector2(7,-20),c+Vector2(13,-14),c+Vector2(15,10)
				]),hi_c,4.5,true)
				h.draw_polyline(PackedVector2Array([
					c+Vector2(-11,10),c+Vector2(-9.5,-12),c+Vector2(-5,-16),
					c+Vector2(5,-16),c+Vector2(9.5,-12),c+Vector2(11,10)
				]),Color(glass_c.r,glass_c.g,glass_c.b,0.55),2.0,true)
				h.draw_circle(c+Vector2(0,-4),2.6,dot_c)
				h.draw_circle(c+Vector2(10,14),2.0,dot_c)
			elif opt_id==2:
				# Boxy armored holographic sight (Holo-Visier)
				h.rect(cx-23,cy+12,46,7,dark_c)
				h.rect(cx-20,cy-16,40,29,body_c)
				h.draw_rect(Rect2(cx-20,cy-16,40,29),hi_c,false,2.2)
				h.rect(cx-14,cy-10,28,17,Color(glass_c.r,glass_c.g,glass_c.b,0.45))
				h.draw_arc(c+Vector2(0,-1.5),5.0,0,TAU,16,dot_c,1.4,true)
				h.draw_circle(c+Vector2(0,-1.5),1.5,dot_c)
			elif opt_id==3:
				# 2x tactical tube optic (Taktik-Optik 2x)
				h.rect(cx-20,cy+11,40,7,dark_c)
				h.rect(cx-26,cy-11,46,20,body_c)
				h.rect(cx-26,cy-11,46,4,hi_c)
				h.rect(cx-6,cy-18,12,7,hi_c)
				h.draw_circle(c+Vector2(19,-1),13.0,hi_c)
				h.draw_circle(c+Vector2(19,-1),9.5,dark_c)
				h.draw_circle(c+Vector2(19,-1),7.5,glass_c)
				h.draw_circle(c+Vector2(16,-4),2.0,Color(1,1,1,0.45))
			else:
				# 4x long sniper scope (Zielfernrohr 4x)
				h.rect(cx-22,cy+10,44,6,dark_c)
				h.rect(cx-14,cy+2,7,9,hi_c)
				h.rect(cx+7,cy+2,7,9,hi_c)
				h.rect(cx-34,cy-8,64,14,body_c)
				h.rect(cx-34,cy-11,16,20,hi_c)
				h.rect(cx+18,cy-13,17,24,hi_c)
				h.rect(cx-5,cy-16,10,8,rim_c)
				h.draw_circle(c+Vector2(30,-1),10.5,dark_c)
				h.draw_circle(c+Vector2(30,-1),8.0,glass_c)
				h.draw_line(c+Vector2(24,-1),c+Vector2(36,-1),dot_c,1.1,true)
				h.draw_line(c+Vector2(30,-7),c+Vector2(30,5),dot_c,1.1,true)
		"muzzle":
			if opt_id==0:
				h.rect(cx-26,cy-5,44,10,body_c)
				h.rect(cx-26,cy-5,44,3,hi_c)
				h.rect(cx+18,cy-6,8,12,rim_c)
			elif opt_id==1:
				# Ported compensator
				h.rect(cx-28,cy-7,52,14,body_c)
				h.rect(cx-28,cy-7,52,3,hi_c)
				for pi in 3: h.rect(cx-12+pi*12,cy-4,6,8,dark_c)
				h.rect(cx+24,cy-5,6,10,rim_c)
			elif opt_id==2:
				# Cylindrical suppressor
				h.rect(cx-32,cy-9,64,18,body_c)
				h.rect(cx-32,cy-9,64,4,hi_c)
				for si in 4: h.rect(cx-22+si*14,cy-9,3,18,dark_c)
				h.rect(cx+29,cy-6,5,12,dark_c)
			elif opt_id==3:
				# Heavy squared muzzle brake
				h.rect(cx-28,cy-11,54,22,body_c)
				h.draw_rect(Rect2(cx-28,cy-11,54,22),hi_c,false,2.0)
				for bi in 2: h.rect(cx-14+bi*20,cy-7,11,14,dark_c)
			else:
				# Vortex tactical suppressor Pro
				h.rect(cx-34,cy-10,68,20,body_c)
				h.rect(cx-34,cy-10,68,4,accent_col if not locked else hi_c)
				for vi in 5: h.draw_line(c+Vector2(-24+vi*11,-9),c+Vector2(-18+vi*11,9),dark_c,2.4,true)
		"underbarrel":
			if opt_id==0:
				h.rect(cx-28,cy-5,56,9,body_c)
				for ri in 6: h.rect(cx-24+ri*9,cy-8,5,4,hi_c)
			elif opt_id==1:
				# Angled foregrip / compact laser
				h.draw_colored_polygon(PackedVector2Array([
					c+Vector2(-26,-8),c+Vector2(24,-8),c+Vector2(18,12),c+Vector2(-10,12),c+Vector2(-26,1)
				]),body_c)
				h.draw_line(c+Vector2(-26,-8),c+Vector2(24,-8),hi_c,2.5,true)
			elif opt_id==2:
				# Vertical tactical grip
				h.rect(cx-18,cy-17,36,7,hi_c)
				h.rect(cx-8,cy-10,16,30,body_c)
				for gi in 4: h.rect(cx-8,cy-5+gi*6,16,2,dark_c)
			elif opt_id==3:
				# PEQ Tactical laser module
				h.rect(cx-22,cy-10,44,20,body_c)
				h.draw_rect(Rect2(cx-22,cy-10,44,20),hi_c,false,1.8)
				h.draw_circle(c+Vector2(12,0),4.5,dark_c)
				h.draw_circle(c+Vector2(12,0),2.4,dot_c)
				h.draw_line(c+Vector2(16,0),c+Vector2(34,0),Color(dot_c.r,dot_c.g,dot_c.b,0.65),1.6,true)
			else:
				# Bipod
				h.rect(cx-14,cy-16,28,7,hi_c)
				h.draw_line(c+Vector2(-6,-9),c+Vector2(-22,18),rim_c,4.0,true)
				h.draw_line(c+Vector2(6,-9),c+Vector2(22,18),rim_c,4.0,true)
				h.rect(cx-26,cy+15,9,5,dark_c)
				h.rect(cx+17,cy+15,9,5,dark_c)
		"magazine":
			if opt_id==0:
				h.draw_colored_polygon(PackedVector2Array([
					c+Vector2(-10,-18),c+Vector2(10,-18),c+Vector2(7,16),c+Vector2(-13,13)
				]),body_c)
				h.draw_line(c+Vector2(-10,-18),c+Vector2(10,-18),hi_c,2.5,true)
			elif opt_id==1:
				# Fast mag with pull tab
				h.draw_colored_polygon(PackedVector2Array([
					c+Vector2(-10,-18),c+Vector2(10,-18),c+Vector2(7,12),c+Vector2(-13,9)
				]),body_c)
				h.rect(cx-12,cy+2,20,4,accent_col if not locked else hi_c)
				h.draw_arc(c+Vector2(-3,13),7.0,0.0,PI,14,hi_c,2.4,true)
			elif opt_id==2:
				# Extended curved mag
				h.draw_colored_polygon(PackedVector2Array([
					c+Vector2(-10,-21),c+Vector2(10,-21),c+Vector2(6,2),c+Vector2(-2,21),c+Vector2(-19,16),c+Vector2(-12,-1)
				]),body_c)
				h.draw_line(c+Vector2(-10,-10),c+Vector2(7,-8),hi_c,2.0,true)
			else:
				# Drum magazine
				h.rect(cx-8,cy-20,16,12,hi_c)
				h.draw_circle(c+Vector2(0,4),18.0,body_c)
				h.draw_arc(c+Vector2(0,4),18.0,0,TAU,24,hi_c,2.2,true)
				h.draw_circle(c+Vector2(0,4),6.0,dark_c)
				h.draw_circle(c+Vector2(0,4),2.5,accent_col if not locked else rim_c)
		"stock":
			if opt_id==0:
				h.draw_colored_polygon(PackedVector2Array([
					c+Vector2(-26,-8),c+Vector2(24,-10),c+Vector2(24,14),c+Vector2(-10,4),c+Vector2(-26,4)
				]),body_c)
				h.draw_line(c+Vector2(-26,-8),c+Vector2(24,-10),hi_c,2.2,true)
			elif opt_id==1:
				# Lightweight skeleton stock
				h.draw_polyline(PackedVector2Array([
					c+Vector2(-26,-10),c+Vector2(24,-10),c+Vector2(24,15),c+Vector2(-10,2),c+Vector2(-26,-10)
				]),hi_c,4.0,true)
				h.draw_line(c+Vector2(8,-10),c+Vector2(8,9),body_c,3.0,true)
			elif opt_id==2:
				# Tactical adjustable stock
				h.rect(cx-26,cy-9,34,9,hi_c)
				h.draw_colored_polygon(PackedVector2Array([
					c+Vector2(-8,-11),c+Vector2(26,-11),c+Vector2(26,16),c+Vector2(8,16),c+Vector2(-8,0)
				]),body_c)
				h.rect(cx+23,cy-11,4,27,dark_c)
			else:
				# Heavy precision / Akimbo dual emblem
				h.rect(cx-26,cy-12,52,24,body_c)
				h.draw_rect(Rect2(cx-26,cy-12,52,24),accent_col if not locked else hi_c,false,2.2)
				h.rect(cx-12,cy-5,24,10,dark_c)
				h.draw_circle(c+Vector2(16,4),4.0,hi_c)
		"ammo":
			var n=3 if opt_id==0 else (4 if opt_id==1 else 3)
			var tip_c=hi_c if opt_id==0 else (accent_col if opt_id==1 else (Color("e85b4c") if opt_id==2 else Color("66e0d4")))
			if locked: tip_c=rim_c
			for ai in n:
				var ax=cx-(n-1)*7.5+ai*15.0
				h.rect(ax-4.0,cy-4.0,8.0,22.0,body_c)
				h.draw_colored_polygon(PackedVector2Array([
					Vector2(ax-4.0,cy-4.0),Vector2(ax,cy-19.0),Vector2(ax+4.0,cy-4.0)
				]),tip_c)
				h.rect(ax-4.5,cy+15.0,9.0,3.5,hi_c)

static func _editor_slot_row(h,x,y,w,rh,slot_key,title,sub,active,avail,t):
	var b=Rect2(x,y,w,rh)
	var focus=b.has_point(h.mouse_pos()) if h.game.pad_index<0 else h.buttons.size()==h.game.pad_index
	var ht=h.hover_t("eslot:"+slot_key,focus)
	if active:
		# Iconic amber-gold banner with 3 sharp black diagonal hazard cuts matching the mockup!
		var sl=16.0
		h.draw_colored_polygon(PackedVector2Array([
			Vector2(x,y),Vector2(x+w,y),Vector2(x+w-sl,y+rh),Vector2(x,y+rh)
		]),t.accent)
		var stripe_c=Color(0.03,0.05,0.07,0.96)
		for si in 3:
			var sx=x+w-14.0-si*17.0
			h.draw_colored_polygon(PackedVector2Array([
				Vector2(sx-7.0,y),Vector2(sx,y),Vector2(sx-sl,y+rh),Vector2(sx-sl-7.0,y+rh)
			]),stripe_c)
		_draw_slot_icon(h,slot_key,x+24.0,y+rh*0.5,DARK)
		if sub!="":
			h.txt(x+54.0,y+21.0,title,22,DARK,h.heading)
			h.txt(x+54.0,y+37.0,sub,h.fit_size(sub,w-116.0,12,10,h.font),Color(DARK.r,DARK.g,DARK.b,0.86),h.font)
		else:
			h.txt(x+54.0,y+rh*0.5+8.5,title,23,DARK,h.heading)
	else:
		if ht>0.01:
			h.rect(x-8.0,y,w+8.0,rh,Color(1.0,1.0,1.0,0.08*ht))
			h.rect(x-8.0,y+4.0,3.0,rh-8.0,Color(t.accent.r,t.accent.g,t.accent.b,ht))
		var alpha=1.0 if avail else 0.45
		var ic=Color(0.92,0.94,0.96,alpha).lerp(t.accent,ht if avail else 0.0)
		var tc=Color(0.94,0.93,0.90,alpha).lerp(Color.WHITE,ht)
		var sc=Color(0.62,0.70,0.76,alpha)
		var shift=roundf(5.0*ht)
		_draw_slot_icon(h,slot_key,x+24.0+shift,y+rh*0.5,ic)
		if sub!="":
			h.ink(x+54.0+shift,y+21.0,title,22,tc,h.heading)
			h.txt(x+54.0+shift,y+37.0,sub,h.fit_size(sub,w-64.0,12,10,h.font),sc,h.font)
		else:
			h.ink(x+54.0+shift,y+rh*0.5+8.5,title,23,tc,h.heading)
	h.buttons.append([b,"ed_slot/"+slot_key])


static func _draw_camo_swatch(h,cid:int,sx:float,sy:float,sw:float,sh:float,locked:bool=false):
	var spec=Arsenal.camo_by_id(cid)
	var c0=Color(spec.colors[0])
	var c1=Color(spec.colors[1])
	var c2=Color(spec.colors[2])
	if locked:
		c0=c0.darkened(0.45)
		c1=c1.darkened(0.42)
		c2=c2.darkened(0.38)
	h.rect(sx,sy,sw,sh,c0)
	match cid:
		0:
			h.rect(sx,sy,sw,sh*0.48,c1)
			h.rect(sx,sy+sh-3.0,sw,3.0,c2)
		1:
			# Crisp geometric arctic ice shards.
			h.draw_colored_polygon(PackedVector2Array([Vector2(sx,sy+sh),Vector2(sx+sw*0.46,sy),Vector2(sx+sw*0.82,sy),Vector2(sx+sw*0.30,sy+sh)]),c1)
			h.draw_colored_polygon(PackedVector2Array([Vector2(sx+sw*0.56,sy+sh),Vector2(sx+sw*0.88,sy),Vector2(sx+sw,sy),Vector2(sx+sw,sy+sh)]),c2)
		2:
			# Volcanic basalt with molten veins.
			h.draw_polyline(PackedVector2Array([Vector2(sx+4,sy+sh-4),Vector2(sx+sw*0.36,sy+sh*0.46),Vector2(sx+sw*0.64,sy+sh*0.64),Vector2(sx+sw-4,sy+5)]),c1,4.0,true)
			h.draw_polyline(PackedVector2Array([Vector2(sx+4,sy+sh-4),Vector2(sx+sw*0.36,sy+sh*0.46),Vector2(sx+sw*0.64,sy+sh*0.64),Vector2(sx+sw-4,sy+5)]),c2,1.6,true)
		3:
			# Obsidian & Kintsugi gold seams.
			h.draw_polyline(PackedVector2Array([Vector2(sx+3,sy+sh*0.65),Vector2(sx+sw*0.40,sy+sh*0.34),Vector2(sx+sw-3,sy+sh*0.48)]),c2,2.0,true)
			h.draw_line(Vector2(sx+sw*0.40,sy+sh*0.34),Vector2(sx+sw*0.64,sy+sh-3),c2,1.4,true)
		4:
			# M90 Desert Splinter polygons.
			h.draw_colored_polygon(PackedVector2Array([Vector2(sx,sy),Vector2(sx+sw*0.58,sy),Vector2(sx+sw*0.26,sy+sh),Vector2(sx,sy+sh)]),c2)
			h.draw_colored_polygon(PackedVector2Array([Vector2(sx+sw*0.44,sy+sh),Vector2(sx+sw*0.72,sy+sh*0.22),Vector2(sx+sw,sy+sh*0.55),Vector2(sx+sw,sy+sh)]),c1)
		5:
			# 2x2 Carbon fiber weave grid.
			for ci in 6:
				for ri in 3:
					if (ci+ri)%2==0:
						h.rect(sx+ci*(sw/6.0),sy+ri*(sh/3.0),sw/6.0-1.0,sh/3.0-1.0,c1)
			h.rect(sx,sy+sh-2.5,sw,2.5,c2)
		6:
			# Topographic contour curves.
			for li in 3:
				var yo=sy+6.0+li*(sh-12.0)*0.48
				h.draw_polyline(PackedVector2Array([Vector2(sx+3,yo+3),Vector2(sx+sw*0.34,yo-3),Vector2(sx+sw*0.68,yo+4),Vector2(sx+sw-3,yo-2)]),c2 if li==1 else c1,1.6 if li==1 else 1.2,true)
		7:
			# Sharp diagonal crimson tiger stripes.
			for ti in 3:
				var x0=sx+ti*sw*0.34
				h.draw_colored_polygon(PackedVector2Array([Vector2(x0,sy+sh),Vector2(x0+sw*0.18,sy),Vector2(x0+sw*0.31,sy),Vector2(x0+sw*0.12,sy+sh)]),c1)
				h.draw_line(Vector2(x0+sw*0.08,sy+sh),Vector2(x0+sw*0.25,sy),c2,1.6,true)
		8:
			# Arctic hexagonal tiles.
			for hi in 4:
				var hx=sx+10.0+hi*(sw-20.0)/3.0
				var hy=sy+sh*(0.36 if hi%2==0 else 0.64)
				h.diamond(Vector2(hx,hy),minf(8.5,sh*0.34),c2 if hi==2 else c1)
				h.draw_arc(Vector2(hx,hy),minf(8.0,sh*0.32),0,TAU,6,c0,1.2,true)
		9:
			# Folded cobalt & crimson Damascus steel waves.
			for wi in 3:
				var yo=sy+5.0+wi*(sh-10.0)*0.48
				h.draw_polyline(PackedVector2Array([Vector2(sx+2,yo+2),Vector2(sx+sw*0.3,yo-4),Vector2(sx+sw*0.66,yo+4),Vector2(sx+sw-2,yo-3)]),c1,2.6,true)
			h.draw_polyline(PackedVector2Array([Vector2(sx+2,sy+sh*0.62),Vector2(sx+sw*0.45,sy+sh*0.36),Vector2(sx+sw-2,sy+sh*0.58)]),c2,1.6,true)
		10:
			# 24k Engraved Gold sheen bar.
			h.draw_colored_polygon(PackedVector2Array([Vector2(sx,sy+sh),Vector2(sx+sw*0.32,sy),Vector2(sx+sw*0.76,sy),Vector2(sx+sw*0.44,sy+sh)]),c1)
			h.draw_colored_polygon(PackedVector2Array([Vector2(sx+sw*0.48,sy+sh),Vector2(sx+sw*0.72,sy),Vector2(sx+sw*0.86,sy),Vector2(sx+sw*0.62,sy+sh)]),c2)
			h.draw_polyline(PackedVector2Array([Vector2(sx+4,sy+sh*0.68),Vector2(sx+sw*0.38,sy+sh*0.34),Vector2(sx+sw*0.72,sy+sh*0.64),Vector2(sx+sw-4,sy+sh*0.32)]),c0,1.2,true)
		11:
			# Faceted Diamond mosaic + 24k gold trim + sparkle star.
			h.rect(sx,sy,sw,sh,c1)
			for di in 4:
				var dx=sx+sw*(0.16+di*0.23)
				var dy=sy+sh*(0.42 if di%2==0 else 0.58)
				h.diamond(Vector2(dx,dy),minf(8.5,sh*0.36),Color("ffffff") if not locked else c1)
				h.draw_polyline(PackedVector2Array([Vector2(dx,dy-6),Vector2(dx+6,dy),Vector2(dx,dy+6),Vector2(dx-6,dy),Vector2(dx,dy-6)]),c0,1.0,true)
			h.rect(sx,sy+sh-4.0,sw,4.0,c2)
			if not locked:
				var sc=Vector2(sx+sw*0.76,sy+sh*0.28)
				h.draw_line(sc+Vector2(-5,0),sc+Vector2(5,0),Color.WHITE,1.4,true)
				h.draw_line(sc+Vector2(0,-5),sc+Vector2(0,5),Color.WHITE,1.4,true)
	h.draw_rect(Rect2(sx,sy,sw,sh),Color(1,1,1,0.22),false,1.0)

static func _stat_delta_chips(w_id:int,eq_load:Dictionary,prev_load:Dictionary) -> Array:
	var a=Arsenal.aggregate(w_id,eq_load)
	var b=Arsenal.aggregate(w_id,prev_load)
	var out=[]
	var pct_specs=[
		["dmg_mul","SCHADEN",false],
		["rpm_mul","FEUERRATE",false],
		["spread_mul","STREUUNG",true],
		["hip_spread_mul","HÜFTE",true],
		["recoil_mul","RÜCKSTOSS",true],
		["ads_mul","ADS",false],
		["reload_mul","NACHLADEN",true],
		["mag_mul","MAGAZIN",false],
		["head_mul","KOPF",false],
		["long_dmg_mul","FERN",false]
	]
	for sp in pct_specs:
		var k=sp[0]
		var va=float(a[k]); var vb=float(b[k])
		if absf(vb-va)<0.005: continue
		var diff=roundi((vb/maxf(0.01,va)-1.0)*100.0)
		if diff==0: continue
		var good=(diff<0) if bool(sp[2]) else (diff>0)
		var sym="▲" if good else "▼"
		var sgn="+" if diff>0 else ""
		out.append([sym+" "+sgn+str(diff)+"% "+sp[1],1 if good else -1])
	var dp=int(b.pierce_add)-int(a.pierce_add)
	if dp!=0:
		out.append([("▲ +" if dp>0 else "▼ ")+str(dp)+" DURCHSCHLAG",1 if dp>0 else -1])
	if bool(b.suppressed)!=bool(a.suppressed):
		out.append(["◆ GEDÄMPFT" if b.suppressed else "▼ UNGEDÄMPFT",0 if b.suppressed else -1])
	if bool(b.has_laser)!=bool(a.has_laser):
		out.append(["◆ TAKTIK-LASER" if b.has_laser else "▼ OHNE LASER",0 if b.has_laser else -1])
	return out

static func _bar_delta_text(idx:int,eq_st:Dictionary,pr_st:Dictionary) -> Array:
	# Returns [delta_label, sign] where sign is 1 (good), -1 (bad), 0 (none).
	var di=roundi(float(pr_st.get("raw",0.0)))-roundi(float(eq_st.get("raw",0.0)))
	if di==0: return ["",0]
	var unit="%" if idx>=2 else ""
	return [("▲+" if di>0 else "▼")+str(di)+unit,1 if di>0 else -1]

static func draw_editor(h,g):
	var t=h.theme(g)
	var mouse=h.mouse_pos()
	var left_edge=-h.ui_offset.x
	var right_edge=1280.0+h.ui_offset.x
	var mx=left_edge+42.0
	var w_id=g.editor_weapon
	var w_xp=int(g.weapon_xp.get(w_id,0))
	var w_prog=Arsenal.xp_progress(w_xp)
	var active_load=g.weapon_loadout(w_id)
	var eq_count=Arsenal.equipped_count(active_load)
	var avail_count=Arsenal.available_slots(w_id).size()
	# Open cinematic workshop framing scrims (left, top, bottom) leaving center 3D weapon showcase completely unobstructed!
	for i in 46:
		h.rect(left_edge+i*8.0,-h.ui_offset.y,8.0,h.vp_size.y,Color(.006,.010,.016,.84*(1.0-smoothstep(10.,45.,float(i)))))
	for ti in 14:
		var ta=0.72*(1.0-smoothstep(0.,13.,float(ti)))
		h.rect(left_edge,-h.ui_offset.y+ti*8.0,h.vp_size.x,8.0,Color(.006,.010,.016,ta))
	for bi in 30:
		var ba=0.90*(1.0-smoothstep(2.,29.,float(bi)))
		h.rect(left_edge,h.vp_size.y-h.ui_offset.y-(bi+1)*8.0,h.vp_size.x,8.0,Color(.006,.010,.016,ba))
	# Top-left header matching Main Menu visual identity.
	h._draw_sector_badge(mx+20.0,44.0,t)
	h._tracked_txt(mx+52.0,50.0,"NACHTSCHICHT  /  ZEUGHAUS",13,Color("c4d4e2"),h.mono,3.0)
	h.ink(mx-2.0,126.0,"WAFFEN-EDITOR",68,Color("f4f1ea"),h.heading)
	h.rect(mx,138.0,126.0,3.0,t.accent)
	# Top-right Weapon Switcher & Level/XP strip.
	var lvl_w=176.0
	var lvl_x=right_edge-42.0-lvl_w
	h._tracked_txt(lvl_x,50.0,"LEVEL %d / %d"%[w_prog.level,Arsenal.MAX_LEVEL],13,Color("d4dfe8"),h.mono,2.0)
	h.rect(lvl_x,64.0,lvl_w,5.0,Color(1.0,1.0,1.0,0.16))
	var xp_ratio=1.0 if w_prog.maxed else clampf(float(w_prog.cur)/maxf(1.0,float(w_prog.need)),0.0,1.0)
	h.rect(lvl_x,64.0,lvl_w*xp_ratio,5.0,t.accent)
	var xp_sub="MAX LEVEL" if w_prog.maxed else ("%d / %d XP"%[w_prog.cur,w_prog.need])
	h.txt(lvl_x+lvl_w,84.0,xp_sub,11,t.muted,h.mono,1)
	var div_x=lvl_x-24.0
	h.rect(div_x,34.0,1.0,54.0,Color(1.0,1.0,1.0,0.28))
	var wsel_w=246.0
	var wsel_x=div_x-18.0-wsel_w
	# Clickable weapon class label above weapon name.
	var cls_r=Rect2(wsel_x+24.0,24.0,wsel_w-48.0,22.0)
	var cls_hov=cls_r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
	var cls_name=R.CLASS_NAMES[R.gun(w_id).group].to_upper()
	h._tracked_txt(wsel_x+wsel_w*0.5,41.0,cls_name,12,t.accent if cls_hov else Color("b4c4d0"),h.mono,2.4,0.5)
	h.buttons.append([cls_r,"ed_grp_cycle"])
	# Big bold weapon name flanked by clickable < and > arrows.
	var wpn_r=Rect2(wsel_x,46.0,wsel_w,44.0)
	var wpn_hov=wpn_r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
	var w_title=R.NAMES[w_id].to_upper()
	var w_fsz=h.fit_size(w_title,wsel_w-44.0,42,24,h.heading)
	h.ink(wsel_x+wsel_w*0.5,82.0,w_title,w_fsz,Color("f4f1ea").lerp(t.accent,0.35 if wpn_hov else 0.0),h.heading,0.5)
	var al_c=t.accent if (wpn_hov and mouse.x<wsel_x+wsel_w*0.38) else Color(1,1,1,0.72)
	var ar_c=t.accent if (wpn_hov and mouse.x>=wsel_x+wsel_w*0.38) else Color(1,1,1,0.72)
	h.draw_polyline(PackedVector2Array([Vector2(wsel_x+14,61),Vector2(wsel_x+8,67),Vector2(wsel_x+14,73)]),al_c,2.0,true)
	h.draw_polyline(PackedVector2Array([Vector2(wsel_x+wsel_w-14,61),Vector2(wsel_x+wsel_w-8,67),Vector2(wsel_x+wsel_w-14,73)]),ar_c,2.0,true)
	h.buttons.append([wpn_r,"ed_wpn_cycle"])
	# Starter pistol selection pill right below top-right header when viewing a starter pistol (0..4).
	if w_id<5:
		var unlocked_start=w_id<g.unlocked()
		var is_start=g.starter==w_id
		var sp_x=wsel_x+16.0
		var sp_y=94.0
		var sp_w=wsel_w-32.0
		if unlocked_start:
			h.tab_btn(sp_x,sp_y,sp_w,28,"★ AKTIVE STARTWAFFE" if is_start else "ALS STARTWAFFE WÄHLEN","ed_starter",is_start,"",t)
		else:
			h.rect(sp_x,sp_y,sp_w,26,Color(0.06,0.09,0.12,0.76))
			h.txt(sp_x+sp_w*0.5,sp_y+17,"STARTWAFFE AB WELLE %d"%(w_id*5),11,t.muted,h.mono,0.5)
	# Left Sidebar: AUFSÄTZE 3/6 + 6 attachment slots + TARNUNG + PACK-A-PUNCH.
	var sw_col=244.0
	h._tracked_txt(mx,172.0,"AUFSÄTZE",13,Color("d4dfe8"),h.mono,2.4)
	h.txt(mx+sw_col,172.0,"%d/%d"%[eq_count,avail_count],14,Color("c8d6e0"),h.mono,1)
	h.rect(mx,182.0,sw_col,1.0,Color(1.0,1.0,1.0,0.28))
	for s_idx in Arsenal.SLOTS.size():
		var sl=Arsenal.SLOTS[s_idx]
		var sl_avail=Arsenal.slot_available(w_id,sl)
		var eq_opt=Arsenal.option_by_id(w_id,sl,active_load[sl])
		var sub_lbl=eq_opt.name if sl_avail else "Nicht verfügbar"
		var sy=192.0+s_idx*50.0
		_editor_slot_row(h,mx,sy,sw_col,44.0,sl,Arsenal.SLOT_NAMES[sl].to_upper(),sub_lbl,g.editor_slot==sl,sl_avail,t)
		if s_idx<Arsenal.SLOTS.size()-1 and g.editor_slot!=sl and g.editor_slot!=Arsenal.SLOTS[s_idx+1]:
			h.rect(mx,sy+47.0,sw_col,1.0,Color(1.0,1.0,1.0,0.14))
	h.rect(mx,494.0,sw_col,1.0,Color(1.0,1.0,1.0,0.26))
	var active_camo_id=g.weapon_camo(w_id)
	var active_pap=clampi(int(active_load.get("pap_skin",2 if active_load.fracture else 1)),0,3)
	var active_dark=bool(active_load.get("pap_dark",false))
	var pap_sub=Arsenal.PAP_SKIN_NAMES[active_pap]+((" · Dunkel" if active_dark else " · Hell") if active_pap>0 else "")
	_editor_slot_row(h,mx,504.0,sw_col,42.0,"camo","TARNUNG",Arsenal.camo_by_id(active_camo_id).name,g.editor_slot=="camo",true,t)
	_editor_slot_row(h,mx,552.0,sw_col,42.0,"pap","PACK-A-PUNCH",pap_sub,g.editor_slot=="pap",true,t)
	# Live 3D callout pointer on the weapon for the selected or hovered attachment slot.
	if g.editor_slot in Arsenal.SLOTS and Arsenal.slot_available(w_id,g.editor_slot):
		var anchor_pt=g.editor_slot_screen_pos(g.editor_slot)
		var show_id=g.editor_att_hover if g.editor_att_hover>=0 else int(active_load[g.editor_slot])
		var active_opt=Arsenal.option_by_id(w_id,g.editor_slot,show_id)
		var is_prev_locked=active_opt.req>w_prog.level
		if anchor_pt.x>mx+sw_col+20.0 and anchor_pt.x<right_edge-110.0 and anchor_pt.y>118.0 and anchor_pt.y<478.0:
			var call_lbl=active_opt.name.to_upper()+("  ·  VORSCHAU (LVL %d)"%active_opt.req if is_prev_locked else ("  ·  VORSCHAU" if g.editor_att_hover>=0 and g.editor_att_hover!=int(active_load[g.editor_slot]) else ""))
			var call_col=t.accent2 if (g.editor_att_hover>=0 and g.editor_att_hover!=int(active_load[g.editor_slot])) else t.accent
			var clw=maxf(88.0,h.mono.get_string_size(call_lbl,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+call_lbl.length()*1.4+22.0)
			var dir_x=1.0 if anchor_pt.x<right_edge-clw-70.0 else -1.0
			var elbow=anchor_pt+Vector2(26.0*dir_x,-28.0)
			var tail=elbow+Vector2(clw*dir_x,0.0)
			h.draw_circle(anchor_pt,4.2,call_col)
			h.draw_circle(anchor_pt,2.0,DARK)
			h.draw_polyline(PackedVector2Array([anchor_pt,elbow,tail]),call_col,1.6,true)
			var tx0=minf(elbow.x,tail.x)+4.0
			h._tracked_txt(tx0,elbow.y-6.0,call_lbl,12,call_col,h.mono,1.4)
	# Bottom-Right WAFFENWERTE panel (anchored to right_edge) + Bottom-Center Option Card Tray.
	var stats_w=296.0
	var stats_x=right_edge-42.0-stats_w
	var tray_x=mx+sw_col+32.0
	var tray_w=maxf(380.0,stats_x-28.0-tray_x)
	var tray_y=528.0
	var card_h=114.0
	var hovered_opt=null
	g.editor_hover=-1
	if g.editor_slot not in Arsenal.SLOTS and g.editor_att_hover!=-1:
		g.call_deferred("set_editor_att_hover",-1)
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
			var hover=r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
			if hover: hover_cid=ci
			var prog=g.camo_progress(w_id,ci)
			var unl=prog.unlocked
			var eq=active_camo_id==ci
			var is_mastery=(ci>=Arsenal.CAMO_GOLD)
			var bg_a=0.92 if (hover or eq) else 0.78
			h.rect(cx,cy,cw,ch,Color(0.055,0.048,0.028,bg_a) if is_mastery and unl else Color(0.036,0.058,0.084,bg_a))
			var bcol=t.accent if eq else (Color("8cf0ff") if (ci==Arsenal.CAMO_DIAMOND and hover) else (Color(1,1,1,0.62) if hover else (Color(t.accent.r,t.accent.g,t.accent.b,0.52) if (is_mastery and unl) else Color(1,1,1,0.20 if unl else 0.11))))
			h.draw_rect(r,bcol,false,2.3 if eq else 1.2)
			_draw_camo_swatch(h,ci,cx+6.0,cy+6.0,cw-12.0,30.0,not unl)
			if eq:
				h.draw_polyline(PackedVector2Array([Vector2(cx+cw-16,cy+12),Vector2(cx+cw-12,cy+16),Vector2(cx+cw-7,cy+9)]),t.accent,2.2,true)
			elif not unl:
				var lock_txt="%d/%d"%[prog.cur,prog.goal] if prog.goal>1 else "LOCK"
				var lw_p=h.mono.get_string_size(lock_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x+8.0
				h.rect(cx+cw-6.0-lw_p,cy+8.0,lw_p,13.0,Color(0.02,0.03,0.04,0.88))
				h.txt(cx+cw-6.0-lw_p*0.5,cy+17.5,lock_txt,9,Color("ff8c6a") if ci<Arsenal.CAMO_GOLD else t.accent,h.mono,0.5)
			var cname=Arsenal.CAMOS[ci].name
			var ncol=t.accent if eq else ((Color("ffe074") if ci==Arsenal.CAMO_GOLD else Color("b8f0ff")) if (is_mastery and unl) else (Color("edf2f6") if unl else Color("6f818e")))
			h.txt(cx+cw*0.5,cy+ch-7.0,cname,h.fit_size(cname,cw-8.0,11,9,h.font),ncol,h.font,0.5)
			h.buttons.append([r,"ed_camo_pick/"+str(ci)])
		if hover_cid!=g.editor_camo_hover:
			g.call_deferred("set_editor_camo_hover",hover_cid)
		# Header readout: inspected camo name + challenge requirement & progress + Test-Account toggle.
		var inspect_cid=hover_cid if hover_cid>=0 else active_camo_id
		var iprog=g.camo_progress(w_id,inspect_cid)
		var ispec=Arsenal.camo_by_id(inspect_cid)
		var head_l=ispec.name.to_upper()+"  ·  "+("FREIGESCHALTET" if iprog.unlocked else iprog.text)
		var acc_btn_w=138.0
		h._tracked_txt(tray_x,512.0,head_l,h.fit_size(head_l,tray_w-acc_btn_w-16.0,11,9,h.mono),Color("52e596") if iprog.unlocked else t.accent,h.mono,1.4)
		var ta_r=Rect2(tray_x+tray_w-acc_btn_w,496.0,acc_btn_w,22.0)
		var ta_hov=ta_r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
		h.rect(ta_r.position.x,ta_r.position.y,ta_r.size.x,ta_r.size.y,t.accent if g.test_account else Color(0.04,0.065,0.09,0.88))
		h.draw_rect(ta_r,t.accent if (g.test_account or ta_hov) else Color(1,1,1,0.24),false,1.1)
		h.txt(ta_r.get_center().x,511.0,"TEST-ACCOUNT: AN" if g.test_account else "TEST-ACCOUNT",10,DARK if g.test_account else (t.accent if ta_hov else Color("9fb2c0")),h.mono,0.5)
		h.buttons.append([ta_r,"ed_test_account"])
	elif g.editor_slot=="pap":
		var applied=Time.get_ticks_msec()<g.finish_applied_until
		var pv=g.editor_element
		var pv2=g.editor_element2 if (pv>=0 and g.editor_element2!=pv) else -1
		var el_lbl=(R.ELEMENTS[pv] if pv>=0 else "Aus")
		var el2_lbl=(R.ELEMENTS[pv2] if (pv>=0 and pv2>=0) else "Aus")
		var hdr_all_w=116.0
		var hdr_plain_w=112.0
		var hdr_dark_w=112.0
		var hdr_right=tray_x+tray_w
		var all_r=Rect2(hdr_right-hdr_all_w,496.0,hdr_all_w,22.0)
		var plain_r=Rect2(all_r.position.x-8.0-hdr_plain_w,496.0,hdr_plain_w,22.0)
		var dark_r=Rect2(plain_r.position.x-8.0-hdr_dark_w,496.0,hdr_dark_w,22.0)
		h._tracked_txt(tray_x,512.0,"PACK-A-PUNCH",h.fit_size("PACK-A-PUNCH",dark_r.position.x-tray_x-10.0,12,9,h.mono),Color("d4dfe8"),h.mono,1.8)
		var dk_hov=dark_r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
		h.rect(dark_r.position.x,dark_r.position.y,dark_r.size.x,dark_r.size.y,t.accent if active_dark else Color(0.04,0.065,0.09,0.88))
		h.draw_rect(dark_r,t.accent if (active_dark or dk_hov) else Color(1,1,1,0.24),false,1.1)
		h.txt(dark_r.get_center().x,511.0,"STIL: DUNKEL" if active_dark else "STIL: HELL",10,DARK if active_dark else (t.accent if dk_hov else Color("9fb2c0")),h.mono,0.5)
		h.buttons.append([dark_r,"ed_pap_dark"])
		var pl_hov=plain_r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
		var pl_sel=pv<0
		h.rect(plain_r.position.x,plain_r.position.y,plain_r.size.x,plain_r.size.y,Color("7a8b96") if pl_sel else Color(0.04,0.065,0.09,0.88))
		h.draw_rect(plain_r,t.accent if (pl_sel or pl_hov) else Color(1,1,1,0.24),false,1.1)
		h.txt(plain_r.get_center().x,511.0,"UNGESCHMIEDET",10,DARK if pl_sel else (t.accent if pl_hov else Color("9fb2c0")),h.mono,0.5)
		h.buttons.append([plain_r,"ed_plain"])
		var al_hov=all_r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
		h.rect(all_r.position.x,all_r.position.y,all_r.size.x,all_r.size.y,t.accent if applied else Color(0.04,0.065,0.09,0.88))
		h.draw_rect(all_r,t.accent if (applied or al_hov) else Color(1,1,1,0.24),false,1.1)
		h.txt(all_r.get_center().x,511.0,"AKTUALISIERT" if applied else ("FÜR ALLE (%d)"%R.NAMES.size()),10,DARK if applied else (t.accent if al_hov else Color("9fb2c0")),h.mono,0.5)
		h.buttons.append([all_r,"ed_all_finishes"])
		var pap_cards=[
			["Galaxy","PaP-Tarnung","ed_pap/1",active_pap==1,Color("6e52d8")],
			["Energierisse","PaP-Tarnung","ed_pap/2",active_pap==2,Color("ff8538")],
			["Hochspannung","TITAN-Skin","ed_pap/3",active_pap==3,Color("32e9ff")],
			["Ohne PaP-Skin","Eigene Tarnung","ed_pap/0",active_pap==0,Color("52e596")],
			["Element 1",el_lbl,"ed_element",pv>=0,Color(R.TINT[maxi(0,pv)]) if pv>=0 else Color("5aa8c8")],
			["Overclock 2.",el2_lbl,"ed_element2",pv>=0 and pv2>=0,Color(R.TINT[maxi(0,pv2)]) if (pv>=0 and pv2>=0) else Color("627684")]
		]
		var gap=8.0
		var cw=(tray_w-(pap_cards.size()-1)*gap)/float(pap_cards.size())
		for pi in pap_cards.size():
			var pc=pap_cards[pi]
			var cx=tray_x+pi*(cw+gap)
			var r=Rect2(cx,tray_y,cw,card_h)
			var hover=r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
			var sel=bool(pc[3])
			h.rect(cx,tray_y,cw,card_h,Color(0.04,0.065,0.092,0.82 if not hover else 0.92))
			h.draw_rect(r,t.accent if sel else (Color(1,1,1,0.55) if hover else Color(1,1,1,0.22)),false,2.4 if sel else 1.2)
			var ac:Color=pc[4]
			h.rect(cx+12,tray_y+24,cw-24,36,Color(ac.r*0.28,ac.g*0.28,ac.b*0.28,0.9))
			h.draw_rect(Rect2(cx+12,tray_y+24,cw-24,36),ac,false,1.5)
			if pi==0:
				for si in 5: h.draw_circle(Vector2(cx+20+si*(cw-40)*0.24,tray_y+36+((si*13)%16)),1.8,Color("b8a8ff"))
			elif pi==1:
				h.draw_polyline(PackedVector2Array([Vector2(cx+18,tray_y+54),Vector2(cx+cw*0.45,tray_y+38),Vector2(cx+cw*0.62,tray_y+46),Vector2(cx+cw-18,tray_y+30)]),ac,2.2,true)
			elif pi==2:
				h.draw_polyline(PackedVector2Array([Vector2(cx+16,tray_y+52),Vector2(cx+cw*0.38,tray_y+34),Vector2(cx+cw*0.62,tray_y+50),Vector2(cx+cw-16,tray_y+31)]),Color("32e9ff"),2.0,true)
				h.draw_polyline(PackedVector2Array([Vector2(cx+16,tray_y+32),Vector2(cx+cw*0.40,tray_y+50),Vector2(cx+cw*0.64,tray_y+34),Vector2(cx+cw-16,tray_y+52)]),Color("ff8722"),1.8,true)
			elif pi==3:
				_draw_camo_swatch(h,active_camo_id,cx+16,tray_y+28,cw-32,28,false)
			elif pi==4:
				h.diamond(Vector2(cx+cw*0.5,tray_y+42),9.0,ac)
			else:
				if pv>=0 and pv2>=0:
					h.diamond(Vector2(cx+cw*0.5-6.0,tray_y+42),7.5,Color(R.TINT[pv]))
					h.diamond(Vector2(cx+cw*0.5+6.0,tray_y+42),7.5,Color(R.TINT[pv2]))
				else:
					h.diamond(Vector2(cx+cw*0.5,tray_y+42),8.0,ac)
			if sel:
				h.draw_polyline(PackedVector2Array([Vector2(cx+cw-17,tray_y+13),Vector2(cx+cw-12,tray_y+18),Vector2(cx+cw-6,tray_y+9)]),t.accent,2.2,true)
			h.txt(cx+cw*0.5,tray_y+card_h-28,pc[0],h.fit_size(pc[0],cw-10,13,9,h.font),t.accent if sel else LIGHT,h.font,0.5)
			h.txt(cx+cw*0.5,tray_y+card_h-11,pc[1],h.fit_size(pc[1],cw-10,10,8,h.font),t.muted,h.font,0.5)
			h.buttons.append([r,pc[2]])
	else:
		var slot_title=Arsenal.SLOT_NAMES[g.editor_slot].to_upper()+" AUSWÄHLEN"
		h._tracked_txt(tray_x,514.0,slot_title,13,Color("d4dfe8"),h.mono,2.4)
		var opts=Arsenal.options_for(w_id,g.editor_slot)
		var slot_usable=Arsenal.slot_available(w_id,g.editor_slot)
		if not slot_usable:
			h.rect(tray_x,tray_y,tray_w,card_h,Color(0.04,0.065,0.092,0.78))
			h.draw_rect(Rect2(tray_x,tray_y,tray_w,card_h),Color(1,1,1,0.20),false,1.2)
			h.txt(tray_x+20,tray_y+38,Arsenal.SLOT_NAMES[g.editor_slot].to_upper()+"  ·  NICHT VERFÜGBAR",20,t.muted,h.heading)
			h.draw_multiline_string(h.font,Vector2(tray_x+20,tray_y+64),Arsenal.slot_lock_reason(w_id,g.editor_slot),HORIZONTAL_ALIGNMENT_LEFT,tray_w-40,14,-1,t.text)
		else:
			var n_opts=opts.size()
			var gap=10.0
			var cw=minf(138.0,(tray_w-(n_opts-1)*gap)/float(maxi(1,n_opts)))
			var hover_aid=-1
			for o_idx in n_opts:
				var opt=opts[o_idx]
				var cx=tray_x+o_idx*(cw+gap)
				var r=Rect2(cx,tray_y,cw,card_h)
				var hover=r.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
				if hover:
					g.editor_hover=opt.id
					hover_aid=opt.id
					hovered_opt=opt
				var unl=opt.req<=w_prog.level
				var eq=active_load[g.editor_slot]==opt.id
				h.rect(cx,tray_y,cw,card_h,Color(0.04,0.065,0.092,0.88 if (eq or hover) else 0.72))
				var bcol=t.accent if eq else (t.accent2 if (hover and not unl) else (Color(1,1,1,0.68) if hover else Color(1,1,1,0.22 if unl else 0.12)))
				h.draw_rect(r,bcol,false,2.5 if eq else (1.8 if hover else 1.2))
				_draw_attachment_thumb(h,g.editor_slot,opt.id,cx+cw*0.5,tray_y+46.0,t.accent,not unl)
				if eq:
					h.draw_polyline(PackedVector2Array([Vector2(cx+cw-19,tray_y+14),Vector2(cx+cw-14,tray_y+19),Vector2(cx+cw-7,tray_y+10)]),t.accent,2.3,true)
				elif not unl:
					h.txt(cx+cw-8,tray_y+18,"LVL %d"%opt.req,10,t.danger,h.mono,1)
					if hover:
						h.txt(cx+7,tray_y+18,"VORSCHAU",9,t.accent2,h.mono)
				h.txt(cx+cw*0.5,tray_y+card_h-13,opt.name,h.fit_size(opt.name,cw-12,14,10,h.font),t.accent if eq else (LIGHT if unl else (t.accent2 if hover else t.muted)),h.font,0.5)
				h.buttons.append([r,"ed_att/"+str(opt.id)])
			if hover_aid!=g.editor_att_hover:
				g.call_deferred("set_editor_att_hover",hover_aid)
			# Crisp pro/con numeric delta chips (or attachment description) & strip button along the tray header line.
			var show_opt=hovered_opt if hovered_opt!=null else Arsenal.option_by_id(w_id,g.editor_slot,active_load[g.editor_slot])
			var strip_w=112.0 if eq_count>0 else 0.0
			var title_end=tray_x+h.mono.get_string_size(slot_title,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+slot_title.length()*2.4+16.0
			var desc_end=tray_x+tray_w-strip_w-10.0
			var desc_space=desc_end-title_end
			var cmp_load=active_load.duplicate()
			if hovered_opt!=null: cmp_load[g.editor_slot]=hovered_opt.id
			var chips=_stat_delta_chips(w_id,active_load,cmp_load) if hovered_opt!=null and hovered_opt.id!=int(active_load[g.editor_slot]) else []
			if not chips.is_empty() and desc_space>90.0:
				var cx_chip=title_end
				for ch in chips:
					var lbl=String(ch[0])
					var sgn=int(ch[1])
					var cw_c=h.mono.get_string_size(lbl,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x+12.0
					if cx_chip+cw_c>desc_end: break
					var cc=Color("52e596") if sgn>0 else (t.danger if sgn<0 else t.accent2)
					h.rect(cx_chip,499.0,cw_c,19.0,Color(cc.r,cc.g,cc.b,0.14))
					h.draw_rect(Rect2(cx_chip,499.0,cw_c,19.0),Color(cc.r,cc.g,cc.b,0.55),false,1.0)
					h.txt(cx_chip+6.0,512.0,lbl,10,cc,h.mono)
					cx_chip+=cw_c+6.0
			elif desc_space>90.0:
				var desc_one=show_opt.desc.replace("\n"," · ")
				h.txt(title_end,514.0,desc_one,h.fit_size(desc_one,desc_space,12,9,h.font),t.accent2 if hovered_opt!=null else t.muted,h.font)
			if eq_count>0:
				var sr=Rect2(tray_x+tray_w-strip_w,498.0,strip_w,22.0)
				var shov=sr.has_point(mouse) if g.pad_index<0 else h.buttons.size()==g.pad_index
				h.txt(tray_x+tray_w,514.0,"ALLE ENTFERNEN",11,t.danger if shov else Color("8ea0ae"),h.mono,1)
				h.buttons.append([sr,"ed_strip"])
	# Bottom-Right WAFFENWERTE panel (5 clean bars + live numeric values & hover comparison deltas!).
	var preview_load=active_load.duplicate()
	var comparing=false
	if hovered_opt!=null and g.editor_slot in Arsenal.SLOTS:
		preview_load[g.editor_slot]=hovered_opt.id
		comparing=hovered_opt.id!=int(active_load[g.editor_slot])
	var base_gun=R.gun(w_id)
	var dmg_mul_cls=g.career.damage_multiplier(base_gun.group)
	var eq_bars=Arsenal.stat_bars(base_gun,active_load,dmg_mul_cls)
	var bars=Arsenal.stat_bars(base_gun,preview_load,dmg_mul_cls)
	h.rect(stats_x-16.0,502.0,1.0,142.0,Color(1.0,1.0,1.0,0.26))
	h._tracked_txt(stats_x,514.0,"WAFFENWERTE",13,Color("d4dfe8"),h.mono,2.4)
	if bars.size()>=6:
		var mag_col=t.accent2 if (comparing and bars[5].text!=eq_bars[5].text) else Color("9fb2c0")
		h.txt(stats_x+stats_w,514.0,"MAG "+bars[5].text,11,mag_col,h.mono,1)
	var stat_labels=["Schaden","Feuerrate","Präzision","Kontrolle","Mobilität"]
	var bar_x=stats_x+78.0
	var val_w=96.0
	var bar_w=stats_w-78.0-val_w-6.0
	for b_idx in mini(5,bars.size()):
		var st=bars[b_idx]
		var eq_st=eq_bars[b_idx]
		var by=538.0+b_idx*23.5
		h.txt(stats_x,by+4.0,stat_labels[b_idx],13,Color("dce4ea"),h.font)
		h.rect(bar_x,by-3.5,bar_w,6.5,Color(1.0,1.0,1.0,0.14))
		var ref_w=bar_w*(eq_st.cur if comparing else st.base)
		var cw2=bar_w*st.cur
		h.rect(bar_x,by-3.5,minf(ref_w,cw2),6.5,Color("eae6dc"))
		if cw2>ref_w+0.5: h.rect(bar_x+ref_w,by-3.5,cw2-ref_w,6.5,Color("52e596"))
		elif cw2<ref_w-0.5: h.rect(bar_x+cw2,by-3.5,ref_w-cw2,6.5,t.danger)
		var dt_info=_bar_delta_text(b_idx,eq_st,st) if comparing else ["",0]
		if dt_info[0]!="":
			var dcol=Color("52e596") if int(dt_info[1])>0 else t.danger
			h.txt(stats_x+stats_w,by+4.0,st.text+" "+dt_info[0],10,dcol,h.mono,1)
		else:
			h.txt(stats_x+stats_w,by+4.0,st.text,11,Color("9fb2c0"),h.mono,1)
	# Sleek bottom control bar matching mockup footer (Esc Zurück | Drehen | Zoom | R Ansicht zurücksetzen).
	h.rect(mx,666.0,right_edge-42.0-mx,1.0,Color(1.0,1.0,1.0,0.22))
	h._draw_editor_keycap(mx,692.0,"Esc","Zurück","ed_close",false,t)
	# Center mouse hints (purely informational, clean minimalist mouse icons).
	var mid_x=640.0
	h.draw_rect(Rect2(mid_x-96,681,12,18),Color("c8d4de"),false,1.4)
	h.draw_line(Vector2(mid_x-90,681),Vector2(mid_x-90,688),Color("c8d4de"),1.3,true)
	h.txt(mid_x-76,696,"Drehen",14,Color("c8d4de"),h.font)
	h.rect(mid_x-12,683,1.0,16.0,Color(1.0,1.0,1.0,0.32))
	h.draw_rect(Rect2(mid_x+6,681,12,18),Color("c8d4de"),false,1.4)
	h.rect(mid_x+11,684,2.5,5.0,t.accent)
	h.txt(mid_x+26,696,"Zoom",14,Color("c8d4de"),h.font)
	h._draw_editor_keycap(right_edge-42.0,692.0,"R","Ansicht zurücksetzen","ed_reset",true,t)

