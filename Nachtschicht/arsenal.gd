extends RefCounted

# Shared by the cylinder rims and the animated speedloader.
static func revolver_chambers(magazine):
	return 8 if magazine==2 else 6

static func revolver_radius(chambers):
	return .0175 if chambers==8 else .015

const SLOTS = ["optic", "muzzle", "underbarrel", "magazine", "stock", "ammo"]
const SLOT_NAMES = {
	"optic": "Visier",
	"muzzle": "Mündung",
	"underbarrel": "Unterlauf",
	"magazine": "Magazin",
	"stock": "Griff / Schaft",
	"ammo": "Munition"
}
const MAX_LEVEL = 100
const XP_LEVELS = [0, 100, 275, 525, 875, 1325, 1925, 2675, 3625, 4825]
const GROUP_RANGES = [[0, 5], [5, 11], [11, 16], [16, 22], [22, 26], [26, 29], [29, 32]]
const PAP_SKIN_NAMES = ["Ohne PaP-Skin", "Galaxy", "Energierisse", "Hochspannung"]
const WEAPON_CAMO_IDS = [4, 5, 6, 7, 8, 9]
const CAMO_GOLD = 10
const CAMO_DIAMOND = 11

const CAMOS = [
	{"id":0,"name":"Standard","tier":"base","stat":"","goal":0,"unit":"","desc":"Werks-Finish dieser Waffe","colors":["2b323a","4b5762","c49b57"]},
	{"id":1,"name":"Gletscher","tier":"career","stat":"career_1","goal":50,"unit":"Kills/Runde","desc":"Karriere: 50 Abschüsse in einer Partie","colors":["14354e","488db4","d8f1ff"]},
	{"id":2,"name":"Glut","tier":"career","stat":"career_2","goal":1,"unit":"Boss","desc":"Karriere: Einen Boss besiegen","colors":["24191b","8e1d10","ff731d"]},
	{"id":3,"name":"Goldader","tier":"career","stat":"career_3","goal":1,"unit":"Prestige","desc":"Karriere: Prestige I erreichen","colors":["161a22","383324","f5ba38"]},
	{"id":4,"name":"Wüsten-Splitter","tier":"weapon","stat":"kills","goal":150,"unit":"Abschüsse","desc":"150 Abschüsse mit dieser Waffe","colors":["6e5e44","404630","b89d72"]},
	{"id":5,"name":"Nacht-Karbon","tier":"weapon","stat":"kills","goal":400,"unit":"Abschüsse","desc":"400 Abschüsse mit dieser Waffe","colors":["161b22","2d3540","6cb8cc"]},
	{"id":6,"name":"Topographie","tier":"weapon","stat":"head_kills","goal":150,"unit":"Kopfschüsse","desc":"150 Kopfschüsse mit dieser Waffe","colors":["141820","6e8294","efb340"]},
	{"id":7,"name":"Blut-Tiger","tier":"weapon","stat":"head_kills","goal":500,"unit":"Kopfschüsse","desc":"500 Kopfschüsse mit dieser Waffe","colors":["1a181c","7a0c12","e6241f"]},
	{"id":8,"name":"Arktis-Hex","tier":"weapon","stat":"pap_kills","goal":250,"unit":"PaP-Kills","desc":"250 Kills mit geschmiedeter Waffe","colors":["15283a","406680","c0e0f2"]},
	{"id":9,"name":"Stahl-Damast","tier":"weapon","stat":"boss_kills","goal":10,"unit":"Boss-Kills","desc":"10 Boss-Kills mit dieser Waffe","colors":["0f224a","2f80c2","df282e"]},
	{"id":10,"name":"Gold","tier":"mastery","stat":"gold","goal":6,"unit":"Tarnungen","desc":"Alle 6 Waffen-Tarnungen dieser Waffe","colors":["5e3d0a","eab32c","fff0a6"]},
	{"id":11,"name":"Diamant","tier":"mastery","stat":"diamond","goal":1,"unit":"Gold-Waffen","desc":"Gold auf allen Waffen dieser Klasse","colors":["788a9e","e4f2ff","f5c64a"]}
]

const SPECS = [
	# Pistolen (0..4)
	{"style":"glock","tag":"Taktik-Pistole · 9 mm","body":"242a30","upper":"363e46","accent":"6d7882","furniture":"1b1f23","trim":"c49b57","wood":false,"bullpup":false},
	{"style":"m1911","tag":"Klassik-Pistole · .45 ACP","body":"5b6268","upper":"8a9298","accent":"c99c58","furniture":"744127","trim":"d2a85f","wood":true,"bullpup":false},
	{"style":"beretta","tag":"Dienstpistole · 9 mm","body":"232c35","upper":"2b3744","accent":"9ca8b0","furniture":"1c2024","trim":"78a8a0","wood":false,"bullpup":false},
	{"style":"revolver","tag":"Schwerer Revolver · .357","body":"606870","upper":"78818a","accent":"c99a54","furniture":"6a371f","trim":"d1a050","wood":true,"bullpup":false},
	{"style":"deagle","tag":"Großkaliber · .50 AE","body":"202428","upper":"a2aab0","accent":"d8a454","furniture":"191c20","trim":"d5a454","wood":false,"bullpup":false},
	# SMGs (5..10)
	{"style":"mp5","tag":"Kompakt-MP · 9 mm","body":"1f252b","upper":"2c333b","accent":"7f8b92","furniture":"1b1f23","trim":"b58c52","wood":false,"bullpup":false},
	{"style":"vector","tag":"Schnellfeuer-MP · .45 ACP","body":"262b31","upper":"343a42","accent":"c98241","furniture":"1d2126","trim":"d88e46","wood":false,"bullpup":false},
	{"style":"p90","tag":"Bullpup-PDW · 5,7 mm","body":"343d38","upper":"424d46","accent":"b28a48","furniture":"282f2b","trim":"73b8a6","wood":false,"bullpup":true},
	{"style":"mp7","tag":"Taktik-PDW · 4,6 mm","body":"293036","upper":"3b444c","accent":"7a9aa6","furniture":"1e2328","trim":"9fb0b5","wood":false,"bullpup":false},
	{"style":"bizon","tag":"Helix-MP · 9 mm","body":"25292c","upper":"353b40","accent":"9c6d42","furniture":"202427","trim":"c38b4e","wood":false,"bullpup":false},
	{"style":"aug_smg","tag":"Bullpup-MP · 9 mm","body":"5e5744","upper":"2c3238","accent":"b89a64","furniture":"4d4738","trim":"85b59f","wood":false,"bullpup":true},
	# Schrotflinten (11..15)
	{"style":"pump","tag":"Pump-Action · Kal. 12","body":"23282d","upper":"353c44","accent":"c9974c","furniture":"7c4024","trim":"cfa054","wood":true,"bullpup":false},
	{"style":"origin12","tag":"Kastenmagazin · Kal. 12","body":"222930","upper":"36404a","accent":"82a8b2","furniture":"1d2125","trim":"8eb5be","wood":false,"bullpup":false},
	{"style":"aa12","tag":"Automatik-Flinte · Kal. 12","body":"3b423c","upper":"4a534b","accent":"c48745","furniture":"2b302c","trim":"c98d4c","wood":false,"bullpup":false},
	{"style":"double_barrel","tag":"Bockdoppelflinte · Kal. 12","body":"2c3035","upper":"434950","accent":"d1a154","furniture":"7a3e22","trim":"d4a659","wood":true,"bullpup":false},
	{"style":"ksg","tag":"Doppelrohr-Bullpup · Kal. 12","body":"645947","upper":"2b3137","accent":"b89868","furniture":"4f4638","trim":"74b8a8","wood":false,"bullpup":true},
	# Sturmgewehre (16..21)
	{"style":"m4","tag":"Taktik-Karabiner · 5,56 mm","body":"293037","upper":"39424b","accent":"8f7d63","furniture":"6c5e4a","trim":"b8965d","wood":false,"bullpup":false},
	{"style":"ak47","tag":"Sturmgewehr · 7,62 mm","body":"23272b","upper":"32373d","accent":"b88a4a","furniture":"7c3b21","trim":"c6914b","wood":true,"bullpup":false},
	{"style":"scar","tag":"Kampfgewehr · 7,62 mm","body":"282c30","upper":"9c8564","accent":"b8a07c","furniture":"8c7656","trim":"c5a468","wood":false,"bullpup":false},
	{"style":"kilo","tag":"M-LOK Gewehr · 5,56 mm","body":"2b333a","upper":"454f57","accent":"74afa4","furniture":"23282d","trim":"7ec2b4","wood":false,"bullpup":false},
	{"style":"ram7","tag":"Bullpup-Gewehr · 5,56 mm","body":"434d3e","upper":"262c28","accent":"a6976c","furniture":"363f32","trim":"89c4a6","wood":false,"bullpup":true},
	{"style":"m13","tag":"Spezial-Karabiner · 5,56 mm","body":"1e2328","upper":"2b323a","accent":"b7824b","furniture":"1a1e22","trim":"c89054","wood":false,"bullpup":false},
	# Präzision (22..25)
	{"style":"ax50","tag":"Anti-Materiel · .50 BMG","body":"786953","upper":"23282d","accent":"b89864","furniture":"5c503f","trim":"caa468","wood":false,"bullpup":false},
	{"style":"kar98","tag":"Repetiergewehr · 7,92 mm","body":"6b3a20","upper":"242a31","accent":"b68e4d","furniture":"6b3a20","trim":"c59b56","wood":true,"bullpup":false},
	{"style":"hdr","tag":"Langstrecken-Sniper · .408","body":"2d3439","upper":"46504b","accent":"8aa69e","furniture":"22282b","trim":"7cc2b5","wood":false,"bullpup":false},
	{"style":"ebr14","tag":"Taktik-DMR · 7,62 mm","body":"5b646b","upper":"2c333a","accent":"a8b2b8","furniture":"32383e","trim":"c69a57","wood":false,"bullpup":false},
	# MG (26..28)
	{"style":"m249","tag":"Gurt-MG · 5,56 mm","body":"2b3238","upper":"3b444c","accent":"c7954b","furniture":"4a513e","trim":"d2a052","wood":false,"bullpup":false},
	{"style":"pkm","tag":"Schweres MG · 7,62 mm","body":"333b37","upper":"444d48","accent":"c99249","furniture":"6d3d22","trim":"cc964d","wood":true,"bullpup":false},
	{"style":"holger","tag":"Doppeltrommel-MG · 5,56 mm","body":"22272c","upper":"343c44","accent":"938268","furniture":"292e34","trim":"a69375","wood":false,"bullpup":false},
	# Spezial (29..31)
	{"style":"railgun","tag":"Impuls-Railgun · 12 MJ","body":"242e38","upper":"374552","accent":"52e6ff","furniture":"1d252d","trim":"d29c4a","wood":false,"bullpup":false},
	{"style":"needler","tag":"Nadelkarabiner · Kristall","body":"2b2834","upper":"3e394a","accent":"ff8247","furniture":"211f28","trim":"6ee5d8","wood":false,"bullpup":false},
	{"style":"flak","tag":"Flak-Werfer · 40 mm","body":"373330","upper":"4b4440","accent":"e07b3a","furniture":"292523","trim":"d49a4e","wood":false,"bullpup":false}
]

static func gun_group(id: int) -> int:
	var group = 0
	for k in [5, 11, 16, 22, 26, 29]:
		if id >= k: group += 1
	return group

static func group_ids(group: int) -> Array:
	var r = GROUP_RANGES[clampi(group, 0, GROUP_RANGES.size() - 1)]
	var out = []
	for i in range(r[0], r[1]): out.append(i)
	return out

static func spec(id: int) -> Dictionary:
	return SPECS[clampi(id, 0, SPECS.size() - 1)]

# Preserve all original unlock thresholds. Each further rank costs 40 XP more.
static func threshold(level: int) -> int:
	if level <= XP_LEVELS.size(): return XP_LEVELS[maxi(0,level-1)]
	var n = level-XP_LEVELS.size()
	return XP_LEVELS.back()+1200*n+20*n*(n+1)

static func level_for_xp(xp: int) -> int:
	var low=1
	var high=MAX_LEVEL
	while low<high:
		var mid=(low+high+1)>>1
		if threshold(mid)<=xp: low=mid
		else: high=mid-1
	return low

static func xp_progress(xp: int) -> Dictionary:
	var total = maxi(0, xp)
	var lvl = level_for_xp(total)
	if lvl >= MAX_LEVEL:
		return {"level": MAX_LEVEL, "cur": 1, "need": 1, "maxed": true, "total": total}
	var floor_xp = threshold(lvl)
	var next_xp = threshold(lvl+1)
	return {"level": lvl, "cur": total - floor_xp, "need": next_xp - floor_xp, "maxed": false, "total": total}

static func kill_xp(kind: String, head: bool, boss: bool) -> int:
	return (150 if boss else (40 if kind != "Infizierter" else 25)) + (15 if head else 0)

static func empty_loadout() -> Dictionary:
	return {"optic": 0, "muzzle": 0, "underbarrel": 0, "magazine": 0, "stock": 0, "ammo": 0, "fracture": false, "pap_skin": 1, "pap_dark": false, "camo": 0, "camo_set": false}

static func empty_stats() -> Dictionary:
	return {"kills": 0, "head_kills": 0, "pap_kills": 0, "boss_kills": 0}

static func camo_by_id(cid: int) -> Dictionary:
	return CAMOS[clampi(cid, 0, CAMOS.size() - 1)]

static func weapon_stat(stats_map: Dictionary, id: int, key: String) -> int:
	var row = stats_map.get(id, {})
	return maxi(0, int(row.get(key, 0))) if row is Dictionary else 0

static func camo_progress(id: int, cid: int, stats_map: Dictionary, career_book = null, all_unlocked: bool = false) -> Dictionary:
	var c = camo_by_id(cid)
	if cid == 0:
		return {"unlocked": true, "cur": 1, "goal": 1, "text": "Immer verfügbar"}
	if cid in [1, 2, 3]:
		var ok = all_unlocked or (career_book != null and career_book.unlocked(cid))
		return {"unlocked": ok, "cur": 1 if ok else 0, "goal": 1, "text": c.desc}
	if cid == CAMO_GOLD:
		var done = 0
		for wcid in WEAPON_CAMO_IDS:
			var wc = camo_by_id(wcid)
			if all_unlocked or weapon_stat(stats_map, id, wc.stat) >= wc.goal:
				done += 1
		var goal = WEAPON_CAMO_IDS.size()
		return {"unlocked": all_unlocked or done >= goal, "cur": goal if all_unlocked else done, "goal": goal, "text": "%d / %d Waffen-Tarnungen" % [goal if all_unlocked else done, goal]}
	if cid == CAMO_DIAMOND:
		var gids = group_ids(gun_group(id))
		var gold_done = 0
		for wid in gids:
			if all_unlocked or camo_progress(wid, CAMO_GOLD, stats_map, career_book, false).unlocked:
				gold_done += 1
		var ggoal = gids.size()
		return {"unlocked": all_unlocked or gold_done >= ggoal, "cur": ggoal if all_unlocked else gold_done, "goal": ggoal, "text": "%d / %d Gold in Waffenklasse" % [ggoal if all_unlocked else gold_done, ggoal]}
	var cur = weapon_stat(stats_map, id, c.stat)
	var goal = int(c.goal)
	var ok = all_unlocked or cur >= goal
	var shown = goal if all_unlocked else mini(cur, goal)
	return {"unlocked": ok, "cur": shown, "goal": goal, "text": "%d / %d %s" % [shown, goal, c.unit]}

static func _neutral_mods() -> Dictionary:
	return {
		"dmg_mul": 1.0,
		"rpm_mul": 1.0,
		"spread_mul": 1.0,
		"hip_spread_mul": 1.0,
		"recoil_mul": 1.0,
		"ads_mul": 1.0,
		"ads_move_mul": 1.0,
		"reload_mul": 1.0,
		"mag_mul": 1.0,
		"reserve_mul": 1.0,
		"head_mul": 1.0,
		"long_dmg_mul": 1.0,
		"pierce_add": 0,
		"zoom_fov": 0.0,
		"suppressed": false,
		"has_glass": false,
		"has_scope": false,
		"has_laser": false
	}

static func _opt(opt_id: int, name: String, req: int, desc: String, overrides: Dictionary = {}) -> Dictionary:
	var mods = _neutral_mods()
	for k in overrides: mods[k] = overrides[k]
	return {"id": opt_id, "name": name, "req": req, "desc": desc, "mods": mods}

static func options_for(id: int, slot: String) -> Array:
	var group = gun_group(id)
	var style = spec(id).style
	var bullpup = spec(id).bullpup
	var pistol = group == 0
	var out = []
	match slot:
		"optic":
			out.append(_opt(0, "Kimme & Korn", 1, "Standard-Visierung\nSchnellstes Zielen"))
			out.append(_opt(1, "Reflexvisier", 4 if group == 4 else 2, "Offenes Rotpunktvisier\n-8 % Streuung", {"spread_mul": 0.92, "has_glass": true}))
			if (group in [1, 3, 5, 6]) or (group == 2 and style != "double_barrel") or style == "ebr14":
				out.append(_opt(2, "Holo-Visier", 6 if group == 2 else 5, "Gepanzertes Ringvisier\n-14 % Streuung · -4 % ADS", {"spread_mul": 0.86, "ads_mul": 0.96, "has_glass": true}))
			if style in ["revolver", "deagle"] or group in [1, 3, 4, 5] or style in ["railgun", "needler"]:
				var req2 = 6 if style in ["revolver", "deagle"] else (8 if group == 1 else 7)
				out.append(_opt(3, "Taktik-Optik 2×", req2, "2× Vergrößerung\n-20 % Streuung · +8 % Kopf", {"spread_mul": 0.80, "head_mul": 1.08, "ads_mul": 0.92, "zoom_fov": 50.0, "has_glass": true}))
			if group in [3, 4] or style in ["holger", "railgun"]:
				out.append(_opt(4, "Zielfernrohr 4×", 2 if group == 4 else 9, "Scharfschützen-Optik\n-28 % Streuung · +15 % Kopf", {"spread_mul": 0.72, "head_mul": 1.15, "ads_mul": 0.85, "zoom_fov": 42.0, "has_glass": true, "has_scope": true}))
		"muzzle":
			if style == "revolver":
				out.append(_opt(0, "Standard-Lauf", 1, "Werks-Lauf\nKeine Modifikation"))
				out.append(_opt(1, "Portierter Lauf", 3, "-22 % Rückstoß\n-12 % Streuung", {"recoil_mul": 0.78, "spread_mul": 0.88}))
				out.append(_opt(2, "Match-Lauf", 6, "-18 % Streuung · -10 % Rückstoß\n+10 % Fernschaden", {"spread_mul": 0.82, "long_dmg_mul": 1.10, "recoil_mul": 0.90}))
				out.append(_opt(3, "Magnum-Bremse", 9, "+12 % Schaden · -22 % Streuung\n+1 Durchschlag · -6 % ADS", {"dmg_mul": 1.12, "spread_mul": 0.78, "pierce_add": 1, "ads_mul": 0.94}))
				out.append(_opt(4, "Laufgewicht Pro", 35, "-35 % Rückstoß · +12 % Feuerrate\nSchwerer Ausgleich · -8 % ADS", {"recoil_mul": 0.65, "rpm_mul": 1.12, "ads_mul": 0.92}))
			elif style == "double_barrel":
				out.append(_opt(0, "Standard-Läufe", 1, "Offene Läufe\nKeine Modifikation"))
				out.append(_opt(1, "Vollchoke", 3, "-24 % Streuung\n+12 % Fernschaden", {"spread_mul": 0.76, "long_dmg_mul": 1.12}))
				out.append(_opt(2, "Doppel-Komp.", 6, "-22 % Rückstoß\n-14 % Streuung", {"recoil_mul": 0.78, "spread_mul": 0.86}))
				out.append(_opt(3, "Brecher-Mündung", 9, "+12 % Schaden · -18 % Streuung\n+1 Durchschlag · -6 % ADS", {"dmg_mul": 1.12, "spread_mul": 0.82, "pierce_add": 1, "ads_mul": 0.94}))
				out.append(_opt(4, "Wettkampf-Choke", 35, "-32 % Streuung · +15 % Fernschaden\n+10 % Feuerrate · -8 % ADS", {"spread_mul": 0.68, "long_dmg_mul": 1.15, "rpm_mul": 1.10, "ads_mul": 0.92}))
			elif group == 2:
				out.append(_opt(0, "Standard", 1, "Werks-Mündung\nKeine Modifikation"))
				out.append(_opt(1, "Vollchoke", 3, "-22 % Streuung\n+12 % Fernschaden", {"spread_mul": 0.78, "long_dmg_mul": 1.12}))
				out.append(_opt(2, "Schrot-Dämpfer", 6, "Gedämpft · -16 % Streuung\n+10 % Fernschaden", {"spread_mul": 0.84, "long_dmg_mul": 1.10, "recoil_mul": 0.90, "suppressed": true}))
				out.append(_opt(3, "Brecher-Mündung", 9, "+10 % Schaden · -20 % Streuung\n+1 Durchschlag · -6 % ADS", {"dmg_mul": 1.10, "spread_mul": 0.80, "pierce_add": 1, "ads_mul": 0.94}))
				out.append(_opt(4, "Wirbeldämpfer", 35, "-35 % Rückstoß · gedämpft\n+12 % Feuerrate · -10 % ADS", {"suppressed": true, "recoil_mul": 0.65, "rpm_mul": 1.12, "ads_mul": 0.90}))
			elif style == "flak":
				out.append(_opt(0, "Standard-Trichter", 1, "Werks-Mündung\nKeine Modifikation"))
				out.append(_opt(1, "Fokus-Trichter", 3, "-22 % Streuung\n+15 % Fernschaden", {"spread_mul": 0.78, "long_dmg_mul": 1.15}))
				out.append(_opt(2, "Flak-Bremse", 6, "-24 % Rückstoß\n-14 % Streuung", {"recoil_mul": 0.76, "spread_mul": 0.86}))
				out.append(_opt(3, "Splitter-Trichter", 9, "+12 % Schaden · -18 % Streuung\n+1 Durchschlag · -6 % ADS", {"dmg_mul": 1.12, "spread_mul": 0.82, "pierce_add": 1, "ads_mul": 0.94}))
				out.append(_opt(4, "Rückstoß-Dämpfer", 35, "-35 % Rückstoß · +14 % Feuerrate\nSchwere Mündung · -10 % ADS", {"recoil_mul": 0.65, "rpm_mul": 1.14, "ads_mul": 0.90}))
			elif style in ["railgun", "needler"]:
				out.append(_opt(0, "Standard-Schienen" if style == "railgun" else "Standard-Emitter", 1, "Werks-Mündung\nKeine Modifikation"))
				out.append(_opt(1, "Feld-Stabilisator", 3, "-20 % Rückstoß\n-10 % Streuung", {"recoil_mul": 0.80, "spread_mul": 0.90}))
				out.append(_opt(2, "Phasen-Dämpfer", 6, "Gedämpft · -14 % Streuung\n+10 % Fernschaden", {"spread_mul": 0.86, "long_dmg_mul": 1.10, "recoil_mul": 0.90, "suppressed": true}))
				out.append(_opt(3, "Beschleuniger", 9, "+10 % Schaden · -22 % Streuung\n+1 Durchschlag · -6 % ADS", {"dmg_mul": 1.10, "spread_mul": 0.78, "pierce_add": 1, "ads_mul": 0.94}))
				out.append(_opt(4, "Resonanz-Dämpfer", 35, "-35 % Rückstoß · gedämpft\n+12 % Feuerrate · -10 % ADS", {"suppressed": true, "recoil_mul": 0.65, "rpm_mul": 1.12, "ads_mul": 0.90}))
			else:
				out.append(_opt(0, "Standard", 1, "Werks-Mündung\nKeine Modifikation"))
				out.append(_opt(1, "Kompensator", 3, "-20 % Rückstoß\n-10 % Streuung", {"recoil_mul": 0.80, "spread_mul": 0.90}))
				out.append(_opt(2, "Schalldämpfer", 6, "Gedämpft · -14 % Streuung\n+10 % Fernschaden", {"spread_mul": 0.86, "long_dmg_mul": 1.10, "recoil_mul": 0.90, "suppressed": true}))
				out.append(_opt(3, "Schwere Bremse", 9, "+10 % Schaden · -22 % Streuung\n+1 Durchschlag · -6 % ADS", {"dmg_mul": 1.10, "spread_mul": 0.78, "pierce_add": 1, "ads_mul": 0.94}))
				out.append(_opt(4, "Wirbeldämpfer", 35, "-35 % Rückstoß · gedämpft\n+12 % Feuerrate · -10 % ADS", {"suppressed": true, "recoil_mul": 0.65, "rpm_mul": 1.12, "ads_mul": 0.90}))
		"underbarrel":
			if style in ["revolver", "m1911", "double_barrel", "kar98"]:
				out.append(_opt(0, "Nicht verfügbar", 1, slot_lock_reason(id, slot)))
			elif pistol:
				out.append(_opt(0, "Standard", 1, "Freie Unterlaufschiene"))
				out.append(_opt(1, "Kompakt-Laser", 4, "-24 % Hüftstreuung\n+15 % ADS-Tempo", {"hip_spread_mul": 0.76, "ads_mul": 1.15, "has_laser": true}))
				out.append(_opt(2, "Laufgewicht", 7, "-25 % Rückstoß\n-15 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.85}))
				out.append(_opt(3, "Taktik-Laser Pro", 10, "-32 % Hüftstreuung · +20 % ADS\n-10 % Streuung", {"hip_spread_mul": 0.68, "ads_mul": 1.20, "spread_mul": 0.90, "has_laser": true}))
			elif style in ["p90", "bizon", "pump"]:
				out.append(_opt(0, "Standard", 1, "Freie Seitenschiene"))
				out.append(_opt(3, "PEQ-Taktik-Laser", 6, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
			elif style in ["ax50", "hdr"]:
				out.append(_opt(0, "Standard", 1, "Freier Handschutz"))
				out.append(_opt(4, "Zweibein", 4, "-30 % Rückstoß · -20 % Streuung\nStabile Auflage · -6 % ADS", {"recoil_mul": 0.70, "spread_mul": 0.80, "ads_mul": 0.94}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
			elif style == "ebr14":
				out.append(_opt(0, "Standard", 1, "Freier Handschutz"))
				out.append(_opt(1, "Angewink. Griff", 4, "+20 % ADS-Tempo\n-10 % Streuung", {"ads_mul": 1.20, "spread_mul": 0.90}))
				out.append(_opt(4, "Zweibein", 7, "-30 % Rückstoß · -20 % Streuung\nStabile Auflage · -6 % ADS", {"recoil_mul": 0.70, "spread_mul": 0.80, "ads_mul": 0.94}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
			elif style in ["m249", "pkm"]:
				out.append(_opt(0, "Standard", 1, "Freier Handschutz"))
				out.append(_opt(4, "Zweibein", 4, "-30 % Rückstoß · -20 % Streuung\nStabile Auflage · -6 % ADS", {"recoil_mul": 0.70, "spread_mul": 0.80, "ads_mul": 0.94}))
				out.append(_opt(2, "Vertikalgriff", 7, "-25 % Rückstoß\n-16 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.84}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
			elif style == "holger":
				out.append(_opt(0, "Standard", 1, "Freier Handschutz"))
				out.append(_opt(1, "Angewink. Griff", 4, "+20 % ADS-Tempo\n-10 % Streuung", {"ads_mul": 1.20, "spread_mul": 0.90}))
				out.append(_opt(2, "Vertikalgriff", 6, "-25 % Rückstoß\n-16 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.84}))
				out.append(_opt(4, "Zweibein", 8, "-30 % Rückstoß · -20 % Streuung\nStabile Auflage · -6 % ADS", {"recoil_mul": 0.70, "spread_mul": 0.80, "ads_mul": 0.94}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
			elif style == "flak":
				out.append(_opt(0, "Standard", 1, "Freier Handschutz"))
				out.append(_opt(2, "Schwerer Griff", 5, "-25 % Rückstoß\n-16 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.84}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
			else:
				out.append(_opt(0, "Standard", 1, "Freier Handschutz"))
				out.append(_opt(1, "Angewink. Griff", 4, "+20 % ADS-Tempo\n-10 % Streuung", {"ads_mul": 1.20, "spread_mul": 0.90}))
				out.append(_opt(2, "Vertikalgriff", 7, "-25 % Rückstoß\n-16 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.84}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
		"magazine":
			match style:
				"revolver":
					out.append(_opt(0, "6-Schuss-Trommel", 1, "Werks-Trommel\nNormales Nachladen"))
					out.append(_opt(1, "Schnelllader", 3, "-22 % Nachladezeit\nSchneller Trommelwechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "8-Schuss-Trommel", 6, "+35 % Kapazität · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
				"pump", "ksg":
					out.append(_opt(0, "Standard-Röhre", 1, "Werks-Kapazität\nEinzelladung"))
					out.append(_opt(1, "Schnelllade-Klappe", 3, "-22 % Nachladezeit\nFlüssiges Nachladen", {"reload_mul": 0.78}))
					out.append(_opt(2, "Verlängerte Röhre", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
				"double_barrel":
					out.append(_opt(0, "Standard-Kammer", 1, "Klassischer Kipplauf\nNormales Nachladen"))
					out.append(_opt(1, "Schnell-Ejektor", 3, "-22 % Nachladezeit\nAutomatischer Auswurf", {"reload_mul": 0.78}))
					out.append(_opt(2, "Schaft-Patronengurt", 6, "+35 % Reserve · -12 % Nachladen\nDirekter Patronenzugriff", {"reserve_mul": 1.35, "reload_mul": 0.88}))
				"aa12":
					out.append(_opt(0, "Standard-Trommel", 1, "Werks-Trommel\nNormales Nachladen"))
					out.append(_opt(1, "Kastenmagazin", 3, "-24 % Nachladezeit · +10 % ADS\nHandlicher Wechsel", {"reload_mul": 0.76, "ads_mul": 1.10}))
					out.append(_opt(2, "32er-Großtrommel", 6, "+45 % Magazin · +25 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.45, "reserve_mul": 1.25, "reload_mul": 1.06}))
				"kar98":
					out.append(_opt(0, "Internes Magazin", 1, "Werks-Kapazität\nNormales Nachladen"))
					out.append(_opt(1, "Ladestreifen", 3, "-22 % Nachladezeit\nSchnelle Ladestreifen", {"reload_mul": 0.78}))
					out.append(_opt(2, "Grabenmagazin", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
				"p90":
					out.append(_opt(0, "50er-Magazin", 1, "Oberes P90-Magazin\nNormales Nachladen"))
					out.append(_opt(1, "Schnellmagazin", 3, "-22 % Nachladezeit\nGriffiger Wechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "Hochkapazitäts-Mag.", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
				"bizon":
					out.append(_opt(0, "Standard-Helix", 1, "Helix-Zylinder\nNormales Nachladen"))
					out.append(_opt(1, "Schnell-Helix", 3, "-22 % Nachladezeit\nSchneller Wechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "Lange Helix", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
					out.append(_opt(3, "Schwere Helix", 8, "+50 % Magazin · +25 % Reserve\n-10 % Nachladezeit", {"mag_mul": 1.50, "reserve_mul": 1.25, "reload_mul": 0.90}))
				"m249", "pkm":
					out.append(_opt(0, "Standard-Gurtkasten", 1, "Werks-Gurtkasten\nNormales Nachladen"))
					out.append(_opt(1, "Leicht-Gurtbeutel", 3, "-24 % Nachladezeit · +10 % ADS\nSchneller Gurtwechsel", {"reload_mul": 0.76, "ads_mul": 1.10}))
					out.append(_opt(2, "Großer Gurtkasten", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
					out.append(_opt(3, "Doppeltrommel-Gurt", 8, "+50 % Magazin · +25 % Reserve\n-10 % Nachladezeit", {"mag_mul": 1.50, "reserve_mul": 1.25, "reload_mul": 0.90}))
				"holger":
					out.append(_opt(0, "Doppeltrommel", 1, "Werks-Doppeltrommel\nNormales Nachladen"))
					out.append(_opt(1, "30er-Schnellmag.", 3, "-24 % Nachladezeit · +12 % ADS\nSchlankes Kastenmagazin", {"reload_mul": 0.76, "ads_mul": 1.12}))
					out.append(_opt(2, "Große Doppeltrommel", 6, "+45 % Magazin · +25 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.45, "reserve_mul": 1.25, "reload_mul": 1.06}))
				"railgun":
					out.append(_opt(0, "Standard-Zelle", 1, "Werks-Energiezelle\nNormales Nachladen"))
					out.append(_opt(1, "Schnellwechsel-Zelle", 3, "-22 % Nachladezeit\nSchneller Zellenwechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "Hochkapazitäts-Zelle", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
				"needler":
					out.append(_opt(0, "Kristallblock", 1, "Standard-Nadelsatz\nNormales Nachladen"))
					out.append(_opt(1, "Schnell-Kristalle", 3, "-22 % Nachladezeit\nSchneller Kristallwechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "Doppel-Kristallblock", 6, "+40 % Magazin · +25 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.40, "reserve_mul": 1.25, "reload_mul": 1.06}))
				"flak":
					out.append(_opt(0, "4-Kammer-Trommel", 1, "Werks-Drehtrommel\nNormales Nachladen"))
					out.append(_opt(1, "Schnell-Trommel", 3, "-22 % Nachladezeit\nSchneller Trommelwechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "6-Kammer-Trommel", 6, "+50 % Magazin · +25 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.50, "reserve_mul": 1.25, "reload_mul": 1.06}))
				"m1911", "beretta", "deagle", "mp7", "aug_smg", "ram7", "ax50", "hdr":
					out.append(_opt(0, "Standard-Magazin", 1, "Werks-Kapazität\nNormales Nachladen"))
					out.append(_opt(1, "Schnellmagazin", 3, "-22 % Nachladezeit\nSchneller Wechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "Erw. Magazin", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
				_:
					out.append(_opt(0, "Standard-Magazin", 1, "Werks-Kapazität\nNormales Nachladen"))
					out.append(_opt(1, "Schnellmagazin", 3, "-22 % Nachladezeit\nSchneller Wechsel", {"reload_mul": 0.78}))
					out.append(_opt(2, "Erw. Magazin", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
					out.append(_opt(3, "Trommel-Magazin", 8, "+50 % Magazin · +25 % Reserve\n-10 % Nachladezeit", {"mag_mul": 1.50, "reserve_mul": 1.25, "reload_mul": 0.90}))
		"stock":
			if pistol:
				out.append(_opt(0, "Standard", 1, "Werks-Griff & Mechanik"))
				out.append(_opt(1, "Gummigriff", 4, "+22 % ADS-Tempo\n-8 % Rückstoß", {"ads_mul": 1.22, "recoil_mul": 0.92}))
				if style == "revolver":
					out.append(_opt(2, "Sport-Hahn", 5, "+8 % Feuerrate · +18 % ADS\n+12 % Zieltempo", {"rpm_mul": 1.08, "ads_mul": 1.18, "ads_move_mul": 1.12}))
				else:
					out.append(_opt(2, "Leichter Schlitten", 5, "+8 % Feuerrate · +18 % ADS\n+12 % Zieltempo", {"rpm_mul": 1.08, "ads_mul": 1.18, "ads_move_mul": 1.12}))
				out.append(_opt(3, "Match-Abzug", 8, "+10 % Kopf · -18 % Rückstoß\n-12 % Streuung", {"head_mul": 1.10, "recoil_mul": 0.82, "spread_mul": 0.88}))
				out.append(_opt(4, "Akimbo", 12, "Zwei Pistolen · LMB Links / RMB Rechts\nGetrenntes Schießen & Nachladen\n+55 % Hüftstreuung", {"mag_mul": 2., "rpm_mul": 1.7, "hip_spread_mul": 1.55, "reload_mul": 1.25}))
			elif bullpup or style == "aa12":
				out.append(_opt(0, "Standard", 1, "Werks-Gehäuse & Polster"))
				out.append(_opt(1, "Grip-Tape" if style == "p90" else "Gummigriff", 4, "+22 % ADS-Tempo\n-8 % Rückstoß", {"ads_mul": 1.22, "recoil_mul": 0.92}))
				out.append(_opt(2, "Leichte Schaftkappe", 5, "+22 % ADS · +18 % Zieltempo\n+5 % Feuerrate", {"ads_mul": 1.22, "ads_move_mul": 1.18, "rpm_mul": 1.05}))
				out.append(_opt(3, "Wangenauflage", 8, "-22 % Rückstoß · -14 % Streuung\n+10 % Kopfschaden", {"recoil_mul": 0.78, "spread_mul": 0.86, "head_mul": 1.10}))
				out.append(_opt(4, "Sturmgriff", 12, "-25 % Hüftstreuung\n+20 % Zieltempo · +8 % Feuerrate", {"hip_spread_mul": 0.75, "ads_move_mul": 1.20, "rpm_mul": 1.08}))
			elif style in ["pump", "double_barrel", "kar98"]:
				out.append(_opt(0, "Walnuss-Schaft", 1, "Klassischer Holzschaft"))
				out.append(_opt(1, "Griff-Tape", 4, "+22 % ADS-Tempo\n-8 % Rückstoß", {"ads_mul": 1.22, "recoil_mul": 0.92}))
				var short_name = "Karabiner-Schaft" if style == "kar98" else "Abgesägter Schaft"
				out.append(_opt(2, short_name, 5, "+24 % ADS · +20 % Zieltempo\n+6 % Feuerrate", {"ads_mul": 1.24, "ads_move_mul": 1.20, "rpm_mul": 1.06}))
				var heavy_name = "Scharfschützen-Schaft" if style == "kar98" else "Match-Holzschaft"
				out.append(_opt(3, heavy_name, 8, "-22 % Rückstoß · -14 % Streuung\n+10 % Kopfschaden", {"recoil_mul": 0.78, "spread_mul": 0.86, "head_mul": 1.10}))
				out.append(_opt(4, "Sturmgriff", 12, "-25 % Hüftstreuung\n+20 % Zieltempo · +8 % Feuerrate", {"hip_spread_mul": 0.75, "ads_move_mul": 1.20, "rpm_mul": 1.08}))
			else:
				out.append(_opt(0, "Standard", 1, "Werks-Griff & Schaft"))
				out.append(_opt(1, "Gummigriff", 4, "+22 % ADS-Tempo\n-8 % Rückstoß", {"ads_mul": 1.22, "recoil_mul": 0.92}))
				out.append(_opt(2, "Skelett-Schaft", 5, "+22 % ADS · +18 % Zieltempo\n+5 % Feuerrate", {"ads_mul": 1.22, "ads_move_mul": 1.18, "rpm_mul": 1.05}))
				out.append(_opt(3, "Taktik-Schaft", 8, "-22 % Rückstoß · -14 % Streuung\n+10 % Kopfschaden", {"recoil_mul": 0.78, "spread_mul": 0.86, "head_mul": 1.10}))
				out.append(_opt(4, "Sturmgriff", 12, "-25 % Hüftstreuung\n+20 % Zieltempo · +8 % Feuerrate", {"hip_spread_mul": 0.75, "ads_move_mul": 1.20, "rpm_mul": 1.08}))
		"ammo":
			if group == 2:
				out.append(_opt(0, "Standard-Schrot", 1, "Normale 12/70-Schrotladung"))
				out.append(_opt(1, "Präzisions-Schrot", 15, "+28 % Kopfschaden\n-12 % Streuung", {"head_mul": 1.28, "spread_mul": 0.88}))
				out.append(_opt(2, "Flechette-Schrot", 25, "+2 Durchschlag · +15 % Fernschaden\n+8 % Rückstoß", {"pierce_add": 2, "long_dmg_mul": 1.15, "recoil_mul": 1.08}))
				out.append(_opt(3, "Flintenlaufgeschoss", 45, "-38 % Streuung · +35 % Fernschaden\n+10 % Kopfschaden", {"spread_mul": 0.62, "long_dmg_mul": 1.35, "head_mul": 1.10}))
				out.append(_opt(4, "Magnum-Schrot", 70, "+22 % Schaden\n+12 % Rückstoß", {"dmg_mul": 1.22, "recoil_mul": 1.12}))
				out.append(_opt(5, "Wolfram-Ladung", 100, "+25 % Schaden · +1 Durchschlag\n+15 % Reserve", {"dmg_mul": 1.25, "pierce_add": 1, "reserve_mul": 1.15}))
			elif style == "railgun":
				out.append(_opt(0, "Standard-Impuls", 1, "Normale Magnet-Bolzen"))
				out.append(_opt(1, "Präzisions-Bolzen", 15, "+28 % Kopfschaden", {"head_mul": 1.28}))
				out.append(_opt(2, "Wolfram-Penetrator", 25, "+2 Durchschlag\n+8 % Rückstoß", {"pierce_add": 2, "recoil_mul": 1.08}))
				out.append(_opt(3, "Hyper-Ladung", 45, "+35 % Fernschaden\n-15 % Streuung", {"long_dmg_mul": 1.35, "spread_mul": 0.85}))
				out.append(_opt(4, "Überstrom-Kern", 70, "+22 % Schaden\n+12 % Rückstoß", {"dmg_mul": 1.22, "recoil_mul": 1.12}))
				out.append(_opt(5, "Resonanz-Kern", 100, "+25 % Schaden · +1 Durchschlag\n+15 % Reserve", {"dmg_mul": 1.25, "pierce_add": 1, "reserve_mul": 1.15}))
			elif style == "needler":
				out.append(_opt(0, "Standard-Kristalle", 1, "Normale Flechette-Kristalle"))
				out.append(_opt(1, "Splitter-Nadeln", 15, "+28 % Kopfschaden", {"head_mul": 1.28}))
				out.append(_opt(2, "Panzer-Kristalle", 25, "+2 Durchschlag\n+8 % Rückstoß", {"pierce_add": 2, "recoil_mul": 1.08}))
				out.append(_opt(3, "Hochdruck-Nadeln", 45, "+35 % Fernschaden\n-15 % Streuung", {"long_dmg_mul": 1.35, "spread_mul": 0.85}))
				out.append(_opt(4, "Instabile Kristalle", 70, "+22 % Schaden\n+12 % Rückstoß", {"dmg_mul": 1.22, "recoil_mul": 1.12}))
				out.append(_opt(5, "Meister-Kristalle", 100, "+25 % Schaden · +1 Durchschlag\n+15 % Reserve", {"dmg_mul": 1.25, "pierce_add": 1, "reserve_mul": 1.15}))
			elif style == "flak":
				out.append(_opt(0, "Standard-Schrapnell", 1, "Normale 40mm-Flak-Ladung"))
				out.append(_opt(1, "Kopf-Schrapnell", 15, "+28 % Kopfschaden\n-10 % Streuung", {"head_mul": 1.28, "spread_mul": 0.90}))
				out.append(_opt(2, "Panzer-Schrapnell", 25, "+2 Durchschlag\n+8 % Rückstoß", {"pierce_add": 2, "recoil_mul": 1.08}))
				out.append(_opt(3, "Bündel-Schrapnell", 45, "+35 % Fernschaden\n-25 % Streuung", {"long_dmg_mul": 1.35, "spread_mul": 0.75}))
				out.append(_opt(4, "Überdruck-Flak", 70, "+22 % Schaden\n+12 % Rückstoß", {"dmg_mul": 1.22, "recoil_mul": 1.12}))
				out.append(_opt(5, "Meister-Flak", 100, "+25 % Schaden · +1 Durchschlag\n+15 % Reserve", {"dmg_mul": 1.25, "pierce_add": 1, "reserve_mul": 1.15}))
			else:
				out.append(_opt(0, "Standard", 1, "Normale Munition"))
				out.append(_opt(1, "Hohlspitz", 15, "+28 % Kopfschaden", {"head_mul": 1.28}))
				out.append(_opt(2, "Hartkern", 25, "+2 Durchschlag\n+8 % Rückstoß", {"pierce_add": 2, "recoil_mul": 1.08}))
				out.append(_opt(3, "Hochgeschwindigkeit", 45, "+35 % Fernschaden\n-15 % Streuung", {"long_dmg_mul": 1.35, "spread_mul": 0.85}))
				out.append(_opt(4, "Überdruck", 70, "+22 % Schaden\n+12 % Rückstoß", {"dmg_mul": 1.22, "recoil_mul": 1.12}))
				out.append(_opt(5, "Meisterladung", 100, "+25 % Schaden · +1 Durchschlag\n+15 % Reserve", {"dmg_mul": 1.25, "pierce_add": 1, "reserve_mul": 1.15}))
	return out

static func slot_available(id: int, slot: String) -> bool:
	return options_for(id, slot).size() > 1

static func available_slots(id: int) -> Array:
	var out = []
	for sl in SLOTS:
		if slot_available(id, sl): out.append(sl)
	return out

static func slot_lock_reason(id: int, slot: String) -> String:
	if slot != "underbarrel": return "Für diese Waffe nicht verfügbar"
	match spec(id).style:
		"revolver": return "Kein Unterlauf\nAusstoßerstange unter dem Lauf"
		"m1911": return "Kein Unterlauf\nKlassisches Gehäuse ohne Schiene"
		"double_barrel": return "Kein Unterlauf\nKlassischer Walnuss-Vorderschaft"
		"kar98": return "Kein Unterlauf\nKlassischer Vollschaft ohne Schiene"
	return "Für diese Waffe nicht verfügbar"

static func option_by_id(id: int, slot: String, opt_id: int) -> Dictionary:
	var opts = options_for(id, slot)
	for o in opts:
		if o.id == opt_id: return o
	return opts[0]

static func normalized_loadout(id: int, raw: Dictionary, max_lvl: int = MAX_LEVEL) -> Dictionary:
	var clean = empty_loadout()
	if not (raw is Dictionary): return clean
	if raw.has("pap_skin") and (raw.get("pap_skin") is int or raw.get("pap_skin") is float):
		clean.pap_skin = clampi(int(raw.get("pap_skin")), 0, 3)
		clean.fracture = clean.pap_skin == 2
	else:
		clean.fracture = raw.get("fracture", false) is bool and raw.get("fracture", false)
		clean.pap_skin = 2 if clean.fracture else 1
	clean.pap_dark = raw.get("pap_dark", false) == true
	if raw.has("camo") and (raw.get("camo") is int or raw.get("camo") is float):
		clean.camo = clampi(int(raw.get("camo")), 0, CAMOS.size() - 1)
	clean.camo_set = (raw.get("camo_set", false) == true) or clean.camo > 0
	for slot in SLOTS:
		var chosen = raw.get(slot, 0)
		if chosen is int or chosen is float:
			var att_id = int(chosen)
			var valid = false
			for o in options_for(id, slot):
				if o.id == att_id and o.req <= max_lvl:
					valid = true
					break
			clean[slot] = att_id if valid else 0
	return clean

static func aggregate(id: int, atts: Dictionary) -> Dictionary:
	var res = _neutral_mods()
	var clean = normalized_loadout(id, atts, MAX_LEVEL)
	for slot in SLOTS:
		var o = option_by_id(id, slot, clean[slot])
		var m = o.mods
		res.dmg_mul *= m.dmg_mul
		res.rpm_mul *= m.rpm_mul
		res.spread_mul *= m.spread_mul
		res.hip_spread_mul *= m.hip_spread_mul
		res.recoil_mul *= m.recoil_mul
		res.ads_mul *= m.ads_mul
		res.ads_move_mul *= m.ads_move_mul
		res.reload_mul *= m.reload_mul
		res.mag_mul *= m.mag_mul
		res.reserve_mul *= m.reserve_mul
		res.head_mul *= m.head_mul
		res.long_dmg_mul *= m.long_dmg_mul
		res.pierce_add += m.pierce_add
		if m.zoom_fov > 0.0: res.zoom_fov = m.zoom_fov
		res.suppressed = res.suppressed or m.suppressed
		res.has_glass = res.has_glass or m.has_glass
		res.has_scope = res.has_scope or m.has_scope
		res.has_laser = res.has_laser or m.has_laser
	return res

static func unlocks_at_level(id: int, lvl: int) -> Array:
	var names = []
	for slot in SLOTS:
		for o in options_for(id, slot):
			if o.req == lvl and o.id > 0:
				names.append(o.name)
	return names

static func equipped_count(atts: Dictionary) -> int:
	var n = 0
	for slot in SLOTS:
		if int(atts.get(slot, 0)) > 0: n += 1
	return n

static func stat_bars(base_gun: Dictionary, atts: Dictionary, class_bonus=1.) -> Array:
	var base_m = _neutral_mods()
	var cur_m = aggregate(base_gun.id, atts)
	var b_dmg = base_gun.dmg * base_gun.pellets
	var c_dmg = b_dmg * cur_m.dmg_mul * class_bonus
	var b_rpm = 60.0 / base_gun.delay
	var c_rpm = b_rpm * cur_m.rpm_mul
	var b_prec = 1.0 / maxf(0.002, base_gun.spread)
	var c_prec = b_prec / cur_m.spread_mul
	var b_ctrl = 1.0 / (0.6 + base_gun.spread * 8.0)
	var c_ctrl = b_ctrl / cur_m.recoil_mul
	var b_mob = 0.85 if base_gun.group == 0 else (0.72 if base_gun.group == 1 else (0.58 if base_gun.group in [2, 3, 6] else 0.44))
	var c_mob = b_mob * ((cur_m.ads_mul + cur_m.ads_move_mul) * 0.5) / (0.94 + 0.06 * cur_m.mag_mul)
	var b_mag = float(base_gun.mag)
	var c_mag = float(roundi(base_gun.mag * cur_m.mag_mul))
	var c_rel = base_gun.reload * cur_m.reload_mul
	var prec_pct = clampf(100.0 / (cur_m.spread_mul * cur_m.hip_spread_mul * 0.5 + cur_m.spread_mul * 0.5), 10.0, 220.0)
	var ctrl_pct = 100.0 / cur_m.recoil_mul
	var mob_pct = cur_m.ads_mul * 100.0
	return [
		{"name": "SCHADEN", "base": clampf(b_dmg / 260.0, 0.08, 1.0), "cur": clampf(c_dmg / 260.0, 0.08, 1.0), "raw": c_dmg, "text": "%d" % roundi(c_dmg)},
		{"name": "FEUERRATE", "base": clampf(b_rpm / 1100.0, 0.08, 1.0), "cur": clampf(c_rpm / 1100.0, 0.08, 1.0), "raw": c_rpm, "text": "%d/m" % roundi(c_rpm)},
		{"name": "PRÄZISION", "base": clampf(log(1.0 + b_prec * 0.14) / 3.7, 0.08, 1.0), "cur": clampf(log(1.0 + c_prec * 0.14) / 3.7, 0.08, 1.0), "raw": prec_pct, "text": "%d%%" % roundi(prec_pct)},
		{"name": "KONTROLLE", "base": clampf(b_ctrl * 0.72, 0.08, 1.0), "cur": clampf(c_ctrl * 0.72, 0.08, 1.0), "raw": ctrl_pct, "text": "%d%%" % roundi(ctrl_pct)},
		{"name": "MOBILITÄT", "base": clampf(b_mob, 0.08, 1.0), "cur": clampf(c_mob, 0.08, 1.0), "raw": mob_pct, "text": "%d%%" % roundi(mob_pct)},
		{"name": "MAGAZIN", "base": clampf(b_mag / 85.0, 0.08, 1.0), "cur": clampf(c_mag / 85.0, 0.08, 1.0), "raw": c_mag, "text": "%d · %.1fs" % [int(c_mag), c_rel]}
	]

static func write_to(config: ConfigFile, xp_map: Dictionary, loadouts_map: Dictionary, stats_map: Dictionary = {}):
	var out_xp = {}
	var out_load = {}
	var out_stats = {}
	for k in xp_map:
		var id = int(k)
		if id >= 0 and id < SPECS.size() and int(xp_map[k]) > 0:
			out_xp[str(id)] = int(xp_map[k])
	for k in loadouts_map:
		var id = int(k)
		if id >= 0 and id < SPECS.size():
			var clean = normalized_loadout(id, loadouts_map[k], level_for_xp(int(xp_map.get(id, 0))))
			if equipped_count(clean) > 0 or clean.fracture or clean.pap_skin != 1 or clean.pap_dark or clean.camo > 0 or clean.camo_set:
				out_load[str(id)] = clean
	for k in stats_map:
		var id = int(k)
		if id >= 0 and id < SPECS.size() and stats_map[k] is Dictionary:
			var row = {}
			var total = 0
			for sk in ["kills", "head_kills", "pap_kills", "boss_kills"]:
				var v = maxi(0, int(stats_map[k].get(sk, 0)))
				row[sk] = v
				total += v
			if total > 0:
				out_stats[str(id)] = row
	config.set_value("waffen", "xp", out_xp)
	config.set_value("waffen", "aufsaetze", out_load)
	config.set_value("waffen", "statistik", out_stats)

static func restore_from(config: ConfigFile) -> Dictionary:
	var xp_out = {}
	var load_out = {}
	var stats_out = {}
	var raw_xp = config.get_value("waffen", "xp", {})
	if raw_xp is Dictionary:
		for k in raw_xp:
			var id = int(k)
			if id >= 0 and id < SPECS.size():
				var v = maxi(0, int(raw_xp[k]))
				if v > 0: xp_out[id] = v
	var raw_load = config.get_value("waffen", "aufsaetze", {})
	if raw_load is Dictionary:
		for k in raw_load:
			var id = int(k)
			if id >= 0 and id < SPECS.size():
				var clean = normalized_loadout(id, raw_load[k], level_for_xp(int(xp_out.get(id, 0))))
				if equipped_count(clean) > 0 or clean.fracture or clean.pap_skin != 1 or clean.pap_dark or clean.camo > 0 or clean.camo_set:
					load_out[id] = clean
	var raw_stats = config.get_value("waffen", "statistik", {})
	if raw_stats is Dictionary:
		for k in raw_stats:
			var id = int(k)
			if id >= 0 and id < SPECS.size() and raw_stats[k] is Dictionary:
				var row = empty_stats()
				var total = 0
				for sk in ["kills", "head_kills", "pap_kills", "boss_kills"]:
					var v = maxi(0, int(raw_stats[k].get(sk, 0)))
					row[sk] = v
					total += v
				if total > 0:
					stats_out[id] = row
	return {"xp": xp_out, "loadouts": load_out, "stats": stats_out}
