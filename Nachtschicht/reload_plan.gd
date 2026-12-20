extends RefCounted
# Seconds for an empty standard weapon, insertion phase, roll, yaw and
# extraction pitch in radians. Negative pitch rocks the toe forward.
const PROFILES={
	"glock":[2.10,.69,-.59,.37,0.],
	"m1911":[2.28,.69,-.68,.46,0.],
	"beretta":[2.18,.69,-.55,.42,0.],
	"revolver":[3.45,.71,-.26,.62,0.],
	"deagle":[2.58,.69,-.49,.53,0.],
	"mp5":[2.78,.65,-.67,.43,-.14],
	"vector":[2.52,.68,-.58,.36,.19],
	"p90":[3.18,.70,.79,.38,-.16],
	"mp7":[2.38,.67,-.72,.44,.24],
	"bizon":[3.12,.73,-.60,.41,-.37],
	"aug_smg":[2.95,.68,-.62,.26,.12],
	"pump":[4.18,.78,-.60,.39,0.],
	"origin12":[3.28,.69,-.58,.36,-.16],
	"aa12":[3.85,.72,-.49,.42,-.22],
	"double_barrel":[2.92,.70,.31,.43,0.],
	"ksg":[4.44,.78,-.67,.22,0.],
	"m4":[2.87,.66,-.63,.32,.06],
	"ak47":[3.24,.71,-.53,.39,-.52],
	"scar":[3.12,.69,-.57,.35,-.10],
	"kilo":[2.82,.64,-.71,.30,.13],
	"ram7":[3.19,.70,-.83,.24,.18],
	"m13":[2.72,.65,-.56,.43,.09],
	"ax50":[4.06,.64,-.45,.27,-.11],
	"kar98":[3.96,.68,.59,.39,0.],
	"hdr":[4.32,.66,-.39,.32,-.17],
	"ebr14":[3.42,.70,-.61,.38,-.38],
	"m249":[5.74,.71,-.34,.32,-.03],
	"pkm":[6.12,.73,-.41,.41,-.09],
	"holger":[4.24,.72,-.48,.29,-.23],
	"railgun":[3.64,.70,-.74,.34,.29],
	"needler":[3.08,.72,.69,.32,-.21],
	"flak":[4.43,.74,-.47,.40,-.18]
}

static func cycles(g):
	return g.style not in ["revolver","double_barrel"]

static func cycle_start(g):
	if g.akimbo: return .82
	if tube(g): return .80
	return PROFILES[g.style][1]

static func cycle_end(g):
	return .985 if tube(g) or g.akimbo else .945

static func tube(g):
	return g.style in ["pump","ksg"]

static func steps(g,missing):
	# A forged weapon can hold several times its base capacity. Load the
	# extra capacity in bundles rather than playing dozens of repeated cycles.
	return clampi(missing,1,g.mag) if tube(g) else (2 if g.akimbo else 1)

static func rack_allowance(g):
	if not cycles(g) or tube(g) or g.style in ["ax50","hdr","kar98"]: return 0.
	return .26

static func duration(g,missing,speed):
	var seconds=g.reload
	if tube(g):
		seconds=1.03+(seconds-1.03)*steps(g,missing)/g.mag
		if g.ammo>0: seconds-=.26
	elif g.ammo>0:
		seconds-=rack_allowance(g)
		seconds*=.94 if g.style in ["double_barrel","revolver","kar98","m249","pkm"] else .84
	# Keep the animation readable when perks, forge and cards stack.
	var bonus=maxf(.60,(1.-.04*floori(g.level/5.))/speed)
	return seconds*g.mods.reload_mul*bonus

static func insert_at(g,step,count):
	if tube(g): return .12+.66*(step+.78)/count
	if g.akimbo: return .43 if step==0 else .82
	return PROFILES[g.style][1]

static func dual_phase(t,second):
	return clampf((t-(.39 if second else 0.))/.61,0.,1.)
