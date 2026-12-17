extends RefCounted

const Sculpt=preload("res://sculpt.gd")
const R=preload("res://rules.gd")
const D="12191f"
const G="313c45"
const L="70818a"
const A="d09447"
const M="!79ffe2"
const FINISH=preload("res://finish.gdshader")
static var finishes={}

static func surface(code):
	if not finishes.has(code):
		var mat=ShaderMaterial.new()
		mat.shader=FINISH
		mat.set_shader_parameter("paint",Color(code))
		finishes[code]=mat
	return finishes[code]

static func block(y,r,x,h,z,w,t,l,c,tilt=0.0):
	y.box(r,Vector3(x,h,z),Vector3(w,t,l),c)
	var b=r.get_child(-1)
	if not c.begins_with("!"): b.material_override=surface(c)
	b.rotation.x=tilt
	b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return b

static func tube(r,x,h,z,rad,length,c,axis=Vector3.RIGHT):
	var b=MeshInstance3D.new()
	var shape=CylinderMesh.new()
	shape.top_radius=rad
	shape.bottom_radius=rad
	shape.height=length
	shape.radial_segments=24
	shape.rings=1
	b.mesh=shape
	b.material_override=surface(c)
	b.position=Vector3(x,h,z)
	b.rotation=axis*PI*0.5
	b.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.add_child(b)
	return b

# Local to the held weapon, so switching weapons also clears its spent cases.
static func eject(r,group):
	if group==6: return
	var case=Node3D.new()
	r.add_child(case)
	var shell_case=group==2
	var rad=0.019 if shell_case else 0.011
	var height=0.081 if shell_case else (0.046 if group<2 else 0.068)
	tube(case,0,0,0,rad,height,"963325" if shell_case else "d6a257",Vector3.ZERO)
	tube(case,0,-height*0.46,0,rad*1.1,0.011,"efc57b",Vector3.ZERO)
	tube(case,0,height*0.5,0,rad*0.78,0.002,D,Vector3.ZERO)
	var origin=Vector3(0.048,0.041,-0.144)
	var velocity=Vector3(randf_range(1.7,2.2),randf_range(2.1,2.75),0.16)
	case.position=origin
	var tween=case.create_tween()
	tween.tween_method(func(t):
		case.position=origin+velocity*t+Vector3.DOWN*5.2*t*t
		case.rotation=Vector3(1.3+15*t,8*t,19*t)
	,0.0,0.39,0.39)
	tween.tween_callback(case.queue_free)

# Bevelled metal housings, with a second smaller ring at either end.
static func shell(r,h,z,w,t,length,code):
	var s=Sculpt.new()
	var key=str([w,t,length])
	if not Sculpt.cache.has(key):
		var rows=[]
		var b=minf(t,w)*0.12
		for j in 4:
			var end=j in [0,3]
			var a=w/2-(b*0.48 if end else 0)
			var v=t/2-(b*0.48 if end else 0)
			var q=length/2-(0 if end else b*0.55)
			if j>=2: q=-q
			var ring=[]
			for p in [[-a+b,-v],[a-b,-v],[a,-v+b],[a,v-b],[a-b,v],[-a+b,v],[-a,v-b],[-a,-v+b]]:
				ring.append(Vector3(p[0],p[1],q))
			rows.append(ring)
		for i in 8:
			var k=(i+1)%8
			for j in 3:
				s.face(rows[j][i],rows[j][k],rows[j+1][k],Color.WHITE)
				s.face(rows[j][i],rows[j+1][k],rows[j+1][i],Color.WHITE)
			s.face(Vector3.BACK*length/2,rows[0][k],rows[0][i],Color.WHITE)
			s.face(Vector3.FORWARD*length/2,rows[3][i],rows[3][k],Color.WHITE)
	var body=s.attach(r,key)
	body.position=Vector3(0,h,z)
	body.material_override=surface(code)
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return body

static func optic(y,r,scope,accent):
	var h=0.159 if scope else 0.145
	var z=-0.108 if scope else -0.136
	block(y,r,0,0.085,z,0.108,0.032,0.135,D)
	for side in [-1,1]:
		block(y,r,side*0.053,0.088,z,0.009,0.015,0.11,accent)
		tube(r,side*0.062,0.087,z,0.012,0.015,L,Vector3.BACK)
	if scope:
		for i in 32:
			var a=i*TAU/32
			for band in [[0.073,-0.186,0.304,D],[0.079,-0.043,0.048,G],[0.078,-0.074,0.008,A],[0.076,-0.34,0.032,G]]:
				var piece=block(y,r,sin(a)*band[0],h+cos(a)*band[0],band[1],0.017,0.016,band[2],band[3])
				piece.rotation.z=-a
		tube(r,0,0.234,-0.185,0.036,0.05,G,Vector3.ZERO)
		tube(r,0,0.255,-0.185,0.037,0.008,L,Vector3.ZERO)
	else:
		for side in [-1,1]:
			block(y,r,side*0.053,h-0.007,z,0.012,0.074,0.054,D)
			block(y,r,side*0.045,h+0.036,z,0.012,0.029,0.054,G).rotation.z=side*0.75
			block(y,r,side*0.052,h-0.012,z+0.028,0.007,0.012,0.004,M)
		block(y,r,0,h+0.046,z,0.077,0.012,0.054,G)
		block(y,r,0,h+0.052,z,0.053,0.003,0.052,L)
		block(y,r,0,0.095,z+0.062,0.043,0.011,0.009,G)
		for j in 3: block(y,r,(j-1)*0.011,0.095,z+0.068,0.006,0.005,0.004,M)
		tube(r,-0.062,h-0.017,z,0.022,0.018,G,Vector3.BACK)
		tube(r,-0.073,h-0.017,z,0.014,0.005,L,Vector3.BACK)
	return h

static func support(parent,z,shot):
	var s=Sculpt.new()
	var key="support_glove"
	if not Sculpt.cache.has(key):
		s.shape([[-0.37,0.098,0.10,0.24,-0.217],[-0.21,0.092,0.09,0.129,-0.153],[-0.145,0.063,0.066,0.068,-0.106],[-0.10,0.056,0.058,0.042,-0.068]],"344958")
		s.shape([[-0.188,0.084,0.092,0.108,-0.14],[-0.158,0.082,0.087,0.087,-0.126]],"161f25")
		s.shape([[-0.161,0.083,0.089,0.088,-0.126],[-0.152,0.081,0.086,0.086,-0.123]],"ac7342")
		s.oval(Vector3(-0.039,-0.09,0.005),Vector3(0.083,0.062,0.09),"242c32")
		s.oval(Vector3(-0.081,-0.04,0.015),Vector3(0.029,0.062,0.046),"323b40",Vector3(-0.55,0,0.28))
		s.oval(Vector3(-0.082,0.002,-0.028),Vector3(0.028,0.029,0.065),"20292e",Vector3(0.22,0,0))
		for j in 4:
			var offset=-0.072+0.039*j
			s.oval(Vector3(0.016,-0.096,offset),Vector3(0.067,0.033,0.024),"1d262c",Vector3(0,0,0.22))
			s.oval(Vector3(0.068,-0.058,offset),Vector3(0.023,0.05,0.023),"323c40",Vector3(0,0,-0.2))
			s.oval(Vector3(-0.082,-0.101,offset),Vector3(0.026,0.025,0.018),"435054")
	s.attach(parent,key).position=Vector3(0,-0.026 if shot else 0,z)

static func long_gun(y,r,g,bolt,pump,mag):
	var smg=g.group==1
	var shotgun=g.group==2
	var sniper=g.group==4
	var heavy=g.group==5
	var accent=R.COLORS[g.group] if g.id%2 else ["506679","27988e","b7562a","647450","4b678d","ae7f43","ab394c"][g.group]
	var l=g.length
	var end=0.252 if smg else 0.341
	shell(r,-0.005,-end*0.5,0.125 if not heavy else 0.151,0.133,end,accent)
	shell(r,0.016,-end*0.5,0.129,0.083,end+0.004,G if not shotgun else "434d52")
	shell(r,0.0,-0.007,0.136,0.127,0.048,D)
	# Rear cover, spring guide, locking lugs and folding-stock bracket.
	shell(r,-0.018,0.022,0.108,0.086,0.031,G)
	block(y,r,0,0.029,0.024,0.092,0.023,0.019,L)
	for side in [-1,1]:
		tube(r,side*0.042,0.028,0.036,0.009,0.012,D)
		tube(r,side*0.042,0.028,0.043,0.004,0.003,L)
		block(y,r,side*0.066,-0.009,-0.064,0.008,0.094,0.014,L)
		for i in 3:
			tube(r,side*0.067,-0.038,-0.094-i*0.061,0.009,0.011,D,Vector3.BACK)
			tube(r,side*0.073,-0.038,-0.094-i*0.061,0.004,0.005,L,Vector3.BACK)
	for i in 4: block(y,r,0,-0.038+i*0.012,0.039,0.073,0.006,0.008,D)
	block(y,r,0,-0.06,0.032,0.059,0.009,0.009,accent)
	block(y,r,-0.066,0.021,-0.141,0.009,0.029,0.128,D)
	tube(bolt,-0.073,0.021,-0.161,0.013,0.074,L)
	tube(bolt,-0.096,0.021,-0.126,0.013,0.053,D,Vector3.BACK)
	tube(bolt,-0.119,0.021,-0.126,0.018,0.013,accent,Vector3.BACK)
	tube(r,0,0.007,-l*0.5,0.031 if not shotgun else 0.041,l,G)
	tube(r,0,0.007,-l-0.034,0.041 if smg else 0.046,0.081,D)
	tube(r,0,0.007,-l-0.06,0.044 if smg else 0.049,0.013,L)
	if shotgun:
		tube(r,0,-0.069,-l*0.61,0.033,l*0.65,D)
		tube(r,0,-0.069,-l*0.93,0.035,0.036,accent)
		tube(pump,0,-0.062,-l*0.665,0.056,0.206,"79472d")
		for i in 10: tube(pump,0,-0.062,-l*0.665+0.086-i*0.019,0.058,0.007,D)
		block(y,r,-0.075,0,-0.213,0.021,0.096,0.255,D)
		for i in 5:
			var z=-0.101-0.053*i
			tube(r,-0.098,0.011,z,0.024,0.112,"a63927",Vector3.ZERO)
			tube(r,-0.098,0.063,z,0.025,0.026,A,Vector3.ZERO)
			tube(r,-0.098,0.077,z,0.026,0.004,"f0bf74",Vector3.ZERO)
			tube(r,-0.098,0.08,z,0.009,0.003,G,Vector3.ZERO)
			tube(r,-0.098,-0.004,z,0.025,0.027,D,Vector3.ZERO)
		block(y,r,0,0.055,-l*0.7,0.023,0.024,l*0.55,G)
		block(y,r,0,0.076,-l,0.013,0.018,0.038,"!ff7a25")
		for side in [-1,1]:
			block(y,r,0.032*side,0.072,-0.055,0.022,0.03,0.038,D)
			block(y,r,0.032*side,0.079,-0.033,0.009,0.009,0.005,M)
		support(pump,-l*0.66,true)
		return 0.09
	var grip_end=l-0.045
	var grip_len=grip_end-end
	shell(r,-0.002,-end-grip_len/2,0.114,0.118,grip_len,accent if not sniper else G)
	for side in [-1,1]:
		for i in (4 if smg else 7):
			block(y,r,side*0.058,0.014,-end-0.028-0.029*i,0.006,0.027,0.016,D,-0.36)
		block(y,r,side*0.059,-0.028,-end-grip_len/2,0.009,0.017,grip_len*0.94,G)
	for i in int((grip_end-0.038)/0.023):
		block(y,r,0,0.063,-0.034-0.023*i,0.081,0.016,0.014,G if i%4 else D)
	var width=0.135 if heavy else (0.055 if smg else 0.079)
	var depth=0.162 if heavy else (0.077 if smg else 0.113)
	var center=-end+0.048
	shell(mag,-0.142,center,width,0.203,depth,"3d4a47" if heavy else D)
	for i in 4:
		block(y,mag,0,-0.105-0.034*i,center,width+0.005,0.008,depth+0.005,G)
	block(y,mag,0,-0.239,center,width+0.01,0.017,depth+0.012,accent)
	if heavy:
		for i in 7: tube(r,-0.09,0.028,-0.094-0.028*i,0.013,0.082,A,Vector3.BACK)
	if g.group==6:
		for i in 7: tube(r,0,0,-0.354-i*0.037,0.076,0.009,"903655")
		block(y,r,-0.073,0.018,-0.4,0.009,0.025,0.19,"!55cdff")
	support(r,-end-grip_len*0.58,false)
	return optic(y,r,sniper,accent)
