extends RefCounted

# Append new ranks after the original 7 classes, 6 machine perks, 5 infusions and 4 field tracks.
const WEAPONS=0
const PERKS=7
const ELEMENTS=13
const FIELD=18
enum { START_MONEY=FIELD, START_HP, RESERVE, DASH, VOLT_PERK, COUNT }
const COSTS=[6,14,28,45,75]
const CATEGORIES=["Waffenklassen","Perks","Elemente","Einsatz","Aufgaben","Prestige"]
const FIELD_NAMES=["Rücklage","Ausdauer","Gürtel","Reflexe"]
const FIELD_TEXT=["Startpunkte","Startleben","Munitionsreserve","Dash-Abklingzeit"]
const TASKS=[["Abschüsse",50,6],["Kopf-Kills",15,4],["Runden überleben",30,20],["Bosse besiegen",2,12]]
const CAMOS=["Original","Gletscher","Glut","Goldader"]
const FEATS=["50 Abschüsse in einer Partie","Einen Boss besiegen","Prestige erreichen"]
const PRESTIGE_RANKS=10
const BASE_REROLLS=2
const REROLL_COSTS=[60,150,280,450]
const SCHEMA=4
const PERK_TEXT=["Schneller ziehen","Nachladetempo","Kürzere Abklingzeit","Heilung pro Sekunde","Maximales Leben","Schutz nach Rettung","Schockfeld · Abklingzeit"]
const EFFECT_TEXT=["Frostdauer","Brandschaden","Kettenschaden","Rückstoßkraft","Folgetreffer bei Durchschlag"]
var balance=0
var ranks=[]
var reroll_rank:=0
var titan_clears:=0
var paid=true
var reward=0
var extra=0
var news=[]
var completed_tasks=[]
var best=[0,0,0,0]
var progress=[0,0,0,0]
var periods=[-1,-1]
var prestige=false
var camo=0
var infinite_marks=false

func _init():
	ranks.resize(COUNT)
	ranks.fill(0)

# Keep an immutable pre-migration copy in addition to the rolling backup.
static func backup_legacy(config,path,source):
	if int(config.get_value("karriere","version",0))>=SCHEMA: return true
	var target=path+".vor-phase4"
	if FileAccess.file_exists(target): return true
	return DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(target))==OK

func restore(config,now=-1):
	ranks.fill(0)
	balance=maxi(0,int(config.get_value("karriere","marken",0)))
	var data=config.get_value("karriere","raenge",[])
	if data is Array:
		for i in mini(data.size(),COUNT):
			if data[i] is int or data[i] is float:
				ranks[i]=clampi(int(data[i]),0,COSTS.size())
	for pair in [["bestwerte",best],["aufgaben",progress],["zeitraeume",periods]]:
		var values=config.get_value("karriere",pair[0],[])
		if not values is Array: continue
		for i in pair[1].size():
			pair[1][i]=maxi(0,values[i]) if i<values.size() and values[i] is int else 0
	refresh(now)
	prestige=config.get_value("karriere","prestige",false)==true
	reroll_rank=clampi(int(config.get_value("karriere","rerolls",0)),0,REROLL_COSTS.size())
	titan_clears=maxi(0,int(config.get_value("karriere","titan_abzeichen",0)))
	var selected=config.get_value("karriere","tarnung",0)
	camo=selected if selected is int and unlocked(selected) else 0

func write_to(config):
	config.set_value("karriere","version",SCHEMA)
	config.set_value("karriere","bestwerte",best.duplicate())
	config.set_value("karriere","aufgaben",progress.duplicate())
	config.set_value("karriere","zeitraeume",periods.duplicate())
	config.set_value("karriere","prestige",prestige)
	config.set_value("karriere","rerolls",reroll_rank)
	config.set_value("karriere","titan_abzeichen",titan_clears)
	config.set_value("karriere","tarnung",camo)
	config.set_value("karriere","marken",balance)
	config.set_value("karriere","raenge",ranks.duplicate())

func begin_run():
	reward=0
	extra=0
	news.clear()
	completed_tasks.clear()
	paid=false

func refresh(now=-1):
	# UTC days and Monday-based weeks. A backwards clock cannot reopen a task.
	var day=floori((Time.get_unix_time_from_system() if now<0 else now)/86400.)
	var keys=[day,floori((day+3)/7.)]
	for i in 2:
		if keys[i]<=periods[i]: continue
		periods[i]=keys[i]
		progress[i*2]=0
		progress[i*2+1]=0

func settle(cleared,kills,heads=0,bosses=0,now=-1):
	if paid: return
	paid=true
	refresh(now)
	var old=[unlocked(1),unlocked(2)]
	var values=[kills,heads,cleared,bosses]
	for i in TASKS.size():
		best[i]=maxi(best[i],values[i])
		var goal=TASKS[i][1]
		if progress[i]>=goal: continue
		progress[i]=mini(goal,progress[i]+values[i])
		if progress[i]==goal:
			extra+=TASKS[i][2]
			completed_tasks.append({"name":TASKS[i][0],"period":"Täglich" if i<2 else "Wöchentlich","reward":TASKS[i][2]})
	for i in 2:
		if not old[i] and unlocked(i+1): news.append(CAMOS[i+1])
	reward=2*cleared+floori(kills/10.)+extra
	balance+=reward

func unlocked(index):
	if infinite_marks and index>=0 and index<CAMOS.size(): return true
	match index:
		0: return true
		1: return best[0]>=50
		2: return best[3]>0
		3: return prestige
	return false

func rank_count():
	return ranks.reduce(func(total,n): return total+n,0)

func promote():
	if prestige or rank_count()<PRESTIGE_RANKS or not paid: return false
	ranks.fill(0)
	prestige=true
	camo=3
	return true

func cost(id):
	return COSTS[ranks[id]] if ranks[id]<COSTS.size() else 0

func buy(id):
	if id<0 or id>=COUNT: return false
	var price=cost(id)
	if price==0: return false
	if not infinite_marks:
		if price>balance: return false
		balance-=price
	ranks[id]+=1
	return true

func max_rerolls() -> int:
	return BASE_REROLLS+reroll_rank

func reroll_cost() -> int:
	return REROLL_COSTS[reroll_rank] if reroll_rank<REROLL_COSTS.size() else 0

func buy_reroll() -> bool:
	var price=reroll_cost()
	if price==0: return false
	if not infinite_marks:
		if price>balance: return false
		balance-=price
	reroll_rank+=1
	return true

func has_titan_badge() -> bool:
	return titan_clears>0

func damage_multiplier(group):
	return 1.+.04*ranks[group]

func tab_ids(tab):
	match tab:
		0: return [0,1,2,3,4,5,6]
		1: return [7,8,9,10,11,12,VOLT_PERK]
		2: return [13,14,15,16,17]
		3: return [START_MONEY,START_HP,RESERVE,DASH]
	return []

func perk(id):
	return ranks[VOLT_PERK] if id==6 else ranks[PERKS+id]

func power(id):
	return 1.+.1*ranks[ELEMENTS+id]

func description(id):
	if id==VOLT_PERK: return PERK_TEXT[6]
	if id<PERKS: return "Waffenschaden"
	if id<ELEMENTS: return PERK_TEXT[id-PERKS]
	if id>=FIELD: return FIELD_TEXT[id-FIELD]
	return EFFECT_TEXT[id-ELEMENTS]

func bonus(id,n):
	if id==VOLT_PERK: return ("%.1f s"%preload("res://rules.gd").shock_cooldown(n)).replace(".",",")
	if id<PERKS: return "+%d %%"%(4*n)
	if id>=FIELD: return ["+%d P"%(50*n),"+%d LP"%(5*n),"+%d %%"%(5*n),"−%d %%"%(4*n)][id-FIELD]
	if id>=ELEMENTS: return "+%d %%"%(10*n)
	match id-PERKS:
		0: return "−%d ms"%(10*n)
		1: return "+%d %%"%(6*n)
		2: return "−%d %%"%(3*n)
		3: return "+%d LP"%n
		4: return "+%d LP"%(8*n)
		_: return "+%.1f s"%(.5*n)
