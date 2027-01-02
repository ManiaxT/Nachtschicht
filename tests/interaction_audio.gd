extends SceneTree
# Check the actual solo and confirmed co-op routes, not just filenames.
class Sample:
	extends "res://game.gd"
	var failures=0

	func check(ok:bool,message:String):
		if not ok:
			push_error(message)
			failures+=1

	func last_cue(offset:=1):
		return audio.bank.find_key(audio.sources[posmod(audio.index-offset,audio.sources.size())].stream)

	func verify():
		location=1
		start(9214)
		await get_tree().physics_frame
		for key in audio.INTERACTION_SAMPLES:
			var wav=audio.bank.get(key)
			if not wav is AudioStreamWAV:
				check(false,"Missing "+key)
				continue
			check(wav.mix_rate==44100 and not wav.stereo and wav.format==AudioStreamWAV.FORMAT_16_BITS,key+" format")
			check(wav.get_length()>.1 and wav.get_length()<5. and wav.loop_mode==AudioStreamWAV.LOOP_DISABLED,key+" length/loop")
			var data=wav.data
			var peak=0
			for i in range(0,data.size(),2):
				peak=maxi(peak,absi(data.decode_s16(i)))
			check(peak>2500 and peak<31000 and data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,key+" silent, clipping or abrupt cut")

		var gun_st=yard.stations.filter(func(st):return st.kind=="gun" and st.id!=gun().id)[0]
		var press=yard.stations.filter(func(st):return st.kind=="bench")[0]
		var doors=yard.stations.filter(func(st):return st.kind=="door")
		var before=audio.index
		audio.play_purchase(gun_st,gun_st.price)
		check(before==audio.index,"Mute ignored")
		audio.volume=.45
		money=0
		interact=gun_st
		use()
		check(last_cue()=="ui_deny","Failed buy played success")
		money=45000
		use()
		check(last_cue()=="weapon_buy","Wall weapon purchase")
		gun().reserve=0
		use()
		check(last_cue()=="ammo_buy","Wall ammo refill")
		yard.power=true
		interact=press
		use()
		check(last_cue()=="forge","Normal PaP")
		coop.station_list=doors
		var cues=[]
		for i in doors.size():
			var door=doors[i]
			var key=audio.door_cue(door)
			if key in cues: continue
			cues.append(key)
			coop.apply_purchase(["sale",coop.me,i,door.price,-1,[],0])
			check(last_cue()==key,"Co-op door")
		check("door" in cues and "shutter" in cues,"Missing door type")
		finish_wave()
		check(last_cue()=="draft_open","Card reveal")
		reroll_draft()
		check(last_cue()=="draft_reroll","Reroll")
		choice(0)
		check(last_cue(2)=="draft_pick" and last_cue()=="start","Selection and round transition")
		audio.play_sfx("siren")
		for i in audio.sources.size()+2: audio.play_sfx("ar")
		check(audio.alarm.playing,"Combat interrupted alarm")
		audio.stop_alarm()
		await get_tree().create_timer(.25).timeout
		check(not audio.alarm.playing,"Alarm did not stop")
		audio.volume=0.0
		for voice in audio.sources: voice.stop()
		# The audio thread drains stopped voices in real time even under --fixed-fps.
		OS.delay_msec(150)
		await get_tree().process_frame
		print("Interaction audio: ",audio.INTERACTION_SAMPLES.size()," samples. Errors: ",failures)
		get_tree().quit(1 if failures else 0)

func _initialize():
	root.add_child(Sample.new())
