extends RefCounted

# Local +Z points away from the wall. Folded leaves have a darker underside.
const H=preload("res://workshop.gd")
const U=Vector3.UP
const Z=Vector3.BACK
const X=Vector3.RIGHT
const GREEN=["34533b","577342","466535","72874b","435d38","798946"]

static func fold(m,a,b,c,d,top,under):
	m.ink(top,H.CLOTH)
	m.quad(a,b,c,d)
	m.ink(under,H.CLOTH)
	m.quad(d,c,b,a)

static func blade(m,p,dir,width,rise,drop,tone):
	var lateral=U.cross(dir).normalized()*width
	var middle=p+dir*.52+U*rise
	var tip=p+dir+U*(rise-drop)
	var ridge=middle+U*width*.36
	for k in [-1,1]:
		var edge=lateral*k
		var shade=tone if k<0 else Color(tone).darkened(.13)
		var lower=Color(tone).darkened(.31)
		fold(m,p,p+edge*.12,middle+edge,ridge,shade,lower)
		fold(m,ridge,middle+edge,tip+edge*.04,tip,shade,lower)

static func bloom(m,root,head,tilt,tone,radius,count):
	var joint=root.lerp(head,.57)-tilt.z*.018
	m.rod(root,joint,.0048,"486337",H.CLOTH,5)
	m.rod(joint,head,.0038,"63803e",H.CLOTH,5)
	# Cup each petal gently around a raised ochre centre.
	var shadow=Color(tone).darkened(.23)
	for j in count:
		var b=tilt*Basis(Z,j*TAU/count)
		var r=radius*(1.+.055*sin(j*4.1))
		var mid=head+(b.y*.56+b.z*.16)*r
		var tip=head+(b.y+b.z*(.33+.13*sin(j*2.7)))*r
		var edge=b.x*r*(.30 if count==7 else .39)
		fold(m,head-edge*.18,head+edge*.18,mid+edge,mid-edge,shadow,shadow)
		fold(m,mid-edge,mid+edge,tip+edge*.53,tip-edge*.53,tone,shadow)
	m.cyl(head+tilt.z*radius*.105,radius*.285,radius*.26,"ac5923",H.PAINT,tilt,8)
	m.cyl(head+tilt.z*radius*.28,radius*.213,radius*.09,"e6b244",H.PAINT,tilt,8)

static func bed(m,rng,s,width,depth,window,origin=Vector3.ZERO):
	# Small clods of earth break up the bare areas between root clusters.
	var soil=RandomNumberGenerator.new()
	soil.seed=234+s
	for j in (104 if window else 124):
		var spot=Vector3(soil.randf_range(-.49,.49)*width,0,soil.randf_range(-.46,.46)*depth)
		m.cyl(origin+spot+U*.002,soil.randf_range(.005,.013),.004,["63422d","38271d","76533b"][j%3],H.RUBBER,H.VERTICAL,5)
	var palette=["d86249","e8d2a3","ac4133"] if s<0 else ["a44152","f0d7a8","d57844"]
	# Stagger two rows. Narrow window boxes have just one row; bias the
	# heads forward to clear the projecting sill, even at full flower size.
	var cols=15 if window else 8
	var rows=1 if window else 2
	for i in cols:
		for row in rows:
			var u=(i+.5+rng.randf_range(-.12,.12))/cols-.5
			var x=u*width
			var z=.044 if window else (row-.5)*depth*.34+.037
			var root=Vector3(x,0,z+rng.randf_range(-.022,.022))
			m.cyl(origin+root+U*.00075,.073 if window else .075,.0015,"32231b",H.RUBBER,H.VERTICAL,9)
			var size=rng.randf_range(.85,1.08)*(.82 if window else 1.)
			for j in 6:
				var a=j*TAU/6.+rng.randf_range(-.31,.31)
				var dir=Vector3(cos(a),0,sin(a))*size*rng.randf_range(.121,.195)
				# Reserve space above the soil for the ground-floor window ledge.
				dir.z=maxf(dir.z,(-.138 if window else -.167)-root.z)
				blade(m,origin+root,dir,.044*size,rng.randf_range(.10,.19)*size,rng.randf_range(-.061,.068),GREEN[rng.randi()%GREEN.size()])
			var stem=Vector3(rng.randf_range(-.029,.029),rng.randf_range(.245,.39)*size,.061 if window else rng.randf_range(-.035,.035))
			if not window and row==0:
				stem.y+=.078
				stem.z=maxf(stem.z,.016)
			var tilt=Basis(U,rng.randf_range(-1.,1.))*Basis(X,rng.randf_range(-1.26,-.32))
			bloom(m,origin+root,origin+root+stem,tilt,palette[(i/3+row)%3],size*rng.randf_range(.068,.091),5 if i%3 else 7)

static func pot(m,p,tint):
	var v=H.VERTICAL
	m.turned(p,v,[[.146,.092],[.024,.065],[0.,.062]],tint,H.PAINT,16)
	m.ring(p+U*.149,.104,.082,.026,tint,H.PAINT,v,16)
	m.cyl(p+U*.152,.082,.012,"49372b",H.RUBBER,v,16)
	for j in 10:
		var a=j*2.4
		var reach=.153-j*.009
		blade(m,p+U*.158,Vector3(cos(a),0,sin(a))*reach,.035,.092+j*.007,.052-j*.018,GREEN[j%6])
