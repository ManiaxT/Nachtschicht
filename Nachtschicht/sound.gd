extends Node
var bank={}
var sources=[]
var volume=0.5
var index=0
func _ready():
	for i in 12:
		var s=AudioStreamPlayer.new()
		add_child(s)
		sources.append(s)
	for kind in ["bang","smg","shotgun","start","pain","buy","bottle","reward","reload","knife","roar","step","groan","impact","slide","draw","hatch","dash","pulse","forge"]:
		var w=AudioStreamWAV.new()
		w.format=AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate=22050
		var bytes=PackedByteArray()
		var count=int(22050*(0.78 if kind in ["bottle","shotgun","start","reward","roar","groan","slide","hatch","pulse"] else 0.31))
		bytes.resize(count*2)
		var prev=0.0
		for i in count:
			var t=float(i)/22050
			var noise=randf_range(-1,1)
			prev=lerpf(prev,noise,0.22)
			var v=0.0
			match kind:
				"smg": v=(noise*0.68+prev*0.65+sin(TAU*t*(184-590*t))*0.48)*exp(-t*40)+noise*0.19*exp(-absf(t-0.032)*190)
				"shotgun": v=(noise*0.57+prev*0.86)*exp(-t*11)+sin(TAU*t*(95-148*t))*0.74*exp(-t*15)+prev*0.5*exp(-absf(t-0.2)*28)+noise*0.32*exp(-absf(t-0.29)*115)
				"bang": v=(noise*0.49+prev+sin(t*TAU*(106-210*t))*0.56)*exp(-t*18)+prev*0.35*exp(-absf(t-0.09)*28)
				"start": v=sin(t*TAU*78)*0.36+sin(t*TAU*81)*0.29
				"roar": v=(prev+sin(t*TAU*(80+7*sin(28*t)))*0.4)*sin(t*14)
				"step": v=(prev*0.38+sin(t*TAU*65)*0.18)*exp(-21*t)
				"groan": v=(prev*0.29+sin(t*TAU*(113-20*t)+sin(80*t)*0.5)*0.14)*sin(t*4)
				"pain": v=(prev+0.4*sin(t*TAU*(143-300*t)))*exp(-11*t)
				"reward": v=0.4*sin(t*TAU*[330,440,660,880][mini(3,int(t*8))])*exp(-2*t)
				"bottle":
					var u=maxf(0,t-.126)
					v=noise*.42*exp(-57*t)+sin(TAU*1320*t)*.28*exp(-12*t)
					if t>.126: v+=prev*.68*exp(-6*u)+sin(TAU*784*u)*.27*exp(-10*u)
					if t>.34: v+=sin(TAU*1046*(t-.34))*.22*exp(-9*(t-.34))
				"forge":
					var u=maxf(0.,t-.11)
					v=(prev*.75+sin(TAU*74*t)*.55)*exp(-17.*t)
					if t>.11: v+=(sin(TAU*392.*u)*.36+sin(TAU*586.*u)*.25+sin(TAU*1174.*u)*.14)*exp(-4.3*u)
				"buy": v=0.28*sin(TAU*t*(550 if t<0.08 else 825))*exp(-7*t)
				"reload": v=noise*(exp(-45*t)+exp(-78*absf(t-0.2)))
				"knife": v=(prev*1.35+noise*0.22)*exp(-25*absf(t-0.177))
				"impact": v=(sin(TAU*t*(169-410*t))*0.73+noise*0.33+prev*0.6)*exp(-24*t)
				"dash": v=(prev*.87+sin(TAU*t*(144.-188.*t))*.13)*sin(PI*t/.31)*exp(-4.*t)
				"pulse": v=(sin(TAU*(46.*t+1.5*(1.-exp(-80.*t))))*.54+prev*.82)*exp(-6.*t)+sin(TAU*490.*t)*.1*exp(-9.*t)
				"slide": v=(prev*0.8+noise*0.088+sin(TAU*62*t)*0.18)*exp(-2.2*t)*(0.85+0.15*sin(115*t))
				"hatch": v=(prev*0.68+0.38*sin(TAU*321*t)+0.21*sin(TAU*872*t))*(exp(-15*t)+exp(-17*absf(t-0.26)))
				"draw": v=(prev*0.39+sin(TAU*1650*t)*0.1+sin(TAU*2220*t)*0.12)*exp(-14*t)
			bytes.encode_s16(i*2,int(clampf(v,-1,1)*25000*minf(1,(count-i)/300.0)))
		w.data=bytes
		bank[kind]=w
func hatch(at):
	if volume<=0: return
	var s=AudioStreamPlayer3D.new()
	add_child(s)
	s.global_position=at+Vector3.UP*0.5
	s.stream=bank["hatch"]
	s.unit_size=8.0
	s.max_distance=28.0
	s.volume_db=linear_to_db(0.76*volume)
	s.finished.connect(s.queue_free)
	s.play()

func play_sfx(kind,pitch=1.0):
	if volume<=0: return
	var v=sources[index]
	index=(index+1)%sources.size()
	v.stream=bank[kind]
	v.volume_db=linear_to_db(0.65*volume)
	v.pitch_scale=pitch*randf_range(0.965,1.035)
	v.play()
