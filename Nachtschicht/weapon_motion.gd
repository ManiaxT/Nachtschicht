extends RefCounted

# Peak camera rise (radians), recovery rate, model pitch, rearward travel, heft.
const RESPONSE=[
	[.010,19.,.112,.037,.76], # pistol
	[.005,23.,.046,.023,.82], # SMG
	[.023,13.,.135,.059,1.10], # shotgun
	[.008,20.,.064,.034,.95], # rifle
	[.025,12.,.108,.060,1.24], # marksman
	[.009,17.,.066,.038,1.18], # machine gun
	[.016,15.,.085,.049,1.07]
]
const LOOK_TIME=3.25
const LATERAL=[-.12,.17,.22,-.08,-.24,-.10,.19,.09]
var inspect_time=0.
var walk=0.
var run=0.
var strafe=0.
var skid=0.
var slide_side=0.
var slide_entry=0.
var rise=0.
var airborne=0.
var impact=0.
var impact_age=1.
var compression=0.
var pitch_lag=0.
var offset=Vector2.ZERO
var velocity=Vector2.ZERO
var rate=19.
var chain=0
var age=2.
var handed=0.

func inspect_phase():
	return inspect_time/LOOK_TIME

func toggle():
	if inspect_time>0.:
		inspect_time=0.
	else:
		inspect_time=.001

func reset(camera):
	camera.rotation.x=clampf(camera.rotation.x-offset.x,-1.42,1.42)
	camera.rotation.y-=offset.y
	offset=Vector2.ZERO
	velocity=Vector2.ZERO
	age=2.
	chain=0
	handed=0.
	pitch_lag=0.
	inspect_time=0.
	walk=0.
	run=0.
	strafe=0.
	skid=0.
	slide_side=0.
	slide_entry=0.
	rise=0.
	airborne=0.
	impact=0.
	impact_age=1.
	compression=0.

# Follow the vertical speed before collision response removes it. A brief
# compression and a slower release replace the one-frame camera drop.
func vertical(dt,grounded,vertical_speed,jump_speed,landed):
	if landed:
		impact=clampf(-vertical_speed/jump_speed,.32,1.45)
		impact_age=0.
	impact_age+=dt
	var target=0. if grounded else clampf(vertical_speed/jump_speed,-1.,1.)
	rise=lerpf(rise,target,1.-exp(-16.*dt))
	airborne=lerpf(airborne,0. if grounded else 1.,1.-exp(-13.*dt))
	var down=smoothstep(0.,.062,impact_age)*(1.-smoothstep(.062,.225,impact_age))
	var rebound=smoothstep(.15,.23,impact_age)*(1.-smoothstep(.23,.34,impact_age))
	compression=impact*(down-.16*rebound)
	return compression

func shot(g,aim,left):
	inspect_time=0.
	run=0.
	var profile=RESPONSE[g.group]
	if age>.32: chain=0
	age=0.
	handed=(1. if left else -1.)*.22 if g.akimbo else LATERAL[chain%LATERAL.size()]
	chain+=1
	rate=profile[1]
	var rise=profile[0]*g.mods.recoil_mul*lerpf(1.,.72,aim)
	if g.style in ["revolver","deagle","ak47","flak"]: rise*=1.23
	if g.style in ["needler","aa12","origin12","ebr14"]: rise*=.63
	# Exact critical damping peaks at 1/rate. Limit stacked impulses at high RPM.
	velocity+=Vector2(1.,handed)*rise*rate*exp(1.)
	velocity=velocity.limit_length(1.45)

func recover(camera,dt):
	age+=dt
	var initial=Vector2(camera.rotation.x,camera.rotation.y)-offset
	var v=velocity+offset*rate
	var decay=exp(-rate*dt)
	offset=(offset+v*dt)*decay
	velocity=(velocity-v*rate*dt)*decay
	if velocity.length_squared()<.00000001 and offset.length_squared()<.000000001:
		offset=Vector2.ZERO
		velocity=Vector2.ZERO
	offset.x=clampf(offset.x,0.,minf(.072,maxf(0.,1.42-initial.x)))
	camera.rotation.x=clampf(initial.x+offset.x,-1.42,1.42)
	camera.rotation.y=initial.y+offset.y
	pitch_lag*=exp(-13.*dt)

func move(dt,local_speed,grounded,sprinting,sliding,dash,aim,blocked):
	var flat=Vector2(local_speed.x,local_speed.z).length()
	var step=clampf(flat/5.9,0.,1.) if grounded and not sliding and not dash else 0.
	walk=lerpf(walk,step,1.-exp(-14.*dt))
	var sprint=step if sprinting and not blocked and age>.24 and inspect_time<=0. else 0.
	run=lerpf(run,sprint,1.-exp((-10. if sprint>run else -19.)*dt))
	strafe=lerpf(strafe,clampf(local_speed.x/7.,-1.,1.),1.-exp(-12.*dt))
	var target=1. if sliding else 0.
	if sliding and skid<.01:
		slide_entry=1.
		slide_side=clampf(local_speed.x/maxf(1.,flat),-1.,1.)
	slide_entry*=exp(-9.*dt)
	skid=lerpf(skid,target,1.-exp((-22. if sliding else -13.)*dt))
	if inspect_time>0.:
		inspect_time+=dt
		if blocked or aim or sliding or dash or sprinting or inspect_time>=LOOK_TIME:
			inspect_time=0.

# Fast initial push with a smaller, damped counter-motion on the way back.
static func impulse(g,seconds):
	var x=seconds*RESPONSE[g.group][1]
	return (exp(-x*1.35)*(.85+.95*sin(x*2.7))-.12*x*exp(-x))*g.mods.recoil_mul

func pose(model,g,ads,seconds,bob,side,loading):
	var profile=RESPONSE[g.group]
	var hip=1.-ads
	var free=hip*(.22 if loading else 1.)
	var pulse=impulse(g,seconds)
	var stride=walk*(1.-skid)*free
	var speed=run*free
	var heavy=profile[4]
	var swing=sin(bob*.5)
	var step=sin(bob-.38)
	var roll=cos(bob*.5-.24)
	var glide=skid*free
	var lateral=strafe*(1.-skid)*free
	model.position+=Vector3(
		side*(swing*stride*(.009+.012*run)-.014*lateral)-.037*speed,
		(.006+.009*run)*step*stride-.041*speed-.031*glide-.014*slide_entry*free,
		-.012*stride*cos(bob)-.035*speed-.031*glide)*heavy
	model.rotation+=Vector3(
		(.012*step*stride-.19*speed+.057*glide+.08*slide_entry*free+pitch_lag*free),
		side*(.039*swing*stride-.053*lateral)+(.23 if not g.akimbo else .075)*speed+.066*glide,
		side*(.035*roll*stride-.069*lateral)-.31*speed+(-.31+.14*slide_side*side)*glide)
	# A heavier weapon lags the takeoff, floats during descent and settles
	# after contact. Dampen this during reloads and keep the sight line fixed.
	var inertia=heavy*free
	model.position+=Vector3(-.011*airborne,-.019*rise-.024*compression,-.016*airborne)*inertia
	model.rotation+=Vector3(-.057*rise-.066*compression,.045*airborne,-.083*airborne+.028*compression)*inertia
	# At full ADS the sight stays on the camera ray. All angular recoil
	# then comes from the same camera transform used by hit detection.
	model.position.z+=profile[3]*pulse*lerpf(1.,.42,ads)
	model.rotation.x+=profile[2]*pulse*hip
	model.rotation.z+=pulse*handed*.16*side*hip
	model.rotation.y+=pulse*handed*.055*side*hip
	if inspect_time>0.: inspect(model,g,side,bob)

func inspect(model,g,side,bob):
	var t=inspect_phase()
	var lift=smoothstep(0.,.17,t)*(1.-smoothstep(.82,1.,t))
	var turn=smoothstep(.31,.52,t)*(1.-smoothstep(.69,.85,t))
	var settle=sin(PI*smoothstep(.09,.27,t))
	var target=Vector3.ZERO
	var angles=Vector3.ZERO
	if g.akimbo:
		# The mirrored rig uses the same local axes. Show each pistol in turn.
		var focus=turn if side<0. else 1.-turn
		target=Vector3(.228-.022*focus,-.114+.111*focus,-.42+.035*focus)
		angles=Vector3(.09+.12*focus,.28+.37*focus,-.22+.60*focus)
	elif g.group==0:
		target=Vector3(.118,-.012+.022*turn,-.36-.04*turn)
		angles=Vector3(.15+.07*settle,1.12-.69*turn,-.27+.94*turn)
	else:
		# Centre the receiver, making extra room for a long stock or optic.
		var length=g.length
		var distance=.352+.19*length+(.055 if g.atts.optic else 0.)
		target=Vector3(.085+.12*length,-.024-.012*turn,-distance)
		angles=Vector3(.09+.053*settle,1.22-.48*turn,-.17+.95*turn)
	target.y+=sin(t*TAU*1.5)*.009+sin(bob)*.004*walk
	model.position=model.position.lerp(target,lift)
	model.rotation=model.rotation.lerp(angles,lift)
