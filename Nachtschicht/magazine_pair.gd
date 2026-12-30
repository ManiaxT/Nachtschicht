extends Node3D
# The two magazines share immutable mesh data, never a pose or a load state.
# The equipped weapon stores the inserted index so re-equipping and late
# network snapshots don't depend on seeing every animation frame.
const H=preload("res://workshop.gd")
var bodies=[]
var rounds=[]
var selected=0
var loaded=true
var release_pose=Transform3D.IDENTITY
var released=false
var top_feed=false
var last_phase=0.
var showing_rest=false

func setup(body,g):
	if not body or g.style=="revolver": return
	top_feed=g.style in ["p90","needler"]
	var bounds=body.mesh.get_aabb()
	var other=body.duplicate()
	add_child(other)
	bodies=[body,other]
	for i in 2:
		var shell=bodies[i]
		shell.name="Mag"+str(i+1)
		var m=H.new()
		var key="rounds/%s/%d"%[g.style,g.atts.magazine]
		if not H.cache.has(key):
			if g.style=="p90":
				for j in 13: m.cyl(Vector3(0,.048,-.066-j*.014),.0034,.028,"e2b65f",H.BRASS,H.SIDE,8)
			elif g.style in ["m249","pkm"] and g.atts.magazine!=3:
				for j in 7:
					var p=Vector3(-.048-.008*sin(j*.40),.004-j*.014,-.23)
					m.cyl(p,.0052,.062,"e2b65f",H.BRASS,Basis.IDENTITY,10)
					m.cyl(p+Vector3.BACK*.009,.006,.010,"1c2429",H.STEEL,Basis.IDENTITY,8)
			elif g.group>0 and g.style not in ["bizon","needler","flak"]:
				var p=Vector3(0,bounds.end.y+.002,bounds.get_center().z)
				var length=clampf(bounds.size.z*.70,.022,.046)
				m.cyl(p,.005,length,"ddad5b",H.BRASS,Basis.IDENTITY,12)
				m.smooth_ellipsoid(p-Vector3.BACK*length*.51,Vector3(.005,.005,.009),"a8653b",H.BRASS)
		if g.group==0:
			preload("res://guns_compact.gd").cartridge(shell)
			rounds.append(shell.get_node("Cartridge"))
		else: rounds.append(m.attach(shell,key))
		# Two different tape colours make the swap readable in peripheral vision.
		var tag=H.new()
		var tag_key="mag tab/%d/%d/%d"%[g.id,g.atts.magazine,i]
		if not H.cache.has(tag_key):
			var p=bounds.get_center()
			var size=Vector3(bounds.size.x+.0018,.009,minf(.024,bounds.size.z*.58))
			if g.group==0:
				p=Vector3(0,-.157,.015)
				size=Vector3(.029,.006,.026)
			elif top_feed:
				p.z+=.046
				size=Vector3(bounds.size.x+.001,bounds.size.y+.001,.006)
			else:
				p.y-=bounds.size.y*.17
			tag.box(p,size,"c89545" if i else "647e86",H.CLOTH,.001)
		tag.attach(shell,tag_key)
	set_feed(0,true)

func set_feed(index,has_ammo):
	if showing_rest and index==selected and loaded==has_ammo: return
	selected=index
	loaded=has_ammo
	showing_rest=true
	if bodies.is_empty(): return
	bodies[selected].show()
	bodies[selected].transform=Transform3D.IDENTITY
	bodies[1-selected].hide()
	if rounds[selected]: rounds[selected].visible=has_ammo

func exchange(t,empty,seat,remote=false,carried=false):
	if bodies.is_empty(): return
	if t<last_phase: released=false
	last_phase=t
	if t<=0. or t>=seat:
		released=false
		set_feed(selected,loaded)
		return
	showing_rest=false
	var old=bodies[selected]
	var fresh=bodies[1-selected]
	if rounds[selected]: rounds[selected].visible=not empty
	if rounds[1-selected]: rounds[1-selected].show()
	# Open the hand after the feed lips clear the receiver. The discarded
	# magazine continues to fall independently while the wrist reaches back.
	fresh.visible=t>=.435
	if fresh.visible:
		# Pistols draw the spare independently. The two-handed rig moves
		# the shared pivot continuously, including while both bodies are hidden.
		if not carried:
			var draw=1.-smoothstep(.435,seat-.035,t)
			var bias=Vector3(-.116,-.048,-.086) if not remote else Vector3(-.039,0,.026)
			position+=bias*draw
			rotation.y+=.36*draw
		fresh.transform=Transform3D.IDENTITY
	var release=.33 if top_feed else .305
	var u=clampf((t-release)/.205,0.,1.)
	if empty and t>=release:
		if not released: release_pose=transform
		released=true
		var axis=get_parent().basis.inverse()*Vector3.DOWN
		var fall=axis*(.14*u+.86*u*u)+Vector3(-.14*u,0,-.08*u)
		var spin=Basis(Vector3.RIGHT,-1.23*u)*Basis(Vector3.BACK,.81*u)
		var center=release_pose*old.mesh.get_aabb().get_center()
		var fling=Transform3D(spin,center-spin*center+fall)
		old.transform=transform.affine_inverse()*fling*release_pose
		old.visible=u<1.
	else:
		old.transform=Transform3D.IDENTITY
		old.visible=t<.405
