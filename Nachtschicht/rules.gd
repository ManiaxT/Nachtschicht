extends RefCounted

const ReloadPlan=preload("res://reload_plan.gd")
const Arsenal = preload("res://arsenal.gd")
const Augments=preload("res://augments.gd")
# Every fifth wave adds one permanent rank. Rebuild the totals from the seed
# and wave so a reconnect or restart of the same wave cannot award it twice.
enum { TOUGH, FAST, BRUTAL, FRENZY }
const THREATS=[
	["Panzerhaut","Leben",25],
	["Jagdtrieb","Lauftempo",9],
	["Blutrausch","Schaden",15],
	["Raserei","Schlagtempo",10]]
const SPEED_RANKS=4
const MELEE_INTERVAL=.90
const WINDUP=.26
const WAVE_COUNT=[.8,1.,1.2]
const INCOMING_DAMAGE=[.85,1.,1.15]
# Fewer enemies on easy should not delay the first wall buy or forge.
const KILL_POINTS=[125,100,100]
const BOSS_BONUS=400
const LINEAR_AFTER=25

static func threat(n,run_seed):
	if n<5: return -1
	var index=floori(n/5.)-1
	# Preserve a dodge window in endless games. Once both speed bonuses
	# reach their limit, alternate additional health and damage indefinitely.
	if index>=SPEED_RANKS*THREATS.size():
		return TOUGH if (index+run_seed)%2==0 else BRUTAL
	var direction=1 if run_seed%8<4 else -1
	return posmod(run_seed+direction*index,THREATS.size())

static func buff_ranks(n,run_seed):
	var total=floori(n/5.)
	var cycles=mini(SPEED_RANKS,floori(total/4.))
	var ranks=[cycles,cycles,cycles,cycles]
	var rest=total-4*cycles
	if cycles==SPEED_RANKS:
		ranks[TOUGH]+=floori(rest/2.)
		ranks[BRUTAL]+=floori(rest/2.)
		rest%=2
	for i in rest: ranks[threat(n-5*i,run_seed)]+=1
	return ranks

static func buff_factor(ranks,id):
	return 1.+.01*THREATS[id][2]*ranks[id]

static func buff_label(id,rank=1):
	return "+%d %% %s"%[THREATS[id][2]*rank,THREATS[id][1]]
const ELEMENTS = ["Frost","Feuer","Blitz","Druck","Metall"]
const FORGE_MAX = 20
const NORMAL_FORGE_MAX = 10
const REINFUSE_PRICE = 2500
const OVERCLOCK_REINFUSE_PRICE = 5000
const PERK_UPGRADE_PRICES = [0, 5000, 10000]
const ARMOR_MAX = [0, 100, 200, 300]
const ARMOR_ABSORB = [0.0, 0.35, 0.45, 0.55]
const ARMOR_PRICES = [0, 1500, 3000, 5000]
const ARMOR_REFILL_PRICE = 1000
const ARMOR_PLATE_AMOUNT = 100.0
const TINT = ["61e6ff","ff642b","eb5cff","52ffc2","ffc456"]
const ELEMENT_EFFECT = ["Frostnova","Flächenbrand","Kettenblitz","Druckwelle","Durchschlag"]
# Original Cold-War-style Pack-a-Punch names (wordplay, folklore & leetspeak) + dual-wield pairs.
const PAP_NAMES = [
	"Clockout","Spite","Vendetta","Fang","Shock",
	"Mephisto 5","KRISS-Kross","P-Ninetmare","Seventh Seal","Stampede 19","Steyrway to Hell",
	"Deathreaper","Original Sin-12","Riot Act","Double Indemnity","K-S-Gorgon",
	"Pale Rider","Koschei's Curse","Scarmageddon","Lorelei","Golem's Wrath","M-C-Xecutioner",
	"Splitting Headache","Kar-nage 98k","Interventionist","E-B-Reaper",
	"S4W-DU5T","Baba Yaga","Tatzelwurm",
	"Faraday's Folly","Acupuncturist","Brimstone 40"]
const PAP_DUAL_NAMES = [
	"Clockout & Overtime","Spite & Malice","Vendetta & Omertà",
	"Fang & Coil","Shock & Awe"]
const MARK = ["","I","II","III","IV","V","VI","VII","VIII","IX","X",
	"XI","XII","XIII","XIV","XV","XVI","XVII","XVIII","XIX","XX"]
const PERKS = ["Schnellzug","Ladehilfe","Taktgeber","Regeneration","Vitalität","Selbstrettung","Funkenschlag"]
const PRICES = [1500,1500,2000,2000,3000,3000,2500]
const NAMES = [
	"Glock 17","Colt M1911","Beretta M9","Colt Python","Desert Eagle",
	"HK MP5","KRISS Vector","FN P90","HK MP7","PP-19 Bizon","Steyr AUG",
	"Remington 870","Origin-12","AA-12","Browning 725","Kel-Tec KSG",
	"M4A1","AK-47","FN SCAR-H","HK433","IWI Tavor","SIG MCX",
	"AI AX50","Kar98k","CheyTac M200","Mk 14 EBR",
	"M249 SAW","PKM","HK MG36",
	"XM-99 Railgun","XM-30 Flechette","M32 Flak-40"]
const CLASS_NAMES = ["Pistole","SMG","Schrotflinte","Sturmgewehr","Präzision","MG","Spezial"]
const RPM = [
	390,365,345,320,290,
	960,1050,900,840,810,780,
	132,156,188,120,105,
	720,695,660,640,605,580,
	114,108,102,96,
	750,705,645,210,840,75]
# Model-space distance from the receiver origin to the muzzle, in metres.
const REACH=[
	.194,.211,.216,.271,.259,
	.427,.406,.345,.361,.438,.388,
	.725,.66,.64,.785,.618,
	.613,.649,.685,.602,.495,.586,
	.925,.814,.894,.718,
	.796,.846,.657,.620,.632,.644]
# Per projectile, in NAMES order. Shotgun and flak pellets hit independently.
const DAMAGE = [
	38.,43.,45.,55.,60.,
	28.,26.,33.,32.,34.,36.,
	25.,22.,20.,27.,30.,
	49.,52.,55.,54.,58.,60.,
	192.,195.,210.,220.,
	46.,50.,48.,150.,47.,77.]
# Magazine, scatter, pellets by class. Timings are per model in ReloadPlan.
const STATS = [
	[12,0.010,1],
	[32,0.022,1],
	[7,0.078,9],
	[27,0.014,1],
	[8,0.004,1],
	[78,0.025,1],
	[10,0.012,1]]
const COLORS = ["597789","21776d","af502d","526653","495474","786142","912f4a"]
const CARDS = [
	["Hartkern","+10 % Grundschaden"],["Ruhige Hand","10 % weniger Streuung"],
	["Flinke Finger","10 % schneller nachladen"],["Schrittmacher","+5 % Lauftempo"],
	["Erste Hilfe","+15 maximales Leben und Heilung"],["Nachschub","+15 % Magazingröße"],
	["Kopfgeld","+20 Punkte je Kopfschuss-Kill"],["Klingenstahl","+40 % Messerschaden"],
	["Dauerfeuer","+8 % Feuerrate"],["Präzision","+20 % Kopfschaden"],
	["Vorrat","+25 % Munitionsreserve"],["Adrenalin","1 LP je Abschuss"],
	["Fernwirkung","+16 % Schaden ab 10 Metern"],["Nahbereich","+12 % Schaden bis 5 Meter"],
	["Schutzweste","8 % weniger erlittener Schaden"],["Wundheilung","25 % schnellere Regeneration"],
	["Hafenlohn","+10 Punkte je Abschuss"],["Durchbruch","+1 durchschlagenes Ziel"],
	["Bajonett","+40 cm Messerreichweite"],["Ausweichschritt","+10 % Sprinttempo"]]
const ECARDS = [
	[["Kälteschock","Bremst getroffene Gegner"],["Spröde","Mehr Schaden gegen Gebremste"],["Eisbruch","Kältering bei Abschuss"],["Raureif","Messertreffer bremsen länger"]],
	[["Glut","Treffer setzen Gegner in Brand"],["Zunder","Mehr Schaden gegen Brennende"],["Feuerball","Brandring bei Abschuss"],["Schweißbrenner","Messer entzündet Gegner"]],
	[["Lichtbogen","Strom springt zum Nachbarn"],["Überspannung","Zusätzlicher Blitz bei Kopftreffer"],["Gewitter","Blitzschlag bei Abschuss"],["Funken","Stromstoß beim Messern"]],
	[["Druckstoß","Treffer stoßen Gegner zurück"],["Rückschlag","Kopftreffer stoßen stärker"],["Schockwelle","Rückstoßring bei Abschuss"],["Rammbock","Messer stößt Gegner zurück"]],
	[["Panzerkern","Schüsse treffen ein Ziel mehr"],["Splitter","Kopftreffer verletzen Nachbarn"],["Schrapnell","Splitterring bei Abschuss"],["Schneide","Mehr Schaden gegen Bosse"]]]
const FALLBACK = [["Patronengurt","Volle Reserve für beide Waffen"],["Schichtzulage","+500 Punkte"],["Medikament","Volle Heilung und +5 Leben"]]

static func gun(id, loadout = {},quality=Augments.COMMON):
	var group = 0
	for k in [5,11,16,22,26,29]:
		if id >= k: group += 1
	var s = STATS[group]
	var variant = id - [0,5,11,16,22,26,29][group]
	var g = {"id":id,"name":NAMES[id],"group":group,"dmg":DAMAGE[id],"delay":60.0/RPM[id],"reload":ReloadPlan.PROFILES[Arsenal.spec(id).style][0],"spread":s[1],"pellets":s[2],"length":REACH[id],"mag":s[0]+(variant%3),"level":0,"pierce":int(group==4)+int(group==6),"infusion":-1,"infusion2":-1,"oc_level":0}
	if id == 30:
		g.mag=25
	if id == 31:
		g.mag=4; g.pellets=6; g.spread=0.06
	g.atts = Arsenal.normalized_loadout(id, loadout)
	g.quality=quality
	g.camo=0
	g.mods = Arsenal.aggregate(id, g.atts)
	g.akimbo = group==0 and g.atts.stock==4
	g.style = Arsenal.spec(id).style
	g.mag_set=0
	g.needs_cycle=false
	g.ammo_r=0
	g.ammo_l=0
	g.cycle_r=false
	g.cycle_l=false
	g.reload+=ReloadPlan.rack_allowance(g)
	return g

static func forge_price(level):
	if level>=FORGE_MAX: return 0
	return 2500+800*level+25*level*level

static func overclock_price(level):
	if level<NORMAL_FORGE_MAX or level>=FORGE_MAX: return 0
	return 14000+2500*(level-NORMAL_FORGE_MAX)

static func forge_name(id,_infusion,level,akimbo=false):
	var title=PAP_DUAL_NAMES[id] if (akimbo and id>=0 and id<PAP_DUAL_NAMES.size()) else PAP_NAMES[id]
	return title+" "+MARK[level]

static func forge(g,infusion,max_level=FORGE_MAX):
	if infusion<0 or infusion>=ELEMENTS.size(): return false
	var dual=bool(g.get("akimbo",false))
	if g.level>=max_level:
		if infusion==g.infusion: return false
		g.infusion=infusion
		if int(g.get("infusion2",-1))==infusion:
			g.infusion2=(infusion+1)%ELEMENTS.size()
		g.name=forge_name(g.id,infusion,g.level,dual)
		return true
	g.level+=1
	g.infusion=infusion
	g.name=forge_name(g.id,infusion,g.level,dual)
	return true

static func overclock(g,second_infusion):
	if g.level<NORMAL_FORGE_MAX: return false
	if second_infusion<0 or second_infusion>=ELEMENTS.size() or second_infusion==g.infusion: return false
	var dual=bool(g.get("akimbo",false))
	if g.level>=FORGE_MAX:
		if int(g.get("infusion2",-1))==second_infusion: return false
		g.infusion2=second_infusion
		g.name=forge_name(g.id,g.infusion,g.level,dual)
		return true
	g.level+=1
	g.oc_level=int(g.get("oc_level",0))+1
	g.infusion2=second_infusion
	g.name=forge_name(g.id,g.infusion,g.level,dual)
	return true

static func shock_cooldown(rank):
	return maxf(2.,4.-.3*rank)

static func magazine_size(g,bonus):
	var base=g.mag*g.mods.mag_mul
	var oc=mini(g.level,int(g.get("oc_level",0)))
	var base_lvl=g.level-oc
	return maxi(1,roundi(base*(1.+.15*bonus)+maxf(1.,base*.10)*base_lvl+maxf(1.,base*.15)*oc))

static func reserve_size(g,bonus,belt=0):
	var base=g.mag*g.mods.mag_mul*g.mods.reserve_mul*(6 if g.group!=5 else 3)
	var oc=mini(g.level,int(g.get("oc_level",0)))
	var base_lvl=g.level-oc
	return maxi(1,roundi(base*(1.+.25*bonus+.10*base_lvl+.15*oc+.05*belt)))

static func damage(g,bonus):
	var oc=mini(g.level,int(g.get("oc_level",0)))
	var base_lvl=g.level-oc
	return g.dmg*g.mods.dmg_mul*(1.+.20*base_lvl+.35*oc+.10*bonus)*(1.+.01*Augments.WEAPON_DAMAGE[g.quality])

static func shot_delay(g,bonus):
	var oc=mini(g.level,int(g.get("oc_level",0)))
	var base_lvl=g.level-oc
	return g.delay/(g.mods.rpm_mul*(1.+.04*base_lvl+.06*oc+.08*bonus))

static func pierce_count(g,charged=true):
	var has_metal=g.infusion==4 or int(g.get("infusion2",-1))==4
	return 1+g.pierce+g.mods.pierce_add+(1+floori(g.level/10.) if charged and has_metal else 0)

static func kill_points(difficulty,boss_kill,lohn_rank):
	return KILL_POINTS[difficulty]+10*lohn_rank+(BOSS_BONUS if boss_kill else 0)

static func health_scale(n,run_seed):
	# At the transition keep the value and slope of the original quadratic.
	# Panzerhaut still stacks independently in endless play.
	var ramp=clampf(n-8.,0.,LINEAR_AFTER-8.)
	var tail=maxf(0.,n-LINEAR_AFTER)
	var base=1.+.11*(n-1)+.0065*ramp*(ramp+2.*tail)
	return base*buff_factor(buff_ranks(n,run_seed),TOUGH)

static func wave(n, difficulty,run_seed=0):
	var boss = ("Taucher" if n%20==10 else "Lotsin") if n%10==0 else ""
	if n%30==0: boss="Echogeber"
	var base = 9+6*(n-1) if n<=20 else mini(207,123+3*(n-20))
	var count = roundi(base*WAVE_COUNT[difficulty]*(1.0 if boss=="" else 2.0/3.0))
	var specials = roundi(count*(0 if n<3 else clampi(n-10,10,25))/100.0)
	var kinds = ["Läufer","Rufer","Kletterer","Brecher"]
	var unlocked=mini(4,floori(n/3.0))
	if n>=6:
		kinds.insert(unlocked,"Zünder")
		unlocked+=1
	var hunt = n>=5 and n%10==5 and boss==""
	var focus = ("Läufer" if n%20==5 else "Kletterer") if hunt else ""
	if hunt: specials = roundi(count*0.58)
	var queue = []
	if boss!="": queue.append(boss)
	var j=0
	for i in range(count):
		if floori((i+1)*specials/float(count))>j:
			queue.append(focus if focus!="" else kinds[(j+n)%unlocked])
			j+=1
		else: queue.append("Infizierter")
	return {"queue":queue,"boss":boss,"scale":health_scale(n,run_seed),"hunt":hunt,"focus":focus}

static func offer(levels,book=null,tiers=[],previous=[]):
	var pool=[]
	for id in 24:
		if (book.rank(levels,id) if book else levels[id])<5: pool.append(id)
	pool.shuffle()
	var picks=[]
	for slot in 3:
		if pool.is_empty():
			picks.append(24+slot)
			continue
		var tier=tiers[slot] if book else 0
		var choices=pool
		# Prefer a new family, retaining the rolled rarity and a non-element option.
		if tier>0:
			# Near the cap, offer another unowned variant before falling back to basic.
			tiers[slot]=0
			for alternative in [tier,1,2,3]:
				var eligible=pool.filter(func(id): return not book.counts[id*3+alternative-1])
				if eligible.is_empty(): continue
				choices=eligible
				tiers[slot]=alternative
				break
		if slot==0:
			var general=choices.filter(func(id): return id<20)
			if not general.is_empty(): choices=general
		var fresh=choices.filter(func(id): return id not in previous)
		var pick=choices[0] if fresh.is_empty() else fresh[0]
		picks.append(pick)
		pool.erase(pick)
	return picks

static func card(id,el,tier=0):
	if tier>0:
		if id>=24: return Augments.SUPPLY[id-24][tier-1]
		return Augments.VARIANTS[id*3+tier-1]
	if id>=24: return FALLBACK[id-24]
	if id>=20: return ECARDS[el][id-20]
	return CARDS[id]
