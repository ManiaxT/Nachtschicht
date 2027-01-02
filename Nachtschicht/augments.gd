extends RefCounted

# levels stores repeatable basic ranks. Each other variant is a unique pick,
# indexed by family * 3 + tier - 1. Both share the five slots per family.
enum { COMMON, RARE, EPIC, LEGENDARY, MASTERWORK }
const NAMES=["Gewöhnlich","Selten","Episch","Legendär","Meisterwerk"]
const COLORS=["c1cdd8","59c1ff","d49aff","ffc65b","ff5c6c"]
const WEAPON_DAMAGE=[0,8,16,28,42]
const WEAPON_HEAD_BONUS=[0,0,0,0,15]
const RARITY_UPGRADE_PRICES=[1500,3500,7000,12000]
const KILL_HEAL_LIMIT=6
enum {
	OPEN, EXECUTE, RUPTURE,
	SIGHT, FOCUS, MARK,
	DRY, RELOAD_DASH, RELOAD_GUARD,
	AIM_WALK, KILL_SPEED, DASH_SHIELD,
	WAVE_SHIELD, TRIAGE, LAST_STAND,
	DASH_AMMO, DASH_LOAD, AUTO_LOAD,
	HEAD_AMMO, HEAD_PULSE, BOUNTY,
	KNIFE_HEAL, KNIFE_SLOW, KNIFE_BLAST,
	HIP, HOT, RAMP,
	HEAD_HEAL, DAZE, CRIT,
	WAVE_AMMO, KILL_AMMO, BACKUP,
	KILL_DASH, KILL_REGEN, FRENZY,
	RANGE_SLOW, RANGE_HEAD, RANGE_ECHO,
	CLOSE_PUSH, CLOSE_FINISH, CLOSE_STUN,
	GUARD, HURT_DASH, ARMOR,
	REST, DASH_HEAL, SURGE,
	KNIFE_PAY, WAVE_PAY, PAYDAY,
	LIMB, BREACH, CLEAVE,
	STAB, KNIFE_DASH, KNIFE_CULL,
	SPRINT_RELOAD, DASH_PULSE, DOUBLE_DASH,
	E_HEAD, RESONANCE, PULSE_DAMAGE,
	E_OPENER, E_STACK, E_ARC,
	E_HEAD_RING, E_KNIFE_RING, E_RING,
	PULSE_SLOW, E_KNIFE, PULSE_HEAL
}
const VARIANTS=[
	["Anbruch","+35 % Schaden gegen unverletzte Ziele"],
	["Vollstrecker","+50 % Schaden unter 35 % Ziel-LP"],
	["Schädelbruch","Kopf-Kills treffen bis zu 6 Gegner in 4 m für 90 Schaden"],
	["Tunnelblick","Beim Zielen 35 % weniger Streuung"],
	["Ruhepuls","Ohne Bewegung 60 % weniger Streuung"],
	["Zielmarke","Kopftreffer markieren 3 s. Weitere Treffer von dir verursachen +45 % Schaden"],
	["Letzte Patrone","30 % kürzere Ladezeit bei leerem Magazin"],
	["Durchladen","Nach dem Nachladen ist der Dash bereit"],
	["Panzergriff","Beim Nachladen 55 % weniger Schaden"],
	["Pirsch","Beim Zielen 35 % schneller gehen"],
	["Jagdfieber","Nach einem Kill 3 s lang +25 % Tempo"],
	["Phasenschritt","Nach dem Dash 0,6 s unverwundbar. Danach 1 s Sperre"],
	["Vorhut","Bei Rundenstart 4 s unverwundbar"],
	["Notverband","Nach einem Treffer unter 35 % Leben einmal pro Runde 35 LP zurück"],
	["Letzter Atem","Einmal pro Runde tödlichen Treffer mit 1 LP und 2 s Schutz überleben"],
	["Taschenmagazin","Dash gibt 3 Schuss Reserve"],
	["Schnellverschluss","Dash lädt 25 % des Magazins aus der Reserve"],
	["Bandzufuhr","Jeder dritte Kill füllt das Magazin gratis. Pausiert beim Nachladen"],
	["Kopflieferung","Kopf-Kill gibt 3 Schuss Reserve"],
	["Gedankenblitz","Kopf-Kill verkürzt die Schockwellenpause um 1,5 s"],
	["Kopfgeldserie","3 Kopf-Kills in Folge geben 200 Punkte und laden die Schockwelle auf"],
	["Aderlass","Messerkill heilt 4 LP"],
	["Sehnenschnitt","Messer bremst das Ziel für 3 s"],
	["Splitterklinge","Messerkill trifft bis zu 6 Gegner in 4 m für 160 Schaden"],
	["Sturmgriff","35 % weniger Streuung aus der Hüfte"],
	["Heißlauf","Nach einem Kill 2 s lang +25 % Feuerrate"],
	["Kettenfeuer","Jeder Kill erhöht die Feuerrate bis zum Nachladen um 8 % (max. 40 %)"],
	["Lebenszeichen","Kopf-Kill heilt 3 LP"],
	["Benommen","Kopftreffer bremsen das Ziel für 2 s"],
	["Todesblick","Kopftreffer gegen volle Ziel-LP verursachen doppelten Schaden"],
	["Versorgungslinie","Rundenstart gibt beiden Waffen 20 % Reserve"],
	["Plünderer","Jeder Kill gibt der aktiven Waffe 2 Schuss Reserve"],
	["Rückendeckung","Kills füllen 8 % der Reserve deiner zweiten Waffe auf"],
	["Anlauf","Kill verkürzt die Dash-Pause um 0,25 s"],
	["Blutfluss","Abschüsse starten die Regeneration sofort"],
	["Kampfrausch","Jeder fünfte Kill gibt 1 s Schutz. 5 s Sperre"],
	["Weitschuss","Treffer ab 10 m bremsen für 2 s"],
	["Fernsicht","Kopftreffer ab 10 m verursachen +60 % Schaden"],
	["Querschläger","Schüsse ab 10 m geben 45 % des Schadens an einen Gegner in 5 m weiter"],
	["Abstandhalter","Treffer unter 5 m stoßen Gegner weg"],
	["Gnadenstoß","Unter 5 m töten Treffer normale Gegner mit höchstens 25 % Leben"],
	["Türbrecher","Erster Treffer unter 5 m unterbricht normale Gegner für 1,5 s"],
	["Abwehrhaltung","Bei vollen LP 45 % weniger Schaden"],
	["Fluchtreflex","Erlittener Treffer macht den Dash bereit"],
	["Keramikplatte","Der erste Treffer jeder Runde wird komplett abgefangen"],
	["Atempause","Regeneration beginnt 1,5 s früher"],
	["Zweiter Wind","Dash heilt 8 LP"],
	["Lebensader","Regeneration unter 50 % Leben ist dreimal so schnell"],
	["Handarbeit","Messerkills geben 40 Punkte extra"],
	["Schichtgeld","Zu jeder neuen Runde 250 Punkte"],
	["Zahltag","Jeder zehnte Kill gibt 400 Punkte und füllt beide Reserven"],
	["Gelenkbruch","Arm- und Beintreffer verursachen +45 % Schaden"],
	["Panzerbrecher","+50 % Schaden gegen Bosse und Brecher"],
	["Spaltgeschoss","Körpertreffer geben 30 % des Schadens an bis zu 2 Gegner in 3 m weiter"],
	["Herzstich","Messer gegen volle Ziel-LP verursacht +80 % Schaden"],
	["Klingenwechsel","Messerkill macht den Dash bereit und gibt 6 Schuss Reserve"],
	["Sensenmann","Messer tötet normale Gegner unter 50 % Leben sofort"],
	["Lauftraining","Nachladestart im Sprint verkürzt die Dauer um 25 %"],
	["Dynamo","Dash verkürzt die Schockwellenpause um 1,5 s"],
	["Doppeltritt","Zwei Dashes direkt hintereinander, dann normale Abklingzeit"],
	["Kopfimpuls","Kopftreffer lösen einen Elementtreffer aus. 2 s Pause je Ziel"],
	["Resonanz","Schmiedeeffekte laden 35 % schneller"],
	["Überladung","Schockwelle verursacht zusätzlich 100 Schaden und wirkt mit deinem Element"],
	["Erstkontakt","Erster Treffer gegen volle LP löst dein Element aus"],
	["Kaskade","Jeder vierte Treffer am selben Gegner löst dein Element doppelt stark aus"],
	["Leitfähigkeit","Kopftreffer leiten dein Element an 2 Gegner in 4 m. 1 s Pause je Ziel"],
	["Sternfall","Kopf-Kills lösen einen Elementring in 5 m aus"],
	["Ritual","Messerkills lösen einen doppelt starken Elementring in 6 m aus"],
	["Nachbeben","Direkte Kills lösen einen Elementring in 6 m aus. Keine Kettenreaktion"],
	["Schwere Luft","Schockwelle bremst Gegner 2 s länger"],
	["Runenklinge","Messertreffer lösen dein Element doppelt stark aus"],
	["Lebensfunke","Schockwelle heilt 20 LP und macht den Dash bereit"]
]
const SUPPLY=[
	[["Felddepot","Volle Reserve und beide Magazine auffüllen"],["Pulskiste","Volle Reserve und Schockwelle bereit"],["Waffenkammer","Volle Munition, beide Fähigkeiten bereit und 3 s Schutz"]],
	[["Vorschuss","500 Punkte und beide Waffenreserven auffüllen"],["Gefahrenzulage","500 Punkte und +15 maximale LP"],["Jackpot","1.500 Punkte und volle Heilung"]],
	[["Knochenmark","Volle Heilung und sofort eine Schockwelle bereit"],["Blutkonserve","Volle Heilung und 6 s Schutz"],["Herztransplantat","Volle Heilung, +25 maximale LP und Dash bereit"]]
]
var counts=[]
var shield_wait=0.
var heal_window=0.
var healed=0.
var streak=0
var head_chain=0
var recent_kill=0.
var frenzy_wait=0.
var armor_ready=false
var triage_ready=false
var rescue_ready=false
var free_dash=true
var previous=[]

func tick(dt):
	shield_wait=maxf(0.,shield_wait-dt)
	heal_window=maxf(0.,heal_window-dt)
	recent_kill=maxf(0.,recent_kill-dt)
	frenzy_wait=maxf(0.,frenzy_wait-dt)
	if heal_window<=0.: healed=0.

func _init():
	counts.resize(VARIANTS.size())
	counts.fill(0)


static func roll(value,bonus=0):
	# A uniform integer from 0 to 99. Later waves shift the thresholds.
	var n=value+bonus
	if n>=97: return LEGENDARY
	if n>=85: return EPIC
	if n>=55: return RARE
	return COMMON

static func draft(wave,bonus=0):
	var tiers=[]
	for i in 3:
		tiers.append(roll(randi_range(0,99),mini(6,floori(wave/5.))+bonus))
	if (wave==1 or wave%5==0) and tiers.max()==COMMON: tiers[randi_range(0,2)]=RARE
	return tiers

static func wall_quality(run_seed,id):
	# All players see the same offer for the entire run, including after a swap.
	var rng=RandomNumberGenerator.new()
	rng.seed=hash(Vector2i(run_seed,id))
	return roll(rng.randi_range(0,99))

func rank(cards,id):
	var i=id*3
	return cards[id]+counts[i]+counts[i+1]+counts[i+2]

func element_rank(cards):
	var total=0
	for id in range(20,24): total+=rank(cards,id)
	return total

func valid_for(cards):
	if counts.size()!=VARIANTS.size() or cards.size()!=24: return false
	for value in counts:
		if not value is int or value not in [0,1]: return false
	for id in 24:
		if not cards[id] is int or cards[id]<0 or rank(cards,id)>5: return false
	return true

func grant(g,id,tier):
	if id<0 or id>26 or tier<COMMON or tier>LEGENDARY: return false
	if id>=24:
		supply(g,id,tier)
		return true
	if rank(g.levels,id)>=5: return false
	if tier==COMMON:
		g.levels[id]+=1
		if id==4:
			g.max_hp+=15
			g.hp=g.max_hp
	else:
		var index=id*3+tier-1
		if counts[index]: return false
		counts[index]=1
	return true

func supply(g,id,tier):
	match id:
		24:
			for w in g.weapons:
				w.reserve=g.capacity(w)
				if tier in [RARE,LEGENDARY]:
					g.fill_gun(w)
					w.needs_cycle=false
			if tier>=EPIC: g.pulse_cooldown=0.
			if tier==LEGENDARY:
				g.dash_cooldown=0.
				g.safe=maxf(g.safe,3.)
		25:
			g.money+=[500,500,500,1500][tier]
			if tier==RARE:
				for w in g.weapons: w.reserve=g.capacity(w)
			if tier==EPIC: g.max_hp+=15
			if tier==LEGENDARY: g.hp=g.max_hp
		26:
			g.max_hp+=[5,0,0,25][tier]
			if tier==RARE: g.pulse_cooldown=0.
			g.hp=g.max_hp
			if tier==EPIC: g.safe=maxf(g.safe,6.)
			if tier==LEGENDARY: g.dash_cooldown=0.

func on_wave(g):
	armor_ready=bool(counts[ARMOR])
	rescue_ready=bool(counts[LAST_STAND])
	triage_ready=bool(counts[TRIAGE])
	if counts[WAVE_PAY]: g.money+=250
	if counts[WAVE_SHIELD]: g.safe=maxf(g.safe,4.)
	if counts[WAVE_AMMO]:
		for w in g.weapons:
			w.reserve=mini(g.capacity(w),w.reserve+ceili(.2*g.capacity(w)))

func on_dash(g):
	var w=g.gun()
	w.reserve=mini(g.capacity(w),w.reserve+3*counts[DASH_AMMO])
	if counts[DASH_LOAD] and g.reload_time<=0 and not w.needs_cycle:
		var transfer=mini(w.reserve,mini(g.mag(w)-w.ammo,ceili(g.mag(w)*.25)))
		w.reserve-=transfer
		w.ammo+=transfer
		if w.akimbo:
			var right=mini(transfer,g.side_mag(w)-w.ammo_r)
			w.ammo_r+=right
			w.ammo_l+=transfer-right
	if counts[DOUBLE_DASH]:
		if free_dash: g.dash_cooldown=g.DASH_DURATION
		free_dash=not free_dash
	if counts[DASH_PULSE]: g.pulse_cooldown=maxf(0.,g.pulse_cooldown-1.5)
	g.hp=minf(g.max_hp,g.hp+8*counts[DASH_HEAL])
	if counts[DASH_SHIELD] and shield_wait<=0.:
		g.safe=maxf(g.safe,.6)
		shield_wait=1.6

func on_kill(g,head,melee):
	var w=g.gun()
	recent_kill=3.
	if counts[RAMP]: streak=mini(5,streak+1)
	if counts[BOUNTY]: head_chain=head_chain+1 if head else 0
	if head and counts[HEAD_PULSE]: g.pulse_cooldown=maxf(0.,g.pulse_cooldown-1.5)
	if counts[BOUNTY] and head_chain>=3:
		head_chain=0
		g.money+=200
		g.pulse_cooldown=0.
	if melee and counts[KNIFE_PAY]: g.money+=40
	if melee and counts[KNIFE_DASH]: g.dash_cooldown=0.
	if counts[PAYDAY] and g.kills%10==0:
		g.money+=400
		for other in g.weapons: other.reserve=g.capacity(other)
	if counts[BACKUP] and g.weapons.size()>1:
		var spare=g.weapons[(g.slot+1)%g.weapons.size()]
		spare.reserve=mini(g.capacity(spare),spare.reserve+ceili(.08*g.capacity(spare)))
	if counts[AUTO_LOAD] and g.kills%3==0 and g.reload_time<=0.:
		g.fill_gun(w)
		w.needs_cycle=false
	var ammo=2*counts[KILL_AMMO]+(3*counts[HEAD_AMMO] if head else 0)+(6*counts[KNIFE_DASH] if melee else 0)
	w.reserve=mini(g.capacity(w),w.reserve+ammo)
	g.dash_cooldown=maxf(0.,g.dash_cooldown-.25*counts[KILL_DASH])
	if g.hp<=0: return
	if counts[FRENZY] and g.kills%5==0 and frenzy_wait<=0.:
		g.safe=maxf(g.safe,1.)
		frenzy_wait=5.
	if counts[KILL_REGEN]: g.hurt_time=0.
	# All healing from a kill shares the same budget.
	var amount=g.levels[11]+(3*counts[HEAD_HEAL] if head else 0)+(4*counts[KNIFE_HEAL] if melee else 0)
	if amount<=0 or g.hp>=g.max_hp: return
	if heal_window<=0.: heal_window=1.
	var gain=minf(g.max_hp-g.hp,minf(amount,KILL_HEAL_LIMIT-healed))
	g.hp+=gain
	healed+=gain

func on_damage(g,amount):
	if armor_ready:
		armor_ready=false
		g.safe=.34
		g.hint("Keramikplatte  /  Treffer abgefangen")
		return
	if counts[GUARD] and g.hp>=g.max_hp: amount*=.55
	if counts[RELOAD_GUARD] and g.reload_time>0.: amount*=.45
	if counts[HURT_DASH]: g.dash_cooldown=0.
	g.hp-=amount
	g.safe=.34
	g.hurt_time=2.5 if counts[REST] else 4.
	g.hurt_flash=.8
	g.audio.play_sfx("pain")
	if g.hp<=0 and rescue_ready:
		rescue_ready=false
		g.hp=1.
		g.safe=2.
		g.hint("Letzter Atem  /  2 Sekunden Schutz")
	elif triage_ready and g.hp>0 and g.hp<g.max_hp*.35:
		triage_ready=false
		g.hp=minf(g.max_hp,g.hp+35.)
		g.hint("Notverband  /  +35 LP")

func cooldown(base,weapon,affinity,cards):
	var match_bonus=.15 if weapon.infusion==affinity and element_rank(cards)>0 else 0.
	return base/(1.+match_bonus+.35*counts[RESONANCE])

func reload_factor(g,empty):
	return (.70 if empty and counts[DRY] else 1.)*(.75 if g.sprinting and counts[SPRINT_RELOAD] else 1.)

func fire_rate():
	return 1.+(.25 if recent_kill>1. and counts[HOT] else 0.)+.08*streak*counts[RAMP]

func spread_factor(g):
	var factor=1.
	if counts[SIGHT] and g.zoom: factor*=.65
	if counts[HIP] and not g.zoom: factor*=.65
	if counts[FOCUS] and g.body.velocity.length_squared()<.04: factor*=.4
	return factor

# Hit effects run once on the host. Target-local counters survive weapon swaps
# without mixing the marks or hit sequences of different players.
func hit(g,z,amount,zone,distance,dir,knife,owner,affinity):
	var fresh=z.hp>=z.max
	var head=zone==0
	if fresh and counts[OPEN]: amount*=1.35
	if counts[EXECUTE] and z.hp<.35*z.max: amount*=1.5
	if counts[LIMB] and zone in [2,3,4,5]: amount*=1.45
	if counts[BREACH] and (z.boss or z.kind=="Brecher"): amount*=1.5
	if head:
		if fresh and counts[CRIT]: amount*=2.
		if counts[DAZE]: z.slow=maxf(z.slow,2.)
	if distance>=10.:
		if counts[RANGE_SLOW]: z.slow=maxf(z.slow,2.)
		if head and counts[RANGE_HEAD]: amount*=1.6
	if distance<5.:
		if counts[CLOSE_PUSH]: z.push=(z.push+Vector3(dir.x,0,dir.z)*4.).limit_length(18.)
		if not z.boss and counts[CLOSE_FINISH] and z.hp<=.25*z.max: amount=maxf(amount,z.hp)
		if not z.boss and counts[CLOSE_STUN] and not z.get("door_stun",false):
			z.door_stun=true
			g.Actor.interrupt_attack(z)
			z.rush=0.
			z.delay=maxf(z.delay,1.5)
	if knife:
		if counts[KNIFE_SLOW]: z.slow=maxf(z.slow,3.)
		if counts[STAB] and fresh: amount*=1.8
		if counts[KNIFE_CULL] and not z.boss and z.hp<.5*z.max: amount=maxf(amount,z.hp)
	if counts[MARK] or counts[E_STACK] or (head and (counts[E_HEAD] or counts[E_ARC])):
		if not z.has("marks"): z.marks={}
		if not z.marks.has(owner): z.marks[owner]={"until":0.,"hits":0,"head":0.,"arc":0.}
		var status=z.marks[owner]
		if status.until>g.time: amount*=1.45
		if head and counts[MARK]: status.until=g.time+3.
		if head and counts[E_HEAD] and status.head<=g.time:
			status.head=g.time+2.
			imbue(g,z,owner,affinity,dir,1.,true)
		if head and counts[E_ARC] and status.arc<=g.time:
			status.arc=g.time+1.
			ring(g,z,owner,affinity,4.,1.,2)
		if counts[E_STACK]:
			status.hits+=1
			if status.hits==4:
				status.hits=0
				imbue(g,z,owner,affinity,dir,2.,true)
	if counts[E_OPENER] and fresh: imbue(g,z,owner,affinity,dir,1.,true)
	if counts[E_KNIFE] and knife: imbue(g,z,owner,affinity,dir,2.,true)
	if not knife and counts[RANGE_ECHO] and distance>=10.: splash(g,z,owner,5.,1,amount*.45)
	if not knife and counts[CLEAVE] and zone==1: splash(g,z,owner,3.,2,amount*.30)
	return amount

func splash(g,z,owner,radius,limit,amount):
	for target in g.Flux.blast_targets(g,z,radius,limit+1):
		if target!=z: g.secondary_damage(target,amount,owner,z.last_gun)

func imbue(g,target,owner,affinity,dir,power,direct=false):
	var wid=target.get("last_gun",-1) if direct else -1
	match affinity:
		0: g.Flux.freeze(target,1,1.25*power)
		1: g.Flux.ignite_card(target,2.,35.*power,wid,owner)
		2: g.secondary_damage(target,60.*power,owner,wid,direct)
		3:
			target.push=(target.push+Vector3(dir.x,0,dir.z)*10.*power).limit_length(22.)
			target.slow=maxf(target.slow,.8*power)
		4: g.secondary_damage(target,(100. if target.boss else 45.)*power,owner,wid,direct)
	g.puff(g.Flux.chest(target),"!"+g.R.TINT[affinity],3)

func ring(g,z,owner,affinity,radius,power,limit=6):
	for target in g.Flux.blast_targets(g,z,radius,limit+1):
		if target!=z:
			imbue(g,target,owner,affinity,z.node.position.direction_to(target.node.position),power)

func on_eliminate(g,z,owner,affinity):
	if not z.get("direct_hit",false): return
	var head=z.get("last_head",false)
	var knife=z.get("last_melee",false)
	var amount=(90 if head and counts[RUPTURE] else 0)+(160 if knife and counts[KNIFE_BLAST] else 0)
	if amount:
		g.puff(g.Flux.chest(z),"!ffb454",14)
		splash(g,z,owner,4.,6,amount)
	if head and counts[E_HEAD_RING]: ring(g,z,owner,affinity,5.,1.)
	if knife and counts[E_KNIFE_RING]: ring(g,z,owner,affinity,6.,2.)
	if counts[E_RING]: ring(g,z,owner,affinity,6.,1.)
