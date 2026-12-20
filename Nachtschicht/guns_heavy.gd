extends RefCounted

const H=preload("res://workshop.gd")
const P=preload("res://weapon_parts.gd")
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
			# Classic sleek rounded M680 receiver + wood pump forend + 5-shell side saddle!
			m.loft_oct([
				[.004,.044,.040,-.034,.040,.008,.010],
				[-.296,.044,.040,-.034,.040,.008,.010]
			],spec.body,H.STEEL)
			for s in [-1,1]: m.box(Vector3(s*.012,.0375,-.146),Vector3(.0015,.003,.25),trim,H.BRASS)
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
			# Turned walnut pump handle with grooves and brass rings.
			var mid=Vector3(0,-.026,-l*.655)
			pump.turned(mid,I,[[.102,.018],[.086,.028,.35],[.062,.030],[-.078,.028],[-.100,.024],[-.106,.019]],spec.furniture,H.WOOD,28)
			for i in 10: pump.ring(mid+Z*(.058-i*.0125),.0305,.027,.0032,"381e16",H.WOOD,I,22)
			for s in [-1,1]: pump.ring(mid+Z*s*.090,.028,.022,.005,trim,H.BRASS,I,24)
			# 5-shell side saddle on left receiver flank.
			m.box(Vector3(-.025,.000,-.165),Vector3(.009,.056,.168),D,H.RUBBER,.003,I,.001,3)
			for i in 5:
				var q=Vector3(-.036,.002,-.098-.033*i)
				m.cyl(q,.0105,.064,"ac3023",H.ENAMEL,V,18,.001)
				m.cyl(q+U*.026,.0112,.016,A,H.BRASS,V,20,.0008)
				m.cyl(q+U*.035,.0122,.003,"dfb059",H.BRASS,V,20,.0008)
				m.cyl(q+U*.0368,.0040,.0012,C,H.CHROME,V,14)
			barrel_y=.016; ub_y=-.056; ub_z=-l*.655; front_z=-l+.026; front_y=.035; side_x=.024
		"origin12":
			m.loft_oct([
				[.004,.048,.044,-.034,.044,.005,.006],
				[-.328,.048,.044,-.034,.044,.005,.006]
			],spec.body,H.STEEL)
			m.box(Vector3(0,-.036,z_mag),Vector3(.052,.018,.092),D,H.STEEL,.004,I,.002,3) # Flared magwell collar
			P.handguard_quad(m,-.32,-.57,.008,.048,.052,spec.upper,D)
			for j in 5: m.cyl(Vector3(.026,.008,-.35-j*.042),.006,.004,D,H.RUBBER,S,12)
			P.receiver_details(m,bolt,.024,.006,end,trim,"m4")
			P.barrel_with_crown(m,-.32,-l,.012,.016,B,"origin12",muz_id,trim)
			if mag_id==3: P.drum_mag(mag,z_mag,-.106,.066,.070,D,trim,false,-.030)
			else: P.curved_mag(mag,z_mag,-.032,.034,.074,8 if mag_id==2 else 6,.0,.0,D,trim,true,true,mag_id)
			barrel_y=.012; ub_y=-.020; ub_z=-.44; front_z=-.55; front_y=.034; side_x=.025
		"aa12":
			# Monolithic JAK-12 polymer chassis reaching z=+0.185 (flush buttpad only in stock_assembly).
			m.extrude_side([
				[.184,.046],[-.428,.046],[-.442,.024],[-.434,-.036],[-.330,-.038],
				[-.100,-.032],[.020,-.032],[.056,-.062],[.184,-.078]
			],.028,spec.body,H.RUBBER,.0055)
			m.loft_oct([
				[.040,.048,.042,.018,.048,.004,.005],
				[-.426,.048,.042,.018,.048,.004,.005]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				for j in 5: m.box(Vector3(s*.029,.006,-.24-j*.034),Vector3(.003,.028,.012),D,H.RUBBER,.001)
				m.box(Vector3(s*.029,-.012,.04),Vector3(.003,.026,.18),D,H.RUBBER,.004)
				m.box(Vector3(s*.029,-.010,-.15),Vector3(.003,.012,.14),D,H.RUBBER,.003)
				m.box(Vector3(s*.029,.012,-.04),Vector3(.0025,.006,.42),spec.accent,H.BRASS)
				m.box(Vector3(s*.029,-.030,-.06),Vector3(.0025,.003,.32),B,H.RUBBER)
				m.screw(Vector3(s*.029,-.018,-.08),.0040,Basis(U,s*PI*.5),L)
				m.screw(Vector3(s*.029,-.018,.13),.0040,Basis(U,s*PI*.5),L)
			P.receiver_details(m,bolt,.028,.010,end,trim,"scar")
			P.barrel_with_crown(m,-.42,-l,.012,.017,B,"aa12",muz_id,trim)
			if mag_id==1: P.curved_mag(mag,z_mag,-.032,.034,.074,6,.0,.0,D,trim,true,true,1)
			else: P.drum_mag(mag,z_mag,-.108,.076 if mag_id==2 else .068,.076,D,trim,false,-.030)
			barrel_y=.012; ub_y=-.038; ub_z=-.38; front_z=-.418; front_y=.048; side_x=.029
		"double_barrel":
			# Classic break-action 725 receiver with brass engraved band & twin stacked barrels!
			m.extrude_side([
				[.004,.034],[-.224,.034],[-.232,.020],[-.228,-.036],[-.010,-.036],[.004,-.028]
			],.022,spec.body,H.STEEL,.0045)
			m.box(Vector3(0,-.002,-.116),Vector3(.046,.018,.148),trim,H.BRASS,.004,I,.0015,3)
			for s in [-1,1]: m.screw(Vector3(s*.0235,-.006,-.072),.0042,Basis(U,s*PI*.5),L)
			m.box(Vector3(0,.036,-.038),Vector3(.009,.008,.044),L,H.CHROME,.002,Basis(U,.15))
			var dlen=l-.215
			for by in [.018,-.014]:
				pump.cyl(Vector3(0,by,-.215-dlen*.5),.015,dlen,spec.upper,H.STEEL,I,26,.0015)
				pump.ring(Vector3(0,by,-.214),.015,.011,.004,L,H.STEEL,I,20)
				pump.cyl(Vector3(0,by,-.214),.011,.001,D,H.RUBBER,I,20)
				pump.ring(Vector3(0,by,-l-.002),.015,.0105,.008,L,H.STEEL,I,22)
			pump.box(Vector3(0,.002,-.215-dlen*.5),Vector3(.012,.018,dlen-.006),D,H.STEEL)
			# Sculpted tapered walnut forend hugging lower barrel.
			pump.loft_oct([
				[-.218,.038,.036,-.042,-.010,.008,.006],
				[-.440,.034,.032,-.038,-.012,.008,.006],
				[-.474,.026,.024,-.030,-.016,.006,.005]
			],spec.furniture,H.WOOD)
			for j in 7: pump.box(Vector3(0,-.042,-.24-j*.026),Vector3(.028,.003,.006),"381e16",H.WOOD)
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
			# Sleek KSG dual-tube bullpup chassis reaching z=+0.184 with cheek weld pad!
			m.extrude_side([
				[.184,.042],[-.316,.042],[-.326,.022],[-.322,-.038],[-.130,-.038],
				[-.060,-.028],[.040,-.028],[.064,-.062],[.184,-.074]
			],.028,spec.body,H.RUBBER,.0055)
			for s in [-1,1]:
				m.box(Vector3(s*.029,.008,-.05),Vector3(.003,.018,.34),D,H.RUBBER,.004)
				m.box(Vector3(s*.029,-.022,-.18),Vector3(.003,.014,.20),D,H.RUBBER,.003)
				m.box(Vector3(s*.029,.030,-.04),Vector3(.0025,.005,.38),spec.accent,H.BRASS)
				for dz in [-.22,-.06,.10]: m.screw(Vector3(s*.029,-.022,dz),.0040,Basis(U,s*PI*.5),L)
				for j in 4: m.box(Vector3(s*.030,.006,.02+j*.032),Vector3(.005,.028,.010),B,H.STEEL,.0015)
			m.box(Vector3(0,.044,.06),Vector3(.042,.009,.14),D,H.RUBBER,.003)
			P.barrel_with_crown(m,-.31,-l,.016,.015,spec.upper,"pump",muz_id,trim)
			m.box(Vector3(0,-.004,-l*.82),Vector3(.052,.054,.014),B,H.STEEL,.004,I,.002,3) # Dual-tube front clamp yoke
			for s in [-1,1]:
				m.cyl(Vector3(s*.016,-.022,-l*.61),.013,l*.62,B,H.STEEL,I,20,.0015)
				m.cyl(Vector3(s*.016,-.022,-l*.92),.014,.018,L,H.STEEL,I,16,.0015)
			pump.loft_oct([
				[-.340,.056,.050,-.048,-.008,.009,.007],
				[-.518,.054,.048,-.048,-.008,.009,.007]
			],D,H.RUBBER)
			for j in 8: pump.box(Vector3(0,-.049,-.36-j*.018),Vector3(.042,.004,.0055),G,H.RUBBER)
			barrel_y=.016; ub_y=-.050; ub_z=-.43; front_z=-.308; front_y=.042; side_x=.028
		# ---------------- Assault Rifles ----------------
		"ak47":
			m.extrude_side([
				[.004,.022],[-.288,.022],[-.288,-.032],[.004,-.032]
			],.022,spec.body,H.STEEL,.0035)
			m.loft_oct([
				[.002,.042,.034,.016,.044,.002,.008],
				[-.286,.042,.034,.016,.044,.002,.008]
			],spec.upper,H.STEEL)
			for j in 6: m.box(Vector3(0,.0445,-.04-j*.038),Vector3(.032,.0025,.008),D,H.STEEL,.0008)
			# Sculpted red-walnut AK lower & upper handguards with steel ferrules + 45° gas block!
			m.loft_oct([
				[-.286,.044,.040,-.026,.014,.009,.004],
				[-.468,.040,.036,-.020,.014,.009,.004]
			],spec.furniture,H.WOOD)
			m.loft_oct([
				[-.288,.032,.028,.014,.038,.003,.007],
				[-.460,.032,.028,.014,.038,.003,.007]
			],spec.furniture,H.WOOD)
			for zr in [-.288,-.468]: m.box(Vector3(0,.006,zr),Vector3(.046,.056,.012),B,H.STEEL,.003,I,.0015,3)
			m.cyl(Vector3(0,.028,-l*.68),.009,l*.46,G,H.STEEL,I,16)
			m.rod(Vector3(0,.028,-l*.83),Vector3(0,.008,-l*.87),.008,B,H.STEEL,10)
			P.receiver_details(m,bolt,.022,.000,end,trim,"ak47")
			P.barrel_with_crown(m,-.29,-l,.008,.011,B,"ak47",muz_id,trim)
			P.curved_mag(mag,z_mag,-.030,.028,.062,8,.14,.062,"2c2422",trim,false,true,mag_id)
			rear_z=-.135; front_z=-l+.040; front_y=.018; ub_y=-.026; ub_z=-.38; side_x=.022
		"scar":
			# Tall monolithic FDE SCAR-H upper extruded via loft_oct + dark lower receiver!
			m.extrude_side([
				[.004,-.002],[-.296,-.002],[-.296,-.034],[.004,-.034]
			],.022,spec.body,H.RUBBER,.0035)
			m.loft_oct([
				[.006,.048,.040,-.006,.056,.004,.006],
				[-.542,.046,.038,-.006,.056,.004,.006]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				for j in 6: m.box(Vector3(s*.0245,.020,-.34-j*.030),Vector3(.003,.020,.014),D,H.RUBBER,.0008)
				m.box(Vector3(s*.024,-.005,-.14),Vector3(.0025,.004,.28),D,H.RUBBER)
				m.screw(Vector3(s*.023,-.020,-.04),.0036,Basis(U,s*PI*.5),trim,H.BRASS)
				m.screw(Vector3(s*.023,-.020,-.24),.0036,Basis(U,s*PI*.5),trim,H.BRASS)
			m.cyl(Vector3(0,.024,-.550),.0085,.020,D,H.STEEL,I,14,.0015)
			P.receiver_details(m,bolt,.024,.012,end,trim,"scar")
			P.barrel_with_crown(m,-.52,-l,.008,.011,B,"scar",muz_id,trim)
			P.curved_mag(mag,z_mag,-.032,.030,.070,6 if mag_id!=2 else 9,.0,.0,spec.body,trim,false,true,mag_id)
			front_z=-.526; front_y=.056; ub_z=-.41; ub_y=-.008; side_x=.024
		"kilo","m13":
			m.extrude_side([
				[.004,.022],[-.296,.022],[-.296,-.032],[.004,-.032]
			],.022,spec.body,H.STEEL,.0035)
			m.loft_oct([
				[.006,.044,.038,.010,.044,.003,.005],
				[-.296,.044,.038,.010,.044,.003,.005]
			],spec.upper,H.STEEL)
			if style=="m13":
				# Perforated round suppressor-ready handguard shroud + bronze bolt!
				m.cyl(Vector3(0,.008,-.420),.024,.264,spec.body,H.STEEL,I,28,.003)
				for j in 6:
					m.ring(Vector3(0,.008,-.31-j*.042),.0255,.022,.004,D,H.RUBBER,I,22)
				front_z=-.535; front_y=.032; ub_y=-.016; side_x=.024
			else:
				P.handguard_mlok(m,-.29,-.54,.008,.044,.048,spec.upper,trim,spec.accent)
				front_z=-.520; front_y=.032; ub_y=-.016; side_x=.022
			P.receiver_details(m,bolt,.023,.000,end,trim,style)
			P.barrel_with_crown(m,-.29,-l,.008,.0105,G,style,muz_id,trim)
			P.curved_mag(mag,z_mag,-.030,.028,.062,7,.09,.038,D,trim,true,true,mag_id)
			ub_z=-.41
		"ram7":
			m.extrude_side([
				[.170,.042],[-.270,.042],[-.286,.024],[-.282,-.038],[-.120,-.038],
				[-.050,-.028],[.056,-.028],[.080,-.056],[.170,-.076]
			],.023,spec.body,H.RUBBER,.005)
			m.loft_oct([
				[.040,.042,.036,.016,.048,.003,.005],
				[-.272,.042,.036,.016,.048,.003,.005]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				m.box(Vector3(s*.024,-.008,.04),Vector3(.003,.024,.18),D,H.RUBBER,.004)
				m.box(Vector3(s*.024,-.008,-.14),Vector3(.003,.012,.13),D,H.RUBBER,.003)
				m.box(Vector3(s*.0245,.018,-.06),Vector3(.0025,.006,.34),spec.accent,H.BRASS)
				for dz in [-.18,-.04,.10]: m.screw(Vector3(s*.024,-.024,dz),.0036,Basis(U,s*PI*.5),L)
			m.box(Vector3(0,-.032,.092),Vector3(.048,.016,.074),D,H.RUBBER,.004,I,.002,3) # Flared magwell collar
			P.handguard_mlok(m,-.26,-.42,.008,.044,.046,spec.body,trim,spec.accent)
			P.receiver_details(m,bolt,.023,.010,end,trim,"ram7")
			P.barrel_with_crown(m,-.34,-l,.010,.011,G,"ram7",muz_id,trim)
			P.curved_mag(mag,.092,-.028,.028,.062,7,.09,.038,D,trim,true,true,mag_id)
			front_z=-.405; front_y=.031; ub_z=-.33; ub_y=-.016; side_x=.022
		"m4":
			m.extrude_side([
				[.004,.018],[-.296,.018],[-.296,-.034],[-.264,-.046],[-.200,-.046],[-.186,-.032],[.004,-.032]
			],.022,spec.body,H.STEEL,.0035)
			m.loft_oct([
				[.006,.044,.038,.010,.046,.003,.005],
				[-.296,.044,.038,.010,.046,.003,.005]
			],spec.upper,H.STEEL)
			P.handguard_quad(m,-.29,-.50,.008,.044,.048,spec.body,spec.furniture)
			P.receiver_details(m,bolt,.023,.000,end,trim,"m4")
			P.barrel_with_crown(m,-.29,-l,.008,.0105,G,"m4",muz_id,trim)
			P.curved_mag(mag,z_mag,-.032,.028,.062,7,.09,.038,D,trim,true,true,mag_id)
			front_z=-l+.088; front_y=.014; ub_z=-.40; ub_y=-.017; side_x=.022
		# ---------------- Snipers & DMR ----------------
		"ax50","hdr":
			m.extrude_side([
				[.004,.024],[-.342,.024],[-.342,-.038],[.004,-.032]
			],.024,spec.body,H.RUBBER,.004)
			for s in [-1,1]:
				m.box(Vector3(s*.025,-.012,-.16),Vector3(.003,.018,.20),D,H.RUBBER,.004)
				m.screw(Vector3(s*.025,-.026,-.07),.0038,Basis(U,s*PI*.5),L)
				m.screw(Vector3(s*.025,-.026,-.26),.0038,Basis(U,s*PI*.5),L)
			if style=="hdr":
				m.loft_oct([[.006,.044,.038,.012,.048,.003,.005],[-.565,.042,.036,.012,.045,.003,.005]],spec.upper,H.STEEL)
				P.handguard_mlok(m,-.33,-.58,.008,.046,.050,spec.upper,trim,spec.accent)
				front_z=-.560; front_y=.034
			else:
				m.loft_oct([[.006,.044,.038,.012,.048,.003,.005],[-.520,.042,.036,.012,.045,.003,.005]],spec.upper,H.STEEL)
				P.handguard_mlok(m,-.34,-.56,.008,.048,.050,spec.body,trim,"")
				front_z=-.540; front_y=.034
			bolt.cyl(Vector3(0,.016,-.09),.011,.13,C,H.CHROME,I,18)
			bolt.rod(Vector3(.022,.012,-.070),Vector3(.056,-.028,-.050),.0065,L,H.STEEL,10)
			bolt.cyl(Vector3(.058,-.030,-.048),.012,.020,D,H.RUBBER,S,16,.0025)
			P.barrel_with_crown(m,-.32,-l,.008,.0145,B,style,muz_id,trim)
			P.curved_mag(mag,z_mag,-.034,.032,.072,5 if mag_id!=2 else 8,.0,.0,B,trim,false,true,mag_id)
			ub_z=-.44; ub_y=-.018; side_x=.024
		"kar98":
			# Classic sleek sculpted full-length walnut stock via extrude_side (NO AR grip!).
			m.extrude_side([
				[.006,.008],[-.220,.014],[-.566,.010],[-.580,-.006],[-.572,-.024],
				[-.280,-.034],[-.080,-.036],[.006,-.036]
			],.0195,spec.furniture,H.WOOD,.0055)
			for bz in [-.31,-.52]:
				m.ring(Vector3(0,.002,bz),.025,.020,.014,G,H.STEEL,I,22)
				m.screw(Vector3(.024,.002,bz),.0034,S,L)
			m.cyl(Vector3(0,-.024,-.58),.0038,.20,C,H.CHROME,I,10) # Cleaning rod
			m.cyl(Vector3(0,.014,-.10),.020,.14,C,H.CHROME,I,22,.0025) # Mauser ring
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
			m.extrude_side([
				[.004,.022],[-.332,.022],[-.332,-.034],[.004,-.032]
			],.022,spec.body,H.STEEL,.0035)
			m.loft_oct([[.006,.042,.036,.014,.044,.003,.005],[-.328,.042,.036,.014,.044,.003,.005]],spec.upper,H.STEEL)
			P.handguard_mlok(m,-.32,-.52,.010,.042,.040,spec.upper,trim,"")
			m.cyl(Vector3(0,-.016,-l*.58),.009,l*.46,L,H.STEEL,I,16)
			P.receiver_details(m,bolt,.023,.000,end,trim,"ebr14")
			P.barrel_with_crown(m,-.31,-l,.008,.0115,B,"ebr14",muz_id,trim)
			P.curved_mag(mag,z_mag,-.030,.028,.062,5,.06,.028,B,trim,false,true,mag_id)
			front_z=-.505; front_y=.030; ub_z=-.41; ub_y=-.012; side_x=.022
		# ---------------- LMGs ----------------
		"m249","pkm","holger":
			m.extrude_side([
				[.004,.030],[-.320,.030],[-.320,-.038],[.004,-.036]
			],.028,spec.body,H.STEEL,.0045)
			var top=.050 if style=="holger" else .040
			m.loft_oct([
				[.006,.056,.048,.016,top,.004,.006],
				[-.318,.056,.048,.016,top,.004,.006]
			],spec.upper,H.STEEL)
			if style=="holger":
				# Iconic G36 open-arch carry-rail bridge!
				m.extrude_side([[-.040,.048],[-.056,.067],[-.084,.067],[-.072,.048]],.018,spec.upper,H.STEEL,.003)
				m.extrude_side([[-.268,.048],[-.272,.067],[-.300,.067],[-.314,.048]],.018,spec.upper,H.STEEL,.003)
				m.loft_oct([[-.051,.038,.032,.062,.072,.002,.003],[-.304,.038,.032,.062,.072,.002,.003]],spec.upper,H.STEEL)
				P.handguard_mlok(m,-.31,-.53,.006,.052,.054,spec.upper,trim,spec.accent)
				front_z=-.515; front_y=.033; side_x=.026
			else:
				# Hinged ribbed MG feed-tray cover & brass barrel-change latch.
				m.cyl(Vector3(0,.048,-.278),.009,.063,L,H.STEEL,S,16)
				pump.box(Vector3(0,.045,-.145),Vector3(.049,.016,.258),spec.upper,H.STEEL,.004)
				for side in [-1,1]:
					for j in 5:
						pump.box(Vector3(.021*side,.052,-.06-j*.042),Vector3(.007,.005,.010),D,H.STEEL,.0008)
				m.box(Vector3(-.029,.028,-.26),Vector3(.006,.014,.026),trim,H.BRASS,.002)
				P.handguard_mlok(m,-.31,-.51,.006,.052,.054,spec.body,trim,"")
				for j in 5: m.cyl(Vector3(.027,.010,-.33-j*.034),.006,.004,D,H.RUBBER,S,12)
				# Top angled carry handle.
				m.rod(Vector3(.026,.030,-.24),Vector3(.052,.066,-.24),.0048,B,H.STEEL,8)
				m.rod(Vector3(.052,.066,-.24),Vector3(.052,.066,-.34),.0062,D,H.RUBBER,10)
				m.rod(Vector3(.052,.066,-.34),Vector3(.023,.026,-.34),.0048,B,H.STEEL,8)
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
			m.extrude_side([
				[.004,.044],[-.308,.044],[-.322,.024],[-.316,-.036],[.004,-.034]
			],.025,spec.body,H.STEEL,.0045)
			var rlen=l-.325
			var rzc=-.305-rlen*.5
			for s in [-1,1]:
				m.box(Vector3(s*.017,.008,rzc),Vector3(.012,.038,rlen),spec.upper,H.STEEL,.003,I,.0018,3)
				m.box(Vector3(s*.026,.006,-.15),Vector3(.003,.007,.20),spec.accent,H.LIGHT)
				for j in 4: m.box(Vector3(s*.026,-.014,-.21-j*.024),Vector3(.003,.014,.009),D,H.RUBBER)
			m.box(Vector3(0,.008,rzc),Vector3(.010,.012,rlen),spec.accent,H.LIGHT)
			for j in 5:
				m.box(Vector3(0,.008,-.31-j*((rlen-.020)/4.)),Vector3(.054,.048,.012),trim,H.BRASS,.003,I,.0015,3)
			# Beveled front accelerator muzzle housing cap anchored to barrel tip -l.
			m.loft_oct([[-l+.032,.058,.050,-.018,.034,.005,.006],[-l,.052,.044,-.014,.030,.005,.006]],spec.upper,H.STEEL)
			P.receiver_details(m,bolt,.026,.004,end,trim,"m13")
			if muz_id>0: P.muzzle_attachment(m,Vector3(0,.008,-l),.016,muz_id,trim)
			P.curved_mag(mag,z_mag,-.032,.028,.062,6,.0,.0,B,spec.accent,true,false,mag_id)
			front_z=-.542; front_y=.032; ub_z=-.41; ub_y=-.018; side_x=.025
		"needler":
			m.extrude_side([
				[.004,.048],[-.290,.048],[-.380,.044],[-.420,.028],[-.414,-.034],[.004,-.032]
			],.024,spec.body,H.RUBBER,.005)
			m.loft_oct([
				[-.060,.052,.042,.018,.054,.004,.005],
				[-.408,.048,.038,.018,.044,.004,.005]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				m.box(Vector3(s*.025,.006,-.18),Vector3(.003,.008,.24),trim,H.LIGHT)
				m.box(Vector3(s*.0245,-.014,-.14),Vector3(.003,.014,.18),D,H.RUBBER,.003)
				for j in 4: m.box(Vector3(s*.025,.006,-.31-j*.024),Vector3(.003,.024,.008),D,H.STEEL,.001)
			m.cyl(Vector3(-.025,-.008,-.05),.009,.006,spec.accent,H.LIGHT,Basis(U,-PI*.5),12)
			var nlen=l-.390
			for k in 3:
				var ang=k*TAU/3.
				var bp=Vector3(cos(ang)*.011,.008+sin(ang)*.011,-.390-nlen*.5)
				m.cyl(bp,.0075,nlen,trim,H.CHROME,I,14,.001)
				m.ring(Vector3(bp.x,bp.y,-l-.002),.0075,.004,.005,B,H.STEEL,I,12)
			m.ring(Vector3(0,.008,-l+.045),.021,.016,.014,B,H.STEEL,I,20)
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
			front_z=-.395; front_y=.044; ub_z=-.36; ub_y=-.024; side_x=.024
		"flak":
			m.extrude_side([
				[.004,.048],[-.322,.048],[-.332,.030],[-.326,-.038],[.004,-.036]
			],.028,spec.body,H.STEEL,.0045)
			for s in [-1,1]:
				m.box(Vector3(s*.0285,.020,-.22),Vector3(.003,.007,.14),trim,H.BRASS,.001)
				m.box(Vector3(s*.0285,-.016,-.09),Vector3(.003,.016,.13),D,H.RUBBER,.003)
				for j in 5: m.box(Vector3(s*.0285,.004,-.21-j*.022),Vector3(.003,.028,.007),D,H.STEEL)
			# Subtle rear top brass-trimmed receiver rib & latch.
			m.rod(Vector3(.022,.046,-.22),Vector3(.022,.064,-.22),.0045,B,H.STEEL,8)
			m.rod(Vector3(.022,.064,-.22),Vector3(.022,.064,-.30),.0055,trim,H.BRASS,10)
			m.rod(Vector3(.022,.064,-.30),Vector3(.022,.046,-.30),.0045,B,H.STEEL,8)
			P.dial(m,Vector3(-.029,.014,-.14),Basis(U,-PI*.5),.016,.006,spec.accent)
			P.barrel_with_crown(m,-.31,-l,.012,.025,spec.upper,"flak",muz_id,trim)
			for j in 4:
				m.ring(Vector3(0,.012,-.35-j*.052),.033,.024,.011,spec.accent,H.BRASS,I,24)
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
