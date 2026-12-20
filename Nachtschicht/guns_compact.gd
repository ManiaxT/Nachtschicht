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
const GRIP="202326"

static func cartridge(parent):
	var round_mesh=H.new()
	if not H.cache.has("pistol cartridge"):
		round_mesh.cyl(Vector3(0,-.041,-.008),.005,.023,A,H.BRASS,I,14)
		round_mesh.smooth_ellipsoid(Vector3(0,-.041,-.021),Vector3(.005,.005,.009),"ba7049",H.BRASS)
	var round_node=round_mesh.attach(parent,"pistol cartridge")
	round_node.name="Cartridge"

static func pistol(m,bolt,mag,g,spec,atts,ry,h):
	var l=g.length
	var style=spec.style
	var stock_id=int(atts.get("stock",0))
	var ub_id=int(atts.get("underbarrel",0))
	var mag_id=int(atts.get("magazine",0))
	var opt_id=int(atts.get("optic",0))
	var muz_id=int(atts.get("muzzle",0))
	var trim=spec.trim
	P.pistol_grip(m,spec,stock_id,true,-.024,-.018,.20 if style=="revolver" else .0)
	if style=="revolver":
		# Slim sculpted solid steel frame + curved recoil shield + fluted 6-shot cylinder on mag pivot.
		m.extrude_side([
			[-.128,.036],[-.018,.036],[-.005,.026],[-.004,.010],[-.012,-.014],
			[-.016,-.038],[-.054,-.044],[-.128,-.042],[-.136,-.026],[-.132,.024]
		],.017,spec.body,H.STEEL,.0035)
		# Slim top strap + ventilated barrel rib up to muzzle.
		m.loft_oct([
			[-.022,.024,.020,.028,.038,.002,.003],
			[-l+.004,.022,.018,.026,.035,.002,.003]
		],spec.upper,H.STEEL)
		for s in [-1,1]:
			var f=Basis(U,s*PI*.5)
			m.screw(Vector3(s*.0175,-.018,-.036),.0032,f,L)
			m.screw(Vector3(s*.0175,-.020,-.124),.0032,f,L)
		m.box(Vector3(-.0185,-.006,-.026),Vector3(.004,.016,.024),D,H.STEEL,.0015)
		# Heavy full-underlug barrel with hollow bore & exposed chrome ejector rod.
		var blen=l-.120
		m.cyl(Vector3(0,.015,-.120-blen*.5),.0135,blen,spec.upper,H.STEEL,I,26,.0015)
		m.ring(Vector3(0,.015,-l-.002),.014,.009,.008,L,H.STEEL,I,22)
		m.extrude_side([
			[-.122,.004],[-l+.008,.004],[-l+.008,-.024],[-.122,-.028]
		],.0105,spec.body,H.STEEL,.0025)
		m.cyl(Vector3(0,-.016,-.184),.0052,.108,C,H.CHROME,I,12)
		for j in 5: m.box(Vector3(0,.032,-.128-j*.026),Vector3(.013,.007,.012),D,H.STEEL,.0008)
		# Curved spur hammer on bolt pivot.
		bolt.extrude_side([[-.012,.016],[.004,.016],[.008,.030],[.015,.038],[.009,.042],[.001,.035],[-.010,.028]],.0055,C if stock_id==2 else trim,H.CHROME if stock_id==2 else H.BRASS,.0015)
		if stock_id==2:
			bolt.ring(Vector3(0,.034,.009),.008,.004,.006,trim,H.BRASS,S,14)
		# Fluted 6-shot (or 8-shot) cylinder with brass rims & silver primers.
		var chambers=8 if mag_id==2 else 6
		var cyl_r=.0295 if mag_id==2 else .0275
		var rim_r=.0175 if mag_id==2 else .015
		mag.cyl(Vector3(0,-.006,-.088),cyl_r,.060,spec.upper,H.STEEL,I,32,.003)
		for k in chambers:
			var ang=k*TAU/chambers
			var cpos=Vector3(cos(ang)*rim_r,-.006+sin(ang)*rim_r,-.057)
			mag.cyl(cpos,.0058 if mag_id==2 else .0065,.0035,A,H.BRASS,I,12)
			mag.cyl(cpos+Z*.0019,.0022,.0008,C,H.CHROME,I,8)
			var f=Basis(Z,ang+PI/chambers)
			mag.box(Vector3(0,-.006,-.088)+f.x*(cyl_r-.0015),Vector3(.006,.008,.042),D,H.STEEL,.0015,f,.0008,2)
		if mag_id==2:
			mag.ring(Vector3(0,-.006,-.088),cyl_r+.0022,cyl_r-.0005,.009,trim,H.BRASS,I,26)
		if opt_id>0:
			m.box(Vector3(0,ry-.004,-.074),Vector3(.026,.009,.100),B,H.STEEL,.002,I,.001,2)
		P.muzzle_attachment(m,Vector3(0,.015,-l),.014,muz_id,trim,"revolver")
		if opt_id==0: P.iron_sights(m,-.036,.036,-l+.020,.032,h,style,trim)
		return
	# Semi-auto pistols: slim frame, dust-cover rail, takedown lever, magazine, distinct sculpted slide!
	var fw=.0165 if style!="deagle" else .0190
	var f_bot=-.038 if style=="deagle" else -.034
	m.extrude_side([
		[.016,-.010],[-l+.010,-.010],[-l+.006,f_bot+.004],[-l+.014,f_bot],
		[-.016,f_bot],[-.002,-.024],[.020,-.022]
	],fw,spec.body,H.RUBBER if style=="glock" else H.STEEL,.003)
	var r_back=-.106
	var r_front=-l+.010
	var r_len=maxf(.032,r_back-r_front)
	var r_c=(r_back+r_front)*.5
	var p_ub_z=r_c
	if style!="m1911":
		m.box(Vector3(0,f_bot-.005,r_c),Vector3(fw*1.75,.010,r_len),G,H.STEEL,.0025,I,.0012,3)
		for j in 3: m.box(Vector3(0,f_bot-.009,r_front+.014+j*((r_len-.028)*.5)),Vector3(fw*1.65,.003,.007),D,H.RUBBER)
	for s in [-1,1]:
		m.cyl(Vector3(s*(fw+.0006),-.022,-.086),.0042,.0025,L,H.STEEL,S,12)
		m.box(Vector3(s*(fw+.0006),-.018,-.056),Vector3(.032,.006,.0035),G,H.STEEL,.002,S,.0008)
	# Hollow-bore barrel.
	var b_rad=.0125 if style=="deagle" else .0100
	var b_col=C if style=="beretta" else B
	m.cyl(Vector3(0,.010,-l*.68),b_rad,l*.56,b_col,H.CHROME if style=="beretta" else H.STEEL,I,24,.0012)
	m.ring(Vector3(0,.010,-l-.002),b_rad+.0015,b_rad*.62,.009,L,H.STEEL,I,20)
	# Magazine seated cleanly inside grip.
	# Full magazine body behind the floor plate, parallel to the grip rake.
	var rail=Basis(X,-.24)
	var center=Vector3(0,-.093,-.002)
	mag.box(center,Vector3(.022,.115,.034),"485059",H.STEEL,.002,rail,.001,2)
	for side in [-1,1]:
		for z in [-.010,.010]:
			mag.box(center+rail*Vector3(.011*side,0,z),Vector3(.0016,.091,.0025),G,H.STEEL,.0006,rail)
		for j in 5:
			mag.cyl(center+rail*Vector3(.0113*side,.026-j*.015,0),.0025,.001,D,H.RUBBER,rail*S,10)
		mag.box(center+rail*Vector3(.008*side,.056,.006),Vector3(.004,.008,.018),B,H.STEEL,.001,rail)
	var mag_extra=.056 if mag_id==2 else 0.0
	if mag_id==3:
		P.drum_mag(mag,.016,-.186,.048,.052,D,trim,false,-.142)
	else:
		var gm=Basis(X,-.24)
		mag.box(Vector3(0,-.156-mag_extra*.5,.014+mag_extra*.12),Vector3(.028,.026+mag_extra,.048),D if mag_id==0 else spec.body,H.RUBBER,.004,gm,.0018,3)
		mag.box(Vector3(0,-.170-mag_extra,.018+mag_extra*.24),Vector3(.032,.009,.054),B,H.RUBBER,.003,gm,.0015,3)
		if mag_id==1:
			mag.ring(Vector3(0,-.184,.020),.014,.009,.007,trim,H.BRASS,S,16)
	# Distinct per-style sculpted slide!
	match style:
		"deagle":
			# Iconic triangular beveled fixed front shroud + rear reciprocating slide!
			m.loft_oct([
				[-.134,.040,.028,-.014,.038,.003,.009],
				[-l+.004,.038,.026,-.014,.038,.003,.009]
			],spec.upper,H.CHROME)
			var d_len=maxf(.030,l-.148)
			m.box(Vector3(0,.0405,-.140-d_len*.5),Vector3(.022,.005,d_len),B,H.STEEL,.0015,I,.0008,2)
			for s in [-1,1]:
				m.box(Vector3(s*.0195,.010,-l*.70),Vector3(.003,.024,l*.38),D,H.STEEL,.0012)
				m.box(Vector3(s*.0198,.025,-l*.68),Vector3(.0024,.004,l*.34),trim,H.BRASS,.0008)
			bolt.loft_oct([
				[.004,.040,.030,-.012,.036,.0025,.0065],
				[-.134,.040,.030,-.012,.036,.0025,.0065]
			],spec.upper,H.CHROME)
			bolt.box(Vector3(0,.010,.005),Vector3(.022,.028,.005),D,H.RUBBER,.003,I,.001,2)
			for s in [-1,1]:
				for j in 5: bolt.box(Vector3(s*.019,.010,-.018-j*.010),Vector3(.0028,.030,.0024),D,H.STEEL)
				m.cyl(Vector3(s*.0195,.018,-.014),.0028,.0025,"c33229",H.PAINT,S,10)
			P.muzzle_attachment(m,Vector3(0,.010,-l),.014,muz_id,trim)
			P.underbarrel_attachment(m,g,ub_id,f_bot-.006,p_ub_z)
			if opt_id==0:
				P.iron_sights(m,-.028,.036,-l+.020,.038,h,style,trim)
			return
		"m1911":
			# Rounded brushed-stainless slide, skeletonized ring hammer & exposed chrome port.
			bolt.ring(Vector3(0,.008,.010),.011,.006,.009,spec.upper,H.STEEL,S,16)
			bolt.loft_oct([
				[.004,.030,.026,-.012,.030,.002,.0075],
				[-l+.002,.030,.026,-.012,.030,.002,.0075]
			],spec.upper,H.CHROME)
			bolt.box(Vector3(.003,.026,-l*.48),Vector3(.022,.006,.064),D,H.RUBBER,.001)
			bolt.cyl(Vector3(.003,.021,-l*.48),.009,.056,C,H.CHROME,I,18)
			for s in [-1,1]:
				for j in 6: bolt.box(Vector3(s*.0155,.007,-.018-j*.0085),Vector3(.0022,.026,.0018),D,H.STEEL)
		"beretta":
			# Open-top cut-away slide exposing gleaming chrome barrel + safety wings.
			bolt.loft_oct([
				[.004,.032,.028,-.012,.026,.0025,.005],
				[-l+.004,.032,.028,-.012,.026,.0025,.005]
			],spec.upper,H.STEEL)
			bolt.cyl(Vector3(0,.020,-l*.50),.0135,l*.66,C,H.CHROME,I,24,.001)
			for s in [-1,1]:
				bolt.box(Vector3(s*.0165,.004,-.054),Vector3(.0035,.026,.068),D,H.STEEL,.0015)
				bolt.cyl(Vector3(s*.018,.014,-.022),.0042,.003,"c33229",H.PAINT,S,10)
		_:
			# Glock X16 crisp chamfered flat-top slide with ejection port, brass barrel hood & backplate.
			bolt.loft_oct([
				[.004,.034,.031,-.012,.030,.0018,.0042],
				[-l+.002,.034,.031,-.012,.030,.0018,.0042]
			],spec.upper,H.STEEL)
			bolt.box(Vector3(.003,.028,-l*.48),Vector3(.024,.005,.068),D,H.RUBBER,.001)
			bolt.cyl(Vector3(.003,.022,-l*.48),.0095,.058,"a68c64",H.BRASS,I,18,.0008)
			bolt.box(Vector3(0,.009,.005),Vector3(.022,.030,.004),D,H.RUBBER,.003,I,.0008,2)
			bolt.cyl(Vector3(0,-.006,.0075),.0024,.0016,"bb4b27",H.ENAMEL)
			for s in [-1,1]:
				for j in 5: bolt.box(Vector3(s*.0175,.007,-.014-j*.0085),Vector3(.0024,.028,.0018),D,H.STEEL)
				for j in 4: bolt.box(Vector3(s*.0175,.007,-l+.058-j*.0082),Vector3(.0024,.026,.0018),D,H.STEEL)
	if stock_id==2:
		for s in [-1,1]:
			for k in 2:
				bolt.box(Vector3(s*.0175,.012,-l*(.62+.14*k)),Vector3(.004,.014,.022),trim,H.BRASS,.002)
	P.muzzle_attachment(m,Vector3(0,.010,-l),.0125,muz_id,trim)
	P.underbarrel_attachment(m,g,ub_id,f_bot-.006,p_ub_z)
	if opt_id==0:
		P.iron_sights(bolt,-.026,.030,-l+.020,.026 if style=="beretta" else .030,h,style,trim)

static func smg(m,bolt,mag,g,spec,atts,ry,h):
	var l=g.length
	var style=spec.style
	var opt_id=int(atts.get("optic",0))
	var muz_id=int(atts.get("muzzle",0))
	var ub_id=int(atts.get("underbarrel",0))
	var mag_id=int(atts.get("magazine",0))
	var stock_id=int(atts.get("stock",0))
	var trim=spec.trim
	var end=.232
	var barrel_y=.008
	var barrel_top=.018
	var ub_y=-.032
	var ub_z=-.30
	var side_x=.022
	var z_mag=.092 if spec.bullpup else -end+.048
	var front_z=-l+.042
	var front_y=barrel_top
	var rear_z=-.050
	if style!="p90":
		P.pistol_grip(m,spec,stock_id,false,-.028,-.018,.0)
	match style:
		"mp5":
			m.extrude_side([
				[.004,.008],[-.234,.008],[-.234,-.034],[-.150,-.034],[-.136,-.042],[-.020,-.040],[.004,-.028]
			],.020,spec.body,H.STEEL,.0035)
			m.cyl(Vector3(0,.016,-.118),.020,.252,spec.upper,H.STEEL,I,28,.0025)
			m.cyl(Vector3(0,.026,-l*.64),.011,l*.56,spec.upper,H.STEEL,I,20,.0015)
			m.ring(Vector3(0,.026,-l*.88),.013,.009,.011,B,H.STEEL,I,18)
			# Sculpted ribbed HK forearm.
			m.loft_oct([
				[-.230,.046,.042,-.032,.024,.010,.009],
				[-.392,.042,.038,-.028,.022,.009,.008]
			],spec.furniture,H.RUBBER)
			for j in 5: m.box(Vector3(0,-.031,-.252-j*.026),Vector3(.034,.006,.007),D,H.RUBBER,.0015)
			P.receiver_details(m,bolt,.021,-.004,end,trim,"mp5")
			P.barrel_with_crown(m,-.37,-l,.008,.0105,G,"mp5",muz_id,trim)
			P.curved_mag(mag,z_mag,-.028,.022,.036,7,-.04,.052,B,trim,false,true,mag_id)
			front_z=-l+.032; front_y=.018; ub_y=-.032; ub_z=-.31; side_x=.022
		"vector":
			# Iconic angular Super-V descending recoil block sculpted via one crisp extrude_side chassis!
			m.extrude_side([
				[.006,.046],[-.362,.046],[-.368,.032],[-.356,-.042],[-.276,-.048],
				[-.264,-.122],[-.186,-.132],[-.150,-.082],[-.136,-.026],[.006,-.026]
			],.022,spec.body,H.RUBBER,.0045)
			m.loft_oct([
				[.008,.046,.042,.010,.048,.004,.005],
				[-.360,.046,.042,.010,.048,.004,.005]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				m.box(Vector3(s*.0225,-.060,-.216),Vector3(.004,.062,.072),D,H.RUBBER,.004,I,.0012,2)
				m.box(Vector3(s*.0235,.018,-.180),Vector3(.003,.008,.210),spec.accent,H.BRASS,.0012)
				for j in 4: m.box(Vector3(s*.0235,-.006,-.262-j*.024),Vector3(.003,.026,.010),D,H.RUBBER)
			P.receiver_details(m,bolt,.023,.014,end,trim,"scar")
			P.barrel_with_crown(m,-.35,-l,-.014,.012,B,"vector",muz_id,trim)
			if mag_id==3: P.drum_mag(mag,-.196,-.162,.054,.062,D,trim,false,-.112)
			else:
				var mlen=.125*(1.38 if mag_id==2 else 1.0)
				mag.box(Vector3(0,-.118-mlen*.42,-.194),Vector3(.024,mlen,.036),D,H.STEEL,.003,Basis(X,-.26),.0015,3)
				mag.box(Vector3(0,-.120-mlen*.92,-.212-mlen*.12),Vector3(.028,.010,.042),B,H.RUBBER,.0025,Basis(X,-.26),.0015,2)
			barrel_y=-.014; front_z=-.335; front_y=.048; ub_y=-.045; ub_z=-.292; side_x=.023
		"p90":
			# NO AR pistol grip! True monolithic sculpted P90 thumbhole bullpup chassis!
			m.extrude_side([
				[.184,.044],[-.280,.044],[-.294,.030],[-.294,-.034],[-.286,-.052],[-.218,-.062],
				[-.134,-.054],[-.080,-.042],[-.036,.004],[.064,.008],[.106,-.012],
				[.128,-.060],[.184,-.062]
			],.022,spec.body,H.RUBBER,.0055)
			m.extrude_side([
				[.184,-.042],[.118,-.044],[.020,-.046],[-.042,-.060],[-.082,-.058],
				[-.110,-.040],[-.220,-.040],[-.220,-.068],[-.040,-.080],[.184,-.086]
			],.020,spec.body,H.RUBBER,.0048)
			# Molded side relief pockets, textured grip grooves, sling eyelet & trim line.
			for s in [-1,1]:
				m.box(Vector3(s*.0228,-.018,.115),Vector3(.0028,.024,.095),D,H.RUBBER,.004)
				m.box(Vector3(s*.0228,-.020,-.155),Vector3(.0028,.022,.160),D,H.RUBBER,.004)
				m.box(Vector3(s*.0232,.024,-.145),Vector3(.0024,.005,.240),spec.accent,H.BRASS,.001)
				m.ring(Vector3(s*.0225,-.052,.145),.0065,.004,.003,G,H.STEEL,Basis(U,s*PI*.5),12)
				for j in 4: m.box(Vector3(s*.0232,-.008-j*.010,-.068),Vector3(.0022,.003,.024),B,H.RUBBER,.0008)
			# Curved integral trigger guard + internal blade.
			m.rod(Vector3(0,-.046,-.148),Vector3(0,-.076,-.162),.0045,spec.body,H.RUBBER,10)
			m.rod(Vector3(0,-.076,-.162),Vector3(0,-.076,-.214),.0045,spec.body,H.RUBBER,10)
			m.rod(Vector3(0,-.076,-.214),Vector3(0,-.048,-.226),.0045,spec.body,H.RUBBER,10)
			m.box(Vector3(0,-.056,-.184),Vector3(.010,.022,.012),L,H.STEEL,.002)
			# Leave the full magazine channel open to the left, including the tall drum.
			m.extrude_side([[-.012,.042],[-.018,.070],[-.046,.070],[-.043,.042]],.018,spec.upper,H.STEEL,.003)
			m.extrude_side([[-.260,.042],[-.260,.070],[-.280,.070],[-.286,.042]],.018,spec.upper,H.STEEL,.003)
			m.loft_oct([[-.015,.038,.034,.066,.074,.002,.003],[-.283,.038,.034,.066,.074,.002,.003]],spec.upper,H.STEEL)
			for s in [-1,1]:
				m.box(Vector3(s*.023,.030,-.23),Vector3(.006,.014,.068),G,H.STEEL,.0015)
			P.barrel_with_crown(m,-.28,-l,.008,.0105,B,"p90",muz_id,trim)
			bolt.box(Vector3(.024,.012,-.21),Vector3(.008,.012,.032),G,H.STEEL,.002)
			# Translucent amber top horizontal 5.7mm magazine resting flush at y=0.044..0.058!
			var mh=.020 if mag_id==2 else .014
			mag.box(Vector3(0,.044+mh*.5,-.152),Vector3(.038 if mag_id==2 else .034,mh,.204),"9c6e2c",H.GLASS,.004,I,.002,3)
			mag.cyl(Vector3(0,.050,-.068),.014,.015,D,H.RUBBER,V,16,.0015)
			rear_z=-.068; front_z=-.258; front_y=ry; ub_z=-.255; ub_y=-.058; side_x=.022
		"mp7":
			m.loft_oct([
				[.004,.040,.039,-.026,.014,.003,.002],
				[-.308,.040,.039,-.026,.014,.003,.002]
			],spec.body,H.RUBBER)
			m.loft_oct([
				[.006,.042,.036,.010,.040,.002,.004],
				[-.306,.042,.036,.010,.040,.002,.004]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				for j in 5: m.box(Vector3(s*.0215,.006,-.15-j*.026),Vector3(.003,.020,.012),D,H.RUBBER,.0008)
			P.receiver_details(m,bolt,.021,.006,end,trim,"m4")
			P.barrel_with_crown(m,-.30,-l,.008,.0095,G,"mp7",muz_id,trim)
			if mag_id==3: P.drum_mag(mag,.016,-.186,.048,.052,D,trim,false,-.142)
			else:
				var mlen=.056*(1.45 if mag_id==2 else 1.0)
				mag.box(Vector3(0,-.152-mlen*.40,.014),Vector3(.026,mlen,.042),D,H.STEEL,.003,Basis(X,-.24),.0015,3)
			front_z=-.295; front_y=.040; ub_z=-.255; ub_y=-.028; side_x=.020
		"bizon":
			m.extrude_side([
				[.004,.022],[-.264,.022],[-.264,-.028],[.004,-.028]
			],.021,spec.body,H.STEEL,.0035)
			m.loft_oct([
				[.002,.040,.032,.014,.040,.002,.008],
				[-.262,.040,.032,.014,.040,.002,.008]
			],spec.upper,H.STEEL)
			P.receiver_details(m,bolt,.022,.000,end,trim,"bizon")
			# Helical cylindrical drum magazine tucked tightly underneath barrel!
			var m_rad=.032 if mag_id==3 else .026
			var m_len=.268 if mag_id==2 else .238
			mag.cyl(Vector3(0,-.036,-.276),m_rad,m_len,spec.body,H.STEEL,I,28,.0045)
			for j in 7: mag.ring(Vector3(0,-.036,-.170-j*.034),m_rad+.0018,m_rad-.002,.0035,trim,H.BRASS,I,24)
			mag.box(Vector3(0,-.016,-.394),Vector3(.024,.028,.018),B,H.STEEL,.003)
			P.barrel_with_crown(m,-.26,-l,.008,.0105,B,"bizon",muz_id,trim)
			rear_z=-.110; front_z=-l+.036; front_y=.018; ub_z=-.220; ub_y=-.070; side_x=.022
		_:
			# AUG-9 sculpted two-tone bullpup chassis with rear mag & anchored front sight!
			m.extrude_side([
				[.172,.042],[-.280,.042],[-.296,.024],[-.292,-.038],[-.130,-.038],
				[-.060,-.028],[.056,-.028],[.078,-.044],[.172,-.076]
			],.022,spec.body,H.RUBBER,.005)
			m.loft_oct([
				[.020,.040,.034,.014,.048,.003,.005],
				[-.312,.040,.034,.014,.048,.003,.005]
			],spec.upper,H.STEEL)
			for s in [-1,1]:
				m.box(Vector3(s*.0235,.018,-.06),Vector3(.003,.008,.28),spec.accent,H.BRASS,.0012)
				m.box(Vector3(s*.023,-.014,.04),Vector3(.003,.026,.14),D,H.RUBBER,.004)
				m.box(Vector3(s*.023,-.010,-.165),Vector3(.003,.020,.115),D,H.RUBBER,.004)
				for j in 4: m.box(Vector3(s*.0235,-.010,-.235-j*.018),Vector3(.0024,.018,.007),B,H.RUBBER)
				m.screw(Vector3(s*.023,-.014,.10),.0036,Basis(U,s*PI*.5),L)
			# Molded rear magwell collar.
			m.box(Vector3(0,-.032,.092),Vector3(.048,.016,.056),D,H.RUBBER,.004,I,.002,3)
			P.receiver_details(m,bolt,.023,.014,end,trim,"aug_smg")
			P.barrel_with_crown(m,-.31,-l,.010,.011,G,"aug_smg",muz_id,trim)
			P.curved_mag(mag,.092,-.028,.024,.040,7,-.04,.046,B,trim,false,true,mag_id)
			front_z=-l+.042; front_y=.021; ub_z=-.248; ub_y=-.040; side_x=.022
	if style!="p90":
		P.rail_picatinny(m,-.036,-minf(l-.16,.34),ry,.030)
	P.underbarrel_attachment(m,g,ub_id,ub_y,ub_z,side_x)
	if opt_id==0:
		P.iron_sights(m,rear_z,ry,front_z,front_y,h,style,trim)
	return Vector3(side_x,ub_y,ub_z)
