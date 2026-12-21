extends RefCounted

# A card always raises its original rank once. The rolled quality grants one
# independent effect. Keep these separate so mixed qualities stack predictably.
enum { COMMON, RARE, EPIC, LEGENDARY }
const NAMES=["Gewöhnlich","Selten","Episch","Legendär"]
const COLORS=["c1cdd8","59c1ff","d49aff","ffc65b"]
const WEAPON_DAMAGE=[0,10,20,35]
enum { HEAD_AMMO, EXECUTE, RUPTURE, WAVE_AMMO, DASH_AMMO, KILL_AMMO,
	HEAD_HEAL, PULSE_HEAL, WAVE_SHIELD, KILL_DASH, DASH_HEAL, DASH_SHIELD,
	KNIFE_HEAL, KNIFE_SLOW, KNIFE_BLAST, PULSE_SLOW, RESONANCE, PULSE_DAMAGE }
const EFFECTS=[
	"Kopf-Kill gibt 2 Schuss Reserve","+25 % Schaden unter 35 % Ziel-LP","Kopf-Kill verursacht 50 Schaden in 4 m",
	"Rundenstart gibt 10 % Reserve","Dash gibt 3 Schuss Reserve","Jeder Kill gibt 1 Schuss Reserve",
	"Kopf-Kill heilt 2 LP","Schockwelle heilt 8 LP (max. 20)","3 s Schutz zum Rundenstart",
	"Kill verkürzt Dash-Pause um 0,15 s","Dash heilt 3 LP (max. 8)","Dash schützt 0,6 s, dann 1 s Sperre",
	"Messerkill heilt 4 LP","Messer bremst das Ziel für 2 s","Messerkill verursacht 95 Schaden in 4 m",
	"Schockwelle bremst 1 s länger","Schmiedeeffekt lädt 20 % schneller","Schockwelle verursacht 80 Schaden"]
const SUPPLY=["","Dazu 250 Punkte","Dazu 15 LP und volle Heilung","Dazu 1.000 Punkte und volle Heilung"]
var counts=[]
var shield_wait=0.
const KILL_HEAL_LIMIT=6
var heal_window=0.
var healed=0.

func tick(dt):
	shield_wait=maxf(0.,shield_wait-dt)
	heal_window=maxf(0.,heal_window-dt)
	if heal_window<=0.: healed=0.

func _init():
	counts.resize(EFFECTS.size())
	counts.fill(0)

static func roll(value,bonus=0):
	# A uniform integer from 0 to 99. Later waves shift the thresholds.
	var n=value+bonus
	if n>=97: return LEGENDARY
	if n>=85: return EPIC
	if n>=55: return RARE
	return COMMON

static func draft(wave):
	var tiers=[]
	for i in 3:
		tiers.append(roll(randi_range(0,99),mini(6,floori(wave/5.))))
	if (wave==1 or wave%5==0) and tiers.max()==COMMON: tiers[randi_range(0,2)]=RARE
	return tiers

static func wall_quality(run_seed,id):
	# All players see the same offer for the entire run, including after a swap.
	var rng=RandomNumberGenerator.new()
	rng.seed=hash(Vector2i(run_seed,id))
	return roll(rng.randi_range(0,99))

static func group(id):
	if id>=20: return 5
	if id in [7,18]: return 4
	if id in [3,19]: return 3
	if id in [4,11,14,15]: return 2
	if id in [2,5,6,10,16]: return 1
	return 0

static func description(id,tier):
	if id>=24: return SUPPLY[tier]
	if tier==COMMON: return ""
	return EFFECTS[group(id)*3+tier-1]

func valid_for(cards):
	if counts.size()!=EFFECTS.size(): return false
	var available=[0,0,0,0,0,0]
	for id in 24: available[group(id)]+=cards[id]
	for i in counts.size():
		var category=floori(i/3.)
		if not counts[i] is int or counts[i]<0 or counts[i]>available[category]: return false
		available[category]-=counts[i]
	return true

func grant(g,id,tier):
	if tier==COMMON: return
	if id<24:
		counts[group(id)*3+tier-1]+=1
		return
	match tier:
		RARE: g.money+=250
		EPIC: g.max_hp+=15; g.hp=g.max_hp
		LEGENDARY: g.money+=1000; g.hp=g.max_hp

func on_wave(g):
	if counts[WAVE_SHIELD]: g.safe=maxf(g.safe,3.*counts[WAVE_SHIELD])
	if counts[WAVE_AMMO]:
		for w in g.weapons:
			w.reserve=mini(g.capacity(w),w.reserve+ceili(.1*g.capacity(w)*counts[WAVE_AMMO]))

func on_dash(g):
	var w=g.gun()
	w.reserve=mini(g.capacity(w),w.reserve+3*counts[DASH_AMMO])
	g.hp=minf(g.max_hp,g.hp+mini(8,3*counts[DASH_HEAL]))
	# Kill refunds can make Dash ready before its shield has worn off.
	if counts[DASH_SHIELD] and shield_wait<=0.:
		var duration=.6*counts[DASH_SHIELD]
		g.safe=maxf(g.safe,duration)
		shield_wait=duration+1.

func on_kill(g,head,melee):
	var w=g.gun()
	w.reserve=mini(g.capacity(w),w.reserve+counts[KILL_AMMO]+(2*counts[HEAD_AMMO] if head else 0))
	g.dash_cooldown=maxf(0.,g.dash_cooldown-.15*counts[KILL_DASH])
	# Adrenaline, headshots and melee share a budget, including multi-kills.
	if g.hp<=0 or g.hp>=g.max_hp: return
	var amount=g.levels[11]+(2*counts[HEAD_HEAL] if head else 0)+(4*counts[KNIFE_HEAL] if melee else 0)
	if amount<=0: return
	if heal_window<=0.: heal_window=1.
	var gain=minf(g.max_hp-g.hp,minf(amount,KILL_HEAL_LIMIT-healed))
	g.hp+=gain
	healed+=gain

func cooldown(base,weapon,affinity,cards):
	var match_bonus=.15 if weapon.infusion==affinity and element_rank(cards)>0 else 0.
	return base/(1.+match_bonus+.2*counts[RESONANCE])

static func element_rank(cards):
	return cards[20]+cards[21]+cards[22]+cards[23]
