extends SceneTree
# Reference mix at normal speed. Indoor wood, pavement, steel, snow,
# then a burst with case impacts spaced by the 90 ms sound cooldown.
func _initialize():
	call_deferred("run")
func run():
	var sound=preload("res://sound.gd").new()
	root.add_child(sound)
	var mix=PackedFloat32Array()
	mix.resize(44100*4)
	var t=.05
	for mat in ["wood","stone","metal","soft"]:
		add_clip(mix,sound.bank["case_"+mat],t,.36)
		t+=.39
	for i in 12:
		add_clip(mix,sound.bank.ar,t+i/12.,.88)
		if i%2==0: add_clip(mix,sound.bank.case_metal,t+.72+i/12.,.36)
	var data=PackedByteArray()
	data.resize(mix.size()*2)
	for i in mix.size(): data.encode_s16(i*2,int(clampf(mix[i],-1.,1.)*32767))
	var out=AudioStreamWAV.new()
	out.format=AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate=44100
	out.data=data
	quit(out.save_to_wav(ProjectSettings.globalize_path("res://../tmp/cases.wav")))
func add_clip(mix,clip,t,volume):
	var data=clip.data
	for i in data.size()/2: mix[int(t*44100)+i]+=data.decode_s16(i*2)/32768.*volume*.68
