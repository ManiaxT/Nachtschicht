extends RefCounted

# Mouse buttons use negative values so keyboard codes remain unambiguous.
const DEFAULTS={
	"forward":KEY_W,"back":KEY_S,"left":KEY_A,"right":KEY_D,
	"sprint":KEY_SHIFT,"jump":KEY_SPACE,"slide":KEY_C,"slide2":KEY_CTRL,"use":KEY_E,
	"map":KEY_M,"dash":KEY_Q,"pulse":KEY_G,
	"fire":-MOUSE_BUTTON_LEFT,"aim":-MOUSE_BUTTON_RIGHT,"reload":KEY_R,"inspect":KEY_I,
	"strike":KEY_F,"blade":KEY_3,"swap":KEY_X,"first":KEY_1,"second":KEY_2,
	"mod":KEY_T,"fullscreen":KEY_F11,"ping":-MOUSE_BUTTON_MIDDLE,"team":KEY_TAB
}
const NAMES={
	"forward":"Vorwärts","back":"Rückwärts","left":"Links","right":"Rechts",
	"sprint":"Sprinten","jump":"Springen / Bunny-Hop","slide":"Rutschen","slide2":"Rutschen · alternativ",
	"use":"Benutzen / Kaufen","map":"Karte halten","dash":"Dash","pulse":"Schockwelle",
	"fire":"Feuern / Hieb","aim":"Zielen / Stich","reload":"Nachladen","inspect":"Waffe inspizieren",
	"strike":"Schneller Hieb","blade":"Messer ziehen","swap":"Waffe wechseln",
	"first":"Waffenplatz 1","second":"Waffenplatz 2","mod":"Schmiedeelement","fullscreen":"Vollbild",
	"ping":"Ziel markieren","team":"Teamübersicht halten"
}
const SPECIAL={-1:"Maus links",-2:"Maus rechts",-3:"Maus Mitte",-8:"Maus 4",-9:"Maus 5",
	KEY_SHIFT:"Umschalt",KEY_CTRL:"Strg",KEY_SPACE:"Leertaste",KEY_ENTER:"Enter",
	KEY_TAB:"Tab",KEY_BACKSPACE:"Rücktaste",KEY_DELETE:"Entf",KEY_UP:"↑",KEY_DOWN:"↓",KEY_LEFT:"←",KEY_RIGHT:"→"}
var keys=DEFAULTS.duplicate()
var sens=1.0
var aim=0.6
var capture=""
var note=""

func restore(config):
	sens=clampf(config.get_value("option","maus",1.0),0.1,4.0)
	aim=clampf(config.get_value("option","zielen",0.6),0.1,1.5)
	var saved=config.get_value("option","tasten",{})
	keys=DEFAULTS.duplicate()
	if not saved is Dictionary: return
	for action in keys:
		var code=saved.get(action,0)
		if action=="map" and code==KEY_TAB and not saved.has("team") and not KEY_M in saved.values(): continue
		# Migrate the former default Q binding, preserving custom keys.
		if action=="swap" and code==KEY_Q and not saved.has("dash"): continue
		if code is int and valid(code): bind(action,code)
	note=""

func write_to(config):
	config.set_value("option","maus",sens)
	config.set_value("option","zielen",aim)
	config.set_value("option","tasten",keys.duplicate())

func reset():
	keys=DEFAULTS.duplicate()
	sens=1.0
	aim=0.6
	note="Standardbelegung wiederhergestellt"

func valid(code):
	return (code>0 and code!=KEY_ESCAPE and code!=KEY_UNKNOWN) or code in [-1,-2,-3,-8,-9]

func bind(action,code):
	if not valid(code):
		note="Andere Taste oder Maustaste wählen"
		return
	var other=keys.find_key(code)
	if other!=null and other!=action:
		keys[other]=keys[action]
		note="Getauscht mit „"+NAMES[other]+"“"
	else: note="Gespeichert"
	keys[action]=code
	capture=""

func label(action):
	var k=keys[action]
	if SPECIAL.has(k): return SPECIAL[k]
	return OS.get_keycode_string(k)

func held(action):
	var k=keys[action]
	return Input.is_mouse_button_pressed(-k) if k<0 else Input.is_key_pressed(k)

func look_scale(zoom):
	return sens*(aim if zoom else 1.0)

func adjust(id,value):
	if id=="sens": sens=clampf(snappedf(value,0.05),0.1,4.0)
	else: aim=clampf(snappedf(value,0.05),0.1,1.5)
	note=""
