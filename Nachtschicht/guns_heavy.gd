extends RefCounted

const H=preload("res://workshop.gd")
const P=preload("res://weapon_parts.gd")
const WS=preload("res://weapon_shell.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const I=Basis.IDENTITY
const V=H.VERTICAL
const S=H.SIDE
const D="11151a"
const G="353e46"
const L="78828b"
const A="e4ac59"
const C="c1cac5"
const B="1c2429"

static func heavy(m,bolt,pump,mag,g,spec,atts,ry,h):
	var l=g.length
	var style=spec.style
	var opt_id=int(atts.get("optic",0))
	var muz_id=int(atts.get("muzzle",0))
	var ub_id=int(atts.get("underbarrel",0))
	var mag_id=int(atts.get("magazine",0))
	var stock_id=int(atts.get("stock",0))
	var trim=spec.trim
	var end=.286
	var barrel_y=.008
	var ub_y=-.034
	var ub_z=-.40
	var side_x=.022
	var z_mag=.094 if spec.bullpup else -end+.056
	var rear_z=-.050
	var front_z=-l+.048
	var front_y=.020
	if style in ["pump","double_barrel","kar98"]:
		P.classic_trigger(m,-.060,-.031 if style=="pump" else -.028,trim,B,false)
	else:
		P.pistol_grip(m,spec,stock_id,false,-.032,-.020,.0)
	match style:
		# ---------------- Shotguns ----------------
		"pump":
			WS.append(m,"pump","frame")
			P.receiver_details(m,bolt,.022,.004,end,trim,"pump")
			P.barrel_with_crown(m,-.29,-l,.016,.015,spec.upper,"pump",muz_id,trim)
			var ext_tube=mag_id==2
			var tube_len=l*(.72 if ext_tube else .66)
			var tube_zc=-l*(.63 if ext_tube else .60)
			m.cyl(Vector3(0,-.026,tube_zc),.013,tube_len,B,H.STEEL,I,22,.0015)
			m.cyl(Vector3(0,-.026,-l*(.985 if ext_tube else .93)),.0145,.022,L,H.STEEL,I,20,.0015)
			if ext_tube:
				m.box(Vector3(0,-.005,-l*.92),Vector3(.028,.044,.014),G,H.STEEL,.003,I,.0015,2)
				m.ring(Vector3(0,-.026,-l*.95),.0152,.0132,.005,trim,H.BRASS,I,18)
			# Ventilated top rib + pillars seated cleanly onto barrel.
			m.box(Vector3(0,.034,-l*.65),Vector3(.011,.006,l*.58),G,H.STEEL,.0015)
			for j in 9: m.box(Vector3(0,.028,-end-.03-j*.042),Vector3(.009,.009,.011),D)
			# Blender 4.5 turned oiled-walnut corncob pump handle (separate AO batch).
			WS.append(pump,"pump","action")
			barrel_y=.016; ub_y=-.056; ub_z=-l*.655; front_z=-l+.026; front_y=.035; side_x=.024
		"origin12":
			WS.append(m,"origin12","frame")
			for j in 5: m.cyl(Vector3(.026,.008,-.35-j*.042),.006,.004,D,H.RUBBER,S,12)
			P.receiver_details(m,bolt,.024,.006,end,trim,"m4")
			P.barrel_with_crown(m,-.32,-l,.012,.016,B,"origin12",muz_id,trim)
			if mag_id==3: P.drum_mag(mag,z_mag,-.106,.066,.070,D,trim,false,-.030)
			else: P.curved_mag(mag,z_mag,-.032,.034,.074,8 if mag_id==2 else 6,.0,.0,D,trim,true,true,mag_id)
			barrel_y=.012; ub_y=-.020; ub_z=-.44; front_z=-.55; front_y=.034; side_x=.025
		"aa12":
			WS.append(m,"aa12","frame")
			P.receiver_details(m,bolt,.028,.010,end,trim,"scar")
			P.barrel_with_crown(m,-.42,-l,.012,.017,B,"aa12",muz_id,trim)
			if mag_id==1: P.curved_mag(mag,z_mag,-.032,.034,.074,6,.0,.0,D,trim,true,true,1)
			else: P.drum_mag(mag,z_mag,-.108,.076 if mag_id==2 else .068,.076,D,trim,false,-.030)
			barrel_y=.012; ub_y=-.038; ub_z=-.38; front_z=-.418; front_y=.048; side_x=.029
		"double_barrel":
			WS.append(m,"double_barrel","frame")
			WS.append(pump,"double_barrel","action")
			if muz_id>0: P.muzzle_attachment(pump,Vector3(0,.018,-l),.015,muz_id,trim,"double_barrel")
			if mag_id==2:
				# 4-shell leather side saddle on left receiver flank.
				m.box(Vector3(-.025,-.002,-.122),Vector3(.007,.052,.136),D,H.RUBBER,.003,I,.001,3)
				for i in 4:
					var q=Vector3(-.034,.000,-.074-.032*i)
					m.cyl(q,.0098,.058,"ac3023",H.ENAMEL,V,16,.001)
					m.cyl(q+U*.023,.0105,.014,A,H.BRASS,V,18,.0008)
					m.cyl(q+U*.031,.0112,.003,"dfb059",H.BRASS,V,18,.0008)
			barrel_y=.018; ub_y=-.042; ub_z=-.36; front_z=-l+.026; front_y=.033; side_x=.022
		"ksg":
			WS.append(m,"ksg","frame")
			P.barrel_with_crown(m,-.31,-l,.016,.015,spec.upper,"pump",muz_id,trim)
			WS.append(pump,"ksg","action")
			barrel_y=.016; ub_y=-.050; ub_z=-.43; front_z=-.308; front_y=.042; side_x=.028
		# ---------------- Assault Rifles ----------------
		"ak47":
			WS.append(m,"ak47","frame")
			P.receiver_details(m,bolt,.022,.000,end,trim,"ak47")
			P.barrel_with_crown(m,-.29,-l,.008,.011,B,"ak47",muz_id,trim)
			P.curved_mag(mag,z_mag,-.030,.028,.062,8,.14,.062,"2c2422",trim,false,true,mag_id)
			rear_z=-.135; front_z=-l+.040; front_y=.018; ub_y=-.026; ub_z=-.38; side_x=.022
		"scar":
			WS.append(m,"scar","frame")
			P.receiver_details(m,bolt,.024,.012,end,trim,"scar")
			P.barrel_with_crown(m,-.52,-l,.008,.011,B,"scar",muz_id,trim)
			P.curved_mag(mag,z_mag,-.032,.030,.070,6 if mag_id!=2 else 9,.0,.0,spec.body,trim,false,true,mag_id)
			front_z=-.526; front_y=.056; ub_z=-.41; ub_y=-.008; side_x=.024
		"kilo","m13":
			WS.append(m,style,"frame")
			if style=="m13":
				front_z=-.535; front_y=.032; ub_y=-.016; side_x=.024
			else:
				front_z=-.520; front_y=.032; ub_y=-.016; side_x=.022
			P.receiver_details(m,bolt,.023,.000,end,trim,style)
			P.barrel_with_crown(m,-.29,-l,.008,.0105,G,style,muz_id,trim)
			P.curved_mag(mag,z_mag,-.030,.028,.062,7,.09,.038,D,trim,true,true,mag_id)
			ub_z=-.41
		"ram7":
			WS.append(m,"ram7","frame")
			P.receiver_details(m,bolt,.023,.010,end,trim,"ram7")
			P.barrel_with_crown(m,-.34,-l,.010,.011,G,"ram7",muz_id,trim)
			P.curved_mag(mag,.092,-.028,.028,.062,7,.09,.038,D,trim,true,true,mag_id)
			front_z=-.405; front_y=.031; ub_z=-.33; ub_y=-.016; side_x=.022
		"m4":
			preload("res://m4_shell.gd").frame(m)
			P.receiver_details(m,bolt,.023,.000,end,trim,"m4")
			P.barrel_with_crown(m,-.29,-l,.008,.0105,G,"m4",muz_id,trim)
			P.curved_mag(mag,z_mag,-.032,.028,.062,7,.09,.038,D,trim,true,true,mag_id)
			front_z=-l+.088; front_y=.014; ub_z=-.40; ub_y=-.023; side_x=.022
		# ---------------- Snipers & DMR ----------------
		"ax50","hdr":
			WS.append(m,style,"frame")
			if style=="hdr":
				front_z=-.560; front_y=.034
			else:
				front_z=-.540; front_y=.034
			bolt.cyl(Vector3(0,.016,-.09),.011,.13,C,H.CHROME,I,18)
			bolt.rod(Vector3(.022,.012,-.070),Vector3(.056,-.028,-.050),.0065,L,H.STEEL,10)
			bolt.cyl(Vector3(.058,-.030,-.048),.012,.020,D,H.RUBBER,S,16,.0025)
			P.barrel_with_crown(m,-.32,-l,.008,.0145,B,style,muz_id,trim)
			P.curved_mag(mag,z_mag,-.034,.032,.072,5 if mag_id!=2 else 8,.0,.0,B,trim,false,true,mag_id)
			ub_z=-.44; ub_y=-.018; side_x=.024
		"kar98":
			WS.append(m,"kar98","frame")
			if opt_id>0:
				m.box(Vector3(0,ry-.002,-.120),Vector3(.028,.010,.135),B,H.STEEL,.002,I,.001,2)
			bolt.rod(Vector3(.018,.014,-.064),Vector3(.048,-.028,-.048),.0062,C,H.CHROME,10)
			bolt.cyl(Vector3(.050,-.030,-.046),.0095,.011,C,H.CHROME,S,14,.0035)
			P.barrel_with_crown(m,-.18,-l,.014,.0115,spec.upper,"kar98",muz_id,trim)
			if mag_id==2:
				# Historical extended Mauser trench box magazine below receiver floorplate.
				m.box(Vector3(0,-.056,-.156),Vector3(.028,.048,.072),B,H.STEEL,.003,I,.0015,3)
				m.box(Vector3(0,-.081,-.156),Vector3(.032,.006,.076),trim,H.BRASS,.002,I,.001,2)
			rear_z=-.18; front_z=-l+.042; front_y=.025; ub_z=-.44; ub_y=-.030; side_x=.020
		"ebr14":
			WS.append(m,"ebr14","frame")
			m.cyl(Vector3(0,-.016,-l*.58),.009,l*.46,L,H.STEEL,I,16)
			P.receiver_details(m,bolt,.023,.000,end,trim,"ebr14")
			P.barrel_with_crown(m,-.31,-l,.008,.0115,B,"ebr14",muz_id,trim)
			P.curved_mag(mag,z_mag,-.030,.028,.062,5,.06,.028,B,trim,false,true,mag_id)
			front_z=-.505; front_y=.030; ub_z=-.41; ub_y=-.025; side_x=.022
		# ---------------- LMGs ----------------
		"m249","pkm","holger":
			WS.append(m,style,"frame")
			if style=="holger":
				front_z=-.515; front_y=.033; side_x=.026
			else:
				WS.append(pump,style,"action")
				for j in 5: m.cyl(Vector3(.027,.010,-.33-j*.034),.006,.004,D,H.RUBBER,S,12)
				front_z=-l+.088; front_y=.022; side_x=.028
			if style=="m249" and ub_id!=4:
				for s in [-1,1]:
					m.rod(Vector3(s*.022,-.028,-.46),Vector3(s*.030,-.038,-.27),.0058,B,H.STEEL,10)
					m.box(Vector3(s*.031,-.038,-.26),Vector3(.013,.008,.015),D,H.RUBBER,.0015)
			P.receiver_details(m,bolt,.029,.002,end,trim,style)
			P.barrel_with_crown(m,-.31,-l,.008,.014,G,style,muz_id,trim)
			if style=="holger":
				if mag_id==1: P.curved_mag(mag,z_mag,-.034,.028,.062,7,.09,.038,D,trim,true,true,1)
				else: P.drum_mag(mag,z_mag,-.086,.060 if mag_id==2 else .054,.062,D,trim,true,-.028)
			elif mag_id==3:
				P.drum_mag(mag,z_mag,-.086,.054,.062,D,trim,true,-.028)
			else:
				var tin_c="465239" if style=="m249" else "3e4b3c"
				var mh=.118*(1.22 if mag_id==2 else (.84 if mag_id==1 else 1.0))
				mag.box(Vector3(.008,-.036-mh*.5,z_mag),Vector3(.112,mh,.102),tin_c,H.CLOTH if style=="m249" else H.STEEL,.012,I,.005,4)
				mag.box(Vector3(.008,-.044,z_mag),Vector3(.118,.028,.108),G,H.STEEL,.007,I,.003,3)
			ub_z=-.42; ub_y=-.022
		# ---------------- Specials ----------------
		"railgun":
			WS.append(m,"railgun","frame")
			P.receiver_details(m,bolt,.026,.004,end,trim,"m13")
			if muz_id>0: P.muzzle_attachment(m,Vector3(0,.008,-l),.016,muz_id,trim)
			P.curved_mag(mag,z_mag,-.032,.028,.062,6,.0,.0,B,spec.accent,true,false,mag_id)
			front_z=-.542; front_y=.032; ub_z=-.41; ub_y=-.018; side_x=.025
		"needler":
			WS.append(m,"needler","frame")
			# Angled dual-row glowing crystal flechette rack flanking top rail (keeps optics clear!).
			var needles=12 if mag_id==2 else 8
			var step_n=.018 if mag_id==2 else .026
			for j in needles:
				var side=-1. if j%2==0 else 1.
				var cb=Basis(Z,-side*.45)*Basis(X,-.38)
				var cp=Vector3(side*.022,.054,-.105-j*step_n)
				mag.cyl(cp,.0058,.062 if mag_id==2 else .056,spec.accent,H.LIGHT,cb,6)
				mag.ring(cp-cb.z*.014,.008,.0055,.007,trim,H.BRASS,cb,10)
			if muz_id>0: P.muzzle_attachment(m,Vector3(0,.008,-l),.018,muz_id,trim,"needler")
			front_z=-.395; front_y=.044; ub_z=-.36; ub_y=-.034; side_x=.024
		"flak":
			WS.append(m,"flak","frame")
			P.dial(m,Vector3(-.029,.014,-.14),Basis(U,-PI*.5),.016,.006,spec.accent)
			P.barrel_with_crown(m,-.31,-l,.012,.025,spec.upper,"flak",muz_id,trim)
			# Chunky 4-chamber (or 6-chamber) rotary flak drum!
			var flak_n=6 if mag_id==2 else 4
			var flak_r=.073 if mag_id==2 else .066
			var flak_ring=.039 if mag_id==2 else .034
			mag.cyl(Vector3(0,-.076 if mag_id==2 else -.074,z_mag),flak_r,.082,spec.body,H.STEEL,I,26,.005)
			mag.ring(Vector3(0,-.076 if mag_id==2 else -.074,z_mag),flak_r+.003,flak_r-.008,.006,trim,H.BRASS,I,26)
			for k in flak_n:
				var ang=k*TAU/flak_n+.4
				var sp=Vector3(cos(ang)*flak_ring,(-.076 if mag_id==2 else -.074)+sin(ang)*flak_ring,z_mag+.042)
				mag.cyl(sp,.014 if mag_id==2 else .016,.006,spec.accent,H.BRASS,I,14)
				mag.cyl(sp+Z*.0025,.0055,.003,C,H.CHROME,I,10)
			barrel_y=.012; front_z=-.506; front_y=.042; ub_z=-.40; ub_y=-.018; side_x=.028
	if style in ["ebr14","m249","needler","flak"]:
		bolt.rod(Vector3(-.022,.008,-.15),Vector3(-.048,.008,-.15),.005,L,H.STEEL,10)
		bolt.cyl(Vector3(-.048,.008,-.15),.009,.016,D,H.RUBBER,S,14,.002)
	if style in ["m249","pkm"]:
		P.rail_picatinny(pump,-.036,-.250,ry)
	elif style=="holger":
		P.rail_picatinny(m,-.060,-.294,ry,.028)
	elif style not in ["double_barrel","kar98"]:
		P.rail_picatinny(m,-.036,-minf(l-.16,.38),ry,.030)
	P.underbarrel_attachment(pump if style=="double_barrel" or (style in ["pump","ksg"] and ub_id!=3) else m,g,ub_id,ub_y,ub_z,side_x)
	if opt_id==0:
		var rear=pump if style in ["m249","pkm"] else m
		P.iron_sights(rear,rear_z,ry,front_z,front_y,h,style,trim,pump if style=="double_barrel" else m)
	return Vector3(side_x,ub_y,ub_z)
