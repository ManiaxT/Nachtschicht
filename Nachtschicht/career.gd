extends RefCounted

# Stable indices in the saved profile: 7 classes, 6 machine perks, 5 infusions.
const WEAPONS=0
const PERKS=7
const ELEMENTS=13
const COUNT=18
const COSTS=[6,14,28,45,75]
const CATEGORIES=["Waffenklassen","Perks","Elemente"]
const LIMITS=[WEAPONS,PERKS,ELEMENTS,COUNT]
const PERK_TEXT=["Schneller ziehen","Nachladetempo","Kürzere Abklingzeit","Heilung pro Sekunde","Maximales Leben","Schutz nach Rettung"]
const EFFECT_TEXT=["Frostdauer","Brandschaden","Kettenschaden","Rückstoßkraft","Folgetreffer bei Durchschlag"]
var balance=0
var ranks=[]
var paid=true
var reward=0

func _init():
	ranks.resize(COUNT)
	ranks.fill(0)

func restore(config):
	balance=maxi(0,int(config.get_value("karriere","marken",0)))
	var data=config.get_value("karriere","raenge",[])
	if data is Array:
		for i in mini(data.size(),COUNT):
			if data[i] is int or data[i] is float:
				ranks[i]=clampi(int(data[i]),0,COSTS.size())

func write_to(config):
	config.set_value("karriere","marken",balance)
	config.set_value("karriere","raenge",ranks.duplicate())

func begin_run():
	reward=0
	paid=false

func settle(cleared,kills):
	if paid: return
	paid=true
	reward=2*cleared+floori(kills/10.)
	balance+=reward

func cost(id):
	return COSTS[ranks[id]] if ranks[id]<COSTS.size() else 0

func buy(id):
	if id<0 or id>=COUNT: return false
	var price=cost(id)
	if price==0 or price>balance: return false
	balance-=price
	ranks[id]+=1
	return true

func damage_multiplier(group):
	return 1.+.04*ranks[group]

func perk(id):
	return ranks[PERKS+id]

func power(id):
	return 1.+.1*ranks[ELEMENTS+id]

func description(id):
	if id<PERKS: return "Waffenschaden"
	if id<ELEMENTS: return PERK_TEXT[id-PERKS]
	return EFFECT_TEXT[id-ELEMENTS]

func bonus(id,n):
	if id<PERKS: return "+%d %%"%(4*n)
	if id>=ELEMENTS: return "+%d %%"%(10*n)
	match id-PERKS:
		0: return "−%d ms"%(10*n)
		1: return "+%d %%"%(6*n)
		2: return "−%d %%"%(3*n)
		3: return "+%d LP"%(2*n)
		4: return "+%d LP"%(8*n)
		_: return "+%.1f s"%(.5*n)
