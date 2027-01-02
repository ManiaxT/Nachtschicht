extends SceneTree

const Exfil=preload("res://exfil.gd")
var failures=0

class Party:
	var playing=true
	var host=true
	var actors={}
	func alive(id): return actors.get(id,false)
	func broadcast(_message): pass

class Bunker:
	var active=true
	var alarm=false
	func sync_machines(_tier,_armor,launch,_progress): alarm=launch

class Sound:
	func stop_alarm(): pass
	func play_sfx(_what,_rate,_volume): pass

class Match:
	var coop=Party.new()
	var audio=Sound.new()
	var yard={"bunker":Bunker.new(),"arrivals":{"clock":0.0,"next_warning":1.0}}
	var town=true
	var wave=20
	var sandbox_mode=false
	var armor=0.0
	var armor_tier=0
	var enemies=[]
	var spawn_list=["Infizierter","Lotsin"]
	var boss="Lotsin"
	var exfil=Exfil.new()
	func is_high_voltage(): return true
	func _init(size):
		for id in range(1,size+1): coop.actors[id]=true
		exfil.available=true

func check(ok,why):
	if not ok:
		push_error(why)
		failures+=1

func _initialize():
	for rocket in [false,true]:
		for size in [1,2,3,4]:
			var g=Match.new(size)
			var need=[0,1,2,2,3][size]
			for id in range(1,need+1):
				g.exfil.receive_vote(g,id,rocket)
				g.exfil.receive_vote(g,id,rocket)
				check(g.exfil.active==(id==need),"wrong majority or duplicate vote for %d players"%size)
			check(g.exfil.nuke_mode==rocket,"wrong ending")
			check(g.spawn_list.front()=="Lotsin" and g.spawn_list.count("Lotsin")==1,"queued boss lost")
		var live=Match.new(1)
		live.enemies=[{"hp":100,"boss":true}]
		live.exfil.receive_vote(live,1,rocket)
		check(not live.spawn_list.any(func(k): return k in Exfil.BOSSES),"second live boss")
		var fresh=Match.new(1)
		fresh.spawn_list.clear()
		fresh.exfil.receive_vote(fresh,1,rocket)
		check(fresh.spawn_list.filter(func(k): return k in Exfil.BOSSES)==[fresh.boss],"fallback boss")
	var g=Match.new(3)
	var ex=g.exfil
	ex.receive_vote(g,1,false)
	ex.receive_vote(g,2,true)
	check(not ex.active and ex.vote_count==1 and ex.nuke_vote_count==1,"mixed ballots")
	g.coop.actors[2]=false
	ex.tick(g,0.1)
	ex.receive_vote(g,2,true)
	check(ex.nuke_vote_count==0 and ex.vote_needed==2,"inactive vote counted")
	g.coop.actors[2]=true
	ex.receive_vote(g,1,true)
	check(ex.vote_count==0 and ex.nuke_vote_count==1 and not ex.active,"vote switch")
	ex.receive_vote(g,3,true)
	ex.tick(g,18.75)
	var guest=Match.new(3)
	guest.coop.host=false
	guest.exfil.restore(guest,bytes_to_var(var_to_bytes(ex.snapshot())))
	check(guest.exfil.active and guest.exfil.nuke_mode and guest.yard.bunker.alarm,"rejoin did not restore rocket")
	check(guest.exfil.timer==56.25 and guest.exfil.duration_max==75.0,"countdown reset on rejoin")
	check(guest.spawn_list.size()==2,"client rebuilt ambush")
	ex.tick(g,60.0)
	guest.exfil.restore(guest,ex.snapshot())
	check(not guest.exfil.active and not guest.yard.bunker.alarm and not guest.exfil.can_start_nuke(guest),"timeout lost on rejoin")
	print("Exfil votes, bosses and recovery. Errors: ",failures)
	quit(1 if failures else 0)
