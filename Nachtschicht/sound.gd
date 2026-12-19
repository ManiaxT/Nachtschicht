extends Node
var bank={}
var sources=[]
var volume=0.5
var music_volume=0.5
var music_duck=1.0
var cur_duck=1.0
var testing_muted=false
var music_dir=""
var playlists={"menu":[],"game":[],"nuketown":[],"frostwacht":[],"hafen":[]}
var current_mode=""
var current_playlist=[]
var current_key=""
var current_track=""
var track_index=0
var active_slot=0
var fade_a=0.0
var fade_b=0.0
var music_a:AudioStreamPlayer
var music_b:AudioStreamPlayer
var index=0
func _ready():
	music_a=AudioStreamPlayer.new()
	music_b=AudioStreamPlayer.new()
	add_child(music_a)
	add_child(music_b)
	music_a.finished.connect(func(): _on_track_finished(0))
	music_b.finished.connect(func(): _on_track_finished(1))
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

func ensure_music_folders():
	if music_dir=="": return
	for sub in ["","menu","game","nuketown","frostwacht","hafen"]:
		var target=music_dir if sub=="" else music_dir.path_join(sub)
		DirAccess.make_dir_recursive_absolute(target)
	var readme=music_dir.path_join("LIESMICH.txt")
	if not FileAccess.file_exists(readme):
		var f=FileAccess.open(readme,FileAccess.WRITE)
		if f:
			f.store_line("NACHTSCHICHT — EIGENE MUSIK (MP3)")
			f.store_line("==================================")
			f.store_line("")
			f.store_line("Lege einfach eigene .mp3-Dateien in die passenden Unterordner:")
			f.store_line("  music\\menu\\        -> Musik im Hauptmenü, Editor & Endbildschirm")
			f.store_line("  music\\game\\        -> Standard-Musik im Spiel (alle Karten)")
			f.store_line("  music\\nuketown\\    -> Optional: eigene Musik nur für Nuketown")
			f.store_line("  music\\frostwacht\\  -> Optional: eigene Musik nur für Frostwacht")
			f.store_line("  music\\hafen\\       -> Optional: eigene Musik nur für Hafen")
			f.store_line("")
			f.store_line("Alternativ funktionieren auch einzelne Dateien direkt in music\\:")
			f.store_line("  menu.mp3, game.mp3 (oder ingame.mp3), nuketown.mp3, frostwacht.mp3, hafen.mp3")
			f.store_line("")
			f.store_line("Mehrere MP3s in einem Ordner werden zufällig gemischt und automatisch weiter abgespielt.")
			f.store_line("Nach dem Einfügen einfach im Spiel auf 'Neu laden' klicken (oder neu starten).")
			f.close()

func init_music(is_testing=false):
	testing_muted=is_testing
	if not OS.has_feature("editor"):
		music_dir=OS.get_executable_path().get_base_dir().path_join("music")
	else:
		var export_dir=ProjectSettings.globalize_path("res://../output/Windows")
		music_dir=export_dir.path_join("music") if DirAccess.dir_exists_absolute(export_dir) else ProjectSettings.globalize_path("res://music")
	if not is_testing: ensure_music_folders()
	reload_music()

func reload_music():
	var next={"menu":[],"game":[],"nuketown":[],"frostwacht":[],"hafen":[]}
	var roots=[]
	for cand in [music_dir,ProjectSettings.globalize_path("res://music"),ProjectSettings.globalize_path("user://music")]:
		if cand=="": continue
		var norm=cand.simplify_path().to_lower()
		var seen=false
		for r in roots:
			if r.simplify_path().to_lower()==norm: seen=true; break
		if not seen: roots.append(cand)
	for root in roots:
		if not DirAccess.dir_exists_absolute(root): continue
		for key in next.keys():
			var sub=root.path_join(key)
			if DirAccess.dir_exists_absolute(sub):
				var da=DirAccess.open(sub)
				if da:
					da.list_dir_begin()
					var fn=da.get_next()
					while fn!="":
						if not da.current_is_dir() and fn.to_lower().ends_with(".mp3"):
							var fp=sub.path_join(fn)
							if not next[key].has(fp): next[key].append(fp)
						fn=da.get_next()
					da.list_dir_end()
			var single=root.path_join(key+".mp3")
			if FileAccess.file_exists(single) and not next[key].has(single):
				next[key].append(single)
		var ingame=root.path_join("ingame.mp3")
		if FileAccess.file_exists(ingame) and not next["game"].has(ingame):
			next["game"].append(ingame)
	playlists=next
	if current_mode!="":
		set_music_mode(current_mode,music_duck,true)

func set_music_mode(mode,duck=1.0,force=false):
	current_mode=mode
	music_duck=duck
	var key="menu" if mode=="menu" else (mode if playlists.has(mode) and not playlists[mode].is_empty() else "game")
	var list=playlists.get(key,[])
	if not force and key==current_key and list.size()==current_playlist.size() and not list.is_empty():
		return
	current_key=key
	if list.is_empty():
		current_playlist=[]
		current_track=""
		track_index=0
		active_slot=-1
		return
	current_playlist=list.duplicate()
	if current_playlist.size()>1: current_playlist.shuffle()
	track_index=0
	_play_path(current_playlist[0],current_playlist.size()==1)

func _play_path(path,single_loop):
	if testing_muted:
		current_track=path.get_file().get_basename()
		return
	var f=FileAccess.open(path,FileAccess.READ)
	if not f: return
	var bytes=f.get_buffer(f.get_length())
	f.close()
	if bytes.is_empty(): return
	var stream=AudioStreamMP3.new()
	stream.data=bytes
	stream.loop=single_loop
	active_slot=0 if active_slot!=0 else 1
	var pl=music_a if active_slot==0 else music_b
	pl.stream=stream
	pl.volume_db=-80.0
	if active_slot==0: fade_a=0.01
	else: fade_b=0.01
	current_track=path.get_file().get_basename()
	pl.play()

func _on_track_finished(slot):
	if slot!=active_slot or current_playlist.size()<=1: return
	track_index+=1
	if track_index>=current_playlist.size():
		current_playlist.shuffle()
		track_index=0
	_play_path(current_playlist[track_index],false)

func next_track():
	if current_playlist.is_empty(): return
	if current_playlist.size()==1:
		_play_path(current_playlist[0],true)
		return
	track_index=(track_index+1)%current_playlist.size()
	_play_path(current_playlist[track_index],false)

func open_music_folder():
	if testing_muted or music_dir=="": return
	ensure_music_folders()
	OS.shell_open(music_dir)

func _process(dt):
	if music_a==null or music_b==null: return
	cur_duck=move_toward(cur_duck,music_duck,dt*3.2)
	var ta=1.0 if active_slot==0 and not current_playlist.is_empty() else 0.0
	var tb=1.0 if active_slot==1 and not current_playlist.is_empty() else 0.0
	fade_a=move_toward(fade_a,ta,dt*1.35)
	fade_b=move_toward(fade_b,tb,dt*1.35)
	var eff=0.0 if testing_muted else clampf(music_volume*cur_duck*0.72,0.0,1.0)
	var va=eff*fade_a
	var vb=eff*fade_b
	music_a.volume_db=-80.0 if va<=0.001 else linear_to_db(va)
	music_b.volume_db=-80.0 if vb<=0.001 else linear_to_db(vb)
	if fade_a<=0.001 and ta==0.0 and music_a.playing: music_a.stop()
	if fade_b<=0.001 and tb==0.0 and music_b.playing: music_b.stop()
