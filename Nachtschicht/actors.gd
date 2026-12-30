extends RefCounted

const ATTACK_RATE=.32/preload("res://rules.gd").WINDUP

static func part(y,parent,pos,sz,code,angle=0.0):
	y.box(parent,pos,sz,code)
	var piece=parent.get_child(-1)
	piece.rotation.x=angle
	return piece

static func pivot(parent,pos):
	var n=Node3D.new()
	n.position=pos
	parent.add_child(n)
	return n

static func cylinder(y,parent,p,top,bottom,h,colour,angle=0.0):
	var b=MeshInstance3D.new()
	var m=CylinderMesh.new()
	m.top_radius=top; m.bottom_radius=bottom; m.height=h
	m.radial_segments=14; m.rings=1
	m.material=y.material(colour)
	b.mesh=m
	b.position=p
	b.rotation.x=angle
	parent.add_child(b)
	return b

const Sculpt=preload("res://sculpt.gd")
const FLESH=Sculpt.FLESH
const WOUND=Sculpt.WOUND
const BONE=Sculpt.BONE
const CLOTH=Sculpt.CLOTH
const LEATHER=Sculpt.LEATHER
const METAL=Sculpt.METAL
const GLOW=Sculpt.GLOW
const GLASS=Sculpt.GLASS

const SKIN_BASE="84725a"
const SKIN_PALE="988e7c"
const SKIN_FERAL="7c6350"
const BRUISE="3e2220"
const GORE="3c0f0e"
const GORE_BRIGHT="5d1614"
const IVORY="b8aa8f"
const IVORY_AGED="94856a"
const INK="140f12"
const DARK_LEATHER="1a1714"
const DARK_STEEL="282e32"
const RUST_STEEL="453b34"
const BRONZE="8a5b2e"
const BRONZE_DARK="52361c"
const BRASS="b08242"
enum Outfit { FIELD, GUARD, FITTER, ORDERLY }
const COATS=["63543e","475537","395c71","b7b49c"]
const TROUSERS=["40372d","474636","202e3a","514236"]

static func _skull_base(f,skin,jaw_drop=0.0,width=1.0,tall=1.0,glow_eye="e99951",eye_scale=1.0):
	# Frontal depth samples across the nose, orbit, cheekbone and temple.
	# Each row continues around the occiput to form one closed head.
	var drop=jaw_drop*.55-.016
	var sections=[
		[-.151-drop,.042,.111,.108,.101,.091,.077,.068,.025],
		[-.131-drop,.073,.131,.13,.115,.084,.057,.036,.009],
		[-.113-drop,.088,.128,.122,.106,.066,.046,.023,-.013],
		[-.091-drop,.095,.082,.083,.086,.084,.064,.03,-.034],
		[-.066,.099,.098,.098,.104,.091,.065,.028,-.057],
		[-.052,.101,.14,.139,.126,.094,.069,.033,-.074],
		[-.031,.109,.143,.139,.12,.099,.092,.044,-.086],
		[-.013,.115,.17,.138,.119,.118,.098,.049,-.102],
		[.004,.116,.169,.13,.107,.099,.09,.047,-.117],
		[.024,.112,.156,.121,.092,.089,.092,.043,-.128],
		[.045,.111,.142,.133,.125,.12,.094,.046,-.131],
		[.062,.116,.143,.146,.142,.129,.101,.051,-.134],
		[.103,.119,.129,.13,.126,.115,.094,.054,-.131],
		[.139,.11,.105,.105,.102,.093,.074,.042,-.119],
		[.17,.078,.066,.066,.062,.054,.042,.018,-.091],
		[.184,.033,.021,.021,.018,.014,.006,-.002,-.053]]
	var rings=[]
	var profile=[0.,.17,.35,.59,.82,.966]
	for row in sections:
		var ring=[]
		for j in range(-5,6):
			var x=profile[absi(j)]*signi(j)*row[1]
			var y=row[0]
			if j<0 and y<.05: y+=.005*sin(j*1.35)
			if row[0] in [.024,.045,.062]: y+=.004*(absi(j)-2)
			ring.append(Vector3(x*width,y*tall,-row[2+absi(j)]))
		for j in 9:
			var a=j*PI/8.
			ring.append(Vector3(cos(a)*row[1]*width,row[0]*tall,lerpf(-row[7]*.29,-row[8],sin(a))))
		rings.append(ring)
	var first=f.verts.size()
	f._emit_loft(rings,Vector3.DOWN,Vector3.UP,Color(skin),FLESH,true,0.)
	for i in sections.size():
		for j in range(-5,6):
			var k=first+i*20+j+5
			if i in [8,9,10] and absi(j) in [2,3]:
				f.colors[k]=Color("352522" if i!=9 else "160f10")
			elif i in [2,3,4,5] and absi(j)<=(3 if j<0 else 2):
				f.colors[k]=Color("581915")
			elif i in [4,5,6] and absi(j) in [3,4]:
				f.colors[k]=Color("6b4c39" if j>0 else "60271e")
			elif i in [11,12,13] and j in [2,3] and i+j==15:
				f.colors[k]=Color("692722")
	for s in [-1,1]:
		var x=.053*s*width
		f.oval(Vector3(x,.022,-.107),Vector3(.027,.011,.012),"1b1010",Vector3(0,-s*.2,s*.16),10,FLESH)
		f.oval(Vector3(x,.022,-.119),Vector3(.007,.0039,.003)*eye_scale,glow_eye,Vector3(0,-s*.2,0),8,GLOW)
		f.shape([[-.026,.011,.009],[-.016,.016,.017],[.007,.009,.009]],"665040",Vector3(.013*s,0,-.142),Vector3(.19,0,-s*.3),8,FLESH)
		f.oval(Vector3(.012*s,-.022,-.159),Vector3(.007,.005,.004),INK,Vector3(.43,0,s*.26),8,FLESH)
		f.shape([[-.041,.008,.009],[-.015,.018,.019],[.016,.016,.024],[.028,.01,.014]],skin,Vector3(.112*s*width,0,.001),Vector3(.19,0,-.18*s),8,FLESH)

	# Recessed mouth with two broken, discoloured dental arches.
	f.shape([[-.116-drop,.024,.009,-.117],[-.103-drop,.041,.013,-.106],[-.074,.048,.016,-.108],[-.052,.036,.01,-.124]],"160c0c",Vector3.ZERO,Vector3.ZERO,10,FLESH)
	for i in range(-4,5):
		var x=.0097*i*width
		var z=-.139+.019*pow(i/4.,2.)
		var enamel="867456" if absi(i)<2 else "6e563e"
		var len=.009+.003*cos(i*3.1)
		f.shape([[-len,.0032,.0027],[0.,.005,.004],[.006,.0044,.003]],enamel,Vector3(x,-.055+.001*i,z),Vector3(-.25,-x*9,i*.054),7,BONE)
		if i!=-2:
			f.shape([[-.006,.004,.004],[.004,.004,.003],[len,.002,.002]],enamel,Vector3(x*.92,-.111-drop+.002*cos(i*4.),z+.009),Vector3(-.15,-x*9,.11*i),7,BONE)
	f.tube(Vector3(-.038,-.112-drop,-.112),Vector3(-.029,-.141-drop,-.115),.007,.003,GORE,6,WOUND)
	f.tube(Vector3(.063,.115,-.103),Vector3(.023,.055,-.145),.004,.002,"633629",6,WOUND)

static func _field_helmet(f):
	var tilt=Vector3(.065,.08,-.068)
	f.shape([[.026,.156,.173],[.038,.158,.176],[.055,.15,.166],[.126,.14,.149],[.181,.103,.119],[.199,.055,.064]],"4d503b",Vector3.ZERO,tilt,16,METAL)
	f.shape([[.019,.156,.176],[.028,.165,.183],[.035,.162,.18]],"292a21",Vector3.ZERO,tilt,16,METAL)
	f.shape([[.063,.15,.166],[.088,.148,.161]],"3a3827",Vector3.ZERO,tilt,16,CLOTH)
	for s in [-1,1]:
		f.tube(Vector3(s*.14,.028,0),Vector3(s*.099,-.117,-.038),.008,.007,DARK_LEATHER,6,LEATHER)
		f.plate(Vector3(.104*s,-.086,-.035),Vector3(.016,.017,.024),"786349",Vector3.ZERO,METAL,.002)

static func _build_head(head,kind,cloth,variant):
	var key="head/"+kind+str(variant)
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		match kind:
			"Infizierter":
				_skull_base(f,SKIN_PALE if variant==Outfit.ORDERLY else SKIN_BASE,
					[.032,.012,.022,.053][variant],[1.,1.06,1.,.94][variant])
				if variant==Outfit.GUARD: _field_helmet(f)
				elif variant==Outfit.FITTER:
					# Faded work cap, stitched crown, curved peak and enamel badge.
					var tilt=Vector3(-.07,.15,.092)
					f.shape([[.055,.128,.16],[.09,.135,.158],[.145,.118,.145],[.184,.079,.095],[.193,.019,.023]],cloth,Vector3.ZERO,tilt,16,CLOTH)
					f.oval(Vector3(-.021,.067,-.155),Vector3(.126,.012,.092),"243744",tilt,14,CLOTH)
					f.plate(Vector3(-.021,.108,-.163),Vector3(.073,.037,.008),"cf9751",tilt,CLOTH,.003)
				elif variant==Outfit.ORDERLY:
					# Remnants of cropped hair leave the temples exposed.
					f.shape([[.086,.12,.086,.049],[.135,.117,.127,.014],[.174,.081,.087,.014],[.189,.034,.044,.014]],"37312a",Vector3.ZERO,Vector3(-.094,0,.051),14,CLOTH)
					for i in 3:
						f.shape([[.056,.125,.154],[.09,.125,.152]],"bcae8c",Vector3(0,i*.022,0),Vector3(.03,0,.15-i*.12),16,CLOTH)
			"Läufer":
				_skull_base(f,SKIN_FERAL,.056,.95,1.01,"f58031",.93)
				for s in [-1,1]:
					f.tube(Vector3(s*.091,-.04,-.083),Vector3(s*.046,-.127,-.11),.008,.004,GORE,8,WOUND)
				f.tube(Vector3(-.075,.142,-.068),Vector3(.007,.106,-.129),.009,.004,GORE,8,WOUND)
			"Zünder":
				_skull_base(f,SKIN_FERAL,.034,1.,1.,"ff9724")
				f.shape([[.048,.17,.182],[.059,.172,.184],[.076,.13,.147],[.155,.112,.132],[.2,.045,.052]],"c96819",Vector3.ZERO,Vector3(.09,0,-.08),18,METAL)
				f.plate(Vector3(0,.122,-.143),Vector3(.058,.071,.023),"ffe388",Vector3.ZERO,GLOW)
				f.oval(Vector3(0,-.077,-.132),Vector3(.088,.063,.071),DARK_STEEL,Vector3.ZERO,12,METAL)
			"Rufer":
				_skull_base(f,SKIN_PALE,.067,.95,1.02,"c983ba")
				for s in [-1,1]:
					f.tube(Vector3(s*.062,-.164,-.044),Vector3(s*.065,-.079,-.083),.009,.004,"723054",7,WOUND)
			"Kletterer":
				_skull_base(f,SKIN_BASE,0.0,0.96,1.0,"4dff94",0.0)
				# Tight rigging hood & rubber respirator mask fitted to slimmer skull.
				f.shape([[0.018,0.136,0.146,0.006],[0.116,0.144,0.154,0.010],[0.174,0.104,0.122,0.016],[0.196,0.044,0.056,0.018]],"2f3c3d",Vector3(0,0,0.006),Vector3.ZERO,16,LEATHER)
				# Respirator nose/mouth cone pulled forward so nose clears mask cleanly.
				f.shape([[-0.128,0.068,0.064,-0.114],[-0.066,0.082,0.082,-0.112],[-0.022,0.054,0.056,-0.114]],"1c2122",Vector3.ZERO,Vector3(0.18,0,0),14,LEATHER)
				# Twin side metal filter canisters.
				for s in [-1,1]:
					var cr=Vector3(0.18,s*0.55,s*1.28)
					f.shape([[-0.032,0.046,0.046],[0.030,0.046,0.046]],RUST_STEEL,Vector3(s*0.095,-0.086,-0.132),cr,16,METAL,true,0.45)
					f.ring(Vector3(s*0.122,-0.096,-0.148),0.046,0.032,0.012,"687872",cr,16,METAL)
					# Goggle rims seated flush on orbit: left intact glass, right shattered toxic-green eye!
					f.ring(Vector3(s*0.052,0.024,-0.116),0.044,0.032,0.026,"2a3234",Vector3(PI*0.5,-0.22*s,0),16,LEATHER)
				f.oval(Vector3(-0.052,0.024,-0.120),Vector3(0.034,0.034,0.010),"1b332d",Vector3(0,0.22,0),14,GLASS)
				f.oval(Vector3(0.052,0.024,-0.122),Vector3(0.022,0.016,0.010),"4dff94",Vector3(0,-0.22,0),10,GLOW)
				# Head strap bands wrapping round cranium.
				f.ring(Vector3(0,0.028,0.004),0.146,0.132,0.026,DARK_LEATHER,Vector3(0.08,0,0),18,LEATHER)
			"Brecher":
				# Exposed snarling bloody lower face beneath heavy steel riot helmet!
				_skull_base(f,SKIN_FERAL,0.022,1.08,1.0,"ff7a24",0.8)
				# Bolted dark-steel half-visor riot helmet dome.
				f.shape([
					[-0.010,0.156,0.166,-0.004],
					[0.068,0.164,0.172,0.002],
					[0.146,0.144,0.152,0.012],
					[0.194,0.096,0.106,0.016],
					[0.214,0.034,0.042,0.018]
				],DARK_STEEL,Vector3.ZERO,Vector3.ZERO,18,METAL,true,0.35)
				f.ring(Vector3(0,0.072,0.004),0.168,0.152,0.024,RUST_STEEL,Vector3.ZERO,18,METAL)
				f.rivets(Vector3(0,0.072,0.004),0.170,10,0.010,BRASS,Vector3.ZERO,METAL)
				# Welded front blast visor plate with glowing horizontal amber slit.
				f.plate(Vector3(0,0.018,-0.156),Vector3(0.240,0.096,0.036),DARK_STEEL,Vector3(0.08,0,0),METAL,0.008)
				f.plate(Vector3(0,0.026,-0.172),Vector3(0.184,0.022,0.012),"ff7a24",Vector3(0.08,0,0),GLOW,0.002)
				f.plate(Vector3(0,0.026,-0.177),Vector3(0.018,0.034,0.012),RUST_STEEL,Vector3(0.08,0,0),METAL,0.002)
				# Side cheek guard wings protecting temples.
				for s in [-1,1]:
					f.plate(Vector3(s*0.144,-0.048,-0.056),Vector3(0.034,0.128,0.132),RUST_STEEL,Vector3(0.12,s*0.18,0),METAL,0.006)
			"Taucher":
				# Iconic Mark V Deep-Sea Brass Diver domed helmet (22-sided smooth tarnished bronze!).
				f.shape([
					[-0.082,0.194,0.196,0.002],
					[-0.020,0.208,0.212,0.000],
					[0.068,0.212,0.214,0.000],
					[0.154,0.196,0.200,0.004],
					[0.218,0.150,0.154,0.008],
					[0.258,0.088,0.092,0.010],
					[0.272,0.024,0.026,0.010]
				],BRONZE,Vector3.ZERO,Vector3.ZERO,22,METAL,true,0.28)
				# Flared bolted bronze neck-lock ring connecting seamlessly into corselet.
				f.ring(Vector3(0,-0.082,0.002),0.222,0.168,0.044,BRONZE_DARK,Vector3.ZERO,22,METAL)
				f.rivets(Vector3(0,-0.072,0.002),0.214,12,0.011,BRASS,Vector3.ZERO,METAL)
				# Front circular porthole rim, dark glass lens, glowing cursed gold eyes behind grille!
				var front_p=Vector3(0,0.052,-0.205)
				f.ring(front_p,0.118,0.086,0.042,BRASS,Vector3(PI*0.5,0,0),24,METAL)
				f.oval(front_p+Vector3(0,0,0.006),Vector3(0.088,0.088,0.016),"13262d",Vector3.ZERO,20,GLASS)
				for s in [-1,1]:
					f.oval(front_p+Vector3(s*0.036,0.008,-0.002),Vector3(0.022,0.017,0.010),"ffe66e",Vector3.ZERO,10,GLOW)
				# Criss-cross protective bronze grille bars.
				for i in [-1,0,1]:
					var l=0.168 if i==0 else 0.142
					f.tube(front_p+Vector3(i*0.040,-l*0.5,-0.020),front_p+Vector3(i*0.040,l*0.5,-0.020),0.0085,0.0085,BRONZE_DARK,8,METAL)
					f.tube(front_p+Vector3(-l*0.5,i*0.038,-0.020),front_p+Vector3(l*0.5,i*0.038,-0.020),0.0075,0.0075,BRONZE_DARK,8,METAL)
				# Twin side oval portholes & grille crossbars.
				for s in [-1,1]:
					var sp=Vector3(s*0.198,0.058,0.010)
					f.ring(sp,0.072,0.050,0.036,BRASS,Vector3(0,0,s*PI*0.5),18,METAL)
					f.oval(sp-Vector3(s*0.006,0,0),Vector3(0.014,0.052,0.052),"142830",Vector3.ZERO,16,GLASS)
					f.tube(sp+Vector3(s*0.018,-0.052,0),sp+Vector3(s*0.018,0.052,0),0.0065,0.0065,BRONZE_DARK,6,METAL)
					f.tube(sp+Vector3(s*0.018,0,-0.052),sp+Vector3(s*0.018,0,0.052),0.0065,0.0065,BRONZE_DARK,6,METAL)
					# Hose inlet valve boss at lower sides for smooth breathing-hose anchor.
					f.ring(Vector3(s*0.190,-0.026,0.072),0.030,0.014,0.034,BRONZE_DARK,Vector3(0.2,s*0.4,s*PI*0.5),14,METAL)
				# Top exhaust valve & curved brass grab handle.
				f.shape([[0.250,0.044,0.044],[0.286,0.036,0.036]],BRONZE_DARK,Vector3(0,0,0.01),Vector3.ZERO,14,METAL)
				f.tube(Vector3(-0.078,0.224,0.012),Vector3(0.078,0.224,0.012),0.010,0.010,BRASS,10,METAL,true,Vector3(0,0.064,0.01))
			"Lotsin":
				# Gaunt decayed harbor officer under sculpted storm peaked captain cap!
				_skull_base(f,SKIN_PALE,0.016,0.98,1.0,"ff8a2a",0.95)
				# Peaked navy storm captain cap seated flush onto brow.
				f.shape([
					[0.068,0.140,0.150,0.008],
					[0.120,0.154,0.162,0.006],
					[0.178,0.168,0.178,0.012],
					[0.204,0.148,0.158,0.014],
					[0.218,0.078,0.088,0.014]
				],"21354c",Vector3.ZERO,Vector3(-0.10,0,0),18,CLOTH)
				f.ring(Vector3(0,0.096,0.004),0.148,0.132,0.022,DARK_LEATHER,Vector3(-0.10,0,0),18,LEATHER)
				f.plate(Vector3(0,0.078,-0.148),Vector3(0.194,0.018,0.098),"14181e",Vector3(0.28,0,0),LEATHER,0.006)
				f.plate(Vector3(0,0.146,-0.140),Vector3(0.056,0.046,0.018),BRASS,Vector3(-0.18,0,0),METAL,0.004)
				# Brass lighthouse-lens monocle seated flush on right eye orbit!
				var mp=Vector3(0.052,0.022,-0.118)
				f.ring(mp,0.044,0.030,0.034,BRASS,Vector3(PI*0.5,-0.18,0),20,METAL)
				f.oval(mp+Vector3(0,0,-0.014),Vector3(0.030,0.030,0.016),"ffaa40",Vector3.ZERO,16,GLOW)
				f.tube(mp+Vector3(0.038,0.004,0.012),Vector3(0.116,0.024,0.004),0.006,0.006,BRASS,8,METAL)
			"Echogeber":
				# Mutated skull fused with steel telemetry headset, jaw clamp & glowing magenta visor!
				_skull_base(f,SKIN_PALE,0.028,0.96,1.0,"ff52b8",0.9)
				# Steel telemetry helmet crown seated flush onto skull.
				f.shape([
					[0.044,0.140,0.150,0.006],
					[0.114,0.146,0.154,0.010],
					[0.172,0.114,0.122,0.016],
					[0.200,0.046,0.054,0.018]
				],"34263a",Vector3.ZERO,Vector3.ZERO,18,METAL,true,0.3)
				f.ring(Vector3(0,0.058,0.004),0.150,0.132,0.020,"6e5874",Vector3.ZERO,18,METAL)
				# Pulsing magenta radar-visor strip flush across both eye sockets.
				f.plate(Vector3(0,0.024,-0.120),Vector3(0.194,0.044,0.038),DARK_STEEL,Vector3(0.06,0,0),METAL,0.006)
				f.plate(Vector3(0,0.024,-0.138),Vector3(0.166,0.024,0.014),"ff52b8",Vector3(0.06,0,0),GLOW,0.002)
				# Steel jaw-clamp brace + glowing ear transceiver cups.
				for s in [-1,1]:
					f.ring(Vector3(s*0.138,0.022,0.008),0.052,0.028,0.036,DARK_STEEL,Vector3(0,0,s*PI*0.5),16,METAL)
					f.oval(Vector3(s*0.154,0.022,0.008),Vector3(0.010,0.026,0.026),"ff52b8",Vector3.ZERO,12,GLOW)
					f.tube(Vector3(s*0.134,-0.008,0.006),Vector3(s*0.064,-0.114,-0.104),0.009,0.007,BRASS,8,METAL,true,Vector3(s*0.012,-0.020,-0.015))
				# Small crown signal fin.
				f.plate(Vector3(0,0.202,0.016),Vector3(0.018,0.074,0.112),"7d4a6f",Vector3(-0.22,0,0),METAL,0.003)
	var mesh=f.attach(head,key)
	mesh.scale=Vector3(.74,.795,.76) if kind!="Taucher" else Vector3(.84,.9,.84)

static func _fatigues(f,cloth,runner):
	var flap="684233" if runner else "626047"
	var seam="362c22"
	# Separate collar, placket and bellow pockets follow the chest taper.
	f.shape([[.522,.154,.133,-.031],[.574,.145,.119,-.031],[.641,.113,.098,-.035]],seam,Vector3.ZERO,Vector3.ZERO,12,CLOTH)
	for s in [-1,1]:
		f.plate(Vector3(s*.078,.546,-.173),Vector3(.087,.139,.028),flap,Vector3(-.29,s*-.34,s*-.52),CLOTH,.006)
		f.plate(Vector3(s*.177,.577,-.063),Vector3(.122,.025,.089),flap,Vector3(.15,0,-s*.31),CLOTH,.005)
		var rot=Vector3(-.15,-s*.28,s*.062)
		var chest=Vector3(.116*s,.384,-.165)
		f.plate(chest,Vector3(.123,.122,.034),flap,rot,CLOTH,.009)
		f.plate(chest+Vector3(0,.044,-.021),Vector3(.128,.047,.015),cloth,rot,CLOTH,.004)
		f.plate(chest+Vector3(0,.037,-.031),Vector3(.014,.014,.006),seam,rot,METAL,.002)
		var pouch=Vector3(.126*s,.053,-.119)
		f.plate(pouch,Vector3(.095,.112,.075),"43372b",rot,LEATHER,.009)
		f.plate(pouch+Vector3(0,.031,-.04),Vector3(.103,.057,.018),"66523a",rot,CLOTH,.005)
		for j in 5:
			var a=Vector3(s*(.021+j*.031),.012,-.13+.012*j)
			f.tube(a,a+Vector3(s*.017,-.089+.042*sin(j*4.+s),-.017),.029,.006,cloth,5,CLOTH,false)
	for i in 6:
		var y=.117+i*.063
		var z=-.144-.054*smoothstep(.15,.43,y)
		f.plate(Vector3(.001,y,z),Vector3(.029,.074,.014),flap,Vector3(-.135,0,.065),CLOTH,.003)
		f.plate(Vector3(0,y,z-.009),Vector3(.011,.013,.005),seam,Vector3.ZERO,METAL,.002)
	# Webbing from the left shoulder down to the belt, with two keepers.
	var strap=[Vector3(.164,.586,-.094),Vector3(.151,.523,-.197),Vector3(.121,.379,-.212),Vector3(.089,.236,-.141),Vector3(.069,.085,-.143)]
	for j in range(1,strap.size()):
		var p=strap[j-1]
		var q=strap[j]
		var dir=(p-q).normalized()
		var angle=Vector3(asin(dir.z),0.,-atan2(dir.x,dir.y))
		f.plate((p+q)*.5,Vector3(.051,p.distance_to(q)+.012,.013),seam,angle,CLOTH,.003)
		if j in [2,4]: f.plate((p+q)*.5-Vector3.BACK*.009,Vector3(.059,.027,.014),"77603f",angle,METAL,.003)
	# Torn jacket on one side, with uneven strips and dark lining.
	var wound=Vector3(-.053,.28,-.163)
	f.shape([[-.112,.022,.009,.026],[-.062,.07,.017,.007],[.004,.064,.021,-.004],[.062,.083,.012,-.02],[.125,.024,.016,-.039]],GORE,wound,Vector3(0,0,.296),9,WOUND,false)
	for i in 5:
		var a=wound+Vector3(-.07+i*.023,.017+.023*sin(i*10.),-.024)
		f.tube(a,a+Vector3(.014,-.079-.038*cos(i*5.),.013),.014,.004,"762c22" if i%2 else BRUISE,6,WOUND)
	for i in 3:
		var a=wound+Vector3(-.066,.045+i*.02,-.036)
		f.tube(a,a+Vector3(.064-i*.011,.016,-.008),.006,.003,"998068",6,BONE)
	for side in [-1,1]:
		f.plate(Vector3(side*.131,.353,.145),Vector3(.046,.45,.023),seam,Vector3(0,0,.191*side),LEATHER,.005)
	f.plate(Vector3(.082,.27,.15),Vector3(.208,.235,.061),flap,Vector3(.05,.13,-.11),CLOTH,.015)

static func workwear(f,variant,cloth):
	var fitter=variant==Outfit.FITTER
	var bib="263744" if fitter else "978e79"
	# Front panels follow the chest rather than floating off the waist.
	f.shape([[.071,.184,.146],[.204,.174,.144,-.006],[.35,.215,.16,-.016],[.434,.225,.17,-.017]],bib,Vector3.ZERO,Vector3.ZERO,18,CLOTH)
	for s in [-1,1]:
		var tilt=Vector3(-.12,-.23*s,0)
		if fitter:
			f.plate(Vector3(s*.121,.491,-.18),Vector3(.054,.194,.019),bib,tilt,CLOTH,.005)
			f.plate(Vector3(s*.122,.422,-.194),Vector3(.056,.041,.016),BRASS,tilt,METAL,.004)
			f.plate(Vector3(s*.122,.422,-.205),Vector3(.038,.02,.008),bib,tilt,CLOTH,.002)
		else:
			f.plate(Vector3(s*.082,.515,-.183),Vector3(.102,.219,.023),"c9c2a8",Vector3(-.19,-.18*s,-.51*s),CLOTH,.007)
			for j in 4:
				f.tube(Vector3(.043*j*s,.089,-.125),Vector3(.044*j*s,-.16+.041*sin(j*4+s),-.15),.049,.021,bib,6,CLOTH)
	f.plate(Vector3(.015,.318,-.177),Vector3(.204,.134,.022),bib,Vector3(-.16,0,0),CLOTH,.008)
	f.plate(Vector3(.015,.37,-.192),Vector3(.205,.014,.008),cloth,Vector3.ZERO,CLOTH,.002)
	if fitter:
		for i in 3:
			var p=Vector3(.032*i,.383,-.188)
			f.tube(p,p+Vector3(.007,.045+.016*i,-.005),.01,.012,[RUST_STEEL,"c48536","862e22"][i],7,METAL)
		f.plate(Vector3(-.184,.084,-.093),Vector3(.092,.183,.092),"583624",Vector3(.1,-.28,.13),LEATHER,.009)
	else:
		f.plate(Vector3(-.137,.432,-.186),Vector3(.079,.103,.015),"68402a",Vector3(.03,.25,-.11),LEATHER,.005)
		f.plate(Vector3(-.137,.435,-.195),Vector3(.062,.075,.009),"c9b57e",Vector3(.03,.25,-.11),CLOTH,.002)
		f.plate(Vector3(-.137,.443,-.201),Vector3(.038,.027,.005),"423833",Vector3(.03,.25,-.11),CLOTH,.002)
	for i in 4:
		var p=Vector3(-.133+i*.009,.274-i*.029,-.141)
		f.tube(p,p+Vector3(.09,.048,-.054),.013,.003,GORE,6,WOUND,true,Vector3(0,0,-.013))

static func _build_torso(body,kind,cloth,heavy,skin=SKIN_BASE,variant=0):
	var key="zbody_v2_"+kind+str(variant)
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		var w=1.18 if heavy else (0.94 if kind=="Läufer" else 1.0)
		var d=1.14 if heavy else 1.0
		var main_mat=CLOTH
		# Base torso loft with organic hunched upper back & narrow waist.
		f.shape([
			[-0.085,0.162*w,0.118*d],
			[0.085,0.184*w,0.128*d],
			[0.240,0.164*w,0.132*d,-0.004],
			[0.420,0.228*w,0.162*d,-0.016],
			[0.525,0.258*w,0.164*d,-0.028],
			[0.592,0.204*w,0.132*d,-0.032],
			[0.642,0.102*w,0.098*d,-0.034]
		],cloth,Vector3.ZERO,Vector3.ZERO,18,main_mat)
		# Heavy leather waist belt + brass buckle + rounded pelvis bridge connecting thighs cleanly.
		f.oval(Vector3(0,-0.020,0.000),Vector3(0.184*w,0.108,0.128*d),"262c30" if not heavy else cloth,Vector3.ZERO,16,CLOTH)
		if variant in [Outfit.FIELD,Outfit.GUARD]:
			f.shape([[.055,.199*w,.154*d],[.114,.193*w,.153*d]],DARK_LEATHER,Vector3.ZERO,Vector3.ZERO,18,LEATHER)
			f.plate(Vector3(0,.086,-.158*d),Vector3(.081,.051,.022),BRASS,Vector3.ZERO,METAL,.005)
			f.plate(Vector3(0,.086,-.171*d),Vector3(.056,.026,.008),DARK_LEATHER,Vector3.ZERO,LEATHER,.003)
		if variant in [Outfit.FITTER,Outfit.ORDERLY]:
			workwear(f,variant,cloth)
		elif kind in ["Infizierter","Läufer"]:
			_fatigues(f,cloth,kind=="Läufer")
			if variant==Outfit.GUARD:
				f.plate(Vector3(0,.35,.175),Vector3(.32,.43,.134),"3d432a",Vector3.ZERO,CLOTH,.022)
				for i in 6:
					var p=Vector3(.104+i*.019,.295,-.208+.008*i)
					f.tube(p,p+Vector3(0,.074,0),.009,.007,BRASS,7,METAL)
		# Hunched spine ridge bumps along back.
		if not heavy:
			for i in 5:
				f.oval(Vector3(0,0.19+i*0.072,0.132+0.016*sin(i*0.6)),Vector3(0.022,0.026,0.024),IVORY_AGED if i>1 and kind=="Läufer" else BRUISE,Vector3.ZERO,8,BONE if i>1 and kind=="Läufer" else FLESH)
		# Belt side pouches.
		for s in [-1,1]:
			f.plate(Vector3(s*0.185*w,0.046,-0.056),Vector3(0.068,0.086,0.086),"352e27",Vector3(0,s*0.2,0),LEATHER,0.008)
		match kind:
			"Rufer":
				# Tattered purple technician coat + swollen mutagenic glowing vocal sacs & cables!
				f.ring(Vector3(0,0.614,-0.032),0.134,0.100,0.082,cloth,Vector3(0.14,0,0),18,CLOTH)
				f.oval(Vector3(0,0.475,-0.148),Vector3(0.112,0.094,0.048),"421f54",Vector3.ZERO,14,WOUND)
				for s in [-1,1]:
					f.oval(Vector3(s*0.074,0.505,-0.162),Vector3(0.036,0.042,0.030),"9a36cc",Vector3.ZERO,12,GLOW)
					f.tube(Vector3(s*0.165,0.555,-0.048),Vector3(s*0.105,0.220,-0.156),0.009,0.007,DARK_LEATHER,8,LEATHER,true,Vector3(s*0.052,-0.02,-0.042))
				# Broken hip radio unit.
				f.plate(Vector3(-0.192,0.148,-0.048),Vector3(0.062,0.118,0.078),DARK_STEEL,Vector3(0,0,0.12),METAL,0.005)
				f.oval(Vector3(-0.222,0.184,-0.062),Vector3(0.010,0.012,0.012),"d44dff",Vector3.ZERO,8,GLOW)
			"Kletterer":
				# Rigging climbing harness straps, D-rings, carabiner & coiled rope on hip!
				f.ring(Vector3(0,0.612,-0.030),0.124,0.094,0.058,"3d5354",Vector3(0.14,0,0),18,CLOTH)
				for s in [-1,1]:
					f.tube(Vector3(s*0.142,0.578,-0.088),Vector3(s*0.104,0.066,-0.132),0.022,0.020,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,-0.042))
					f.tube(Vector3(s*0.142,0.578,0.088),Vector3(s*0.104,0.066,0.118),0.022,0.020,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,0.042))
					f.ring(Vector3(s*0.116,0.440,-0.166),0.028,0.018,0.012,BRASS,Vector3(PI*0.5,s*0.2,0),14,METAL)
				f.plate(Vector3(0,0.340,-0.158),Vector3(0.168,0.048,0.024),DARK_LEATHER,Vector3.ZERO,LEATHER,0.005)
				f.plate(Vector3(0,0.340,-0.172),Vector3(0.068,0.056,0.018),RUST_STEEL,Vector3.ZERO,METAL,0.004)
				# Coiled climbing rope hung on right hip.
				for i in 3:
					f.ring(Vector3(0.205,0.060+i*0.018,0.010),0.072,0.052,0.018,"8e7856",Vector3(0.25,0,PI*0.42),16,CLOTH)
			"Zünder":
				for s in [-1,1]:
					var p=Vector3(s*.129,0,.196)
					f.shape([[.016,.057,.057],[.08,.109,.109],[.69,.109,.109],[.742,.074,.074]],"a33719",p,Vector3.ZERO,12,METAL)
					for y in [.18,.55]:
						f.ring(p+Vector3.UP*y,.117,.094,.056,"d9b469",Vector3.ZERO,12,METAL)
					f.tube(p+Vector3.UP*.74,Vector3(s*.052,.4,-.203),.022,.017,DARK_LEATHER,9,LEATHER,true,Vector3(.12*s,.22,-.1))
				f.plate(Vector3(0,.37,-.176),Vector3(.254,.262,.074),DARK_STEEL,Vector3.ZERO,METAL,.017)
				f.oval(Vector3(0,.37,-.234),Vector3(.113,.113,.048),"ff710e",Vector3.ZERO,16,GLOW)
				f.ring(Vector3(0,.37,-.235),.119,.095,.044,BRASS,Vector3(PI*.5,0,0),18,METAL)
			"Brecher":
				# Bolted scrap-steel juggernaut breastplate tightly strapped to torso!
				f.plate(Vector3(0,0.390,-0.164),Vector3(0.355,0.340,0.062),DARK_STEEL,Vector3(-0.08,0,0),METAL,0.016)
				f.plate(Vector3(0,0.390,0.160),Vector3(0.345,0.320,0.062),DARK_STEEL,Vector3(0.06,0,0),METAL,0.014)
				for s in [-1,1]:
					# Heavy leather over-shoulder & side buckle straps locking armor plate onto body.
					f.tube(Vector3(s*0.138,0.540,-0.174),Vector3(s*0.138,0.540,0.154),0.026,0.026,DARK_LEATHER,8,LEATHER,true,Vector3(0,0.065,0))
					f.tube(Vector3(s*0.168,0.340,-0.170),Vector3(s*0.168,0.340,0.156),0.022,0.022,DARK_LEATHER,8,LEATHER,true,Vector3(s*0.095,0,0))
				for i in 4:
					f.plate(Vector3(-0.096+i*0.064,0.295,-0.198),Vector3(0.032,0.072,0.012),"a87028",Vector3(-0.08,0,0.45),METAL,0.003)
				f.rivets(Vector3(0,0.390,-0.198),0.140,8,0.010,BRASS,Vector3(PI*0.5-0.08,0,0),METAL)
				f.ring(Vector3(0,0.612,-0.030),0.172,0.128,0.078,RUST_STEEL,Vector3(0.14,0,0),18,METAL) # Armored gorget collar
				# Massive bolted & spiked left ramming pauldron!
				f.oval(Vector3(-0.295,0.525,-0.020),Vector3(0.140,0.145,0.175),RUST_STEEL,Vector3(0,0,0.38),16,METAL)
				for i in 3:
					f.tube(Vector3(-0.360,0.500+i*0.052,-0.075+i*0.062),Vector3(-0.465,0.545+i*0.056,-0.085+i*0.064),0.022,0.005,IVORY_AGED,8,METAL)
				f.oval(Vector3(0.290,0.520,-0.018),Vector3(0.118,0.122,0.152),DARK_STEEL,Vector3(0,0,-0.36),14,METAL)
				# Heavy waist chain links.
				for i in 8:
					var a=TAU*i/8.0
					f.ring(Vector3(sin(a)*0.228,0.064,-cos(a)*0.168),0.032,0.020,0.012,RUST_STEEL,Vector3(0,a,PI*0.35),12,METAL)
			"Taucher":
				# Mark V Heavy Vulcanized Diving Suit + Bolted Bronze Corselet SEALED flush up to helmet lock ring!
				f.shape([[0.465,0.308,0.236,-0.020],[0.578,0.282,0.220,-0.042],[0.682,0.222,0.200,-0.082]],BRONZE,Vector3.ZERO,Vector3.ZERO,22,METAL,true,0.35)
				f.rivets(Vector3(0,0.515,-0.020),0.278,12,0.011,BRASS,Vector3.ZERO,METAL)
				# Lead chest & back ballast plates strapped tightly with leather harness.
				f.plate(Vector3(0,0.330,-0.176),Vector3(0.300,0.215,0.056),DARK_STEEL,Vector3(-0.06,0,0),METAL,0.012)
				f.plate(Vector3(0,0.330,-0.208),Vector3(0.150,0.048,0.014),BRASS,Vector3(-0.06,0,0),METAL,0.004)
				for s in [-1,1]:
					f.tube(Vector3(s*0.162,0.530,-0.120),Vector3(s*0.162,0.072,-0.166),0.028,0.026,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,-0.054))
					f.tube(Vector3(s*0.162,0.530,0.118),Vector3(s*0.162,0.072,0.148),0.028,0.026,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,0.062))
					# Sculpted rounded padded canvas shoulder guards (NO floating lamp cones!).
					f.oval(Vector3(s*0.295,0.505,-0.025),Vector3(0.122,0.128,0.148),"4d3d2c",Vector3(0,0,-s*0.28),16,CLOTH)
					f.ring(Vector3(s*0.305,0.505,-0.025),0.122,0.104,0.018,BRONZE_DARK,Vector3(0,0,-s*0.35),16,METAL)
				# Heavy weighted bronze diver waist belt blocks.
				for i in 6:
					var a=TAU*i/6.0+0.52
					f.plate(Vector3(sin(a)*0.228,0.042,-cos(a)*0.168),Vector3(0.088,0.084,0.044),BRONZE_DARK if i%2==0 else DARK_STEEL,Vector3(0,-a,0),METAL,0.008)
				# Twin corroded steel oxygen tanks + brass manifold + dial + curved hoses into helmet sides!
				for s in [-1,1]:
					var tx=s*0.112
					f.shape([[0.120,0.088,0.088],[0.545,0.090,0.090],[0.618,0.062,0.062],[0.648,0.024,0.024]],"455d59",Vector3(tx,0,0.236),Vector3.ZERO,16,METAL,true,0.3)
					f.ring(Vector3(tx,0.22,0.236),0.096,0.082,0.024,BRONZE_DARK,Vector3.ZERO,16,METAL)
					f.ring(Vector3(tx,0.48,0.236),0.096,0.082,0.024,BRONZE_DARK,Vector3.ZERO,16,METAL)
					f.shape([[0.640,0.028,0.028],[0.692,0.022,0.022]],BRASS,Vector3(tx,0,0.236),Vector3.ZERO,12,METAL)
					# Smooth corrugated rubber breathing hoses curving up & over shoulders into helmet inlets!
					f.tube(Vector3(tx,0.680,0.230),Vector3(s*0.188,0.728,-0.032),0.026,0.024,DARK_LEATHER,10,LEATHER,true,Vector3(s*0.105,0.165,0.015))
				f.tube(Vector3(-0.112,0.668,0.236),Vector3(0.112,0.668,0.236),0.020,0.020,BRASS,10,METAL)
				f.ring(Vector3(0,0.678,0.278),0.038,0.026,0.020,BRASS,Vector3(PI*0.5,0,0),16,METAL)
			"Lotsin":
				# Dramatic broad-shouldered navy storm greatcoat + brass buttons + chest beacon lantern!
				f.shape([[-0.220,0.242,0.182],[0.020,0.228,0.162],[0.180,0.205,0.156]],cloth,Vector3.ZERO,Vector3.ZERO,18,CLOTH)
				f.ring(Vector3(0,0.625,-0.030),0.154,0.114,0.110,"1c2e42",Vector3(0.22,0,0),18,CLOTH)
				# Upturned lapels & double-breasted brass button rows.
				for s in [-1,1]:
					f.plate(Vector3(s*0.118,0.485,-0.174),Vector3(0.088,0.250,0.028),"1c2e42",Vector3(-0.14,s*0.26,-s*0.22),CLOTH,0.008)
					f.oval(Vector3(s*0.295,0.560,-0.022),Vector3(0.126,0.044,0.116),BRASS,Vector3(0,0,-s*0.24),14,METAL)
					for bi in 4:
						f.oval(Vector3(s*0.098,0.16+bi*0.092,-0.188),Vector3(0.014,0.014,0.010),BRASS,Vector3.ZERO,8,METAL)
				# Cracked brass lighthouse beacon lantern strapped across chest with crisp iron cage bars!
				f.plate(Vector3(0,0.365,-0.178),Vector3(0.184,0.206,0.070),BRONZE_DARK,Vector3(-0.08,0,0),METAL,0.010)
				f.shape([[0.292,0.052,0.040],[0.438,0.052,0.040]],"d47d28",Vector3(0,0,-0.198),Vector3(-0.08,0,0),14,GLOW)
				for i in [-1,0,1]:
					f.tube(Vector3(i*0.044,0.276,-0.232),Vector3(i*0.044,0.454,-0.218),0.011,0.011,DARK_STEEL,6,METAL)
				f.tube(Vector3(-0.078,0.365,-0.228),Vector3(0.078,0.365,-0.228),0.010,0.010,DARK_STEEL,6,METAL)
				f.tube(Vector3(-0.165,0.545,-0.090),Vector3(0.088,0.340,-0.182),0.024,0.022,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,-0.045))
				f.tube(Vector3(0.165,0.545,-0.090),Vector3(-0.088,0.340,-0.182),0.024,0.022,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,-0.045))
			"Echogeber":
				# Armored coastal transceiver torso + magenta capacitor core inside crisp bronze rings!
				f.plate(Vector3(0,0.375,-0.168),Vector3(0.340,0.340,0.068),DARK_STEEL,Vector3(-0.08,0,0),METAL,0.014)
				# Open steel chest cage holding vertical glowing magenta capacitor core.
				f.shape([[0.246,0.038,0.038],[0.498,0.038,0.038]],"c83296",Vector3(0,0,-0.204),Vector3(-0.08,0,0),16,GLOW)
				for i in 4:
					f.ring(Vector3(0,0.276+i*0.066,-0.204+i*0.005),0.064,0.040,0.018,BRASS,Vector3(-0.08,0,0),16,METAL)
				for s in [-1,1]:
					f.tube(Vector3(s*0.056,0.248,-0.214),Vector3(s*0.056,0.496,-0.196),0.009,0.009,DARK_STEEL,6,METAL)
				# Heavy rear transceiver pack with twin tapered radio masts & resonant coils!
				f.plate(Vector3(0,0.380,0.205),Vector3(0.345,0.390,0.145),"2d2432",Vector3(0.06,0,0),METAL,0.014)
				for s in [-1,1]:
					f.oval(Vector3(s*0.295,0.515,-0.020),Vector3(0.118,0.116,0.140),"3a2a3f",Vector3(0,0,-s*0.28),14,METAL)
					var mx=s*0.148
					f.tube(Vector3(mx,0.545,0.215),Vector3(mx*1.28,1.18,0.185),0.022,0.008,"5a5462",10,METAL)
					for ci in 3:
						var t=0.28+ci*0.25
						var cp=Vector3(lerpf(mx,mx*1.28,t),lerpf(0.545,1.18,t),lerpf(0.215,0.185,t))
						f.ring(cp,0.042-ci*0.006,0.018,0.022,"ff52b8",Vector3(-0.05,0,-s*0.08),14,GLOW)
					# Arcing copper signal cable from pack into shoulders.
					f.tube(Vector3(mx,0.500,0.268),Vector3(s*0.262,0.560,0.020),0.015,0.013,BRASS,8,METAL,true,Vector3(s*0.060,0.125,0.055))
		if kind!="Taucher":
			var neck=Vector3(0,.565,-.046)
			f.tube(neck,Vector3(0,.75,-.126),.092,.072,skin,11,FLESH)
			for s in [-1,1]:
				f.tube(neck+Vector3(s*.056,.015,-.064),Vector3(s*.082,.741,-.112),.012,.008,BRUISE,7,FLESH)
	var mesh=f.attach(body,key)
	mesh.scale=Vector3(.91,1,.85) if heavy else Vector3(.834,1,.788)

static func _build_limb(node,section,s,kind,skin,cloth,heavy,variant):
	var key="zlimb_v2_%s_%d_%s_%d"%[section,s,kind,variant]
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		var pant="474636" if kind in ["Infizierter","Kletterer"] else ("2c282a" if kind=="Läufer" else ("2e2938" if kind=="Rufer" else ("3d3428" if kind=="Taucher" else ("1f2c3c" if kind=="Lotsin" else "2b262f"))))
		var bw=1.18 if heavy else (0.90 if kind=="Läufer" else 1.0)
		if kind=="Infizierter": pant=TROUSERS[variant]
		match section:
			"thigh":
				f.shape([
					[-0.445,0.078*bw,0.086*bw],
					[-.398,.082*bw,.093*bw],
					[-.37,.099*bw,.109*bw,.002],
					[-.35,.087*bw,.094*bw],
					[-.309,.096*bw,.11*bw,-.006],
					[-.29,.092*bw,.098*bw],
					[-0.260,0.098*bw,0.106*bw],
					[-0.120,0.118*bw,0.124*bw],
					[0.000,0.112*bw,0.122*bw],
					[0.068,0.076*bw,0.080*bw]
				],pant,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				if kind=="Kletterer":
					f.ring(Vector3(0,-0.25,0),0.108,0.088,0.030,DARK_LEATHER,Vector3.ZERO,14,LEATHER)
				elif kind=="Brecher":
					f.plate(Vector3(s*0.055,-0.22,-0.088),Vector3(0.118,0.165,0.036),DARK_STEEL,Vector3(0,s*0.35,0),METAL,0.008)
				elif kind=="Infizierter" and variant in [Outfit.GUARD,Outfit.FIELD]:
					f.plate(Vector3(s*.094,-.207,0),Vector3(.051,.152,.159),"55543e",Vector3(.08,0,.06*s),CLOTH,.008)
					f.plate(Vector3(s*.115,-.155,0),Vector3(.023,.055,.17),"69654f",Vector3(.08,0,0),CLOTH,.006)
			"shin":
				# Rounded knee joint sphere bridging thigh & shin smoothly at ANY bend angle!
				f.oval(Vector3(0,0.002,0.000),Vector3(0.082*bw,0.080*bw,0.088*bw),pant,Vector3.ZERO,14,CLOTH)
				f.shape([
					[-0.365,0.066*bw,0.068*bw],
					[-.27,.086*bw,.098*bw],
					[-.237,.094*bw,.107*bw,.009],
					[-.216,.081*bw,.094*bw],
					[-.197,.088*bw,.098*bw,.017],
					[-0.120,0.082*bw,0.098*bw,0.010],
					[0.000,0.084*bw,0.096*bw]
				],pant,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				# Knee pad strapped cleanly around leg / flush ragged bloody tear!
				if variant==Outfit.FITTER:
					f.plate(Vector3(0,-.045,-.075),Vector3(.123,.14,.026),"473831",Vector3(.12,0,0),LEATHER,.01)
				elif kind=="Infizierter" and s==-1 and variant!=Outfit.ORDERLY:
					f.oval(Vector3(0,-0.012,-0.078),Vector3(0.046,0.048,0.018),GORE,Vector3.ZERO,10,WOUND)
					f.oval(Vector3(0,-0.012,-0.090),Vector3(0.020,0.022,0.010),IVORY_AGED,Vector3.ZERO,8,BONE)
				elif kind in ["Kletterer","Brecher","Taucher","Echogeber"]:
					f.ring(Vector3(0,-0.032,0.000),0.092*bw,0.074*bw,0.028,DARK_LEATHER,Vector3.ZERO,14,LEATHER)
					f.plate(Vector3(0,-0.032,-0.078*bw),Vector3(0.106*bw,0.108,0.034),DARK_STEEL if heavy else DARK_LEATHER,Vector3(0.08,0,0),METAL if heavy else LEATHER,0.008)
				# Heavy shin greave strapped cleanly on Brecher.
				if kind=="Brecher":
					f.ring(Vector3(0,-0.200,0.000),0.092*bw,0.072*bw,0.024,DARK_LEATHER,Vector3.ZERO,14,LEATHER)
					f.plate(Vector3(0,-0.200,-0.078),Vector3(0.118,0.205,0.034),RUST_STEEL,Vector3.ZERO,METAL,0.008)
				# Heavy laced rubber/leather harbor boot (or bronze lead-soled diver boot!).
				var boot_col=BRONZE_DARK if kind=="Taucher" else DARK_LEATHER
				var boot_mat=METAL if kind=="Taucher" else LEATHER
				f.shape([
					[-0.452,0.088*bw,0.148*bw,-0.054],
					[-0.388,0.088*bw,0.156*bw,-0.052],
					[-0.326,0.080*bw,0.096*bw],
					[-0.268,0.078*bw,0.084*bw]
				],boot_col,Vector3.ZERO,Vector3.ZERO,14,boot_mat)
				for j in 4:
					var v=Vector3(0,-.294-.021*j,-.084*bw-.011*j)
					for k in [-1,1]:
						f.tube(v+Vector3(.041*k*bw,0,.004),v+Vector3(-.041*k*bw,-.019,-.009),.004,.004,"695c46",5,CLOTH)
				# Sole tread rim.
				f.shape([[-0.464,0.092*bw,0.156*bw,-0.054],[-0.440,0.092*bw,0.156*bw,-0.054]],"121518",Vector3.ZERO,Vector3.ZERO,14,LEATHER)
				if heavy:
					f.oval(Vector3(0,-0.415,-0.162*bw),Vector3(0.082*bw,0.048,0.064*bw),BRASS if kind=="Taucher" else DARK_STEEL,Vector3.ZERO,12,METAL)
			"sleeve":
				f.shape([
					[-0.320,0.062*bw,0.060*bw],
					[-.245,.085*bw,.086*bw],
					[-.217,.073*bw,.079*bw,.005],
					[-.194,.086*bw,.094*bw],
					[-.167,.077*bw,.084*bw,-.005],
					[-0.100,0.088*bw,0.100*bw],
					[0.000,0.092*bw,0.102*bw],
					[0.082,0.056*bw,0.068*bw],
					[0.094,0.020*bw,0.040*bw]
				],cloth,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				if kind in ["Infizierter","Läufer"]:
					for j in 7:
						var a=TAU*j/7.
						var rag=Vector3(sin(a)*.065,-.25,cos(a)*.071)
						f.tube(rag,rag+Vector3(sin(a)*.013,-.092+.048*sin(j*9.+s),cos(a)*.012),.021,.003,cloth,6,CLOTH)
				if kind=="Infizierter":
					f.shape([[-0.215,0.088,0.102],[-0.174,0.089,0.103]],"a47a39" if variant==Outfit.FITTER else pant,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				elif kind=="Lotsin":
					for ci in 2:
						f.ring(Vector3(0,-0.270+ci*0.030,0),0.084,0.066,0.012,BRASS,Vector3.ZERO,14,METAL)
				elif kind=="Taucher":
					f.ring(Vector3(0,-0.296,0),0.092,0.064,0.036,BRASS,Vector3.ZERO,16,METAL)
				f.oval(Vector3(s*0.012,-0.296,0),Vector3(0.054*bw,0.072,0.056*bw),BRUISE,Vector3.ZERO,10,FLESH)
			"hand":
				var arm_skin=cloth if kind in ["Taucher","Lotsin","Echogeber"] else ("784c38" if kind=="Läufer" else skin)
				var arm_mat=CLOTH if kind in ["Taucher","Lotsin","Echogeber"] else FLESH
				f.shape([
					[-0.278,0.038*bw,0.040*bw],
					[-0.155,0.052*bw,0.056*bw],
					[-0.078,0.064*bw,0.066*bw],
					[0.016,0.058*bw,0.062*bw]
				],arm_skin,Vector3.ZERO,Vector3.ZERO,14,arm_mat)
				if kind=="Brecher":
					f.plate(Vector3(0,-0.165,0),Vector3(0.132,0.195,0.136),RUST_STEEL,Vector3.ZERO,METAL,0.010)
					f.rivets(Vector3(0,-0.165,0),0.074,6,0.009,BRASS,Vector3.ZERO,METAL)
				elif kind=="Echogeber":
					f.ring(Vector3(0,-0.140,0),0.076,0.054,0.018,BRASS,Vector3.ZERO,14,METAL)
					f.ring(Vector3(0,-0.210,0),0.070,0.046,0.018,"ff52b8",Vector3.ZERO,14,GLOW)
				elif kind=="Kletterer":
					f.ring(Vector3(0,-0.245,0),0.052,0.038,0.048,"6a6458",Vector3.ZERO,12,CLOTH)
				elif kind=="Taucher":
					# Heavy bronze cuff + vulcanized diver mitt.
					f.ring(Vector3(0,-0.268,0),0.064,0.044,0.032,BRASS,Vector3.ZERO,14,METAL)
				# Palm + 4 curved claws/fingers + thumb!
				var palm_col=BRONZE_DARK if kind=="Taucher" else (DARK_LEATHER if kind=="Brecher" else skin)
				var palm_mat=METAL if kind=="Taucher" else (LEATHER if kind=="Brecher" else FLESH)
				f.shape([[-.362,.053*bw,.026],[-.328,.059*bw,.033],[-.291,.048*bw,.033],[-.247,.037*bw,.039]],palm_col,Vector3.ZERO,Vector3.ZERO,9,palm_mat)
				if not heavy:
					for k in range(-1,2):
						f.tube(Vector3(.012*k,-.288,-.029),Vector3(.018*k,-.348,-.025),.004,.002,"775441",6,FLESH)
					if kind not in ["Taucher","Lotsin","Echogeber"]:
						f.shape([[-.147,.052*bw,.059*bw],[-.121,.056*bw,.064*bw]],"574b3a",Vector3.ZERO,Vector3(.06,0,s*.131),10,CLOTH)
				var claw_len=.105 if kind in ["Kletterer","Läufer"] else .086
				var claw_col=DARK_STEEL if kind=="Kletterer" else (GORE_BRIGHT if kind=="Läufer" else palm_col)
				var claw_mat=METAL if kind=="Kletterer" else (WOUND if kind=="Läufer" else palm_mat)
				for k in 4:
					var fx=(k-1.5)*0.024*bw
					var a=Vector3(fx,-.346,-.008)
					var b=a+Vector3(fx*.28,-claw_len*(.68-.094*absf(k-1.42)),.014)
					var c=b+Vector3(-fx*.15,-.021+.005*sin(s*4.+k),.028+.009*sin(k*2.7))
					f.tube(a,b,.012*bw,.009,claw_col,7,claw_mat)
					f.tube(b+Vector3.UP*.004,c,.01,.006,claw_col,7,claw_mat)
				f.tube(Vector3(-s*0.048*bw,-0.310,-0.014),Vector3(-s*0.068*bw,-0.362,-0.042),0.012*bw,0.006,claw_col,6,claw_mat,true,Vector3(-s*0.01,0,-0.012))
	var mesh=f.attach(node,key)
	var thickness=.91 if heavy else (.89 if section=="thigh" else .784)
	mesh.scale=Vector3(thickness,1.,.876 if section=="shin" else thickness)

# A short decal catches diffuse contact in the covered halls, where the sun
# cannot cast a silhouette. Projection follows sloped bridges and stairs.
static var contact_mask: GradientTexture2D
static func contact_shadow(root):
	if not contact_mask:
		contact_mask=GradientTexture2D.new()
		contact_mask.width=64
		contact_mask.height=64
		contact_mask.fill=GradientTexture2D.FILL_RADIAL
		contact_mask.fill_from=Vector2(.5,.5)
		contact_mask.fill_to=Vector2(.5,0.)
		contact_mask.gradient=Gradient.new()
		contact_mask.gradient.offsets=PackedFloat32Array([0.,.32,.72,1.])
		contact_mask.gradient.colors=PackedColorArray([Color("080914db"),Color("08091499"),Color("08091429"),Color("08091400")])
	var shadow=Decal.new()
	shadow.size=Vector3(1.19,.47,1.52)
	shadow.texture_albedo=contact_mask
	shadow.cull_mask=1
	shadow.normal_fade=.65
	shadow.distance_fade_enabled=true
	shadow.distance_fade_begin=14.
	shadow.distance_fade_length=6.
	shadow.add_to_group("infected_shadow")
	root.add_child(shadow)
	return shadow

static func zombie(y,kind,at,scale_hp,serial=-1):
	var boss=kind in ["Taucher","Lotsin","Echogeber"]
	var root=pivot(y,at)
	if serial<0:
		serial=y.get_meta("infected_count",0)
		y.set_meta("infected_count",serial+1)
	var variant=serial%COATS.size() if kind=="Infizierter" else Outfit.FIELD
	var cloth={
		"Läufer":"744333",
		"Rufer":"493d46",
		"Kletterer":"535d53",
		"Brecher":"524334",
		"Zünder":"a14a1c",
		"Taucher":"5a4632",
		"Lotsin":"243e59",
		"Echogeber":"4a2946"
	}.get(kind,COATS[variant])
	var skin=SKIN_PALE if kind in ["Rufer","Lotsin","Echogeber"] else (SKIN_FERAL if kind in ["Läufer","Brecher"] else SKIN_BASE)
	var scale=1.55 if boss else (1.24 if kind=="Brecher" else 1.0)
	root.scale=Vector3.ONE*scale
	if kind=="Infizierter":
		root.scale.x*=[.94,1.12,1.04,.89][variant]
		root.scale.z*=[1.,1.06,1.09,.93][variant]
		if variant==Outfit.ORDERLY: skin=SKIN_PALE
	var body=pivot(root,Vector3.UP*0.885)
	var heavy=boss or kind=="Brecher"
	_build_torso(body,kind,cloth,heavy,skin,variant)
	var head=pivot(body,Vector3(0,0.740 if kind=="Taucher" else (0.755 if heavy else 0.752),-0.100 if heavy else -0.135))
	_build_head(head,kind,cloth,variant)
	var legs=[]
	var arms=[]
	var knees=[]
	var elbows=[]
	var leg_x=.108 if heavy else .088
	var arm_x=.274 if heavy else .193
	for s in [-1,1]:
		var leg=pivot(root,Vector3(s*leg_x,0.89,0))
		var shin=pivot(leg,Vector3(0,-0.43,0))
		var arm=pivot(body,Vector3(s*arm_x,0.50,-0.028))
		var hand=pivot(arm,Vector3(0,-0.314,0))
		_build_limb(leg,"thigh",s,kind,skin,cloth,heavy,variant)
		_build_limb(shin,"shin",s,kind,skin,cloth,heavy,variant)
		_build_limb(arm,"sleeve",s,kind,skin,cloth,heavy,variant)
		_build_limb(hand,"hand",s,kind,skin,cloth,heavy,variant)
		legs.append(leg)
		knees.append(shin)
		arms.append(arm)
		elbows.append(hand)
	var wear=fposmod(at.x*7.31+at.z*3.47+serial*.618034,1.)
	for joint in [head,body]+arms+legs+elbows+knees:
		for item in joint.get_children():
			if item is MeshInstance3D:
				item.layers=2
				item.set_instance_shader_parameter("weathering",wear)
				item.add_to_group("infected_geometry")
				if y.environment.glow_enabled: item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var shadow=null
	if RenderingServer.get_current_rendering_method()=="forward_plus": shadow=contact_shadow(root)
	var hp=120.0*scale_hp*(14.0 if boss else (3.0 if kind=="Brecher" else (0.85 if kind=="Läufer" else (1.15 if kind!="Infizierter" else 1.0))))
	return {"node":root,"kind":kind,"body":body,"lean":(wear-.5)*.24,"head":head,"knees":knees,"elbows":elbows,"legs":legs,"arms":arms,"shadow":shadow,"hp":hp,"max":hp,"scale":scale,"boss":boss,"t":randf()*6,"wind":0.0,"delay":0.3,"speed":randf_range(1.38,1.92),"crawl":false,"fire":0.0,"slow":0.0,"rime":0.0,"ember":0.0,"burn_dps":0.0,"burn_source":-1,"push":Vector3.ZERO,"hurt":0.0,"special":randf_range(3,6),"charge":Vector3.ZERO,"rush":0.0,"lost":0.0,"rising":0.0,"exit_point":null,"recover":0.0,"mark":at,"arm":false}

# The sole is part of the shin mesh. Use the lowest corner of the boot
# to place the pelvis over the supporting foot throughout the stride.
static func stride(z,t,motion,sprint,weight):
	var floor_height=0.
	for i in 2:
		var s=2*i-1
		var forward=sin(t)*s
		var swing=maxf(0.,cos(t)*s)
		var lift=swing*swing*motion
		var angle=.105+motion*forward*lerpf(.36,.62,sprint)+lift*(.29+.17*sprint)+weight*.29
		var bend=-.21-lift*(.64+.54*sprint)-weight*.50
		z.legs[i].rotation.x=angle
		z.knees[i].rotation.x=bend
		var shin=angle+bend
		var toe=(.184 if shin<0 else .089)*absf(sin(shin))
		floor_height=maxf(floor_height,.43*cos(angle)+.464*cos(shin)+toe)
	var hips=floor_height-.008+.026*sprint*motion
	for leg in z.legs:
		leg.position.y=hips
	return hips

static func interrupt_attack(z):
	z.wind=0.
	z.attack_time=1.
	z.winding=false

static func animate(z,dt,pace=-1.0):
	var run=z.kind=="Läufer" or z.rush>0
	var heavy=z.scale>1.1
	var speed=(4.8 if run else 2.3) if pace<0. else pace
	var target=clampf(speed/1.35,0.,1.)
	z.motion=lerpf(z.get("motion",target),target,1.-exp(-dt*13.))
	var motion=z.motion
	var sprint=smoothstep(2.5,5.6,speed)
	if run: sprint=maxf(sprint,.78*motion)
	var cadence=clampf(speed*PI/(.65+.37*sprint)/z.scale,2.,18.)
	z.t+=dt*cadence*motion
	z.breath=z.get("breath",z.t)+dt*(1.9+z.lean*3.)
	var t=z.t
	var breath=sin(z.breath)
	var sway=cos(t)*motion
	var lead=(-1. if z.get("missing",1)==1 else 1.) if z.arm else signf(z.lean+.0001)
	# Attack begins on the wind-up edge. The network also sends a boolean
	# wind-up, so never interpret its numeric value as a remaining time.
	if z.wind>0 and not z.get("winding",false): z.attack_time=0.
	z.winding=z.wind>0
	var phase=z.get("attack_time",1.)
	if z.winding: phase=minf(phase,.32)
	elif phase<.32:
		# On peers the wind-up bit may clear early after an interrupt.
		phase=.66 if phase<.24 else .32
	z.attack_time=phase+dt*ATTACK_RATE
	var load_up=smoothstep(0.,.16,phase)*(1.-smoothstep(.16,.3,phase))
	var strike=smoothstep(.15,.32,phase)*(1.-smoothstep(.34,.66,phase))
	var twist=lead*(-.32*load_up+.24*strike)
	var hit=smoothstep(0.,.165,z.hurt)
	var zone=z.get("impact_zone",1)
	var head_hit=hit if zone==0 else 0.
	var body_hit=hit if zone in [1,CORE] else hit*.28
	var hips=stride(z,t,motion,sprint,load_up)
	var hunch=.22+(.06 if heavy else .13)*sprint+.17*strike-.12*load_up+.05*sway
	if z.kind=="Kletterer": hunch+=.11
	if z.kind=="Rufer" and z.special>5.45: hunch-=.18*sin((6.-z.special)*PI/.55)
	z.body.position=Vector3(.028*sway,hips-.018+.007*breath,.035)
	z.body.rotation=Vector3(-hunch+.32*body_hit+.019*breath,.14*sin(t)*motion+twist,
		z.lean+.064*sway+.12*lead*hit)
	z.prone=move_toward(z.get("prone",0.),float(z.crawl),dt*4.8)
	var low=smoothstep(0.,1.,z.prone)
	if low>0.:
		z.body.position=z.body.position.lerp(Vector3(.046*sway,.255+.032*sway,.18),low)
		z.body.rotation.x=lerpf(z.body.rotation.x,-1.05+.12*sway-.17*strike,low)
	var damp=.48 if heavy else 1.
	z.head.rotation=Vector3((.12+.05*sway+.35*head_hit)*damp+.53*hunch,
		-z.body.rotation.y*.64+.075*sin(.71*z.breath),(.08*breath+z.lean+.16*lead*hit)*damp)
	z.head.rotation.x=lerpf(z.head.rotation.x,.83+.05*sway,low)
	for i in 2:
		var s=2*i-1
		var primary=s==lead
		var forward=sin(t)*s*motion
		var reach=(.86 if primary else .39)+.13*sin(z.breath+s)-forward*(.37+.34*sprint)
		var elbow=.31+.44*sprint+.16*sway*s
		if heavy: reach=.45-.27*forward+.09*breath
		if low>0.:
			reach=lerpf(reach,1.94-.49*forward,low)
			elbow=lerpf(elbow,.34+.32*sway*s,low)
			# Drag the legs behind the hips while pulling forward by hand.
			z.legs[i].position.z=.18*low
			z.legs[i].position.y=lerpf(hips,.24,low)
			z.legs[i].rotation=Vector3(lerpf(z.legs[i].rotation.x,-1.24+.06*forward,low),.12*s*low,0)
			z.knees[i].rotation.x=lerpf(z.knees[i].rotation.x,-.42-.09*sway*s,low)
		var spread=.18+.052*sin(t+s)+.07*hit
		if primary:
			reach=lerpf(reach,1.19,load_up)
			elbow=lerpf(elbow,1.17,load_up)
			spread+=.71*load_up
			reach=lerpf(reach,1.95+.47*low,strike)
			elbow=lerpf(elbow,.11,strike)
			spread-=.26*strike
		else:
			reach+=.31*load_up-.29*strike
			spread+=.32*strike
		z.arms[i].rotation=Vector3(reach-.21*hit,s*.11*load_up,s*spread)
		z.elbows[i].rotation=Vector3(elbow,s*(.32-.28*strike),0)
		z.arms[i].visible=not z.arm or z.get("missing",1)!=i
		if zone==4+i:
			z.arms[i].rotation.z+=s*.68*hit
			z.elbows[i].rotation.x+=.51*hit
		if zone==2+i:
			z.legs[i].rotation.x+=.32*hit
			z.knees[i].rotation.x-=.68*hit
	z.hurt=maxf(0,z.hurt-dt)

# Network zone IDs: head, trunk, left/right legs, left/right arms, core.
const CORE=6
static func core_position(z):
	return z.body.to_global(Vector3(0,.37,-.185))

static func trace(z,origin,dir,limit):
	var scale=z.scale
	var along=(z.node.position-origin).dot(dir)
	if along < -scale or along>limit+scale: return []
	if (z.node.position+Vector3.UP*scale-origin).cross(dir).length_squared()>3.5*scale*scale: return []
	var best=limit
	var zone=-1
	var parts=[[z.head.global_position,.165,0],[z.body.to_global(Vector3.UP*.43),.245,1],
		[z.body.to_global(Vector3.UP*.115),.208,1]]
	for i in 2:
		parts.append([z.legs[i].to_global(Vector3.DOWN*.205),.22,2+i])
		parts.append([z.knees[i].to_global(Vector3.DOWN*.175),.225,2+i])
		if z.arms[i].visible:
			parts.append([z.arms[i].to_global(Vector3.DOWN*.14),.137,4+i])
			parts.append([z.elbows[i].to_global(Vector3.DOWN*.139),.145,4+i])
			parts.append([z.elbows[i].to_global(Vector3.DOWN*.34),.097,4+i])
	if z.kind in ["Echogeber","Zünder"]: parts.append([core_position(z),.109,CORE])
	for part in parts:
		var offset=part[0]-origin
		var distance=dir.dot(offset)
		var chord=pow(part[1]*scale,2)-offset.cross(dir).length_squared()
		if chord<0. or distance<0.: continue
		var depth=maxf(0.,distance-sqrt(chord))
		if depth<best:
			best=depth
			zone=part[2]
	return [best,z,zone] if zone>=0 else []

const Guns=preload("res://firearms.gd")

static func weapon(_y,cam,g,fabric="605f49",high=true,design=-1):
	return Guns.model(cam,g,false,fabric,high,design)
