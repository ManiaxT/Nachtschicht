extends RefCounted

const H=preload("res://workshop.gd")
const WS=preload("res://weapon_shell.gd")
const Arsenal=preload("res://arsenal.gd")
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

static func dial(m,p,b,r,depth,trim):
	m.cyl(p,r,depth,D,H.STEEL,b,24,.0015)
	for j in 16:
		var f=b*Basis(Z,j*TAU/16.)
		m.box(p+f.y*r,Vector3(.0014,r*.11,depth*.72),G,H.STEEL,0.,f)
	var face=p+b.z*depth*.5
	m.cyl(face,r*.86,.0016,L,H.STEEL,b,20,.0004)
	m.cyl(face+b.z*.0008,r*.74,.0016,B,H.RUBBER,b,20)
	m.box(face+b.z*.0018,Vector3(r*.92,.0014,.0008),trim,H.PAINT,0.,b*Basis(Z,.44))

# Classic trigger guard and curved blade (for shotgun, double barrel, bolt action rifles).
static func classic_trigger(m,z_tr,y_tr,trim,guard_col=B,gold=false):
	var pts=[
		[z_tr+.042,y_tr+.004],
		[z_tr+.040,y_tr-.014],
		[z_tr+.020,y_tr-.030],
		[z_tr-.020,y_tr-.030],
		[z_tr-.038,y_tr-.014],
		[z_tr-.040,y_tr+.004]
	]
	# Curved steel guard strap built from rods so the loop stays open inside.
	for i in pts.size()-1:
		m.rod(Vector3(0,pts[i][1],pts[i][0]),Vector3(0,pts[i+1][1],pts[i+1][0]),.0038,guard_col,H.STEEL,10)
	# Bottom tang plate tying guard neatly into receiver underside.
	m.box(Vector3(0,y_tr-.002,z_tr),Vector3(.026,.008,.092),guard_col,H.STEEL,.003,I,.0015,2)
	var tc=trim if gold else L
	var tm=H.BRASS if gold else H.STEEL
	m.rod(Vector3(0,y_tr+.002,z_tr-.002),Vector3(0,y_tr-.014,z_tr+.006),.0030,tc,tm,8)
	m.rod(Vector3(0,y_tr-.014,z_tr+.006),Vector3(0,y_tr-.023,z_tr+.000),.0026,tc,tm,8)

# Sculpted ergonomic pistol grip using extrude_side (swept backstrap, undercut, finger swells, angle-matched panels).
static func pistol_grip(m,spec,stock_id,is_pistol=false,grip_z=-.026,y_top=-.018,rake=.0):
	var wood=spec.wood
	var col=spec.furniture if wood else GRIP
	var mat=H.WOOD if wood else H.RUBBER
	var hw=.0160 if is_pistol else .0158
	var dz=.020*rake
	var profile
	if is_pistol:
		profile=[
			[grip_z-.030,y_top+.006],
			[grip_z+.022,y_top+.006],
			[grip_z+.038,y_top+.001], # Swept beavertail tang
			[grip_z+.036,y_top-.009],
			[grip_z+.028,y_top-.018], # Web of hand curve
			[grip_z+.033,y_top-.034],
			[grip_z+.043,y_top-.066],
			[grip_z+.052,y_top-.102],
			[grip_z+.057,y_top-.126],
			[grip_z+.015,y_top-.131], # Crisp toe-to-heel base
			[grip_z+.008,y_top-.104], # Finger swell curve
			[grip_z+.003,y_top-.076],
			[grip_z-.002,y_top-.050],
			[grip_z-.007,y_top-.030], # Deep undercut
			[grip_z-.022,y_top-.020]
		]
	else:
		# Fuller contoured MW/BO4 rifle grip with smooth beaver-tail blend & slight palm swell.
		profile=[
			[grip_z-.020,y_top+.014],
			[grip_z+.022,y_top+.014],
			[grip_z+.036,y_top+.002], # Smooth tang sweep into lower receiver
			[grip_z+.032,y_top-.012],
			[grip_z+.039+dz*.4,y_top-.036],
			[grip_z+.049+dz*.7,y_top-.068],
			[grip_z+.057+dz,y_top-.108],
			[grip_z+.054+dz,y_top-.121],
			[grip_z+.014+dz,y_top-.122], # Wider ergonomic base front-to-back
			[grip_z+.009+dz*.7,y_top-.088],
			[grip_z+.003+dz*.4,y_top-.052],
			[grip_z-.004,y_top-.026],
			[grip_z-.016,y_top-.014]
		]
	m.extrude_side(profile,hw,spec.body if is_pistol else col,H.STEEL if is_pistol else mat,.0040)
	# Derive exact grip tilt angle directly from upper-to-lower backstrap so panels NEVER skew!
	var top_bk=Vector2(grip_z+.031,y_top-.024)
	var bot_bk=Vector2(grip_z+(.054 if is_pistol else .054+dz),y_top-(.120 if is_pistol else .114))
	var spine=(bot_bk-top_bk).normalized()
	var tilt=atan2(-spine.x,-spine.y)
	var p_b=Basis(X,tilt)
	var heel_z=grip_z+(.036 if is_pistol else .034+dz)
	var heel_y=y_top-(.129 if is_pistol else .122)
	m.box(Vector3(0,heel_y,heel_z),Vector3(hw*2.10,.009,.049),D,H.RUBBER,.003,p_b,.0018,3)
	if is_pistol and stock_id==3:
		m.box(Vector3(0,heel_y-.004,heel_z),Vector3(hw*2.55,.013,.060),spec.trim,H.BRASS,.005,p_b,.003,4)
		m.extrude_side([[grip_z+.016,y_top+.005],[grip_z+.048,y_top+.007],[grip_z+.042,y_top-.009],[grip_z+.016,y_top-.012]],hw*.76,spec.upper,H.CHROME,.0025)
	var panel_z=(top_bk.x+bot_bk.x)*.5-.020
	var panel_y=(top_bk.y+bot_bk.y)*.5
	var panel_col=spec.furniture if wood else D
	var panel_mat=H.WOOD if wood else H.RUBBER
	for s in [-1,1]:
		var f=p_b*Basis(U,PI*.5*s)
		var p_p=Vector3(s*(hw+.0006),panel_y,panel_z)
		m.box(p_p,Vector3(.032,.076,.0035),panel_col,panel_mat,.005,f,.001,3)
		for j in 6:
			m.box(p_p+p_b.y*(-.024+j*.0096)+X*s*.0018,Vector3(.024,.0020,.0012),L if (wood and j%3==0) else G,panel_mat,.0005,f)
		if wood:
			for ky in [-.022,.022]:
				m.screw(p_p+p_b.y*ky+X*s*.0020,.0030,f,spec.trim,H.BRASS)
	if stock_id==1:
		var wrap_p=Vector3(0,panel_y,panel_z)
		m.box(wrap_p,Vector3(hw*2.18,.062,.048),D,H.RUBBER,.007,p_b,.0025,4)
		for j in 5:
			m.box(wrap_p+p_b.y*(-.020+j*.010),Vector3(hw*2.24,.0028,.050),spec.trim if (j==0 or j==4) else G,H.RUBBER,.001,p_b)
	if stock_id==4:
		var center=Vector3(0,panel_y,panel_z)
		for j in [-1,1]:
			var band=center+p_b.y*(j*.025)
			m.box(band,Vector3(hw*2.35,.012,.046),D,H.RUBBER,.004,p_b,.002,3)
			m.box(band,Vector3(hw*2.38,.003,.047),spec.trim,H.BRASS,.001,p_b)
	# Curved trigger guard loop + blade.
	var yg=y_top-(.014 if is_pistol else .012)
	var gz0=grip_z-(.018 if is_pistol else .012)
	var gpts=[
		Vector3(0,yg,gz0),
		Vector3(0,yg-.036,gz0-.006),
		Vector3(0,yg-.038,gz0-.046),
		Vector3(0,yg-.024,gz0-.058),
		Vector3(0,yg+.004,gz0-.060)
	]
	for i in gpts.size()-1:
		m.rod(gpts[i],gpts[i+1],.0038,B,H.STEEL,10)
	var tc=spec.trim if (is_pistol and stock_id==3) else L
	var tm=H.BRASS if (is_pistol and stock_id==3) else H.STEEL
	m.rod(Vector3(0,yg+.002,gz0-.026),Vector3(0,yg-.016,gz0-.018),.0030,tc,tm,8)
	m.rod(Vector3(0,yg-.016,gz0-.018),Vector3(0,yg-.027,gz0-.025),.0026,tc,tm,8)
	# Mag release button.
	for s in [-1,1]:
		m.cyl(Vector3(s*(hw+.001),yg-.006,gz0-.004),.0042,.004,G,H.STEEL,Basis(U,s*PI*.5),12,.0008)
	if not is_pistol:
		# Ambidextrous AR/MW fire selector lever & red/white ticks.
		for s in [-1,1]:
			var q=Vector3(s*(hw+.006),y_top+.006,grip_z-.018)
			var b=Basis(U,s*PI*.5)
			m.cyl(q,.0085,.006,G,H.STEEL,b,16,.001)
			m.screw(q+X*s*.0038,.0034,b)
			m.rod(q+X*s*.0028,q+Vector3(s*.0028,-.006,.018),.0032,L,H.STEEL,8)
			m.cyl(q+Vector3(0,.009,.008),.0018,.003,"c33229",H.PAINT,b,8)
			m.cyl(q+Vector3(0,.012,.001),.0016,.003,"ddd5b9",H.PAINT,b,8)

static func receiver_details(m,bolt,half_w,y_c,end,trim,style="ar"):
	var port_z=-end*.46
	var bc_col=trim if style=="m13" else (C if style in ["kar98","m1911","ebr14"] else L)
	var bc_mat=H.BRASS if style=="m13" else (H.CHROME if style in ["kar98","m1911","ebr14"] else H.STEEL)
	for s in [-1,1]:
		var f=Basis(U,s*PI*.5)
		var sx=X*s*(half_w+.0004)
		for dz in [.022,end*.42,end-.030]:
			m.screw(sx+Vector3(0,y_c-.016,-dz),.0040,f,L,H.STEEL)
		# Crisp milled upper/lower receiver parting line & side reinforcement groove.
		m.box(sx+Vector3(0,y_c+.002,-end*.49),Vector3(end*.88,.0020,.0018),D,H.RUBBER,0.,f)
		m.box(sx+Vector3(0,y_c-.022,-end*.50),Vector3(end*.62,.0022,.0018),D,H.RUBBER,0.,f)
		if style in ["ak47","bizon","pkm"]:
			# Stamped receiver dimple + rivet line.
			m.box(sx+Vector3(0,y_c-.004,-end*.54),Vector3(.044,.011,.003),D,H.STEEL,.003,f,.0008)
			for rz in [.06,.11,.19]:
				m.cyl(sx+Vector3(0,y_c+.010,-rz),.0028,.0025,L,H.STEEL,f,10)
		if s<0:
			# Rich LEFT-side details visible in Gunsmith showcase!
			m.box(sx+Vector3(0,y_c+.012,-end*.46),Vector3(end*.42,.012,.0022),D,H.STEEL,.003,f,.0008) # Milled lightening pocket
			m.box(sx+Vector3(0,y_c+.012,-end*.46),Vector3(end*.36,.004,.0026),trim,H.BRASS,.001,f) # Inlaid billet stripe
			# Textured bolt-catch / paddle lever above magwell.
			var bc_z=-end*.64
			m.box(sx+Vector3(0,y_c-.002,bc_z),Vector3(.018,.024,.0042),G,H.STEEL,.002,f,.001,2)
			for j in 3: m.box(sx+Vector3(0,y_c-.008+j*.006,bc_z)+X*s*(-.0022),Vector3(.014,.0018,.0015),D,H.RUBBER,0.,f)
			# Rear QD sling socket boss & engraved serial plate.
			m.ring(sx+Vector3(0,y_c+.008,-.018),.0068,.0042,.0035,G,H.STEEL,f,14)
			m.box(sx+Vector3(0,y_c-.012,-end*.30),Vector3(.044,.008,.002),B,H.STEEL,.0015,f)
		else:
			var p=sx+Vector3(0,y_c+.010,port_z)
			m.box(p-X*.0018,Vector3(.092,.018,.005),D,H.RUBBER,.004,f,.001,3)
			m.box(p+U*.010,Vector3(.086,.002,.003),L,H.STEEL,0.,f)
			if style in ["m4","kilo","m13"]:
				m.box(p-U*.013,Vector3(.082,.012,.003),G,H.STEEL,.002,f,.0008)
				m.cyl(p-U*.018,.0028,.082,D,H.STEEL,f*S,8)
				m.box(p+Vector3(.004,.001,.052),Vector3(.013,.015,.016),G,H.STEEL,.003,Basis(U,.4),.0015)
				m.cyl(p+Vector3(.009,-.004,.074),.0065,.020,B,H.STEEL,Basis(U,.35),14,.0015)
			bolt.box(p+Vector3(.001,0,-.012),Vector3(.056,.013,.004),bc_col,bc_mat,.003,f,.001,3)
	match style:
		"ak47","bizon","pkm":
			var at=Vector3(half_w+.001,y_c+.010,port_z-.014)
			bolt.rod(at,at+X*.024,.0050,bc_col,bc_mat,10)
			bolt.cyl(at+X*.026,.0075,.018,D,H.STEEL,S,14,.0015)
		"scar","mp5","aug_smg","ram7":
			var at=Vector3(-half_w-.001,y_c+.016,-.22 if style=="mp5" else port_z-.040)
			bolt.rod(at,at-X*.025,.0052,G,H.STEEL,10)
			bolt.cyl(at-X*.027,.0082,.016,D,H.RUBBER,S,14,.0015)
		"m4","kilo","m13","holger":
			var rear=Vector3(0,y_c+.024,.004)
			bolt.box(rear,Vector3(.056,.012,.022),D,H.STEEL,.003,I,.0015,3)
			for s in [-1,1]:
				bolt.box(rear+X*.026*s+Z*.004,Vector3(.018,.014,.026),G,H.STEEL,.003,I,.0015,3)
				for k in 3: bolt.box(rear+X*.036*s+Z*(.009-k*.006),Vector3(.0016,.010,.0022),D,H.RUBBER)

static func rail_picatinny(m,z_start,z_end,y,width=.030):
	var length=absf(z_end-z_start)
	if length<.03: return
	var count=maxi(2,int(length/.016))
	var zc=(z_start+z_end)*.5
	# Base riser anchored smoothly down into receiver top (y - 0.008).
	m.box(Vector3(0,y-.0045,zc),Vector3(width*.76,.008,length),B,H.STEEL,.0015,I,.001,2)
	for k in count:
		var at=z_start-(k+.5)*(length/count) if z_end<z_start else z_start+(k+.5)*(length/count)
		m.box(Vector3(0,y,at),Vector3(width,.006,.0095),G,H.STEEL,.0012,I,.001,2)
		if k%4==0: m.box(Vector3(0,y+.0032,at),Vector3(.008,.0007,.0011),L,H.PAINT)

# Crisp octagonal faceted M-LOK free-float handguard using loft_oct.
static func handguard_mlok(m,z_start,z_end,y,w,h,col,trim,accent=""):
	var z0=maxf(z_start,z_end)
	var z1=minf(z_start,z_end)
	var length=z0-z1
	if length<.04: return
	var zc=(z0+z1)*.5
	var yb=y-h*.5
	var yt=y+h*.5
	var ch=minf(w,h)*.24
	# Subtle sleek forward taper from receiver lockup to muzzle collar.
	m.loft_oct([
		[z0,w*1.04,w*1.00,yb-.001,yt+.001,ch*1.05,ch],
		[z0-.026,w,w*.94,yb,yt,ch,ch],
		[z1+.022,w*.94,w*.88,yb+.0015,yt-.0005,ch*.95,ch*.92],
		[z1,w*.96,w*.90,yb+.001,yt,ch,ch*.95]
	],col,H.STEEL)
	# Clamped barrel-nut rear collar with side bolts.
	m.loft_oct([[z0+.008,w*1.10,w*1.06,yb-.0025,yt+.0025,ch*1.1,ch],[z0-.014,w*1.10,w*1.06,yb-.0025,yt+.0025,ch*1.1,ch]],B,H.STEEL)
	for s in [-1,1]:
		m.screw(Vector3(s*(w*.55),y-.008,z0-.003),.0034,Basis(U,s*PI*.5),trim,H.BRASS)
	# M-LOK cooling slots on both side flats.
	var slots=maxi(2,int((length-.05)/.044))
	for s in [-1,1]:
		var f=Basis(U,s*PI*.5)
		for j in slots:
			var zz=z0-.032-j*((length-.064)/maxf(1,slots-1))
			var t=clampf((z0-zz)/length,0.,1.)
			var hw_at=lerpf(w*.5,w*.46,t)
			var sp=Vector3(s*(hw_at+.0004),y,zz)
			m.box(sp,Vector3(.026,.010,.0022),L,H.STEEL,.0035,f,.0006,2)
			m.box(sp+X*s*.0008,Vector3(.021,.007,.0022),D,H.RUBBER,.0025,f,0.,2)
		if accent!="":
			m.box(Vector3(s*(w*.475),y-.012,zc),Vector3(.0025,.004,length*.78),accent,H.BRASS,.0008)
		m.box(Vector3(s*(w*.34),yb+.003,zc),Vector3(.004,.005,length*.82),D,H.RUBBER,.001)

# Slim octagonal tactical quad-rail handguard with ribbed side rail covers.
static func handguard_quad(m,z_start,z_end,y,w,h,col,cover_col):
	var z0=maxf(z_start,z_end)
	var z1=minf(z_start,z_end)
	var length=z0-z1
	if length<.04: return
	var zc=(z0+z1)*.5
	var yb=y-h*.5
	var yt=y+h*.5
	var ch=minf(w,h)*.18
	m.loft_oct([
		[z0,w,w,yb,yt,ch,ch],
		[z1,w*.98,w*.98,yb+.0005,yt-.0005,ch,ch]
	],col,H.STEEL)
	# Delta ring / end cap collars.
	for z_e in [z0,z1]:
		m.cyl(Vector3(0,y,z_e),maxf(w,h)*.54,.016,B,H.STEEL,I,20,.002)
	var ribs=maxi(4,int(length/.020))
	for s in [-1,1]:
		var f=Basis(U,s*PI*.5)
		m.box(Vector3(s*(w*.5+.003),y,zc),Vector3(length*.84,.021,.006),cover_col,H.RUBBER,.003,f,.0012,3)
		for j in ribs:
			var zz=z0-.018-j*((length-.036)/maxf(1,ribs-1))
			m.box(Vector3(s*(w*.5+.0065),y,zz),Vector3(.0045,.018,.0025),D,H.RUBBER,.0008,f)
	var bt=maxi(3,int(length/.024))
	for j in bt:
		var zz=z0-.020-j*((length-.040)/maxf(1,bt-1))
		m.box(Vector3(0,yb-.0035,zz),Vector3(.021,.006,.0085),B,H.STEEL,.0012)

static func barrel_with_crown(m,z_start,z_end,y,rad,col,style,muz_id,trim):
	var length=absf(z_end-z_start)
	var zc=(z_start+z_end)*.5
	m.cyl(Vector3(0,y,zc),rad,length,col,H.STEEL,I,24,.0012)
	if style in ["ax50","hdr","m13","ebr14","kar98"]:
		for k in 6:
			var f=Basis(Z,k*TAU/6.)
			m.box(Vector3(0,y,zc)+f.y*(rad*.95),Vector3(.0030,.0030,length*.74),D,H.STEEL,.0006,f)
	var end_p=Vector3(0,y,z_end)
	if muz_id>0:
		muzzle_attachment(m,end_p,rad,muz_id,trim,style)
		return
	match style:
		"m4","kilo","ebr14","m249","m13","ram7","aug_smg","mp7":
			m.turned(end_p,I,[[.020,rad*.94],[.010,rad*1.16],[-.036,rad*1.16],[-.040,rad*1.02]],B,H.SATIN,22)
			m.ring(end_p-Z*.040,rad*1.08,rad*.62,.007,L,H.SATIN,I,22)
			for j in 3:
				var p=end_p-Z*(.006+j*.0095)
				m.ring(p,rad*1.18,rad*.96,.0025,G,H.SATIN,I,18)
				for s in [-1,1]: m.box(p+X*s*rad*1.12,Vector3(.0024,.008,.0045),D,H.RUBBER)
		"ak47","bizon":
			m.cyl(end_p-Z*.010,rad*1.18,.026,B,H.SATIN,I,20,.0015)
			m.ring(end_p-Z*.024,rad*1.14,rad*.64,.008,L,H.SATIN,I,20)
			m.box(end_p+Vector3(0,.007,-.026),Vector3(rad*1.5,.006,.012),B,H.SATIN,.0015)
		"mp5":
			m.cyl(end_p-Z*.010,rad*1.16,.024,B,H.SATIN,I,20,.0015)
			for k in 3:
				var f=Basis(Z,k*TAU/3.)
				m.box(end_p-Z*.010+f.y*rad*1.14,Vector3(.005,.005,.011),G,H.SATIN,.0015,f)
			m.ring(end_p-Z*.023,rad*1.02,rad*.64,.005,L,H.SATIN,I,18)
		"origin12","aa12":
			m.cyl(end_p-Z*.018,rad*1.18,.040,B,H.SATIN,I,22,.002)
			for k in 8:
				var f=Basis(Z,k*TAU/8.)
				m.box(end_p-Z*.041+f.y*rad*1.04,Vector3(.005,.005,.012),L,H.SATIN,.001,f)
			m.ring(end_p-Z*.038,rad*1.10,rad*.72,.005,D,H.SATIN,I,22)
		"ax50","hdr","scar":
			m.cyl(end_p-Z*.008,rad*1.18,.020,B,H.SATIN,I,20,.0015)
			var bw=rad*(2.8 if style!="scar" else 2.2)
			var bh=rad*(1.9 if style!="scar" else 1.7)
			var bl=.058 if style!="scar" else .042
			m.box(end_p-Z*(bl*.5+.003),Vector3(bw,bh,bl),B,H.SATIN,.005,I,.002,3)
			for s in [-1,1]:
				for j in (2 if style!="scar" else 1):
					m.box(end_p+Vector3(s*bw*.47,0,-.018-j*.020),Vector3(.006,bh*.62,.013),D,H.RUBBER,.0015)
			m.ring(end_p-Z*(bl+.004),rad*1.04,rad*.64,.006,L,H.SATIN,I,20)
		"pkm":
			m.turned(end_p,I,[[.026,rad*.94],[.0,rad*1.08],[-.040,rad*1.68]],B,H.SATIN,22)
			m.ring(end_p-Z*.041,rad*1.68,rad*.82,.005,L,H.SATIN,I,22)
		"flak":
			m.turned(end_p,I,[[.028,rad*1.02],[.0,rad*1.14],[-.032,rad*1.52],[-.052,rad*1.48]],B,H.SATIN,26)
			m.ring(end_p-Z*.053,rad*1.50,rad*1.04,.008,trim,H.BRASS,I,26)
		_:
			m.ring(end_p-Z*.004,rad*1.08,rad*.64,.010,B,H.SATIN,I,20)
			m.ring(end_p-Z*.009,rad*.98,rad*.62,.004,L,H.SATIN,I,20)

static func muzzle_attachment(m,pos,rad,muz_id,trim,style=""):
	if muz_id==0: return
	if style=="double_barrel":
		# 32 mm bore spacing also has to accommodate the widest collar.
		rad=minf(rad,.0134)
		for by in [pos.y,pos.y-.032]:
			var bp=Vector3(pos.x,by,pos.z)
			match muz_id:
				1: # Extended knurled full choke tube on both stacked barrels.
					m.cyl(bp-Z*.018,rad*1.08,.036,B,H.SATIN,I,22,.0015)
					m.ring(bp-Z*.028,rad*1.12,rad*.94,.004,trim,H.BRASS,I,20)
					m.ring(bp-Z*.036,rad*1.04,rad*.72,.004,L,H.SATIN,I,20)
				2: # Twin ported barrel compensators.
					m.cyl(bp-Z*.022,rad*1.14,.044,D,H.SATIN,I,22,.0018)
					for j in 3:
						for s in [-1,1]: m.box(bp+Vector3(s*rad*1.12,0,-.010-j*.011),Vector3(.003,.007,.005),B,H.RUBBER)
					m.ring(bp-Z*.044,rad*1.06,rad*.70,.005,L,H.SATIN,I,20)
				3: # Twin toothed breacher crowns.
					m.cyl(bp-Z*.024,rad*1.16,.048,B,H.SATIN,I,22,.002)
					for k in 6:
						var f=Basis(Z,k*TAU/6.)
						m.box(bp-Z*.049+f.y*rad*1.02,Vector3(.004,.004,.010),L,H.SATIN,.001,f)
					m.ring(bp-Z*.0475,rad*1.10,rad*.72,.004,D,H.SATIN,I,20)
				4: # Competition fluted extended chokes.
					m.cyl(bp-Z*.029,rad*1.12,.058,D,H.SATIN,I,24,.002)
					for j in 2:
						m.ring(bp-Z*(.014+j*.030),rad*1.16,rad*.96,.004,trim,H.BRASS,I,22)
					m.ring(bp-Z*.058,rad*1.06,rad*.72,.005,G,H.SATIN,I,22)
		return
	if style=="revolver":
		match muz_id:
			1: # Ported revolver barrel compensator.
				var c=pos-Z*.021
				m.box(c,Vector3(rad*1.9,rad*2.2,.042),G,H.SATIN,.004,I,.0018,3)
				for j in 3:
					m.box(Vector3(0,c.y+rad*.95,c.z+.012-j*.011),Vector3(rad*1.1,.004,.005),D,H.RUBBER)
				m.ring(pos-Z*.042,rad*.98,rad*.62,.005,L,H.SATIN,I,20)
			2: # Elongated heavy vented match barrel extension.
				m.cyl(pos-Z*.036,rad*1.06,.072,G,H.SATIN,I,24,.0015)
				m.box(pos+Vector3(0,-.016,-.034),Vector3(rad*1.32,.024,.068),B,H.SATIN,.003,I,.0015,2)
				m.ring(pos-Z*.012,rad*1.12,rad*.94,.004,trim,H.BRASS,I,22)
				m.ring(pos-Z*.072,rad*1.02,rad*.62,.005,L,H.SATIN,I,22)
			3: # Dual-port heavy magnum brake.
				var c=pos-Z*.034
				m.box(c,Vector3(rad*2.5,rad*2.1,.056),D,H.SATIN,.005,I,.002,3)
				for s in [-1,1]:
					for j in 2: m.box(c+Vector3(s*rad*1.18,0,.010-j*.020),Vector3(.004,rad*1.1,.011),B,H.RUBBER)
				m.ring(pos-Z*.062,rad*1.02,rad*.64,.006,L,H.SATIN,I,20)
			4: # Precision weighted match shroud.
				m.box(pos+Vector3(0,-.012,-.034),Vector3(rad*1.92,.044,.068),B,H.SATIN,.004,I,.002,3)
				for j in 3:
					m.box(pos+Vector3(0,.010,-.014-j*.018),Vector3(rad*1.4,.004,.006),D,H.RUBBER)
				m.ring(pos-Z*.068,rad*1.04,rad*.62,.006,trim,H.BRASS,I,22)
		return
	if style=="flak":
		match muz_id:
			1: # Narrow focus choke funnel.
				m.turned(pos,I,[[.008,rad*1.02],[-.020,rad*1.22],[-.064,rad*1.04]],D,H.SATIN,24)
				m.ring(pos-Z*.064,rad*1.06,rad*.72,.006,trim,H.BRASS,I,24)
			2: # Heavy artillery side-port brake.
				var c=pos-Z*.032
				m.box(c,Vector3(rad*2.6,rad*2.1,.064),D,H.SATIN,.005,I,.002,3)
				for s in [-1,1]:
					for j in 2: m.box(c+Vector3(s*rad*1.25,0,.013-j*.026),Vector3(.005,rad*1.2,.015),B,H.RUBBER)
				m.ring(pos-Z*.064,rad*1.08,rad*.72,.007,L,H.SATIN,I,24)
			3: # Ribbed shrapnel breacher bell.
				m.turned(pos,I,[[.008,rad*1.04],[-.036,rad*1.42],[-.070,rad*1.38]],B,H.SATIN,24)
				for k in 8:
					var f=Basis(Z,k*TAU/8.)
					m.box(pos-Z*.071+f.y*rad*1.22,Vector3(.006,.006,.012),trim,H.BRASS,.001,f)
			4: # Heavy double-ring recoil compensator.
				m.cyl(pos-Z*.039,rad*1.24,.078,D,H.SATIN,I,26,.002)
				for j in 3:
					m.ring(pos-Z*(.012+j*.026),rad*1.32,rad*1.12,.006,trim if j==1 else G,H.BRASS if j==1 else H.SATIN,I,24)
				m.ring(pos-Z*.078,rad*1.18,rad*.78,.006,L,H.SATIN,I,24)
		return
	if style in ["pump","origin12","aa12","ksg"] and muz_id==1:
		# Extended knurled shotgun full-choke tube.
		m.cyl(pos-Z*.021,rad*1.12,.042,B,H.SATIN,I,24,.0015)
		m.ring(pos-Z*.031,rad*1.16,rad*.96,.004,trim,H.BRASS,I,22)
		m.ring(pos-Z*.042,rad*1.08,rad*.72,.005,L,H.SATIN,I,22)
		return
	match muz_id:
		1: # Machined ported compensator.
			var c=pos-Z*.021
			m.box(c,Vector3(rad*2.2,rad*2.1,.044),D,H.SATIN,.005,I,.0022,3)
			for j in 3:
				m.box(Vector3(0,c.y,c.z+.012-j*.012),Vector3(rad*2.26,rad*.72,.0055),B,H.RUBBER,.001)
			m.ring(pos-Z*.043,rad*1.00,rad*.60,.006,L,H.SATIN,I,20)
		2: # Slim fluted suppressor with knurled lock collar & brass crown.
			var length=.138
			var sr=maxf(.0185,rad*1.32)
			m.turned(pos,I,[[.008,sr*.84],[.0,sr],[-.022,sr],[-.027,sr*.96],[-length+.010,sr*.96],[-length,sr*.88]],D,H.SATIN,26)
			m.cyl(pos-Z*.011,sr*1.04,.019,G,H.SATIN,I,22,.0015)
			for j in 10:
				var f=Basis(Z,j*TAU/10.)
				m.box(pos-Z*.011+f.y*sr*1.04,Vector3(.0032,.0024,.014),B,H.RUBBER,0.,f)
			for j in 6:
				m.ring(pos-Z*(.038+j*.014),sr+.0008,sr-.0018,.0022,B,H.RUBBER,I,20)
			m.ring(pos-Z*(length+.001),sr*.80,sr*.44,.0045,trim,H.BRASS,I,20)
		4: # Short suppressor with a spiral heat shield.
			var sr=maxf(.019,rad*1.35)
			m.cyl(pos-Z*.047,sr,.094,D,H.SATIN,I,24,.002)
			for i in 3:
				m.ring(pos-Z*(.009+i*.04),sr+.001,sr*.87,.004,trim,H.BRASS,I,24)
			for i in 12:
				var turn=Basis(Z,i*TAU/12.)
				m.box(pos-Z*.048+turn.y*sr,Vector3(.003,.002,.062),B,H.RUBBER,.0008,turn*Basis(U,.07))
			m.ring(pos-Z*.095,sr*.87,sr*.52,.004,G,H.SATIN,I,24)
		3: # Dual-port extended tank muzzle brake.
			var c=pos-Z*.038
			m.cyl(pos-Z*.012,rad*1.16,.024,B,H.SATIN,I,20,.0015)
			m.box(c,Vector3(rad*3.0,rad*2.0,.058),D,H.SATIN,.006,I,.0025,3)
			for s in [-1,1]:
				m.box(c+X*s*rad*1.32,Vector3(.008,rad*1.42,.038),B,H.RUBBER,.0015)
				for j in 2: m.box(c+Vector3(s*rad*1.42,0,.010-j*.020),Vector3(.003,rad*1.1,.012),L,H.SATIN)
			m.ring(pos-Z*.068,rad*1.06,rad*.64,.007,L,H.SATIN,I,20)

# Drum magazine with explicit vertical feed tower connecting cleanly into receiver magwell.
static func drum_mag(m,z_pos,y_c,rad,depth,col,trim,twin=false,y_top=-.018):
	var tower_h=maxf(.02,y_top-y_c)
	m.box(Vector3(0,y_c+tower_h*.5,z_pos),Vector3(.032,tower_h,.056),B,H.STEEL,.004,I,.002,2)
	var offsets=[-rad*.96,rad*.96] if twin else [0.0]
	for ox in offsets:
		var p=Vector3(ox,y_c,z_pos)
		m.cyl(p,rad,depth,col,H.RUBBER,I,30,.0055)
		m.ring(p,rad+.002,rad-.009,.007,trim,H.BRASS,I,26)
		for k in 10:
			var f=Basis(Z,k*TAU/10.)
			m.box(p+f.y*(rad*.96),Vector3(.006,.0045,depth*.80),B,H.RUBBER,.0015,f)
		m.cyl(p+Z*(depth*.5+.003),rad*.32,.008,G,H.STEEL,I,18,.0015)
		m.cyl(p+Z*(depth*.5+.006),rad*.15,.006,trim,H.BRASS,I,14,.001)
		m.box(p+Vector3(0,0,depth*.5+.008),Vector3(rad*.54,.007,.004),D,H.STEEL,.0015)

# Seamless curved magazine built via extrude_side — ZERO stepped segments!
static func curved_mag(m,z_pos,y_top,width,depth,segs,start_rake,curve_step,col,trim,windowed=false,ribs=true,mag_id=0):
	if mag_id==3:
		drum_mag(m,z_pos,y_top-.066,.058,.066,D,trim,false,y_top+.014)
		return
	var total=segs+(3 if mag_id==2 else 0)
	var step_len=.020
	var p=Vector2(z_pos,y_top+.014)
	var front_pts=[]
	var back_pts=[]
	var hd=depth*.5
	var ang=start_rake
	for i in total+1:
		var fwd=Vector2(-cos(ang),sin(ang)) # Along magazine width (front/back normal)
		var down=Vector2(-sin(ang),-cos(ang)) # Downward along spine
		front_pts.append(p+fwd*hd)
		back_pts.append(p-fwd*hd)
		if i<total:
			p+=down*step_len
			ang+=curve_step
	var poly=[]
	for q in front_pts: poly.append([q.x,q.y])
	for i in range(back_pts.size()-1,-1,-1): poly.append([back_pts[i].x,back_pts[i].y])
	var hw=width*.5
	var mat=H.RUBBER if windowed else H.STEEL
	m.extrude_side(poly,hw,col,mat,.0028)
	# Subtle reinforcing ribs along curved body.
	if ribs:
		var r_idx=1
		while r_idx<total:
			var a=(front_pts[r_idx]+back_pts[r_idx])*.5
			var b_pt=(front_pts[mini(total,r_idx+1)]+back_pts[mini(total,r_idx+1)])*.5
			var tang=(b_pt-a).normalized()
			var r_b=Basis(X,atan2(-tang.x,-tang.y))
			for s in [-1,1]:
				m.box(Vector3(s*(hw+.0006),a.y,a.x),Vector3(.0024,.0032,depth*.80),G,H.STEEL,.0008,r_b)
			r_idx+=2
	# Translucent side ammo window with brass cartridges.
	if windowed and total>=4:
		var mid_i=clampi(int(total*.42),1,total-2)
		var wp=(front_pts[mid_i]+back_pts[mid_i])*.5
		var wnext=(front_pts[mid_i+1]+back_pts[mid_i+1])*.5
		var wt=(wnext-wp).normalized()
		var wb=Basis(X,atan2(-wt.x,-wt.y))
		for s in [-1,1]:
			var f=wb*Basis(U,s*PI*.5)
			m.box(Vector3(s*(hw+.0008),wp.y,wp.x),Vector3(depth*.36,.040,.0022),"8f6a2d",H.GLASS,.002,f)
			for k in [-1,0,1]:
				m.cyl(Vector3(s*(hw-.0004),wp.y+k*.011,wp.x),0.0038,.004,A,H.BRASS,f,8)
	# Beveled bumper baseplate at bottom tip.
	var tip_c=(front_pts[total]+back_pts[total])*.5
	var end_ang=start_rake+curve_step*(total-1)
	var end_b=Basis(X,end_ang)
	m.set_meta("floor_grip",Transform3D(end_b,Vector3(0,tip_c.y,tip_c.x)-end_b.y*.0095))
	m.box(Vector3(0,tip_c.y,tip_c.x)-end_b.y*.004,Vector3(width+.006,.011,depth+.008),D,H.RUBBER,.003,end_b,.002,3)
	if mag_id==1:
		var mid_c=(front_pts[2]+back_pts[2])*.5
		var mb=Basis(X,start_rake+curve_step*2)
		m.box(Vector3(0,mid_c.y,mid_c.x),Vector3(width+.006,.020,depth+.007),trim,H.CLOTH,.0025,mb)
		m.ring(Vector3(0,tip_c.y,tip_c.x)-end_b.y*.018,.015,.010,.007,D,H.RUBBER,S,16)

# Underbarrel attachments slimmed & hug-mounted against real forend width.
static func underbarrel_attachment(m,g,ub_id,y_bottom,fore_z,side_x=.023):
	if ub_id==0: return
	var trim=Arsenal.spec(g.id).trim
	if g.group==0:
		match ub_id:
			1: # Compact pistol rail laser.
				var p=Vector3(0,y_bottom-.008,fore_z)
				m.box(p,Vector3(.026,.016,.050),D,H.RUBBER,.004,I,.0015,3)
				m.cyl(p-Z*.026,.005,.005,"42ff70",H.LIGHT,I,12)
				m.screw(p+X*.014,.003,S,L)
			2: # Machined under-rail match weight.
				var p=Vector3(0,y_bottom-.010,fore_z-.010)
				m.box(p,Vector3(.032,.019,.082),G,H.STEEL,.005,I,.002,3)
				for s in [-1,1]: m.screw(p+X*s*.017,.0036,Basis(U,s*PI*.5),trim,H.BRASS)
			3: # Pro tactical laser/light module.
				var p=Vector3(0,y_bottom-.010,fore_z)
				m.box(p,Vector3(.030,.020,.054),B,H.STEEL,.004,I,.002,3)
				m.cyl(p+Vector3(.009,0,-.028),.0055,.004,"42ff70",H.LIGHT,I,12)
				m.cyl(p+Vector3(-.008,0,-.028),.007,.004,"ffeeb0",H.LIGHT,I,14)
		return
	match ub_id:
		1: # Sculpted MW angled polymer foregrip flush on rail.
			m.box(Vector3(0,y_bottom-.003,fore_z),Vector3(.032,.010,.104),B,H.STEEL,.003,I,.0015,3)
			for s in [-1,1]: m.screw(Vector3(s*.017,y_bottom-.003,fore_z),.0034,Basis(U,s*PI*.5),L)
			m.extrude_side([
				[fore_z+.048,y_bottom+.001],
				[fore_z-.048,y_bottom+.001],
				[fore_z-.054,y_bottom-.018],
				[fore_z-.026,y_bottom-.032],
				[fore_z+.024,y_bottom-.014],
				[fore_z+.046,y_bottom-.026]
			],.0135,GRIP,H.RUBBER,.0032)
		2: # Slim knurled vertical tactical foregrip.
			m.box(Vector3(0,y_bottom-.003,fore_z),Vector3(.032,.010,.054),B,H.STEEL,.003,I,.0015,3)
			for s in [-1,1]: m.screw(Vector3(s*.017,y_bottom-.003,fore_z),.0034,Basis(U,s*PI*.5),L)
			var c=Vector3(0,y_bottom-.052,fore_z)
			m.turned(c,V,[[.052,.0165],[.036,.0148],[-.036,.0155],[-.048,.0178],[-.052,.0135]],GRIP,H.RUBBER,20)
			for j in 6: m.ring(c+U*(.026-.0105*j),.0165,.0136,.0026,D,H.RUBBER,V,16)
			m.ring(c-U*.042,.0175,.0142,.004,trim,H.BRASS,V,16)
		3: # Side-mounted PEQ-15 tactical laser unit tightly clamped onto right handguard face!
			var p=Vector3(side_x+.012,.010,fore_z)
			m.box(Vector3(side_x+.001,.010,fore_z),Vector3(.010,.022,.056),B,H.STEEL,.002)
			m.box(p,Vector3(.024,.028,.076),"5e5540",H.RUBBER,.005,I,.002,3)
			m.box(p+X*.0125,Vector3(.004,.016,.054),D,H.RUBBER,.0015)
			m.cyl(p+Vector3(0,.016,.014),.0065,.004,D,H.RUBBER,V,12)
			m.cyl(p+Vector3(0,.006,-.039),.0058,.004,"42ff70",H.LIGHT,I,12)
			m.cyl(p+Vector3(0,-.007,-.039),.0050,.004,G,H.STEEL,I,12)
			dial(m,p+Vector3(.013,-.007,-.016),S,.006,.004,trim)
		4: # Tactical folding bipod mounted under forward rail.
			var mount_p=Vector3(0,y_bottom-.005,fore_z)
			m.box(mount_p,Vector3(.034,.010,.056),B,H.STEEL,.003,I,.0015,3)
			m.cyl(mount_p-U*.009,.011,.024,G,H.STEEL,S,16,.0015)
			for s in [-1,1]:
				var pivot=mount_p+Vector3(s*.014,-.009,.004)
				var foot=pivot+Vector3(s*.030,-.024,-.132)
				m.rod(pivot,foot,.0056,G,H.STEEL,12)
				m.rod(pivot.lerp(foot,.25),pivot.lerp(foot,.75),.0070,D,H.STEEL,10)
				m.cyl(foot,.0095,.018,D,H.RUBBER,Basis(U,s*.22)*Basis(X,-.18),14,.002)
				m.ring(pivot.lerp(foot,.16),.0082,.0058,.004,trim,H.BRASS,I,12)

# HARD-ANCHORED iron sights: EVERY rear/front base physically penetrates rear_y/front_y by 0.005 m!
static func iron_sights(m,rear_z,rear_y,front_z,front_y,sight_h,style,trim,barrel=null):
	var glow="6ef5c8" if style in ["railgun","needler"] else "ff8b38"
	var rear_base=rear_y-.005
	var rear_span=maxf(.010,sight_h-rear_base)
	var front=barrel if barrel else m
	var rear_start=m.tags.size()
	var front_start=front.tags.size()
	var front_base=front_y-.005
	var front_span=maxf(.010,sight_h-front_base)
	match style:
		"mp5":
			m.box(Vector3(0,rear_base+rear_span*.42,rear_z),Vector3(.033,rear_span*.84,.032),B,H.SATIN,.004,I,.0015,3)
			m.cyl(Vector3(0,sight_h-.011,rear_z+.002),.012,.011,D,H.SATIN,V,16,.0015)
			m.ring(Vector3(0,sight_h+.001,rear_z+.002),.009,.0055,.006,G,H.SATIN,I,16)
			# Solid HK drum hood anchored squarely onto barrel top front_y.
			m.box(Vector3(0,front_base+front_span*.5,front_z),Vector3(.014,front_span,.016),B,H.SATIN,.002,I,.0012,2)
			m.ring(Vector3(0,sight_h+.001,front_z),.014,.010,.013,B,H.SATIN,I,20)
			m.box(Vector3(0,sight_h-.006,front_z),Vector3(.003,.011,.006),D,H.SATIN)
			m.cyl(Vector3(0,sight_h-.001,front_z),.0020,.011,glow,H.LIGHT)
		"m4":
			m.box(Vector3(0,rear_base+rear_span*.40,rear_z),Vector3(.032,rear_span*.80,.026),B,H.SATIN,.003,I,.0015,2)
			for s in [-1,1]: m.box(Vector3(s*.011,sight_h-.002,rear_z),Vector3(.0055,.016,.012),D,H.SATIN,.0015)
			# Classic M4 triangular A-frame front sight gas block anchored straight around barrel!
			m.extrude_side([
				[front_z-.018,front_base-.004],
				[front_z+.024,front_base-.004],
				[front_z+.020,front_y+.006],
				[front_z+.005,sight_h-.003],
				[front_z-.005,sight_h-.003],
				[front_z-.014,front_y+.006]
			],.0085,B,H.SATIN,.0018)
			for s in [-1,1]: m.box(Vector3(s*.009,sight_h+.002,front_z),Vector3(.0035,.014,.012),B,H.SATIN,.001)
			m.box(Vector3(0,sight_h-.001,front_z),Vector3(.0028,.010,.005),glow,H.LIGHT)
		"ak47","bizon","pkm":
			# Tangent leaf rear sight block seated firmly on trunnion.
			m.box(Vector3(0,rear_base+rear_span*.45,rear_z),Vector3(.022,rear_span*.90,.052),D,H.SATIN,.0025,I,.0012,2)
			m.box(Vector3(0,sight_h-.006,rear_z),Vector3(.018,.006,.042),L,H.SATIN,.001)
			for s in [-1,1]: m.box(Vector3(s*.009,sight_h-.001,rear_z+.018),Vector3(.005,.010,.007),B,H.SATIN)
			# Hooded AK front sight tower wrapped down onto barrel.
			front.extrude_side([
				[front_z-.014,front_base-.006],
				[front_z+.016,front_base-.006],
				[front_z+.008,sight_h+.001],
				[front_z-.008,sight_h+.001]
			],.0085,B,H.SATIN,.0015)
			front.ring(Vector3(0,sight_h+.001,front_z),.011,.008,.012,B,H.SATIN,I,16)
			front.cyl(Vector3(0,sight_h-.002,front_z),.0020,.010,glow,H.LIGHT)
		"double_barrel","pump":
			# Low classic shotgun bead sight anchored cleanly onto receiver & barrel rib.
			m.box(Vector3(0,rear_base+rear_span*.34,rear_z),Vector3(.026,rear_span*.68,.022),B,H.SATIN,.002,I,.001,2)
			for s in [-1,1]:
				m.box(Vector3(s*.008,sight_h-.003,rear_z),Vector3(.008,.010,.018),B,H.SATIN,.001)
				m.cyl(Vector3(s*.008,sight_h-.001,rear_z+.010),.0020,.003,"a3f5d0",H.LIGHT)
			front.box(Vector3(0,front_base+front_span*.42,front_z),Vector3(.009,front_span*.84,.012),B,H.SATIN,.0015)
			front.cyl(Vector3(0,sight_h-.001,front_z),.0031,.006,glow,H.LIGHT,V,12,.0008)
		"glock","m1911","beretta","revolver","deagle":
			# Crisp slim dovetail pistol iron sights.
			m.box(Vector3(0,rear_base+rear_span*.42,rear_z),Vector3(.028,rear_span*.84,.016),B,H.SATIN,.002,I,.001,2)
			for s in [-1,1]:
				var q=Vector3(.0085*s,sight_h-.001,rear_z+.001)
				m.box(q,Vector3(.0085,.011,.013),D,H.SATIN,.0015,I,.0008,2)
				m.cyl(q+Vector3(0,.001,.007),.0020,.0015,"8dffbb",H.LIGHT)
			m.box(Vector3(0,front_base+front_span*.5,front_z),Vector3(.0062,front_span,.016),B,H.SATIN,.001,I,.0008,2)
			m.cyl(Vector3(0,sight_h-.001,front_z+.006),.0019,.003,glow,H.LIGHT)
		_:
			# Sleek MW low-profile flip-up sights strictly anchored to rear_y and front_y!
			m.box(Vector3(0,rear_base+rear_span*.38,rear_z),Vector3(.033,rear_span*.76,.024),B,H.SATIN,.0025,I,.0012,2)
			for s in [-1,1]:
				m.box(Vector3(s*.010,sight_h-.002,rear_z),Vector3(.0055,.015,.012),D,H.SATIN,.0012)
				m.cyl(Vector3(s*.010,sight_h-.001,rear_z+.0065),.0018,.0018,"8dffbb",H.LIGHT)
			front.box(Vector3(0,front_base+front_span*.48,front_z),Vector3(.020,front_span*.96,.020),B,H.SATIN,.0025,I,.0012,2)
			for s in [-1,1]: front.box(Vector3(s*.0085,sight_h-.001,front_z),Vector3(.0038,.014,.011),D,H.SATIN,.001)
			front.box(Vector3(0,sight_h-.002,front_z),Vector3(.0026,.010,.004),glow,H.LIGHT)

	keep_sight_clear(m,rear_start)
	if front!=m: keep_sight_clear(front,front_start)

# Preserve the original material ID and edge finish inside the shared mesh.
# finish.gdshader skips only the animated PaP layer on these triangles.
static func keep_sight_clear(m,first):
	for i in range(first,m.tags.size()): m.tags[i].x+=40.

static func optic(m,g,opt_id,ry,h,trim):
	var first=m.tags.size()
	var glass=build_optic(m,g,opt_id,ry,h,trim)
	keep_sight_clear(m,first)
	return glass

static func build_optic(m,g,opt_id,ry,h,trim):
	var pistol=g.group==0
	var z=-.070 if pistol else (-.150 if opt_id==4 else -.120)
	var foot_y=ry+.003
	var foot_len=.058 if pistol else (.110 if opt_id==4 else .072)
	var foot_w=.034 if pistol else .038
	m.box(Vector3(0,foot_y,z),Vector3(foot_w,.011,foot_len),D,H.SATIN,.0025,I,.0015,3)
	for s in [-1,1]:
		m.screw(Vector3(s*(foot_w*.48),foot_y,z+.018),.0034,Basis(U,s*PI*.5),L)
		m.screw(Vector3(s*(foot_w*.48),foot_y,z-.018),.0034,Basis(U,s*PI*.5),L)
	var o=Vector3(0,h,z)
	match opt_id:
		1: # Sleek open Reflex sight (glass fully clear from y=-.021 to +.021).
			var stem_h=maxf(.008,(h-.028)-(foot_y+.003))
			m.box(Vector3(0,foot_y+.003+stem_h*.5,z+.002),Vector3(.036,stem_h+.006,.046),B,H.SATIN,.003,I,.0015,3)
			m.box(o+Vector3(0,-.024,.004),Vector3(.046,.008,.048),B,H.SATIN,.0025,I,.0012,3)
			for s in [-1,1]:
				m.box(o+Vector3(s*.0225,-.006,0),Vector3(.005,.034,.022),G,H.SATIN,.0015,I,.0008,2)
			for n in 20:
				var a0=PI*n/20.
				var a1=PI*(n+1)/20.
				var d0=Vector3(cos(a0),sin(a0),0)
				var d1=Vector3(cos(a1),sin(a1),0)
				var q=o+U*.004
				var fg=q+Z*.012
				var bg=q-Z*.012
				m.ink(G,H.SATIN)
				m.quad(fg+d0*.024,fg+d1*.024,bg+d1*.024,bg+d0*.024)
				m.ink(D,H.RUBBER)
				m.quad(fg+d1*.020,fg+d0*.020,bg+d0*.020,bg+d1*.020)
				m.quad(fg+d0*.020,fg+d1*.020,fg+d1*.024,fg+d0*.024)
			dial(m,o+Vector3(-.027,-.014,0),Basis(U,-PI/2),.008,.010,trim)
			m.cyl(o+Vector3(0,-.0195,.018),.0022,.0014,"ff4b3a",H.LIGHT)
			return {"pos":o+Z*.003,"size":Vector2(.042,.042),"scope":false}
		2: # Armored squared Holo-Visier (EOTech) with completely unobstructed sight window.
			var riser_h=maxf(.008,(h-.030)-(foot_y+.003))
			m.box(Vector3(0,foot_y+.003+riser_h*.5,z+.006),Vector3(.044,riser_h+.006,.068),B,H.SATIN,.003,I,.0015,3)
			m.box(o+Vector3(0,-.025,.006),Vector3(.052,.010,.072),B,H.SATIN,.003,I,.0015,3)
			m.box(o+Vector3(0,.024,0),Vector3(.058,.008,.057),G,H.SATIN,.002,I,.0012,2)
			for s in [-1,1]:
				m.box(o+Vector3(s*.026,-.001,0),Vector3(.007,.056,.054),G,H.SATIN,.002,I,.001,2)
				m.box(o+Vector3(s*.0225,0,0),Vector3(.002,.040,.042),D,H.RUBBER,.0006)
			# Rear control button pod & front battery cap sit strictly below glass bottom (o.y - .020).
			# The two corner steps separate the pod from the riser bevel on Low.
			m.box(o+Vector3(0,-.026,.036),Vector3(.048,.010,.014),D,H.RUBBER,.002,I,.001,2,true)
			for bx in [-.008,.008]:
				m.box(o+Vector3(bx,-.025,.0435),Vector3(.006,.005,.002),L,H.RUBBER,.001)
			m.cyl(o+Vector3(.018,-.028,-.026),.0075,.034,B,H.SATIN,I,16,.0015)
			m.box(o+Vector3(0,.029,-.004),Vector3(.054,.002,.006),trim,H.BRASS)
			return {"pos":o+Z*.002,"size":Vector2(.044,.040),"scope":false}
		3: # Compact Taktik-Optik 2x tube.
			var mount_h=maxf(.010,(h-.025)-(foot_y+.002))
			m.box(Vector3(0,foot_y+.002+mount_h*.5,z),Vector3(.032,mount_h+.008,.062),B,H.SATIN,.003,I,.0015,3)
			m.ring(o,.029,.023,.092,D,H.SATIN,I,30)
			for s in [-1,1]:
				var q=o+Z*s*.040
				m.ring(q,.033,.0225,.018,G,H.SATIN,I,30)
				m.ring(q-Z*s*.006,.034,.030,.0028,trim,H.BRASS,I,26)
			dial(m,o+U*.034,V,.010,.011,trim)
			dial(m,o-X*.036,Basis(U,-PI/2),.011,.015,trim)
			return {"pos":o+Z*.024,"size":Vector2(.046,.046),"scope":false}
		4: # Sleek Zielfernrohr 4x telescopic scope clamped solidly via dual rings.
			# Central tube stops cleanly inside front/rear bells (±0.092) so it never Z-fights with the rear lens at +0.124!
			m.ring(o,.029,.024,.184,B,H.SATIN,I,36)
			for s in [-1,1]:
				var p=o+Z*.046*s
				m.ring(p,.035,.028,.019,G,H.SATIN,I,32)
				var leg_h=maxf(.008,(h-.028)-(foot_y+.002))
				m.box(Vector3(0,foot_y+.002+leg_h*.5,p.z),Vector3(.036,leg_h+.008,.019),B,H.SATIN,.003,I,.0015,2)
				for k in [-1,1]: m.screw(p+X*.034*k+U*.006,.0034,V,L)
				var q=o+Z*.108*s
				m.ring(q,.041,.028,.044,D,H.SATIN,I,36)
				m.ring(q-Z*s*.015,.042,.038,.003,trim,H.BRASS,I,32)
				m.ring(q+Z*s*.024,.036,.027,.006,G,H.RUBBER,I,36)
				for j in 22:
					var b=Basis(Z,TAU*j/22.)
					m.box(q+b.y*.041,Vector3(.0034,.0026,.020),G,H.RUBBER,0.,b)
			dial(m,o+U*.040,V,.016,.024,trim)
			dial(m,o-X*.042,Basis(U,-PI/2),.015,.022,trim)
			return {"pos":o+Z*.124,"size":Vector2(.0568,.0568),"scope":true}
	return {}

# Subtle flush rubber recoil-pad grooves (zero saw-tooth sticking out!).
static func pad_grooves(m,z_back,y_top,y_bot,width,count=6):
	var h=y_top-y_bot
	for j in count:
		var yy=y_bot+.012+j*((h-.024)/maxf(1,count-1))
		m.box(Vector3(0,yy,z_back+.0003),Vector3(width*.84,.0026,.0010),B,H.RUBBER,0.)

# Sculpted continuous stocks via extrude_side — EVERY stock starts firmly inside z <= -0.004!
static func stock_assembly(m,g,spec,stock_id):
	if g.group==0: return
	var wood=spec.wood
	var col=spec.furniture
	var mat=H.WOOD if wood else H.RUBBER
	var trim=spec.trim
	if spec.bullpup or spec.style=="aa12":
		var butt_z=.178 if spec.style=="aa12" else (.182 if spec.style in ["ksg","p90"] else .170)
		var pad_width=.027 if spec.style=="aa12" else (.0295 if spec.style=="ksg" else .0245)
		var pad_top=.048 if spec.style=="aa12" else .046
		var pad_bot=-.080 if spec.style=="aa12" else -.102
		if stock_id==2:
			# Slimmer contoured lightweight sport buttpad with brass trim band.
			m.extrude_side([
				[butt_z-.008,pad_top-.001],[butt_z+.006,pad_top-.001],[butt_z+.014,pad_top-.014],
				[butt_z+.015,pad_bot+.012],[butt_z+.002,pad_bot+.008],[butt_z-.008,pad_bot+.016]
			],pad_width*.92,D,H.RUBBER,.0035)
			m.box(Vector3(0,(pad_top+pad_bot)*.5,butt_z+.004),Vector3(pad_width*1.90,.008,.005),trim,H.BRASS,.001)
		else:
			var extra=.008 if stock_id==3 else .0
			m.extrude_side([
				[butt_z-.012,pad_top],[butt_z+.006+extra,pad_top],[butt_z+.020+extra,pad_top-.012],
				[butt_z+.022+extra,pad_bot+.006],[butt_z+.004,pad_bot],[butt_z-.012,pad_bot+.012]
			],pad_width,D,H.RUBBER,.004)
			pad_grooves(m,butt_z+.022+extra,pad_top-.014,pad_bot+.008,pad_width*1.48,7)
		if stock_id==3:
			# Raised tactical rubber cheek riser sitting cleanly atop the rear chassis.
			var top_y=.049 if spec.style=="ksg" else (.0465 if spec.style=="aa12" else (.0445 if spec.style=="p90" else .0425))
			var z0=.042 if spec.style=="ksg" else .052
			var z1=butt_z-.018
			m.extrude_side([
				[z0,top_y],[z0+.014,top_y+.012],[z1-.012,top_y+.012],[z1,top_y]
			],pad_width*.86,D,H.RUBBER,.003)
			m.box(Vector3(0,top_y+.005,(z0+z1)*.5),Vector3(pad_width*1.76,.0025,(z1-z0)*.72),trim,H.BRASS)
		return
	if spec.style in ["pump","double_barrel","kar98"]:
		var top_y=.004 if spec.style=="kar98" else .006
		if stock_id==2:
			if spec.style=="kar98":
				# Compact shortened walnut carbine stock.
				m.extrude_side([
					[-.012,top_y],[.040,-.012],[.078,-.024],[.206,-.008],[.214,-.014],
					[.216,-.098],[.198,-.108],[.102,-.076],[.040,-.080],[-.012,-.036]
				],.0185,col,H.WOOD,.006)
				m.extrude_side([[.208,-.008],[.224,-.010],[.226,-.100],[.210,-.106]],.020,D,H.RUBBER,.0035)
				pad_grooves(m,.226,-.012,-.098,.032,5)
			else:
				# Classic sawed-off walnut raptor pistol-grip stock with brass heel cap.
				m.extrude_side([
					[-.012,top_y],[.036,-.008],[.086,-.036],[.136,-.088],[.124,-.112],
					[.088,-.114],[.042,-.076],[-.012,-.036]
				],.020,col,H.WOOD,.0065)
				m.box(Vector3(0,-.016,-.008),Vector3(.042,.044,.008),trim,H.BRASS,.008,I,.0015,4)
				m.cyl(Vector3(0,-.102,.130),.018,.009,trim,H.BRASS,Basis(X,.72),16,.002)
			return
		WS.append(m,spec.style,"stock")
		if stock_id==3:
			# Stitched leather sniper/match cheek riser atop sculpted walnut stock.
			m.extrude_side([
				[.116,-.018],[.130,.008],[.244,.008],[.254,-.012],[.244,-.028],[.124,-.030]
			],.0228,D,H.RUBBER,.004)
			for j in 3:
				m.box(Vector3(0,-.034,.145+j*.038),Vector3(.048,.004,.009),trim,H.BRASS,.001)
		elif stock_id in [1,4]:
			# Tactile cloth/rubber grip wrap around the wrist of the walnut stock.
			for j in 4:
				var wz=.032+j*.014
				m.box(Vector3(0,-.044-j*.004,wz),Vector3(.043,.046,.009),D if j%2==0 else B,H.CLOTH,.003,Basis(X,-.25))
		return
	if stock_id==2:
		# Sleek folding skeleton wire stock anchored inside receiver rear.
		m.box(Vector3(0,-.006,.010),Vector3(.045,.048,.042),D,H.STEEL,.007,I,.0025,3)
		for y in [.012,-.030]:
			m.rod(Vector3(0,y,-.002),Vector3(0,y-.012,.212),.0068,G,H.STEEL,12)
		m.rod(Vector3(0,.003,.138),Vector3(0,-.038,.138),.0048,B,H.STEEL,10)
		m.extrude_side([[.204,.020],[.224,.020],[.226,-.092],[.206,-.092]],.016,D,H.RUBBER,.003)
		pad_grooves(m,.226,.018,-.090,.028,6)
		return
	if stock_id==3:
		# Heavy precision cheek-riser chassis stock with open bottom window!
		m.box(Vector3(0,-.004,.012),Vector3(.045,.048,.032),B,H.STEEL,.006,I,.002,3)
		m.extrude_side([
			[-.004,.022],[.110,.024],[.266,.024],[.272,.016],[.272,-.106],[.244,-.106],
			[.224,-.044],[.124,-.030],[-.004,-.028]
		],.019,spec.body,H.RUBBER,.0045)
		m.rod(Vector3(0,-.028,.076),Vector3(0,-.094,.246),.009,spec.body,H.RUBBER,12)
		m.extrude_side([[.116,.036],[.242,.036],[.242,.020],[.116,.020]],.015,D,H.RUBBER,.003)
		m.box(Vector3(0,.019,.179),Vector3(.040,.003,.116),trim,H.BRASS)
		m.extrude_side([[.268,.020],[.286,.018],[.288,-.108],[.270,-.108]],.020,D,H.RUBBER,.0035)
		pad_grooves(m,.288,.016,-.106,.036,7)
		return
	if WS.append(m,spec.style,"stock"):
		return
	match spec.style:
		"mp5","mp7","ebr14":
			m.cyl(Vector3(0,-.004,.002),.021,.028,B,H.STEEL,I,22,.002)
			for s in [-1,1]: m.rod(Vector3(s*.020,-.005,.000),Vector3(s*.020,-.005,.240),.0052,G,H.STEEL,10)
			m.extrude_side([[.230,.028],[.250,.028],[.252,-.086],[.232,-.088]],.021,D,H.RUBBER,.004)
			pad_grooves(m,.252,.026,-.084,.038,6)
		"bizon","holger","vector":
			# Crisp folding side-hinge skeletal triangle stock!
			m.box(Vector3(0,-.006,.006),Vector3(.045,.050,.032),B,H.STEEL,.006,I,.002,3)
			m.cyl(Vector3(-.022,-.006,.012),.006,.044,G,H.STEEL,V,14,.001)
			m.rod(Vector3(0,.014,.000),Vector3(0,.010,.240),.0076,G if spec.style!="vector" else spec.body,H.STEEL if spec.style!="vector" else H.RUBBER,12)
			m.rod(Vector3(0,-.024,.000),Vector3(0,-.080,.240),.0076,G if spec.style!="vector" else spec.body,H.STEEL if spec.style!="vector" else H.RUBBER,12)
			m.rod(Vector3(0,.012,.132),Vector3(0,-.054,.132),.0050,B,H.STEEL,10)
			m.extrude_side([[.234,.020],[.254,.020],[.256,-.094],[.236,-.094]],.019,D,H.RUBBER,.0035)
			pad_grooves(m,.256,.018,-.092,.034,6)
		"pkm":
			# Classic hollow Russian PKM laminated walnut MG stock with upper comb & thumb cutout!
			m.box(Vector3(0,-.006,-.006),Vector3(.048,.052,.012),B,H.STEEL,.005,I,.0015,3)
			m.extrude_side([
				[-.006,.020],[.090,.010],[.260,.004],[.264,-.028],[.106,-.022],[-.006,-.014]
			],.021,col,H.WOOD,.005)
			m.extrude_side([
				[-.006,-.022],[.124,-.042],[.264,-.072],[.258,-.106],[.100,-.064],[-.006,-.038]
			],.020,col,H.WOOD,.0045)
			m.extrude_side([[.236,.004],[.268,.004],[.268,-.108],[.236,-.102]],.022,col,H.WOOD,.005)
			m.extrude_side([[.264,.004],[.282,.002],[.284,-.108],[.266,-.110]],.023,D,H.RUBBER,.003)
			pad_grooves(m,.284,.000,-.106,.036,6)
		"m249":
			# Heavy Para/SAW skeletonized buttstock with open frame & folding shoulder flap!
			m.box(Vector3(0,-.004,.008),Vector3(.048,.056,.036),B,H.STEEL,.006,I,.002,3)
			m.extrude_side([
				[.002,.022],[.262,.020],[.268,-.008],[.080,-.016],[.002,-.018]
			],.020,spec.body,H.RUBBER,.004)
			m.extrude_side([
				[.050,-.016],[.254,-.094],[.266,-.070],[.090,-.014]
			],.019,spec.body,H.RUBBER,.004)
			m.extrude_side([[.232,.018],[.268,.018],[.270,-.102],[.234,-.102]],.021,spec.body,H.RUBBER,.004)
			m.extrude_side([[.264,.020],[.284,.018],[.286,-.104],[.266,-.106]],.022,D,H.RUBBER,.0035)
			pad_grooves(m,.286,.016,-.102,.038,6)
		"scar":
			# Slimmer iconic FDE SCAR-H Ugg-boot stock with adjustable cheek pad & recessed latch panel!
			m.box(Vector3(0,-.004,.008),Vector3(.046,.054,.034),B,H.STEEL,.006,I,.002,3)
			m.extrude_side([
				[.002,.024],[.086,.024],[.114,.032],[.236,.032],[.264,.020],
				[.266,-.088],[.232,-.096],[.206,-.088],[.192,-.038],[.002,-.032]
			],.0185,col,H.RUBBER,.0045)
			for s in [-1,1]:
				m.box(Vector3(s*.0192,-.008,.125),Vector3(.0024,.020,.095),D,H.RUBBER,.003)
				m.screw(Vector3(s*.0196,-.008,.078),.0036,Basis(U,s*PI*.5),L)
			m.extrude_side([[.260,.024],[.278,.022],[.280,-.092],[.262,-.096]],.0195,D,H.RUBBER,.0035)
			pad_grooves(m,.280,.020,-.090,.034,6)
		"ak47":
			m.box(Vector3(0,-.006,-.006),Vector3(.043,.046,.010),trim,H.BRASS,.005,I,.0015,3)
			m.extrude_side([
				[-.008,.018],[.088,.004],[.254,-.006],[.260,-.104],[.244,-.112],[.056,-.062],[-.008,-.038]
			],.019,col,H.WOOD,.0055)
			m.extrude_side([[.252,-.006],[.270,-.008],[.272,-.104],[.256,-.110]],.0195,D,H.RUBBER,.003)
			pad_grooves(m,.272,-.010,-.102,.032,6)
		"ax50","hdr":
			# Precision thumbhole sniper chassis stock with clean beveled bridge strut!
			m.extrude_side([
				[-.006,.022],[.120,.020],[.264,.022],[.274,.012],[.274,-.096],[.250,-.096],
				[.228,-.038],[.120,-.030],[-.006,-.030]
			],.021,spec.body,H.RUBBER,.0045)
			m.extrude_side([
				[.022,-.096],[.258,-.078],[.258,-.100],[.022,-.114]
			],.016,spec.body,H.RUBBER,.0035)
			m.extrude_side([[.116,.038],[.240,.038],[.240,.018],[.116,.018]],.016,D,H.RUBBER,.003)
			for s in [-1,1]:
				m.screw(Vector3(s*.022,.024,.132),.0034,Basis(U,s*PI*.5),L)
				m.screw(Vector3(s*.022,.024,.212),.0034,Basis(U,s*PI*.5),L)
			m.extrude_side([[.270,.018],[.288,.016],[.290,-.100],[.272,-.102]],.021,D,H.RUBBER,.0035)
			pad_grooves(m,.290,.014,-.098,.036,7)
		_:
			# Authentic M4 SOPMOD / crane A-frame stock with open triangular cutout & buffer tube!
			m.cyl(Vector3(0,-.002,.128),.0155,.264,B,H.STEEL,I,22,.0015)
			for i in 2: m.cyl(Vector3(0,-.002,.008+i*.012),.019,.006,G,H.STEEL,I,16,.001)
			if spec.style=="m4":
				preload("res://m4_shell.gd").stock(m)
				return
			# Upper cheek saddle sleeve wrapping around buffer tube.
			m.extrude_side([
				[.078,.018],[.262,.020],[.270,.010],[.270,-.024],[.078,-.020]
			],.0195,col,mat,.0045)
			# Lower angled diagonal A-frame strut + release latch.
			m.extrude_side([
				[.084,-.018],[.114,-.018],[.228,-.084],[.256,-.096],[.224,-.098],[.110,-.038]
			],.0155,col,mat,.0035)
			# Rear vertical spine closing the A-frame cleanly!
			m.extrude_side([
				[.234,.011],[.267,.011],[.270,-.096],[.238,-.096]
			],.018,col,mat,.003)
			m.ring(Vector3(0,-.056,.222),.011,.0075,.006,L,H.STEEL,S,16)
			m.extrude_side([[.266,.020],[.284,.018],[.286,-.098],[.268,-.100]],.020,D,H.RUBBER,.0035)
			pad_grooves(m,.286,.016,-.096,.034,7)
