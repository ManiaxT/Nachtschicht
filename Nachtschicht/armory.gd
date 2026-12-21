extends RefCounted

const R=preload("res://rules.gd")
const H=preload("res://workshop.gd")
const Drawings=preload("res://drafts.gd")
const DARK="11191c"
const BRASS="c7954c"
const RIM="5d6866"

static func mount(y,room,face,id,cost):
	var p=face.p+face.normal*.53
	var rack=Node3D.new()
	y.add_child(rack)
	rack.position=p+Vector3.UP*1.72
	rack.rotation.y=atan2(face.normal.x,face.normal.z)
	var group=R.gun(id).group
	var is_town=y.has_method("sunlight")
	var m=H.new()
	var key="weapons plate town" if is_town else "weapons plate "+str(y.winter)
	if not H.cache.has(key):
		if is_town:
			# 1950s Nevada Test Site / Civil Defense Walnut & Brass Pegboard Chalk Rack!
			m.box(Vector3.ZERO,Vector3(2.74,1.42,.122),"6a4228",H.WOOD,.05,H.FRONT,.018,4)
			m.box(Vector3(0,0,.064),Vector3(2.62,1.30,.026),"d6a44e",H.BRASS,.035,H.FRONT,.006)
			m.box(Vector3(0,0,.079),Vector3(2.56,1.24,.014),"1c2721",H.PAINT,.028,H.FRONT,.004)
			m.box(Vector3(0,-.045,.086),Vector3(2.45,.86,.009),"c49548",H.BRASS,.012)
			for s in [-1,1]:
				m.box(Vector3(s*1.024,0,-.156),Vector3(.158,1.28,.228),"4e311e",H.WOOD,.018)
				# Vintage Civil Defense amber/black checkered side accent pips & brass corner brackets.
				for ci in 7:
					m.box(Vector3(1.258*s,-.35+ci*.102,.092),Vector3(.026,.078,.012),"e2ab3b" if ci%2==0 else "222824",H.ENAMEL,.004)
				for k in [-1,1]:
					m.box(Vector3(1.32*s,k*.63,.035),Vector3(.16,.18,.115),"c9994a",H.BRASS,.014,H.FRONT,.008)
					m.screw(Vector3(1.255*s,k*.583,.092),.024,H.FRONT,"5a4224")
				m.box(Vector3(.985*s,.507,.088),Vector3(.332,.012,.014),"d6a44e",H.BRASS)
				m.box(Vector3(.985*s,.473,.088),Vector3(.332,.007,.014),"d6a44e",H.BRASS)
				m.box(Vector3(.92*s,-.551,.088),Vector3(.42,.012,.012),"d6a44e",H.BRASS)
			# Retro brass-rimmed green shop-lamp canopy casting warm incandescent light onto the chalk rack.
			m.box(Vector3(0,.692,.125),Vector3(1.86,.092,.175),"245646",H.ENAMEL,.02,H.FRONT,.012)
			m.box(Vector3(0,.692,.215),Vector3(1.88,.024,.024),"d6a44e",H.BRASS,.006)
			m.box(Vector3(0,.652,.182),Vector3(1.66,.020,.028),"ffe2a2",H.LIGHT,.006)
		else:
			var casing="3b3532" if y.winter else "253138"
			m.box(Vector3.ZERO,Vector3(2.72,1.396,.118),casing,H.STEEL,.081,H.FRONT,.018,6)
			m.box(Vector3(0,0,.063),Vector3(2.643,1.316,.027),BRASS,H.BRASS,.064,H.FRONT,.005)
			m.box(Vector3(0,0,.079),Vector3(2.62,1.294,.014),DARK,H.ENAMEL,.059,H.FRONT,.004)
			m.box(Vector3(0,-.045,.086),Vector3(2.44,.85,.009),RIM,H.CHROME,.017)
			for s in [-1,1]:
				m.box(Vector3(s*1.024,0,-.156),Vector3(.158,1.28,.228),DARK,H.RUBBER,.021)
				m.box(Vector3(1.256*s,-.043,.093),Vector3(.014,.701,.015),"8ee8cb",H.LIGHT,.006)
				for k in [-1,1]:
					m.screw(Vector3(1.255*s,k*.583,.089),.026,H.FRONT,BRASS)
					m.box(Vector3(1.35*s,k*.416,.01),Vector3(.088,.248,.142),RIM,H.STEEL,.016,H.FRONT,.01)
					m.box(Vector3(1.35*s,k*.416,.084),Vector3(.044,.109,.016),BRASS,H.BRASS,.007)
				for j in 17:
					m.box(Vector3(s*(1.125-j*.032),-.551,.09),Vector3(.006,.041 if j%4 else .069,.007),BRASS,H.BRASS)
				m.box(Vector3(.985*s,.507,.088),Vector3(.332,.011,.014),BRASS,H.BRASS)
				m.box(Vector3(.985*s,.473,.088),Vector3(.332,.006,.014),BRASS,H.BRASS)
			m.box(Vector3(0,.676,.113),Vector3(1.7,.082,.14),DARK,H.STEEL,.015,H.FRONT,.01)
			m.box(Vector3(0,.649,.18),Vector3(1.51,.017,.024),"ffdb92",H.LIGHT,.006)
	m.attach(rack,key)
	# Solid cabinet collider matching the physical wallbuy casing so the player never clips inside it.
	var sb=StaticBody3D.new()
	sb.collision_layer=1
	sb.collision_mask=0
	var cs=CollisionShape3D.new()
	var sh=BoxShape3D.new()
	sh.size=Vector3(2.74,1.42,.34)
	cs.shape=sh
	cs.set_meta("ping",["gun",R.NAMES[id]])
	cs.position=Vector3(0,0,-.02)
	sb.add_child(cs)
	rack.add_child(sb)
	var view=MeshInstance3D.new()
	var plate=QuadMesh.new()
	plate.size=Vector2(2.427,.831)
	plate.material=Drawings.material(id,y.paint,is_town)
	view.mesh=plate
	view.position=Vector3(0,-.045,.094)
	view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rack.add_child(view)
	var lbl=H.lettering(rack,Vector3(0,.49,.098),R.NAMES[id].to_upper()+"   /   "+str(cost)+" P","ffe8b2" if is_town else "ffe9bc",.00211,"display")
	H.lettering(rack,Vector3(0,-.55,.098),R.CLASS_NAMES[group].to_upper(),"f0b858" if is_town else "98f0dc",.00147,"mono")
	y.stations.append({"p":p,"kind":"gun","normal":face.normal,"room":room,"id":id,"price":cost,"label":lbl})

static func supply(y,p):
	y.box(y,p+Vector3.UP*0.45,Vector3(1.52,0.9,0.93),"3e5040",true)
	y.solid_body.get_child(-1).set_meta("ping",["station","Munition"])
	y.box(y,p+Vector3.UP*0.93,Vector3(1.62,0.16,1.02),"64704c")
	y.box(y,p+Vector3.UP*0.83,Vector3(1.61,0.041,1.01),"!e8a747")
	for s in [-1,1]:
		y.box(y,p+Vector3(0.54*s,0.55,0),Vector3(0.14,0.97,1.06),"202c2e")
		for f in [-1,1]:
			y.box(y,p+Vector3(0.54*s,0.73,0.54*f),Vector3(0.105,0.2,0.05),"bca675")
			for j in [-1,0,1]:
				y.box(y,p+Vector3(j*0.135,0.46,0.476*f),Vector3(0.08,0.24,0.025),"!e2ad55")
				y.box(y,p+Vector3(j*0.135,0.62,0.476*f),Vector3(0.045,0.07,0.025),"!e2ad55")
	for k in [-1,1]:
		var anchor=p+Vector3(.53*k,1.026,0)
		y.box(y,anchor,Vector3(.167,.055,1.044),"202c2e")
		for t in [-1,1]:
			y.box(y,p+Vector3(.69*k,.214,.469*t),Vector3(.16,.263,.071),"202c2e")
			var handle=p+Vector3(.204*k,1.033,.0)
			y.box(y,handle+Vector3.BACK*.25*t,Vector3(.077,.058,.089),"bca675")
			for h in [.22,.815]:
				var bolt=p+Vector3(k*.54,h,.543*t)
				y.pipe(bolt,bolt+Vector3.BACK*t*.024,.022,"697675")
	for s in [-1,1]:
		var grip=p+Vector3(0,1.068,s*.25)
		y.pipe(grip-Vector3.RIGHT*.236,grip+Vector3.RIGHT*.236,.029,"202c2e")
		y.box(y,p+Vector3(.785*s,.51,0),Vector3(.051,.28,.466),"202c2e")
		for n in 3:
			y.box(y,p+Vector3(.813*s,.427+n*.075,0),Vector3(.013,.029,.346),"64704c")
	var lbl=y.text3(y,p+Vector3.UP*1.38,"MUNITION","ffd077",0.0058)
	y.stations.append({"p":p,"kind":"ammo","id":0,"price":200,"label":lbl})
