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
	var m=H.new()
	var key="weapons plate "+str(y.winter)
	if not H.cache.has(key):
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
	var view=MeshInstance3D.new()
	var plate=QuadMesh.new()
	plate.size=Vector2(2.427,.831)
	plate.material=Drawings.material(group,y.paint)
	view.mesh=plate
	view.position=Vector3(0,-.045,.094)
	view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rack.add_child(view)
	var lbl=H.lettering(rack,Vector3(0,.49,.098),R.NAMES[id].to_upper()+"   /   "+str(cost)+" P","ffe9bc",.00211,"display")
	H.lettering(rack,Vector3(0,-.55,.098),R.CLASS_NAMES[group].to_upper(),"98f0dc",.00147,"mono")
	y.stations.append({"p":p,"kind":"gun","normal":face.normal,"room":room,"id":id,"price":cost,"label":lbl})

static func supply(y,p):
	y.box(y,p+Vector3.UP*0.45,Vector3(1.52,0.9,0.93),"3e5040",true)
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
