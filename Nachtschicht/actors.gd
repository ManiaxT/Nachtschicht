extends RefCounted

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

const SKIN_BASE="5b624f"
const SKIN_PALE="5e6770"
const SKIN_FERAL="63483e"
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

static func _skull_base(f,skin,jaw_drop=0.0,width=1.0,tall=1.0,glow_eye="ff581c",eye_scale=1.0):
	# Gaunt 16-sided cranium + sunken brow/cheekbone/jaw anatomy.
	f.shape([
		[-0.135*tall,0.062*width,0.072,-0.044],
		[-0.088*tall,0.098*width,0.108,-0.022],
		[-0.015*tall,0.126*width,0.132,-0.004],
		[0.056*tall,0.138*width,0.146,0.002],
		[0.126*tall,0.124*width,0.130,0.010],
		[0.168*tall,0.084*width,0.092,0.016],
		[0.184*tall,0.028*width,0.046,0.018]
	],skin,Vector3.ZERO,Vector3.ZERO,16,FLESH)
	# Neck tendons entering collar cleanly.
	f.shape([[-0.20,0.066*width,0.074,0.010],[-0.11,0.074*width,0.080,0.004]],BRUISE,Vector3.ZERO,Vector3.ZERO,12,FLESH)
	for s in [-1,1]:
		# Prominent cheekbones & sunken temple hollows.
		f.oval(Vector3(s*0.090*width,-0.024,-0.098),Vector3(0.036,0.024,0.030),skin,Vector3(0,0,s*0.18),12,FLESH)
		f.oval(Vector3(s*0.122*width,0.000,0.002),Vector3(0.020,0.038,0.026),BRUISE,Vector3(0,0,0),10,FLESH)
		# Dark sunken eye sockets & heavy brow ridge.
		f.oval(Vector3(s*0.056*width,0.022,-0.120),Vector3(0.044,0.032,0.024),INK,Vector3(0,-0.25*s,0.14*s),12,FLESH)
		f.oval(Vector3(s*0.054*width,0.056,-0.130),Vector3(0.062,0.020,0.022),skin,Vector3(0.15,-0.22*s,0.22*s),12,FLESH)
		# Recessed glowing infected eyes positioned strictly in FRONT of socket cavity!
		f.oval(Vector3(s*0.054*width,0.021,-0.148),Vector3(0.020*eye_scale,0.013*eye_scale,0.012),glow_eye,Vector3(0,-0.22*s,0),10,GLOW)
		# Dark nostrils.
		f.oval(Vector3(s*0.012,-0.028,-0.160),Vector3(0.008,0.006,0.007),INK,Vector3.ZERO,8,FLESH)
	# Bridge of decayed nose.
	f.shape([[-0.034,0.023,0.024,-0.142],[0.028,0.013,0.016,-0.130]],BRUISE,Vector3.ZERO,Vector3.ZERO,10,FLESH)
	# Open wet mouth cavity & hinged decayed lower jaw.
	var joff=-jaw_drop
	f.oval(Vector3(0,-0.078+joff*0.4,-0.122),Vector3(0.068*width,0.048+jaw_drop*0.65,0.030),GORE,Vector3(0.12,0,0),12,WOUND)
	f.oval(Vector3(0,-0.076+joff*0.4,-0.140),Vector3(0.056*width,0.036+jaw_drop*0.58,0.018),INK,Vector3.ZERO,12,FLESH)
	f.oval(Vector3(0,-0.132+joff,-0.104),Vector3(0.064*width,0.036,0.058),skin,Vector3(0.22*jaw_drop*10.0,0,0),12,FLESH)
	# Asymmetrical ragged ivory upper & lower teeth.
	for i in range(-3,4):
		var tx=0.0145*i*width
		var tz=-0.152+absf(tx)*0.22
		if i!=2:
			f.tube(Vector3(tx,-0.044,tz),Vector3(tx*0.97,-0.062-0.004*(absi(i)%2),tz-0.002),0.0065,0.0032,IVORY,6,BONE)
		if i!=-1:
			f.tube(Vector3(tx,-0.112+joff,tz),Vector3(tx*0.96,-0.095+joff+0.003*(absi(i)%2),tz-0.002),0.0060,0.0030,IVORY_AGED,6,BONE)

static func _build_head(head,kind,cloth):
	var key="zhead_v2_"+kind
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		match kind:
			"Infizierter":
				_skull_base(f,SKIN_BASE,0.0,1.0,1.0,"ff581c",1.0)
				# Flush bruised jaw laceration (not a protruding cherry bump!).
				f.tube(Vector3(0.062,-0.072,-0.128),Vector3(0.118,-0.044,-0.062),0.011,0.008,BRUISE,8,WOUND,true,Vector3(0.012,-0.006,-0.008))
				f.tube(Vector3(0.068,-0.070,-0.128),Vector3(0.106,-0.050,-0.080),0.0055,0.004,IVORY_AGED,6,BONE)
				# Matted dark harbor hair cap + stray strands.
				f.shape([[0.058,0.142,0.152,0.008],[0.116,0.145,0.158,0.012],[0.168,0.106,0.124,0.016],[0.190,0.042,0.062,0.018]],"23211e",Vector3(0,0.006,0.012),Vector3(-0.18,0,0.16),16,CLOTH)
				for i in 4:
					f.tube(Vector3(-0.075+i*0.024,0.130,-0.098),Vector3(-0.060+i*0.026,0.064,-0.138),0.011,0.004,"25221f",6,CLOTH,true,Vector3(0.006,0.01,-0.012))
				# Bruised gash across forehead.
				f.tube(Vector3(-0.080,0.105,-0.112),Vector3(0.010,0.072,-0.138),0.008,0.005,GORE,6,WOUND,true,Vector3(0,0.01,-0.008))
			"Läufer":
				_skull_base(f,SKIN_FERAL,0.048,0.92,1.06,"ff3212",1.18)
				# Exposed sinewy neck tendons pulled taut for feral sprint scream.
				for s in [-1,1]:
					f.tube(Vector3(s*0.066,-0.21,-0.010),Vector3(s*0.048,-0.096,-0.072),0.013,0.009,GORE_BRIGHT,8,WOUND,true,Vector3(s*0.012,0,-0.018))
					f.tube(Vector3(s*0.092,0.090,-0.062),Vector3(s*0.042,0.148,-0.034),0.006,0.003,GORE,6,WOUND)
				# Bloody jaw smears & fang elongation.
				f.oval(Vector3(0,-0.138,-0.128),Vector3(0.054,0.026,0.024),GORE_BRIGHT,Vector3.ZERO,10,WOUND)
				for s in [-1,1]:
					f.tube(Vector3(s*0.034,-0.046,-0.145),Vector3(s*0.036,-0.078,-0.148),0.007,0.0025,IVORY,6,BONE)
				# Fresh scalp laceration.
				f.oval(Vector3(-0.032,0.146,-0.048),Vector3(0.052,0.024,0.068),GORE,Vector3(0.18,0,0.35),10,WOUND)
			"Rufer":
				_skull_base(f,SKIN_PALE,0.068,0.96,1.04,"c845ef",1.10)
				# Distended shrieking throat cavity glowing violet-magenta!
				f.oval(Vector3(0,-0.096,-0.126),Vector3(0.038,0.044,0.018),"b23ce0",Vector3.ZERO,12,GLOW)
				f.oval(Vector3(0,-0.172,-0.048),Vector3(0.060,0.046,0.046),"422452",Vector3.ZERO,12,WOUND)
				for s in [-1,1]:
					f.tube(Vector3(s*0.088,-0.19,-0.040),Vector3(s*0.052,-0.065,-0.105),0.0085,0.004,"9c35d4",8,GLOW,true,Vector3(s*0.014,0,-0.018))
				# Wild ragged hair tufts sticking from sides & crown.
				for i in 5:
					var a=-1.0+i*0.5
					f.tube(Vector3(sin(a)*0.115,0.115,cos(a)*0.025+0.035),Vector3(sin(a)*0.158,0.180,cos(a)*0.055+0.065),0.018,0.005,"2b2632",6,CLOTH,true,Vector3(0,0.02,0.02))
			"Kletterer":
				_skull_base(f,SKIN_BASE,0.0,0.96,1.0,"4dff94",1.0)
				# Tight rigging hood & rubber respirator mask.
				f.shape([[0.018,0.136,0.146,0.006],[0.116,0.144,0.154,0.010],[0.174,0.104,0.122,0.016],[0.196,0.044,0.056,0.018]],"2f3c3d",Vector3(0,0,0.006),Vector3.ZERO,16,LEATHER)
				# Respirator nose/mouth cone.
				f.shape([[-0.128,0.068,0.064,-0.108],[-0.066,0.082,0.082,-0.106],[-0.022,0.054,0.056,-0.106]],"1c2122",Vector3.ZERO,Vector3(0.28,0,0),14,LEATHER)
				# Twin side metal filter canisters.
				for s in [-1,1]:
					var cr=Vector3(0.18,s*0.55,s*1.28)
					f.shape([[-0.032,0.046,0.046],[0.030,0.046,0.046]],RUST_STEEL,Vector3(s*0.095,-0.086,-0.132),cr,16,METAL,true,0.45)
					f.ring(Vector3(s*0.122,-0.096,-0.148),0.046,0.032,0.012,"687872",cr,16,METAL)
					# Goggle rims: left intact dark glass, right shattered exposing toxic-green eye!
					f.ring(Vector3(s*0.056,0.024,-0.136),0.044,0.032,0.026,"2a3234",Vector3(PI*0.5,-0.22*s,0),16,LEATHER)
				f.oval(Vector3(-0.056,0.024,-0.142),Vector3(0.034,0.034,0.010),"1b332d",Vector3(0,0.22,0),14,GLASS)
				f.oval(Vector3(0.056,0.024,-0.146),Vector3(0.022,0.016,0.010),"4dff94",Vector3(0,-0.22,0),10,GLOW)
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
				# Peaked navy storm captain cap + gold anchor badge + gloss leather visor peak.
				f.shape([
					[0.088,0.144,0.156,0.008],
					[0.140,0.158,0.168,0.006],
					[0.198,0.172,0.184,0.012],
					[0.224,0.152,0.164,0.014],
					[0.236,0.078,0.088,0.014]
				],"21354c",Vector3.ZERO,Vector3(-0.10,0,0),18,CLOTH)
				f.ring(Vector3(0,0.118,0.004),0.154,0.140,0.022,DARK_LEATHER,Vector3(-0.10,0,0),18,LEATHER)
				f.plate(Vector3(0,0.098,-0.162),Vector3(0.202,0.018,0.102),"14181e",Vector3(0.28,0,0),LEATHER,0.006)
				f.plate(Vector3(0,0.168,-0.152),Vector3(0.056,0.046,0.018),BRASS,Vector3(-0.18,0,0),METAL,0.004)
				# Brass lighthouse-lens monocle emitter blazing intense amber-orange!
				var mp=Vector3(0.058,0.022,-0.146)
				f.ring(mp,0.046,0.032,0.036,BRASS,Vector3(PI*0.5,-0.18,0),20,METAL)
				f.oval(mp+Vector3(0,0,-0.016),Vector3(0.032,0.032,0.018),"ffaa40",Vector3.ZERO,16,GLOW)
				f.tube(mp+Vector3(0.042,0.004,0.014),Vector3(0.132,0.024,0.004),0.006,0.006,BRASS,8,METAL)
			"Echogeber":
				# Mutated skull fused with steel telemetry headset, jaw clamp & glowing magenta visor!
				_skull_base(f,SKIN_PALE,0.028,0.96,1.0,"ff52b8",0.9)
				# Steel telemetry helmet crown + bolted temple bands.
				f.shape([
					[0.056,0.146,0.156,0.006],
					[0.128,0.152,0.160,0.010],
					[0.186,0.118,0.126,0.016],
					[0.212,0.046,0.054,0.018]
				],"34263a",Vector3.ZERO,Vector3.ZERO,18,METAL,true,0.3)
				f.ring(Vector3(0,0.070,0.004),0.156,0.140,0.020,"6e5874",Vector3.ZERO,18,METAL)
				# Pulsing magenta radar-visor strip spanning both eyes.
				f.plate(Vector3(0,0.024,-0.144),Vector3(0.204,0.044,0.042),DARK_STEEL,Vector3(0.06,0,0),METAL,0.006)
				f.plate(Vector3(0,0.024,-0.162),Vector3(0.172,0.024,0.014),"ff52b8",Vector3(0.06,0,0),GLOW,0.002)
				# Steel jaw-clamp brace + glowing ear transceiver cups.
				for s in [-1,1]:
					f.ring(Vector3(s*0.146,0.022,0.008),0.052,0.028,0.036,DARK_STEEL,Vector3(0,0,s*PI*0.5),16,METAL)
					f.oval(Vector3(s*0.162,0.022,0.008),Vector3(0.010,0.026,0.026),"ff52b8",Vector3.ZERO,12,GLOW)
					f.tube(Vector3(s*0.142,-0.008,0.006),Vector3(s*0.066,-0.114,-0.104),0.009,0.007,BRASS,8,METAL,true,Vector3(s*0.012,-0.020,-0.015))
				# Small crown signal fin.
				f.plate(Vector3(0,0.214,0.016),Vector3(0.018,0.074,0.112),"7d4a6f",Vector3(-0.22,0,0),METAL,0.003)
	f.attach(head,key)

static func _build_torso(body,kind,cloth,heavy):
	var key="zbody_v2_"+kind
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
		f.shape([[0.004,0.194*w,0.138*d],[0.076,0.192*w,0.136*d]],DARK_LEATHER,Vector3.ZERO,Vector3.ZERO,18,LEATHER)
		f.plate(Vector3(0,0.042,-0.140*d),Vector3(0.084,0.062,0.022),BRASS,Vector3.ZERO,METAL,0.005)
		# Hunched spine ridge bumps along back.
		if not heavy:
			for i in 5:
				f.oval(Vector3(0,0.19+i*0.072,0.132+0.016*sin(i*0.6)),Vector3(0.022,0.026,0.024),IVORY_AGED if i>1 and kind=="Läufer" else BRUISE,Vector3.ZERO,8,BONE if i>1 and kind=="Läufer" else FLESH)
		# Belt side pouches.
		for s in [-1,1]:
			f.plate(Vector3(s*0.185*w,0.046,-0.056),Vector3(0.068,0.086,0.086),"352e27",Vector3(0,s*0.2,0),LEATHER,0.008)
		match kind:
			"Infizierter":
				# Upturned dockworker oilskin collar.
				f.ring(Vector3(0,0.618,-0.032),0.128,0.098,0.072,cloth,Vector3(0.18,0,0),18,CLOTH)
				# Recessed dark torn chest cavity with ragged cloth flaps & crisp curved ribs in front!
				f.oval(Vector3(0,0.365,-0.148),Vector3(0.112,0.158,0.018),GORE,Vector3(0.08,0,0.18),14,WOUND)
				for i in 4:
					var yy=0.285+i*0.044
					var hw=0.078+0.012*sin(i*0.8)
					f.tube(Vector3(-hw,yy,-0.150),Vector3(hw*0.92,yy+0.008,-0.148),0.011,0.010,IVORY,8,BONE,true,Vector3(0,-0.006,-0.052))
				# Dark tattered cloth tear edges framing the ribs.
				for s in [-1,1]:
					f.plate(Vector3(s*0.122,0.365,-0.144),Vector3(0.044,0.235,0.022),"1c363a",Vector3(-0.08,s*0.28,0.18),CLOTH,0.006)
				# Cross-chest leather harness strap + brass shoulder ring.
				f.tube(Vector3(-0.155,0.560,-0.095),Vector3(0.145,0.070,-0.130),0.024,0.022,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,-0.038))
				f.tube(Vector3(-0.148,0.560,0.092),Vector3(0.145,0.070,0.120),0.022,0.022,DARK_LEATHER,8,LEATHER,true,Vector3(0,0,0.040))
				f.plate(Vector3(-0.088,0.440,-0.168),Vector3(0.058,0.046,0.016),BRASS,Vector3(0,0,-0.62),METAL,0.004)
				# High-vis aged dock stripe patch on left chest.
				f.plate(Vector3(0.138,0.478,-0.140),Vector3(0.068,0.054,0.016),"a47a36",Vector3(-0.14,-0.25,0),CLOTH,0.004)
			"Läufer":
				# Shredded crimson life-vest ripped wide across ribs & belly (ribs clearly in FRONT of dark gore!).
				f.oval(Vector3(0,0.340,-0.136),Vector3(0.128,0.195,0.018),GORE,Vector3(0.08,0,0),14,WOUND)
				for i in 5:
					var yy=0.220+i*0.048
					f.tube(Vector3(-0.088,yy,-0.144),Vector3(0.088,yy+0.006,-0.144),0.011,0.011,IVORY,8,BONE,true,Vector3(0,-0.006,-0.056))
				# Ragged shredded side fabric strips clinging to ribs.
				for s in [-1,1]:
					f.plate(Vector3(s*0.162,0.440,-0.118),Vector3(0.082,0.195,0.044),"8c3424",Vector3(-0.14,s*0.24,s*0.08),CLOTH,0.008)
					f.plate(Vector3(s*0.158,0.502,-0.144),Vector3(0.072,0.026,0.016),"be9456",Vector3(-0.12,s*0.24,0),CLOTH,0.003)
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
	f.attach(body,key)

static func _build_limb(node,section,s,kind,skin,cloth,heavy):
	var key="zlimb_v2_%s_%d_%s"%[section,s,kind]
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		var pant="2b3438" if kind in ["Infizierter","Kletterer"] else ("2c282a" if kind=="Läufer" else ("2e2938" if kind=="Rufer" else ("3d3428" if kind=="Taucher" else ("1f2c3c" if kind=="Lotsin" else "2b262f"))))
		var bw=1.18 if heavy else (0.90 if kind=="Läufer" else 1.0)
		match section:
			"thigh":
				f.shape([
					[-0.445,0.078*bw,0.086*bw],
					[-0.260,0.098*bw,0.106*bw],
					[-0.120,0.118*bw,0.124*bw],
					[0.000,0.112*bw,0.122*bw],
					[0.068,0.076*bw,0.080*bw]
				],pant,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				if kind=="Kletterer":
					f.ring(Vector3(0,-0.25,0),0.108,0.088,0.030,DARK_LEATHER,Vector3.ZERO,14,LEATHER)
				elif kind=="Brecher":
					f.plate(Vector3(s*0.055,-0.22,-0.088),Vector3(0.118,0.165,0.036),DARK_STEEL,Vector3(0,s*0.35,0),METAL,0.008)
				elif kind=="Infizierter":
					f.oval(Vector3(s*0.084*bw,-0.200,0.000),Vector3(0.036,0.074,0.068),"404648",Vector3.ZERO,10,CLOTH)
			"shin":
				# Rounded knee joint sphere bridging thigh & shin smoothly at ANY bend angle!
				f.oval(Vector3(0,0.002,0.000),Vector3(0.082*bw,0.080*bw,0.088*bw),pant,Vector3.ZERO,14,CLOTH)
				f.shape([
					[-0.365,0.066*bw,0.068*bw],
					[-0.220,0.070*bw,0.084*bw],
					[-0.120,0.082*bw,0.098*bw,0.010],
					[0.000,0.084*bw,0.096*bw]
				],pant,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				# Knee pad strapped cleanly around leg / flush ragged bloody tear!
				if kind=="Infizierter" and s==-1:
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
				# Sole tread rim.
				f.shape([[-0.464,0.092*bw,0.156*bw,-0.054],[-0.440,0.092*bw,0.156*bw,-0.054]],"121518",Vector3.ZERO,Vector3.ZERO,14,LEATHER)
				if heavy:
					f.oval(Vector3(0,-0.415,-0.162*bw),Vector3(0.082*bw,0.048,0.064*bw),BRASS if kind=="Taucher" else DARK_STEEL,Vector3.ZERO,12,METAL)
			"sleeve":
				f.shape([
					[-0.320,0.062*bw,0.060*bw],
					[-0.235,0.072*bw,0.084*bw],
					[-0.100,0.088*bw,0.100*bw],
					[0.000,0.092*bw,0.102*bw],
					[0.082,0.056*bw,0.068*bw],
					[0.094,0.020*bw,0.040*bw]
				],cloth,Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				if kind=="Infizierter":
					f.shape([[-0.215,0.078,0.092],[-0.174,0.084,0.098]],"b88f4c",Vector3.ZERO,Vector3.ZERO,14,CLOTH)
				elif kind=="Lotsin":
					for ci in 2:
						f.ring(Vector3(0,-0.270+ci*0.030,0),0.084,0.066,0.012,BRASS,Vector3.ZERO,14,METAL)
				elif kind=="Taucher":
					f.ring(Vector3(0,-0.296,0),0.092,0.064,0.036,BRASS,Vector3.ZERO,16,METAL)
				f.oval(Vector3(s*0.012,-0.296,0),Vector3(0.054*bw,0.072,0.056*bw),BRUISE,Vector3.ZERO,10,FLESH)
			"hand":
				var arm_skin=cloth if kind in ["Taucher","Lotsin","Echogeber"] else (GORE if kind=="Läufer" else skin)
				var arm_mat=CLOTH if kind in ["Taucher","Lotsin","Echogeber"] else (WOUND if kind=="Läufer" else FLESH)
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
				var palm_col=BRONZE_DARK if kind=="Taucher" else (DARK_LEATHER if kind=="Brecher" else BRUISE)
				var palm_mat=METAL if kind=="Taucher" else (LEATHER if kind=="Brecher" else FLESH)
				f.oval(Vector3(0,-0.312,0),Vector3(0.052*bw,0.066,0.034*bw),palm_col,Vector3.ZERO,12,palm_mat)
				var claw_len=0.098 if kind in ["Kletterer","Läufer"] else 0.068
				var claw_col=DARK_STEEL if kind=="Kletterer" else (GORE_BRIGHT if kind=="Läufer" else palm_col)
				var claw_mat=METAL if kind=="Kletterer" else (WOUND if kind=="Läufer" else palm_mat)
				for k in 4:
					var fx=(k-1.5)*0.024*bw
					f.tube(Vector3(fx,-0.344,-0.008),Vector3(fx*1.08,-0.344-claw_len,-0.036),0.011*bw,0.005,claw_col,6,claw_mat,true,Vector3(0,-claw_len*0.18,-0.018))
				f.tube(Vector3(-s*0.048*bw,-0.310,-0.014),Vector3(-s*0.068*bw,-0.362,-0.042),0.012*bw,0.006,claw_col,6,claw_mat,true,Vector3(-s*0.01,0,-0.012))
	f.attach(node,key)

static func zombie(y,kind,at,scale_hp):
	var boss=kind in ["Taucher","Lotsin","Echogeber"]
	var root=pivot(y,at)
	var cloth={
		"Läufer":"6e2b22",
		"Rufer":"4a375f",
		"Kletterer":"516e6e",
		"Brecher":"524334",
		"Taucher":"5a4632",
		"Lotsin":"243e59",
		"Echogeber":"4a2946"
	}.get(kind,"27494e")
	var skin=SKIN_PALE if kind in ["Rufer","Lotsin","Echogeber"] else (SKIN_FERAL if kind in ["Läufer","Brecher"] else SKIN_BASE)
	var scale=1.55 if boss else (1.24 if kind=="Brecher" else 1.0)
	root.scale=Vector3.ONE*scale
	var body=pivot(root,Vector3.UP*0.885)
	var heavy=boss or kind=="Brecher"
	_build_torso(body,kind,cloth,heavy)
	var head=pivot(body,Vector3(0,0.740 if kind=="Taucher" else (0.755 if heavy else 0.752),-0.100 if heavy else -0.135))
	_build_head(head,kind,cloth)
	var legs=[]
	var arms=[]
	var knees=[]
	var elbows=[]
	var leg_x=0.135 if heavy else 0.111
	var arm_x=0.310 if heavy else 0.242
	for s in [-1,1]:
		var leg=pivot(root,Vector3(s*leg_x,0.89,0))
		var shin=pivot(leg,Vector3(0,-0.43,0))
		var arm=pivot(body,Vector3(s*arm_x,0.50,-0.028))
		var hand=pivot(arm,Vector3(0,-0.314,0))
		_build_limb(leg,"thigh",s,kind,skin,cloth,heavy)
		_build_limb(shin,"shin",s,kind,skin,cloth,heavy)
		_build_limb(arm,"sleeve",s,kind,skin,cloth,heavy)
		_build_limb(hand,"hand",s,kind,skin,cloth,heavy)
		legs.append(leg)
		knees.append(shin)
		arms.append(arm)
		elbows.append(hand)
	var hp=86.0*scale_hp*(10 if boss else (2.7 if kind=="Brecher" else (0.8 if kind=="Läufer" else 1.0)))
	return {"node":root,"kind":kind,"body":body,"head":head,"knees":knees,"elbows":elbows,"legs":legs,"arms":arms,"hp":hp,"max":hp,"scale":scale,"boss":boss,"t":randf()*6,"wind":0.0,"delay":0.3,"speed":randf_range(1.38,1.92),"crawl":false,"fire":0.0,"slow":0.0,"push":Vector3.ZERO,"hurt":0.0,"special":randf_range(3,6),"charge":Vector3.ZERO,"rush":0.0,"lost":0.0,"rising":0.0,"exit_point":null,"recover":0.0,"mark":at,"arm":false}

static func animate(z,dt):
	var n=z.node
	var run=z.kind=="Läufer" or z.rush>0
	z.t+=dt*(12 if run else 6)
	var t=z.t
	z.body.position.y=(0.32 if z.crawl else 0.885)+sin(2*t)*0.024
	z.body.rotation.x=(-0.97 if z.crawl else (-0.24 if run else -0.135))+minf(z.hurt*2,0.42)
	z.body.rotation.z=cos(t)*0.07
	z.body.rotation.y=sin(t)*0.16
	if z.head:
		var damp=0.45 if z.scale>1.1 else 1.0
		z.head.rotation.z=(0.105*sin(t*0.5)+0.05*cos(t*2.0))*damp
		z.head.rotation.x=(0.08+sin(t)*0.076)*damp-z.hurt*0.65
		z.head.rotation.y=-z.body.rotation.y*0.55*damp
	for i in 2:
		var s=1 if i else -1
		var forward=sin(t)*s
		var knee=clampf(cos(t)*s,0,1)
		z.legs[i].rotation.x=forward*(0.79 if run else 0.47)+knee*0.43
		z.knees[i].rotation.x=-0.08-knee*(1.15 if run else 0.72)
		z.legs[i].visible=not z.crawl
		z.arms[i].rotation.x=(2.4 if z.wind>0 else (0.72 if i else 0.44))-0.38*forward
		z.arms[i].rotation.z=(0.19+sin(t)*0.065)*s
		z.elbows[i].rotation.x=0.14+0.16*knee
	z.arms[1].visible=not z.arm
	if z.kind=="Kletterer":
		n.position.y=move_toward(n.position.y,0.0,dt*3.8)
	z.hurt=maxf(0,z.hurt-dt)

const Guns=preload("res://firearms.gd")

static func weapon(_y,cam,g):
	return Guns.model(cam,g)
