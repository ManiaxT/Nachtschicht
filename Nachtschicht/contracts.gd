extends RefCounted

# Optional dynamic in-run mini-contracts triggered every 3-4 regular waves.
enum { HEADSHOTS, NO_DAMAGE, MELEE, HOLD_SECTOR }

const SPECS=[
	{"title":"KOPFJAGD","goal":5,"dur":35.0,"pts":600,"drop":true,"col":"ffd24c"},
	{"title":"UNBERÜHRT","goal":8,"dur":45.0,"pts":750,"drop":false,"col":"58e6b8"},
	{"title":"NAHKAMPF","goal":4,"dur":40.0,"pts":650,"drop":true,"col":"ff8a4c"},
	{"title":"SEKTOR HALTEN","goal":20,"dur":42.0,"pts":700,"drop":true,"col":"5cc8ff"}
]

var active=false
var kind=HEADSHOTS
var goal=5
var progress=0.0
var timer=0.0
var duration=35.0
var sector_id=-1
var sector_name=""
var reward_pts=600
var drop_reward=true
var last_kind=-1
var completed_count=0
var sync_cd=0.0
var toast_text=""
var toast_sub=""
var toast_col=Color("ffd24c")
var toast_time=0.0
var rng=RandomNumberGenerator.new()

func reset_run():
	clear()
	last_kind=-1
	completed_count=0
	toast_text=""
	toast_sub=""
	toast_time=0.0

func clear():
	active=false
	progress=0.0
	timer=0.0
	sync_cd=0.0

static func is_contract_wave(wave:int,sandbox:bool,hunt:bool,boss_name:String) -> bool:
	if sandbox or hunt or boss_name!="" or wave<3: return false
	if wave%5==0: return false
	return wave==3 or wave==7 or wave==11 or wave==14 or (wave>=18 and (wave-14)%4==0)

func _sector_label(g,rid:int) -> String:
	if g and g.yard:
		if g.fortress: return g.yard.place(g.body.position)
		if "NAMES" in g.yard and rid>=0 and rid<g.yard.NAMES.size(): return g.yard.NAMES[rid]
	return "Sektor"

func on_wave(g):
	clear()
	if g.testing: return
	if g.coop.playing and not g.coop.host: return
	if not is_contract_wave(g.wave,g.sandbox_mode,g.hunt_wave,g.boss): return
	rng.seed=g.game_seed+g.wave*97+13
	var pool=[]
	for i in SPECS.size():
		if i!=last_kind: pool.append(i)
	var chosen=pool[rng.randi_range(0,pool.size()-1)]
	var target_sec=g.last_room
	start_contract(g,chosen,target_sec)
	if g.coop.playing and g.coop.host:
		g.coop.broadcast(["contract_set",kind,goal,duration,sector_id])

func start_contract(g,chosen_kind:int,sec_id:int=-1,custom_goal:int=-1,custom_dur:float=-1.0):
	kind=clampi(chosen_kind,0,SPECS.size()-1)
	var sp=SPECS[kind]
	goal=custom_goal if custom_goal>0 else int(sp.goal)
	duration=custom_dur if custom_dur>0.0 else float(sp.dur)
	timer=duration
	progress=0.0
	sector_id=sec_id if sec_id>=0 else g.last_room
	sector_name=_sector_label(g,sector_id)
	reward_pts=int(sp.pts)
	drop_reward=bool(sp.drop)
	last_kind=kind
	active=true
	sync_cd=0.0
	toast_text="AUFTRAG  ·  "+sp.title
	toast_sub=objective_text()+"  →  +%d P%s"%[reward_pts," + DROP" if drop_reward else " + RESERVE"]
	toast_col=Color(sp.col)
	toast_time=2.6
	if g.audio: g.audio.play_sfx("ping",1.12,0.72)

func title_text() -> String:
	return String(SPECS[clampi(kind,0,SPECS.size()-1)].title)

func accent_color() -> Color:
	return Color(SPECS[clampi(kind,0,SPECS.size()-1)].col)

func objective_text() -> String:
	match kind:
		HEADSHOTS: return "%d Kopfschuss-Kills"%goal
		NO_DAMAGE: return "%d Kills ohne Schaden"%goal
		MELEE: return "%d Messer-Kills"%goal
		HOLD_SECTOR: return "%s %d s halten"%[sector_name,goal]
	return ""

func progress_text() -> String:
	if kind==HOLD_SECTOR: return "%d / %d s"%[mini(goal,floori(progress)),goal]
	return "%d / %d"%[mini(goal,int(progress)),goal]

func reward_text() -> String:
	return "+%d P · %s"%[reward_pts,"DROP" if drop_reward else "RESERVE"]

func on_kill(g,head:bool,melee:bool,pos:Vector3):
	if not active: return
	if g.coop.playing and not g.coop.host: return
	var inc=false
	match kind:
		HEADSHOTS: inc=head
		NO_DAMAGE: inc=true
		MELEE: inc=melee
	if not inc: return
	progress=minf(float(goal),progress+1.0)
	if progress>=float(goal):
		complete(g,true,pos)
	elif g.coop.playing and g.coop.host:
		g.coop.broadcast(["contract_upd",progress])

func on_damage(g):
	if not active or kind!=NO_DAMAGE: return
	if g.coop.playing and not g.coop.host: return
	complete(g,false)

func tick(g,dt:float):
	toast_time=maxf(0.0,toast_time-dt)
	if not active: return
	timer=maxf(0.0,timer-dt)
	if kind==HOLD_SECTOR:
		var inside=false
		if g.coop.playing:
			if g.coop.host:
				for id in g.coop.actors:
					if g.coop.alive(id) and g.yard.room(g.coop.actors[id].pos)==sector_id:
						inside=true
						break
			else:
				inside=(g.last_room==sector_id)
		else:
			inside=(g.last_room==sector_id)
		if inside:
			progress=minf(float(goal),progress+dt)
		sync_cd-=dt
		if g.coop.playing and g.coop.host and sync_cd<=0.0:
			sync_cd=0.5
			g.coop.broadcast(["contract_upd",progress])
		if (not g.coop.playing or g.coop.host) and progress>=float(goal):
			complete(g,true,g.body.position)
			return
	if (not g.coop.playing or g.coop.host) and timer<=0.0:
		complete(g,false)

func complete(g,won:bool,drop_pos:Vector3=Vector3.ZERO):
	if not active: return
	active=false
	var pts=reward_pts if won else 0
	if g.coop.playing and g.coop.host:
		g.coop.broadcast(["contract_done",won,pts])
	apply_result(g,won,pts,drop_pos)

func apply_result(g,won:bool,pts:int,drop_pos:Vector3=Vector3.ZERO):
	active=false
	if won:
		completed_count+=1
		var payout=pts*g.powerups.point_multiplier()
		g.money+=payout
		if drop_reward:
			if not g.coop.playing or g.coop.host:
				var spot=drop_pos if drop_pos.length_squared()>0.01 else g.body.position
				var dk=g.powerups._draw_kind(g,true)
				g.powerups.force_drop(g,dk,spot)
		else:
			for w in g.weapons:
				w.reserve=g.capacity(w)
		toast_text="AUFTRAG ERFÜLLT!"
		toast_sub="+%d P  ·  %s"%[payout,"POWER-UP DROP" if drop_reward else "VOLLE RESERVE"]
		toast_col=Color("52e596")
		toast_time=2.8
		if g.audio: g.audio.play_sfx("reward",1.12,0.88)
	else:
		toast_text="AUFTRAG ABGELAUFEN"
		toast_sub="Kein Abzug · Weiterkämpfen!"
		toast_col=Color("ff7a58")
		toast_time=2.0
		if g.audio: g.audio.play_sfx("ui_deny",0.88,0.72)
