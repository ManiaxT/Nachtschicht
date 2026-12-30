extends RefCounted

# Legacy outfits use (helmet, suit, gear colour). New outfits keep the first
# two fields and carry four 7-bit pattern/colour pairs in the third field.
const CUSTOM=1<<28
const PARTS=["Helm","Jacke","Hose","Weste"]
const PATTERNS=["Uni","Wald","Digital","Splitter","Streifen","Fleck"]
const NAMES=["Oliv","Salbei","Moos","Tanne","Sand","Lehm","Rost","Weinrot",
	"Schnee","Nebel","Schiefer","Graphit","Nacht","Marine","Petrol","Ocker"]
const COLORS=["696650","859077","556438","304d40","c19a6c","886846","ad523b","773442",
	"c4cbd0","919b9c","606675","393e44","202730","40516a","327974","b17a32"]
const GEAR=[0,4,10,6,14]
const BASES=[0,8,13,3,5]
const PRINTS=[1,5,2,4,3]
const SHADE_COUNT=16
const MATERIAL=20
const RIGID=30

static func valid(code):
	if code>=0 and code<GEAR.size(): return true
	if code<CUSTOM or code>=CUSTOM*2: return false
	for i in 4:
		if ((code>>(7*i))&127)>=PATTERNS.size()*SHADE_COUNT: return false
	return true

static func pair(look,part):
	if look.z>=CUSTOM: return (look.z>>(7*part))&127
	match part:
		0: return PRINTS[look.y]*16+GEAR[look.z]
		3: return GEAR[look.z]
		_: return PRINTS[look.y]*16+BASES[look.y]

static func pattern(look,part):
	return pair(look,part)>>4

static func shade(look,part):
	return pair(look,part)&15

static func dye(look,part):
	return COLORS[shade(look,part)]

static func change(look,part,design,color):
	if part<0 or part>3 or design<0 or design>=PATTERNS.size() or color<0 or color>=COLORS.size(): return look
	var code=CUSTOM
	for i in 4:
		var value=design*16+color if i==part else pair(look,i)
		code|=value<<(i*7)
	return Vector3i(look.x,look.y,code)

# Encode UVs in the unposed mesh, so the print follows the cloth through a bend.
static func coordinates(points,sleeve=false):
	var result=PackedVector2Array()
	result.resize(points.size())
	for i in points.size():
		var v=points[i]
		result[i]=Vector2(v.x+.73*v.y,v.z) if sleeve else Vector2(v.x+.74*v.z,v.y)
	return result

# Only the active four pairs are sent to peers. Remember the other choices locally.
static func memory(saved=null):
	var count=PARTS.size()*PATTERNS.size()
	if saved is PackedInt32Array and saved.size()==count:
		var valid_values=true
		for v in saved:
			if v< -1 or v>=COLORS.size(): valid_values=false
		if valid_values: return saved.duplicate()
	var prefs=PackedInt32Array()
	prefs.resize(count)
	prefs.fill(-1)
	return prefs
