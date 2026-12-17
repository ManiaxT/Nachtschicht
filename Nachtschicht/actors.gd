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
	m.radial_segments=9; m.rings=1
	m.material=y.material(colour)
	b.mesh=m
	b.position=p
	b.rotation.x=angle
	parent.add_child(b)
	return b

const Sculpt=preload("res://sculpt.gd")
const SKIN="8e937a"
const BRUISE="593833"
const INK="241c22"

static func infected_head(y,body,kind):
	var head=pivot(body,Vector3(0,0.758,-0.146))
	var key="face"+kind
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		f.shape([[-0.139,0.069,0.075,-0.056],[-0.092,0.107,0.116,-0.027],[-0.015,0.138,0.141],[0.06,0.147,0.155],[0.13,0.131,0.135,0.009],[0.17,0.086,0.094,0.016],[0.185,0.031,0.054,0.018]],SKIN)
		# Jaw, split lip, nose and ragged teeth
		f.oval(Vector3(0,-0.086,-0.134),Vector3(0.083,0.057,0.029),"5d2d27",Vector3(0,0,-0.18))
		f.oval(Vector3(0,-0.083,-0.153),Vector3(0.074,0.044,0.018),INK)
		f.oval(Vector3(0,-0.145,-0.109),Vector3(0.07,0.037,0.062),"685949")
		f.shape([[-0.038,0.026,0.026,-0.157],[0.028,0.015,0.018,-0.139]],"645b49")
		for i in range(-3,4):
			var x=0.016*i
			var depth=-0.168+absf(x)*0.17
			if i!=2:
				f.oval(Vector3(x,-0.055+0.006*(i%2),depth),Vector3(0.009,0.015,0.009),"d1bea0",Vector3.ZERO,5)
			if i!=-1:
				f.oval(Vector3(x,-0.113+0.004*i,depth),Vector3(0.008,0.013,0.009),"b89c7f",Vector3.ZERO,5)
		for s in [-1,1]:
			f.oval(Vector3(0.132*s,-0.005,0),Vector3(0.022,0.044,0.034),BRUISE)
			f.oval(Vector3(0.064*s,0.021,-0.126),Vector3(0.059,0.045,0.031),"312327",Vector3(0,-0.27*s,0.16*s))
			f.oval(Vector3(0.057*s,0.057,-0.14),Vector3(0.071,0.025,0.021),"626553",Vector3(0,-0.27*s,0.23*s))
			f.oval(Vector3(0.098*s,-0.032,-0.109),Vector3(0.035,0.024,0.028),"736756")
			f.oval(Vector3(0.014*s,-0.031,-0.177),Vector3(0.009,0.006,0.007),INK)
		for i in 4:
			f.oval(Vector3(-0.066+i*0.011,0.095,-0.129+i*(-0.004)),Vector3(0.006,0.05,0.006),BRUISE,Vector3(0.28,0,0.33))
		if kind=="Infizierter" or kind=="Rufer":
			f.shape([[0.068,0.146,0.16],[0.117,0.149,0.163],[0.171,0.109,0.13],[0.19,0.05,0.075]],"332f2b",Vector3(0,0.006,0.01),Vector3(-0.16,0,0.34))
	f.attach(head,key)
	for s in [-1,1]:
		var eye=cylinder(y,head,Vector3(s*0.061,0.019,-0.156),0.016,0.014,0.012,"!ff5019",PI*0.5)
		eye.scale.x=1.35
	return head

static func uniform_mesh(body,kind,cloth,heavy):
	var f=Sculpt.new()
	var key="uniform"+kind
	if not Sculpt.cache.has(key):
		f.shape([[-0.08,0.164,0.114],[0.12,0.197,0.125],[0.26,0.159,0.134],[0.45,0.232,0.161,-0.012],[0.53,0.256,0.158,-0.022],[0.591,0.197,0.128,-0.026],[0.637,0.094,0.095,-0.029]],cloth)
		f.shape([[0.52,0.075,0.089,-0.034],[0.74,0.088,0.097,-0.101]],BRUISE)
		f.shape([[0.01,0.209,0.141],[0.091,0.209,0.141]],"2a2a27")
		f.oval(Vector3(0,0.055,-0.145),Vector3(0.055,0.034,0.012),"8e7858")
		for s in [-1,1]:
			f.oval(Vector3(s*0.161,0.398,-0.123),Vector3(0.044,0.231,0.026),"232e2e",Vector3(-0.16,0,-0.11*s))
			f.oval(Vector3(s*0.157,0.505,-0.157),Vector3(0.044,0.045,0.016),"ab7e3a")
			f.oval(Vector3(s*0.17,0.165,-0.09),Vector3(0.049,0.069,0.048),"504938")
		if heavy:
			f.shape([[0.19,0.239,0.161],[0.50,0.295,0.21],[0.58,0.28,0.21]],"414847")
			for i in 4:
				f.oval(Vector3(0,0.265+0.07*i,-0.191),Vector3(0.152,0.026,0.03),cloth)
		else:
			f.oval(Vector3(0,0.378,-0.156),Vector3(0.125,0.182,0.032),"522323",Vector3(0.08,0,0.25))
			for i in 5:
				f.oval(Vector3(0.014,0.29+i*0.041,-0.184),Vector3(0.096-i*0.006,0.014,0.011),"b39c73",Vector3(0,0,0.19))
			for i in 4:
				f.oval(Vector3(-0.056+i*0.026,0.217,-0.14),Vector3(0.013,0.08-i*0.009,0.012),"71302a",Vector3(-0.17,0,-0.15))
	f.attach(body,key)

static func limb(node,section,s,cloth):
	var key=section+str(s)+cloth
	var f=Sculpt.new()
	if not Sculpt.cache.has(key):
		match section:
			"thigh":
				f.shape([[-0.445,0.082,0.09],[-0.26,0.098,0.106],[-0.124,0.119,0.125],[0,0.11,0.123],[0.066,0.076,0.08]],"313f49")
				f.shape([[-0.294,0.103,0.119],[-0.248,0.109,0.12]],"202729")
				f.oval(Vector3(0.087*s,-0.203,0),Vector3(0.044,0.08,0.077),"3d4649")
			"shin":
				f.shape([[-0.392,0.072,0.071],[-0.246,0.072,0.086],[-0.14,0.082,0.101,0.012],[0,0.085,0.097]],"2b3741")
				f.oval(Vector3(0,-0.004,-0.07),Vector3(0.081,0.091,0.054),"3f4340")
				f.shape([[-0.454,0.091,0.153,-0.058],[-0.393,0.092,0.162,-0.056],[-0.33,0.083,0.099],[-0.27,0.082,0.087]],"181e22")
				f.shape([[-0.464,0.094,0.16,-0.055],[-0.44,0.094,0.16,-0.055]],"101416")
			"sleeve":
				f.shape([[-0.32,0.064,0.061],[-0.24,0.073,0.087],[-0.102,0.09,0.103],[0,0.094,0.104],[0.083,0.056,0.071],[0.095,0.018,0.044]],cloth)
				f.shape([[-0.215,0.079,0.095],[-0.171,0.087,0.102]],"d5a968")
				f.oval(Vector3(0.013,-0.296,0),Vector3(0.058,0.081,0.062),BRUISE)
			"hand":
				f.shape([[-0.284,0.037,0.04],[-0.157,0.053,0.056],[-0.079,0.067,0.069],[0.016,0.062,0.066]],SKIN)
				f.shape([[-0.221,0.049,0.049],[-0.201,0.051,0.05]],BRUISE)
				f.oval(Vector3(0,-0.32,0),Vector3(0.05,0.072,0.033),"805b4d")
				for k in 4:
					f.oval(Vector3((k-1.5)*0.024,-0.397+0.005*k,-0.012),Vector3(0.011,0.054,0.013),"6a3932",Vector3(0.36,0,0.062*(k-1.5)),5)
				f.oval(Vector3(-s*0.052,-0.329,-0.027),Vector3(0.019,0.047,0.018),BRUISE,Vector3(0.47,0,-s*0.45))
	f.attach(node,key)

static func zombie(y,kind,at,scale_hp):
	var boss=kind in ["Taucher","Lotsin","Echogeber"]
	var root=pivot(y,at)
	var cloth={"Läufer":"97412c","Rufer":"7d5393","Kletterer":"799b99","Brecher":"946425","Taucher":"ad6425","Lotsin":"416593","Echogeber":"873957"}.get(kind,"2d5354")
	var scale=1.55 if boss else (1.24 if kind=="Brecher" else 1.0)
	root.scale=Vector3.ONE*scale
	var body=pivot(root,Vector3.UP*0.885)
	var heavy=boss or kind=="Brecher"
	uniform_mesh(body,kind,cloth,heavy)
	var head=null
	if heavy:
		cylinder(y,body,Vector3(0,0.96,-0.14),0.22,0.294,0.22,cloth)
		cylinder(y,body,Vector3(0,0.85,-0.14),0.31,0.31,0.044,"353232")
		cylinder(y,body,Vector3(0,0.62,-0.111),0.26,0.36,0.145,cloth)
		cylinder(y,body,Vector3(0,0.81,-0.332),0.192,0.192,0.105,"c8894b",PI*0.5)
		cylinder(y,body,Vector3(0,0.81,-0.39),0.158,0.158,0.045,"162833",PI*0.5)
		for i in [-1,0,1]:
			part(y,body,Vector3(i*0.082,0.81,-0.443),Vector3(0.023,0.28,0.025),"7c542e")
		for s in [-1,1]:
			cylinder(y,body,Vector3(s*0.21,0.44,0.26),0.119,0.119,0.86,"48605c")
			cylinder(y,body,Vector3(s*0.366,0.55,-0.04),0.126,0.186,0.22,cloth)
			part(y,body,Vector3(s*0.21,0.335,-0.147),Vector3(0.09,0.54,0.105),"44392e",-0.16)
			part(y,body,Vector3(s*0.069,0.819,-0.419),Vector3(0.064,0.041,0.032),"!fcf175")
	else:
		head=infected_head(y,body,kind)
	if kind=="Echogeber":
		for s in [-1,1]:
			part(y,body,Vector3(0.26*s,1.15,0),Vector3(0.05,0.55,0.05),"!f85faf")
	var legs=[]
	var arms=[]
	var knees=[]
	var elbows=[]
	for s in [-1,1]:
		var leg=pivot(root,Vector3(s*0.111,0.89,0))
		var shin=pivot(leg,Vector3(0,-0.43,0))
		var arm=pivot(body,Vector3(s*(0.33 if heavy else 0.248),0.50,-0.035))
		var hand=pivot(arm,Vector3(0,-0.314,0))
		limb(leg,"thigh",s,"")
		limb(shin,"shin",s,"")
		limb(arm,"sleeve",s,cloth)
		limb(hand,"hand",s,"")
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
		z.head.rotation.z=0.105*sin(t*0.5)+0.05*cos(t*2.0)
		z.head.rotation.x=0.08+sin(t)*0.076-z.hurt
		z.head.rotation.y=-z.body.rotation.y*0.55
	for i in 2:
		var s=1 if i else -1
		var forward=sin(t)*s
		var knee=clampf(cos(t)*s,0,1)
		z.legs[i].rotation.x=forward*(0.79 if run else 0.47)+knee*0.43
		z.knees[i].rotation.x=-0.08-knee*(1.15 if run else 0.72)
		z.legs[i].visible=not z.crawl
		z.arms[i].rotation.x=(2.6 if z.wind>0 else (0.95 if i else 0.47))-0.46*forward
		z.arms[i].rotation.z=(0.22+sin(t)*0.075)*s
		z.elbows[i].rotation.x=0.33+0.29*knee
	z.arms[1].visible=not z.arm
	if z.kind=="Kletterer":
		n.position.y=move_toward(n.position.y,0.0,dt*3.8)
	z.hurt=maxf(0,z.hurt-dt)

static func sidearm_shell(y,root,l,c):
	# A chamfered receiver. The rear sight, locking plate and slide are
	# separate solids so they catch the yard lights at different angles.
	var m=Sculpt.new()
	var key="receiver"+c
	if not Sculpt.cache.has(key):
		var outline=[[-0.046,-0.056],[0.046,-0.056],[0.054,-0.048],[0.054,0.041],[0.039,0.064],[-0.039,0.064],[-0.054,0.041],[-0.054,-0.048]]
		var back=[]
		var front=[]
		for v in outline:
			back.append(Vector3(v[0],v[1],0))
			front.append(Vector3(v[0],v[1],-l))
		for i in back.size():
			var j=(i+1)%back.size()
			var hue=Color(["192027",c,"373f49","63707c","434e57","78828b","35414b",c][i]).srgb_to_linear()
			m.face(back[i],back[j],front[j],hue)
			m.face(back[i],front[j],front[i],hue)
			m.face(Vector3.ZERO,back[j],back[i],Color("212833").srgb_to_linear())
			m.face(Vector3.FORWARD*l,front[i],front[j],hue)
	m.attach(root,key)
	for s in [-1,1]:
		for i in 7:
			part(y,root,Vector3(0.054*s,0.012,-0.023-0.012*i),Vector3(0.003,0.054,0.005),"17212a",0.26)
		part(y,root,Vector3(0.053*s,-0.033,-l*0.52),Vector3(0.005,0.012,l*0.9),c)
		part(y,root,Vector3(0.038*s,0.005,0.002),Vector3(0.015,0.074,0.011),"5c727c")
		for h in [-0.021,0.032]:
			cylinder(y,root,Vector3(0.038*s,h,0.009),0.005,0.005,0.005,"17212a",PI/2)
		part(y,root,Vector3(0.055*s,-0.01,-l*0.66),Vector3(0.005,0.018,0.051),"222a2e")
		for i in 3:
			part(y,root,Vector3(0.059*s,-0.009,-l*0.66+i*0.011),Vector3(0.003,0.012,0.004),"d0904e",0.31)
	part(y,root,Vector3(0,0.014,0.005),Vector3(0.049,0.061,0.011),"10171d")
	part(y,root,Vector3(0,0.016,0.011),Vector3(0.036,0.047,0.009),"29333a")
	for i in 5:
		part(y,root,Vector3(0,0.002+i*0.007,0.016),Vector3(0.031,0.002,0.002),"5c727c")
	part(y,root,Vector3(0,-0.046,0.008),Vector3(0.057,0.009,0.012),c)
	part(y,root,Vector3(0,-0.032,0.012),Vector3(0.02,0.006,0.007),"!eb7f30")
	part(y,root,Vector3(-0.02,0.062,-l*0.58),Vector3(0.048,0.014,0.086),"14181b")
	cylinder(y,root,Vector3(-0.017,0.058,-l*0.58),0.016,0.016,0.07,"b48442",PI/2)

const Guns=preload("res://firearms.gd")

static func weapon(y,cam,g):
	var root=pivot(cam,Vector3.ZERO)
	var l=g.length
	var bolt=pivot(root,Vector3.ZERO)
	var pump=pivot(root,Vector3.ZERO)
	var magazine=pivot(root,Vector3.ZERO)
	var sight=0.117
	var c=preload("res://rules.gd").COLORS[g.group]
	Guns.block(y,root,0,-0.118,-0.049,0.089,0.19,0.082,"17212a",-0.2)
	if g.group==0:
		sidearm_shell(y,bolt,l,c)
		Guns.tube(root,0,0.017,-l+0.032,0.033,0.183,"3b4650")
		Guns.tube(root,0,0.017,-l-0.055,0.035,0.017,"798891")
		Guns.shell(root,-0.058,-0.142,0.103,0.049,0.264,"1d252c")
		Guns.shell(bolt,0.071,-0.046,0.097,0.023,0.066,"171f24")
		for s in [-1,1]:
			Guns.block(y,bolt,0.034*s,0.095,-0.047,0.02,0.043,0.025,"17212a")
			Guns.block(y,bolt,0.034*s,0.102,-0.032,0.01,0.01,0.005,"!92ffcf")
			for i in 6:
				Guns.block(y,bolt,0.042*s,0.057,-0.098-0.012*i,0.013,0.007,0.006,"10191f").rotation.z=-s*0.56
			Guns.tube(bolt,0.038*s,-0.02,0.013,0.006,0.009,"be844b")
		Guns.block(y,bolt,0,0.09,-l+0.02,0.015,0.052,0.023,"17212a")
		Guns.block(y,bolt,0,0.112,-l+0.02,0.009,0.01,0.023,"!ffc36b")
		for child in bolt.get_children():
			if child is MeshInstance3D and child.material_override==null and child.mesh is BoxMesh and not child.mesh.material.emission_enabled:
				child.material_override=Guns.surface(child.mesh.material.albedo_color.to_html(false))
	else:
		sight=Guns.long_gun(y,root,g,bolt,pump,magazine)
	if g.level>0:
		for s in [-1,1]:
			Guns.block(y,root,s*0.067,-0.028,-l*0.53,0.006,0.007,l*0.44,"!71f4ec")
	var glove=Sculpt.new()
	if not Sculpt.cache.has("glove"):
		glove.oval(Vector3(0.025,-0.12,0.018),Vector3(0.092,0.09,0.098),"293238")
		glove.oval(Vector3(-0.039,-0.084,-0.032),Vector3(0.041,0.036,0.104),"353b3a",Vector3(0.13,0.16,0))
		for i in 3:
			glove.oval(Vector3(-0.014,-0.109-i*0.035,-0.068),Vector3(0.075,0.026,0.037),"1d2528")
		for i in 4:
			glove.oval(Vector3(0.078-i*0.033,-0.123+i*0.004,0.085),Vector3(0.016,0.038,0.025),"171f22")
		glove.shape([[-0.43,0.112,0.12,0.105,0.09],[-0.213,0.08,0.085,0.063,0.041],[-0.15,0.059,0.07,0.034,0.03]],"29404c")
		for h in [-0.21,-0.19]:
			glove.shape([[h,0.08,0.08,0.06,0.042],[h+0.016,0.077,0.082,0.054,0.042]],"926733")
	glove.attach(root,"glove")
	var flash=pivot(root,Vector3(0,0.01,-l-0.078))
	for i in 6:
		var ray=cylinder(y,flash,Vector3(0,0,-0.088),0.001,0.035,0.22,"!ffa044",-PI/2)
		ray.rotation.y=0.46*cos(PI*i/3.0)
		ray.rotation.x+=0.46*sin(PI*i/3.0)
	flash.visible=false
	return [root,flash,bolt,pump,magazine,sight]
