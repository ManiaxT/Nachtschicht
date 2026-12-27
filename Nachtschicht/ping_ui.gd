extends RefCounted

const CENTER=Vector2(640,360)
const LIMIT=Vector2(575,223)

static func symbol(h,pos,kind,color,alpha):
	var dark=Color("08121a",alpha)
	h.diamond(pos,12.,dark)
	h.diamond(pos,9.5,color)
	match kind:
		"enemy":
			h.rect(pos.x-1.3,pos.y-5,2.6,6,dark)
			h.draw_circle(pos+Vector2.DOWN*4,1.45,dark)
		"station":
			h.rect(pos.x-5,pos.y-1,10,2,dark)
			h.rect(pos.x-1,pos.y-5,2,10,dark)
		"gun":
			h.draw_polyline(PackedVector2Array([pos+Vector2(-4,1),pos+Vector2(-4,-2),pos+Vector2(4,-2),pos+Vector2(3,4)]),dark,2.4,true)
		_: h.diamond(pos,4.,dark)

static func draw(h,g,on_map=false):
	var n=g.coop
	var taken=[]
	for id in g.pings.marks:
		var m=g.pings.marks[id]
		var alpha=smoothstep(0.,.55,m.left)
		var tint=Color(n.Avatar.COLORS[n.roster[id].slot] if n.playing else "ffce72",alpha)
		var color=Color("ff7060",alpha) if m.kind=="enemy" else tint
		if on_map:
			var spot=h.projected(Vector2(m.pos.x,m.pos.z))
			var me=h.projected(Vector2(g.body.position.x,g.body.position.z))
			var offset=spot-me
			var pin=spot
			if offset.length()<28.:
				pin=me+(offset.normalized() if offset.length()>.1 else Vector2.UP)*28.
			for attempt in 4:
				var overlap=false
				for other in taken:
					if other.distance_to(pin)<27.: overlap=true
				if not overlap: break
				pin=spot+Vector2.RIGHT.rotated(attempt*PI*.5)*30.
			taken.append(pin)
			h.draw_line(spot,pin,tint,1.8,true)
			symbol(h,pin,m.kind,color,alpha)
			h.draw_arc(pin,13.,0.,TAU*clampf(m.left/g.pings.LIFE,0.,1.),30,tint,2.,true)
			continue
		var local=g.cam.to_local(m.pos)
		var behind=local.z>=-.01
		var offset=g.cam.unproject_position(m.pos)-h.ui_offset-CENTER if not behind else Vector2(local.x,-local.y)
		if behind:
			# Behind the player, indicate which way to turn even at equal height.
			offset.x=signf(offset.x)*maxf(absf(offset.x),absf(local.z)) if absf(offset.x)>.01 else 0.
			if offset.x==0.: offset=Vector2.DOWN
		var ratio=maxf(absf(offset.x)/LIMIT.x,absf(offset.y)/LIMIT.y)
		var edge=behind or ratio>1.
		var pin=CENTER+(offset/maxf(.00001,ratio) if edge else offset)
		if not edge: pin.y-=25.
		var distance="%d m"%maxi(1,roundi(g.cam.global_position.distance_to(m.pos)))
		var owner="Du" if id==n.me else n.roster[id].nick
		var name=m.label
		var sub=owner+"  ·  "+distance if n.playing else distance
		var width=clampf(maxf(h.mono.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x,h.mono.get_string_size(sub,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x)+24.,84.,206.)
		var center=Vector2(clampf(pin.x,22.+width*.5,1258.-width*.5),clampf(pin.y-40.,113.,559.))
		if center.x-width*.5<230. and center.y<275. and n.playing: center.y=275.
		# Stack labels when several players mark the same doorway.
		var box=Rect2(center-Vector2(width*.5,21.),Vector2(width,42.))
		var step=46. if center.y<300. else -46.
		for i in 5:
			var blocked=box.intersects(Rect2(612,330,56,60))
			for other in taken:
				if box.intersects(other): blocked=true
			if not blocked: break
			box.position.y+=step
		taken.append(box)
		center=box.get_center()
		h.draw_line(pin,center,Color(tint,.65*alpha),1.4,true)
		if edge:
			var dir=offset.normalized()
			var tip=pin+dir*22.
			h.draw_colored_polygon(PackedVector2Array([tip,tip-dir.rotated(.57)*12.,tip-dir.rotated(-.57)*12.]),color)
		symbol(h,pin,m.kind,color,alpha)
		h.draw_rect(box,Color("07141e",.91*alpha))
		h.rect(box.position.x,box.end.y-2,width*m.left/g.pings.LIFE,2.,tint)
		h.txt(center.x,center.y-4,name,h.fit_size(name,width-12,15,11,h.mono),color if m.enemy else Color(h.LIGHT,alpha),h.mono,.5)
		h.txt(center.x,center.y+12,sub,h.fit_size(sub,width-12,13,10,h.mono),tint,h.mono,.5)
