extends RefCounted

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

const SPECS = [
	# Pistolen (0..4)
	{"style":"glock","tag":"Taktik-Pistole (X16)","body":"242a30","upper":"363e46","accent":"6d7882","furniture":"1b1f23","trim":"c49b57","wood":false,"bullpup":false},
	{"style":"m1911","tag":"Klassik .45 (1911)","body":"5b6268","upper":"8a9298","accent":"c99c58","furniture":"744127","trim":"d2a85f","wood":true,"bullpup":false},
	{"style":"beretta","tag":"Offener Schlitten (M9)","body":"232c35","upper":"2b3744","accent":"9ca8b0","furniture":"1c2024","trim":"78a8a0","wood":false,"bullpup":false},
	{"style":"revolver","tag":"Schwerer Revolver (.357)","body":"606870","upper":"78818a","accent":"c99a54","furniture":"6a371f","trim":"d1a050","wood":true,"bullpup":false},
	{"style":"deagle","tag":"Großkaliber (.50 GS)","body":"202428","upper":"a2aab0","accent":"d8a454","furniture":"191c20","trim":"d5a454","wood":false,"bullpup":false},
	# SMGs (5..10)
	{"style":"mp5","tag":"Kompakt-MP (MP5)","body":"1f252b","upper":"2c333b","accent":"7f8b92","furniture":"1b1f23","trim":"b58c52","wood":false,"bullpup":false},
	{"style":"vector","tag":"Schnellfeuer-MP (Vector)","body":"262b31","upper":"343a42","accent":"c98241","furniture":"1d2126","trim":"d88e46","wood":false,"bullpup":false},
	{"style":"p90","tag":"Bullpup-PDW (P90)","body":"343d38","upper":"424d46","accent":"b28a48","furniture":"282f2b","trim":"73b8a6","wood":false,"bullpup":true},
	{"style":"mp7","tag":"Taktik-PDW (MP7)","body":"293036","upper":"3b444c","accent":"7a9aa6","furniture":"1e2328","trim":"9fb0b5","wood":false,"bullpup":false},
	{"style":"bizon","tag":"Helix-MP (PP-19 Bizon)","body":"25292c","upper":"353b40","accent":"9c6d42","furniture":"202427","trim":"c38b4e","wood":false,"bullpup":false},
	{"style":"aug_smg","tag":"Bullpup-MP (AUG-9)","body":"5e5744","upper":"2c3238","accent":"b89a64","furniture":"4d4738","trim":"85b59f","wood":false,"bullpup":true},
	# Schrotflinten (11..15)
	{"style":"pump","tag":"Pump-Action (M680)","body":"23282d","upper":"353c44","accent":"c9974c","furniture":"7c4024","trim":"cfa054","wood":true,"bullpup":false},
	{"style":"origin12","tag":"Kastenmagazin (Origin 12)","body":"222930","upper":"36404a","accent":"82a8b2","furniture":"1d2125","trim":"8eb5be","wood":false,"bullpup":false},
	{"style":"aa12","tag":"Trommel-Schrot (JAK-12)","body":"3b423c","upper":"4a534b","accent":"c48745","furniture":"2b302c","trim":"c98d4c","wood":false,"bullpup":false},
	{"style":"double_barrel","tag":"Doppelflinte (725)","body":"2c3035","upper":"434950","accent":"d1a154","furniture":"7a3e22","trim":"d4a659","wood":true,"bullpup":false},
	{"style":"ksg","tag":"Doppelrohr-Bullpup (KSG)","body":"645947","upper":"2b3137","accent":"b89868","furniture":"4f4638","trim":"74b8a8","wood":false,"bullpup":true},
	# Sturmgewehre (16..21)
	{"style":"m4","tag":"Taktik-Karabiner (M4A1)","body":"293037","upper":"39424b","accent":"8f7d63","furniture":"6c5e4a","trim":"b8965d","wood":false,"bullpup":false},
	{"style":"ak47","tag":"Sturmgewehr (AK-47)","body":"23272b","upper":"32373d","accent":"b88a4a","furniture":"7c3b21","trim":"c6914b","wood":true,"bullpup":false},
	{"style":"scar","tag":"Schweres Gewehr (SCAR-H)","body":"282c30","upper":"9c8564","accent":"b8a07c","furniture":"8c7656","trim":"c5a468","wood":false,"bullpup":false},
	{"style":"kilo","tag":"M-LOK Gewehr (Kilo 141)","body":"2b333a","upper":"454f57","accent":"74afa4","furniture":"23282d","trim":"7ec2b4","wood":false,"bullpup":false},
	{"style":"ram7","tag":"Bullpup-Gewehr (RAM-7)","body":"434d3e","upper":"262c28","accent":"a6976c","furniture":"363f32","trim":"89c4a6","wood":false,"bullpup":true},
	{"style":"m13","tag":"Spezial-Karabiner (M13)","body":"1e2328","upper":"2b323a","accent":"b7824b","furniture":"1a1e22","trim":"c89054","wood":false,"bullpup":false},
	# Präzision (22..25)
	{"style":"ax50","tag":"Anti-Materiel (AX-50)","body":"786953","upper":"23282d","accent":"b89864","furniture":"5c503f","trim":"caa468","wood":false,"bullpup":false},
	{"style":"kar98","tag":"Repetiergewehr (Kar98k)","body":"6b3a20","upper":"242a31","accent":"b68e4d","furniture":"6b3a20","trim":"c59b56","wood":true,"bullpup":false},
	{"style":"hdr","tag":"Langstrecken-Sniper (HDR)","body":"2d3439","upper":"46504b","accent":"8aa69e","furniture":"22282b","trim":"7cc2b5","wood":false,"bullpup":false},
	{"style":"ebr14","tag":"Taktik-DMR (EBR-14)","body":"5b646b","upper":"2c333a","accent":"a8b2b8","furniture":"32383e","trim":"c69a57","wood":false,"bullpup":false},
	# MG (26..28)
	{"style":"m249","tag":"Gurt-MG (Bruen Mk9)","body":"2b3238","upper":"3b444c","accent":"c7954b","furniture":"4a513e","trim":"d2a052","wood":false,"bullpup":false},
	{"style":"pkm","tag":"Schweres MG (PKM)","body":"333b37","upper":"444d48","accent":"c99249","furniture":"6d3d22","trim":"cc964d","wood":true,"bullpup":false},
	{"style":"holger","tag":"Doppeltrommel-MG (Holger)","body":"22272c","upper":"343c44","accent":"938268","furniture":"292e34","trim":"a69375","wood":false,"bullpup":false},
	# Spezial (29..31)
	{"style":"railgun","tag":"Impuls-Railgun (Tempest)","body":"242e38","upper":"374552","accent":"52e6ff","furniture":"1d252d","trim":"d29c4a","wood":false,"bullpup":false},
	{"style":"needler","tag":"Nadelkarabiner (Sturm)","body":"2b2834","upper":"3e394a","accent":"ff8247","furniture":"211f28","trim":"6ee5d8","wood":false,"bullpup":false},
	{"style":"flak","tag":"Flak-Werfer (Donner)","body":"373330","upper":"4b4440","accent":"e07b3a","furniture":"292523","trim":"d49a4e","wood":false,"bullpup":false}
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
	return {"optic": 0, "muzzle": 0, "underbarrel": 0, "magazine": 0, "stock": 0, "ammo": 0}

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
	var pistol = group == 0
	var out = []
	match slot:
		"optic":
			out.append(_opt(0, "Kimme & Korn", 1, "Standard-Visierung\nSchnellstes Zielen"))
			out.append(_opt(1, "Reflexvisier", 4 if group == 4 else 2, "Offenes Rotpunktvisier\n-8 % Streuung", {"spread_mul": 0.92, "has_glass": true}))
			if group != 4:
				out.append(_opt(2, "Holo-Visier", 6 if group in [0, 2] else 5, "Gepanzertes Ringvisier\n-14 % Streuung · -4 % ADS", {"spread_mul": 0.86, "ads_mul": 0.96, "has_glass": true}))
			if group in [1, 3, 4, 5, 6]:
				out.append(_opt(3, "Taktik-Optik 2×", 8 if group == 1 else 7, "2× Vergrößerung\n-20 % Streuung · +8 % Kopf", {"spread_mul": 0.80, "head_mul": 1.08, "ads_mul": 0.92, "zoom_fov": 50.0, "has_glass": true}))
			if group in [3, 4, 5, 6]:
				out.append(_opt(4, "Zielfernrohr 4×", 2 if group == 4 else 9, "Scharfschützen-Optik\n-28 % Streuung · +15 % Kopf", {"spread_mul": 0.72, "head_mul": 1.15, "ads_mul": 0.85, "zoom_fov": 42.0, "has_glass": true, "has_scope": true}))
		"muzzle":
			out.append(_opt(0, "Standard", 1, "Werks-Mündung\nKeine Modifikation"))
			out.append(_opt(1, "Kompensator", 3, "-20 % Rückstoß\n-10 % Streuung", {"recoil_mul": 0.80, "spread_mul": 0.90}))
			out.append(_opt(2, "Schalldämpfer", 6, "Gedämpft · -14 % Streuung\n+10 % Fernschaden", {"spread_mul": 0.86, "long_dmg_mul": 1.10, "recoil_mul": 0.90, "suppressed": true}))
			out.append(_opt(3, "Schwere Bremse", 9, "+10 % Schaden · -22 % Streuung\n+1 Durchschlag", {"dmg_mul": 1.10, "spread_mul": 0.78, "pierce_add": 1, "ads_mul": 0.94}))
			out.append(_opt(4, "Wirbeldämpfer", 35, "-35 % Rückstoß · gedämpft\n+12 % Feuerrate · -10 % ADS", {"suppressed":true,"recoil_mul":.65,"rpm_mul":1.12,"ads_mul":.9}))
		"underbarrel":
			out.append(_opt(0, "Standard", 1, "Freie Unterlaufschiene" if pistol else "Freier Handschutz"))
			if pistol:
				out.append(_opt(1, "Kompakt-Laser", 4, "-24 % Hüftstreuung\n+15 % ADS-Tempo", {"hip_spread_mul": 0.76, "ads_mul": 1.15, "has_laser": true}))
				out.append(_opt(2, "Laufgewicht", 7, "-25 % Rückstoß\n-15 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.85}))
				out.append(_opt(3, "Taktik-Laser Pro", 10, "-32 % Hüftstreuung · +20 % ADS\n-10 % Streuung", {"hip_spread_mul": 0.68, "ads_mul": 1.20, "spread_mul": 0.90, "has_laser": true}))
			else:
				out.append(_opt(1, "Angewink. Griff", 4, "+20 % ADS-Tempo\n-10 % Streuung", {"ads_mul": 1.20, "spread_mul": 0.90}))
				out.append(_opt(2, "Vertikalgriff", 7, "-25 % Rückstoß\n-16 % Streuung", {"recoil_mul": 0.75, "spread_mul": 0.84}))
				out.append(_opt(3, "PEQ-Taktik-Laser", 10, "-30 % Hüftstreuung · +18 % ADS\nSichtbarer Laserstrahl", {"hip_spread_mul": 0.70, "ads_mul": 1.18, "has_laser": true}))
		"magazine":
			out.append(_opt(0, "Standard-Magazin", 1, "Werks-Kapazität\nNormales Nachladen"))
			out.append(_opt(1, "Schnellmagazin", 3, "-22 % Nachladezeit\nSchneller Wechsel", {"reload_mul": 0.78}))
			out.append(_opt(2, "Erw. Magazin", 6, "+35 % Magazin · +20 % Reserve\n+6 % Nachladezeit", {"mag_mul": 1.35, "reserve_mul": 1.20, "reload_mul": 1.06}))
			out.append(_opt(3, "Trommel-Magazin", 8, "+50 % Magazin · +25 % Reserve\n-10 % Nachladezeit", {"mag_mul": 1.50, "reserve_mul": 1.25, "reload_mul": 0.90}))
		"stock":
			out.append(_opt(0, "Standard", 1, "Werks-Griff & Schaft"))
			out.append(_opt(1, "Gummigriff", 4, "+22 % ADS-Tempo\n-8 % Rückstoß", {"ads_mul": 1.22, "recoil_mul": 0.92}))
			if pistol:
				out.append(_opt(2, "Leichter Schlitten", 5, "+8 % Feuerrate · +18 % ADS\n+12 % Zieltempo", {"rpm_mul": 1.08, "ads_mul": 1.18, "ads_move_mul": 1.12}))
				out.append(_opt(3, "Match-Abzug", 8, "+10 % Kopf · -18 % Rückstoß\n-12 % Streuung", {"head_mul": 1.10, "recoil_mul": 0.82, "spread_mul": 0.88}))
			else:
				out.append(_opt(2, "Skelett-Schaft", 5, "+22 % ADS · +18 % Zieltempo\n+5 % Feuerrate", {"ads_mul": 1.22, "ads_move_mul": 1.18, "rpm_mul": 1.05}))
				out.append(_opt(3, "Taktik-Schaft", 8, "-22 % Rückstoß · -14 % Streuung\n+10 % Kopfschaden", {"recoil_mul": 0.78, "spread_mul": 0.86, "head_mul": 1.10}))
			if pistol:
				out.append(_opt(4,"Akimbo",12,"Zwei Pistolen · +70 % Feuerrate\nDoppelmagazin · nur Hüftfeuer\n+55 % Hüftstreuung",{"mag_mul":2.,"rpm_mul":1.7,"hip_spread_mul":1.55,"reload_mul":1.25}))
			else:
				out.append(_opt(4,"Sturmgriff",12,"-25 % Hüftstreuung\n+20 % Zieltempo · +8 % Feuerrate",{"hip_spread_mul":.75,"ads_move_mul":1.2,"rpm_mul":1.08}))
		"ammo":
			out.append(_opt(0,"Standard",1,"Normale Munition"))
			out.append(_opt(1,"Hohlspitz",15,"+28 % Kopfschaden",{"head_mul":1.28}))
			out.append(_opt(2,"Hartkern",25,"+2 Durchschlag\n+8 % Rückstoß",{"pierce_add":2,"recoil_mul":1.08}))
			out.append(_opt(3,"Hochgeschwindigkeit",45,"+35 % Fernschaden\n-15 % Streuung",{"long_dmg_mul":1.35,"spread_mul":.85}))
			out.append(_opt(4,"Überdruck",70,"+22 % Schaden\n+12 % Rückstoß",{"dmg_mul":1.22,"recoil_mul":1.12}))
			out.append(_opt(5,"Meisterladung",100,"+25 % Schaden · +1 Durchschlag\n+15 % Reserve",{"dmg_mul":1.25,"pierce_add":1,"reserve_mul":1.15}))
	return out

static func option_by_id(id: int, slot: String, opt_id: int) -> Dictionary:
	var opts = options_for(id, slot)
	for o in opts:
		if o.id == opt_id: return o
	return opts[0]

static func normalized_loadout(id: int, raw: Dictionary, max_lvl: int = MAX_LEVEL) -> Dictionary:
	var clean = empty_loadout()
	if not (raw is Dictionary): return clean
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
	return [
		{"name": "SCHADEN", "base": clampf(b_dmg / 260.0, 0.08, 1.0), "cur": clampf(c_dmg / 260.0, 0.08, 1.0), "text": "%d" % roundi(c_dmg)},
		{"name": "FEUERRATE", "base": clampf(b_rpm / 1100.0, 0.08, 1.0), "cur": clampf(c_rpm / 1100.0, 0.08, 1.0), "text": "%d/m" % roundi(c_rpm)},
		{"name": "PRÄZISION", "base": clampf(log(1.0 + b_prec * 0.14) / 3.7, 0.08, 1.0), "cur": clampf(log(1.0 + c_prec * 0.14) / 3.7, 0.08, 1.0), "text": "%d%%" % roundi(clampf(100.0 / (cur_m.spread_mul * cur_m.hip_spread_mul * 0.5 + cur_m.spread_mul * 0.5), 10.0, 220.0))},
		{"name": "KONTROLLE", "base": clampf(b_ctrl * 0.72, 0.08, 1.0), "cur": clampf(c_ctrl * 0.72, 0.08, 1.0), "text": "%d%%" % roundi(100.0 / cur_m.recoil_mul)},
		{"name": "MOBILITÄT", "base": clampf(b_mob, 0.08, 1.0), "cur": clampf(c_mob, 0.08, 1.0), "text": "%d%%" % roundi(cur_m.ads_mul * 100.0)},
		{"name": "MAGAZIN", "base": clampf(b_mag / 85.0, 0.08, 1.0), "cur": clampf(c_mag / 85.0, 0.08, 1.0), "text": "%d · %.1fs" % [int(c_mag), c_rel]}
	]

static func write_to(config: ConfigFile, xp_map: Dictionary, loadouts_map: Dictionary):
	var out_xp = {}
	var out_load = {}
	for k in xp_map:
		var id = int(k)
		if id >= 0 and id < SPECS.size() and int(xp_map[k]) > 0:
			out_xp[str(id)] = int(xp_map[k])
	for k in loadouts_map:
		var id = int(k)
		if id >= 0 and id < SPECS.size():
			var clean = normalized_loadout(id, loadouts_map[k], level_for_xp(int(xp_map.get(id, 0))))
			if equipped_count(clean) > 0:
				out_load[str(id)] = clean
	config.set_value("waffen", "xp", out_xp)
	config.set_value("waffen", "aufsaetze", out_load)

static func restore_from(config: ConfigFile) -> Dictionary:
	var xp_out = {}
	var load_out = {}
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
				if equipped_count(clean) > 0:
					load_out[id] = clean
	return {"xp": xp_out, "loadouts": load_out}
