extends RefCounted

# Distinct per-weapon blueprint drawings (1200x410 viewBox), showing bare
# stock configurations with iron sights only (no starter optics).
const Arsenal=preload("res://arsenal.gd")
const BLUEPRINT=preload("res://print.gdshader")
static var prints={}
const INK="e4fff6"
const FADE="82b7bc"
const STEEL="284856"
const DARK="132933"

static func path(data,fill="none",width=5,color=INK):
	return '<path d="'+data+'" fill="'+("none" if fill=="none" else "#"+fill)+'" stroke="#'+color+'" stroke-width="'+str(width)+'"/>'

static func dot(x,y,r):
	return '<circle cx="%d" cy="%d" r="%d" stroke="#c4eee5" stroke-width="3" fill="#15222a"/>'%[x,y,r]

static func stripes(x,y,count,dx,dy,lx,ly,w=3,c=FADE):
	var d=""
	for i in count:
		d+="M%d %d l%d %d "%[x+dx*i,y+dy*i,lx,ly]
	return path(d,"none",w,c)

static func irons(rx,fx,y,hooded=false):
	var s=path("M%d %d v-20 h16 v20 Z"%[rx,y],DARK,4)
	if hooded:
		s+=path("M%d %d v-24 h20 v24 M%d %d v-12"%[fx,y,fx+10,y-4],DARK,4)
		s+='<circle cx="%d" cy="%d" r="14" stroke="#%s" stroke-width="4" fill="none"/>'%[fx+10,y-16,INK]
	else:
		s+=path("M%d %d v-22 h14 v22 Z"%[fx,y],DARK,4)
	return s

static func grip_std(x,y):
	return path("M%d %d L%d %d L%d %d L%d %d L%d %d L%d %d Z"%[x,y,x-28,y+122,x-14,y+134,x+44,y+132,x+48,y+120,x+62,y],STEEL,5)+stripes(x-4,y+30,6,-4,14,32,-4,3)

static func trigger_guard(x,y):
	return path("M%d %d L%d %d Q%d %d %d %d H%d Q%d %d %d %d V%d M%d %d Q%d %d %d %d"%[x,y,x+18,y+34,x+28,y+46,x+48,y+46,x+94,x+110,y+44,x+112,y+28,y,x+52,y+10,x+42,y+26,x+58,y+30],"none",4)

static func plate(id):
	var style=Arsenal.spec(id).style
	var s=""
	match style:
		# ---- Pistols ----
		"glock":
			s+=path("M375 112 H815 V178 H375 Z",STEEL,6)
			s+=stripes(395,122,7,14,0,0,46,4)+stripes(710,122,4,14,0,0,46,4)
			s+=path("M385 178 H808 V208 H545 L515 245 H432 L385 178 Z",DARK,5)
			s+=path("M390 198 L335 352 L428 358 L480 208 Z",STEEL,6)+stripes(370,248,6,-5,16,52,-4,3)
			s+=path("M480 208 H618 L636 254 H478 Z","none",5)+path("M526 208 Q514 232 532 238")
			s+=path("M700 184 H798 V204 H700 Z",STEEL,3)+irons(390,782,112)
		"m1911":
			s+=path("M355 128 Q372 104 405 104 H830 V168 H355 Z",STEEL,6)
			s+=path("M342 150 L315 118 L345 112 L365 144 Z",DARK,5) # Hammer & beavertail
			s+=stripes(388,116,6,12,0,0,42,4)
			s+=path("M362 168 H822 V198 H362 Z",DARK,5)
			s+=path("M372 192 L322 346 L418 358 L466 198 Z",STEEL,6)
			s+=path("M364 218 L434 222 L396 332 L334 324 Z",DARK,4)+stripes(352,238,5,0,18,52,12,2)
			s+=path("M468 198 H604 Q612 244 576 244 H462 Z","none",5)+irons(380,796,104)
		"beretta":
			s+=path("M370 116 H520 V142 H735 V116 H818 V176 H370 Z",STEEL,6)
			s+=path("M512 114 H742 V146 H512 Z",DARK,4) # Exposed top chrome barrel
			s+=path("M376 176 H810 V206 H376 Z",DARK,5)
			s+=path("M388 198 L334 348 L430 356 L478 206 Z",STEEL,6)+stripes(370,242,6,-5,16,52,-4,3)
			s+=path("M482 206 H622 Q634 248 594 252 H472 Z","none",5)+irons(390,788,116)
		"revolver":
			s+=path("M336 168 Q304 198 308 320 L388 356 Q418 294 428 218 Z",STEEL,6)+stripes(326,232,5,6,18,46,10,3)
			s+=path("M402 120 H592 V236 H402 Z",DARK,6)
			s+=path("M428 134 H568 V222 H428 Z",STEEL,5)+stripes(448,144,3,38,0,0,68,6,INK) # Fluted cylinder
			s+=path("M380 120 L345 92 L372 86 L402 118 Z",DARK,4) # Spur hammer
			s+=path("M592 122 H892 V198 H592 Z",STEEL,6)+stripes(624,132,6,34,0,0,18,4)
			s+=path("M442 236 Q468 278 518 272 Q546 258 544 236","none",5)+irons(416,862,122)
		"deagle":
			s+=path("M358 98 H555 V180 H358 Z",STEEL,6)+stripes(378,108,5,14,0,0,58,4)
			s+=path("M555 98 L858 112 V186 H555 Z",DARK,6) # Massive triangular shroud
			s+=path("M568 122 H838 V158 H568 Z",STEEL,4)
			s+=path("M376 180 H852 V214 H376 Z",DARK,5)
			s+=path("M386 208 L334 356 L440 364 L486 214 Z",STEEL,6)+stripes(370,252,6,-5,16,56,-4,3)
			s+=path("M492 214 H642 L658 262 H488 Z","none",5)+irons(380,828,102)
		# ---- SMGs ----
		"mp5":
			s+=path("M118 144 H352 V166 H118 Z M118 188 H348 V206 H118 Z M94 134 H122 V276 H94 Z",DARK,6)
			s+=path("M348 126 H676 V188 H348 Z",STEEL,6)+path("M370 112 H788 V130 H370 Z",DARK,4)
			s+=path("M676 128 H892 L878 192 H676 Z",DARK,5)+stripes(706,144,6,26,0,0,34,4)
			s+=path("M892 142 H1022 V166 H892 Z",STEEL,5)+path("M856 122 V146 H876 V122 Z",DARK,4)
			s+=path("M566 188 Q576 286 626 356 L572 368 Q526 296 520 188 Z",STEEL,6)
			s+=grip_std(392,190)+trigger_guard(436,188)+irons(366,856,112,true)
		"vector":
			s+=path("M98 146 H340 V168 H138 L98 258 V276 H76 V146 Z",DARK,6)
			s+=path("M340 120 H835 V184 H340 Z",STEEL,6)
			s+=path("M542 184 H742 L722 302 H542 Z",DARK,6) # Iconic Super-V drop block
			s+=path("M582 296 L642 384 L688 370 L634 294 Z",STEEL,5) # Forward angled stick mag
			s+=path("M835 162 H952 V190 H835 Z",STEEL,5)
			s+=grip_std(390,184)+trigger_guard(434,184)+irons(368,790,120)
		"p90":
			s+=path("M122 146 H848 L882 178 V254 H728 Q686 208 618 208 H522 Q458 208 426 266 H340 L264 218 H186 L122 288 Z",STEEL,6)
			s+=path("M188 186 H312 L274 246 H166 Z",DARK,4) # Thumbhole cutout
			s+=path("M336 118 H762 V146 H336 Z",DARK,5)+stripes(366,122,14,24,0,0,18,3,INK) # Top horizontal mag
			s+=path("M882 172 H996 V196 H882 Z",STEEL,5)+irons(360,796,118)
		"mp7":
			s+=path("M132 148 H372 V166 H132 Z M108 134 H134 V266 H108 Z",DARK,6)
			s+=path("M372 120 H814 V208 H372 Z",STEEL,6)+stripes(624,142,6,26,0,0,40,4)
			s+=path("M426 208 L390 368 L452 372 L490 208 Z",DARK,6) # Grip-seated mag
			s+=path("M814 148 H948 V176 H814 Z",STEEL,5)+stripes(406,112,24,16,0,0,8,5)+irons(392,782,120)
		"bizon":
			s+=path("M112 142 H346 V166 H148 L112 248 Z",DARK,6)
			s+=path("M346 128 H714 V190 H346 Z",STEEL,6)
			s+=path("M638 190 H948 V248 H638 Z",DARK,6)+stripes(666,194,8,34,0,0,50,4,INK) # Helical cylinder mag
			s+=path("M714 140 H1022 V166 H714 Z",STEEL,5)
			s+=grip_std(392,190)+trigger_guard(436,190)+irons(372,942,128)
		"aug_smg":
			s+=path("M138 142 H764 L782 188 H652 L592 222 H138 V288 Z",STEEL,6)
			s+=path("M282 222 L248 358 L314 366 L346 222 Z",DARK,6) # Rear bullpup mag
			s+=path("M764 148 H996 V174 H764 Z",STEEL,5)+path("M658 196 L642 292 H678 L692 196 Z",DARK,5)
			s+=grip_std(486,192)+trigger_guard(532,192)+irons(348,722,126)
		# ---- Shotguns ----
		"pump":
			s+=path("M48 214 L232 162 L352 164 L378 140 H604 V212 H372 L308 228 L82 346 L58 340 Z",STEEL,6)
			s+=path("M604 140 H1120 V168 H604 Z",STEEL,5)+path("M604 172 H1022 V198 H604 Z",DARK,5)
			s+=path("M646 172 H902 V222 H646 Z",DARK,6)+stripes(672,182,12,18,0,0,32,4) # Ribbed pump
			for j in 5: s+=path("M%d 156 h22 v52 h-22 Z"%[412+j*32],"466875",3)
			s+=trigger_guard(378,214)+irons(392,1084,140)
		"origin12":
			s+=path("M76 142 H372 V192 H98 L76 286 Z",DARK,6)
			s+=path("M372 122 H692 V208 H372 Z",STEEL,6)
			s+=path("M692 124 H996 V206 H692 Z",DARK,5)+stripes(720,142,8,30,0,0,46,4)
			s+=path("M996 144 H1118 V178 H996 Z",STEEL,5)
			s+=path("M558 208 H668 V364 H558 Z",STEEL,6)+stripes(574,238,4,22,0,0,98,3) # Box mag
			s+=grip_std(392,208)+trigger_guard(436,208)+irons(392,958,122)
		"aa12":
			s+=path("M78 134 H934 V218 H78 V292 Z",STEEL,6)+path("M312 114 H796 V134 H312 Z",DARK,5)
			s+=path("M934 146 H1092 V184 H934 Z",STEEL,5)
			s+=dot(606,282,78)+dot(606,282,42) # Huge drum mag
			s+=grip_std(362,218)+trigger_guard(412,218)+irons(328,768,114)
		"double_barrel":
			s+=path("M52 216 L246 164 L356 164 L378 144 H558 V224 H364 L306 238 L84 352 L58 344 Z",STEEL,6)
			s+=path("M558 144 H1148 V174 H558 Z M558 178 H1148 V208 H558 Z",STEEL,5) # Over-under twins
			s+=path("M560 208 H840 V236 H560 Z",DARK,5)+path("M416 156 H532 V210 H416 Z",DARK,4)+irons(392,1112,144)
		"ksg":
			s+=path("M124 128 H846 V228 H124 V288 Z",STEEL,6)
			s+=path("M846 142 H986 V174 H846 Z M602 184 H958 V212 H602 Z",DARK,5)
			s+=path("M624 188 H842 V246 H624 Z",DARK,6)+stripes(648,198,10,18,0,0,38,4)
			s+=grip_std(452,226)+trigger_guard(498,226)+irons(288,808,128)
		# ---- Assault Rifles ----
		"ak47":
			s+=path("M56 144 H352 L348 194 L72 284 L52 276 Z",DARK,6)
			s+=path("M352 128 H686 V196 H352 Z",STEEL,6)
			s+=path("M686 148 H922 V202 H686 Z M686 118 H906 V142 H686 Z",DARK,5)
			s+=path("M922 146 H1124 V168 H922 Z",STEEL,5)+path("M922 126 H1038 V142 H922 Z",DARK,4)
			s+=path("M568 196 Q586 296 672 374 L738 338 Q666 278 656 196 Z",STEEL,6) # Banana mag
			s+=grip_std(392,196)+trigger_guard(436,196)+irons(526,1054,124,true)
		"scar":
			s+=path("M58 134 H364 V212 H276 L266 266 H162 L152 214 L64 268 Z",DARK,6) # Ugg-boot stock
			s+=path("M364 114 H928 V186 H364 Z",STEEL,6)+stripes(716,136,6,30,0,0,26,4)
			s+=path("M364 186 H684 V218 H364 Z",DARK,5)+path("M928 144 H1118 V170 H928 Z",STEEL,5)
			s+=path("M566 218 H652 V348 H566 Z",STEEL,6) # Straight 7.62 mag
			s+=grip_std(392,216)+trigger_guard(438,216)+irons(392,892,114)
		"ram7":
			s+=path("M126 128 H826 V218 H126 V290 Z",STEEL,6)
			s+=path("M826 150 H1026 V178 H826 Z",STEEL,5)
			s+=path("M242 218 Q248 296 296 364 L356 346 Q314 288 310 218 Z",DARK,6) # Rear bullpup mag
			s+=grip_std(492,216)+trigger_guard(538,216)+irons(318,782,128)
		"m13":
			s+=path("M88 146 H356 V168 H88 Z M88 188 H344 V206 H88 Z M66 136 H94 V276 H66 Z",DARK,6)
			s+=path("M356 126 H692 V198 H356 Z",STEEL,6)
			s+=path("M692 122 H1022 V194 H692 Z",DARK,6)+stripes(720,134,9,28,0,0,48,4,INK) # Thick shroud
			s+=path("M1022 146 H1118 V172 H1022 Z",STEEL,5)
			s+=path("M560 198 Q576 286 632 356 L692 332 Q646 276 642 198 Z",STEEL,6)
			s+=grip_std(394,198)+trigger_guard(440,198)+irons(392,986,122)
		"kilo":
			s+=path("M64 138 H348 V192 H102 L64 274 Z",DARK,6)
			s+=path("M348 126 H694 V196 H348 Z",STEEL,6)
			s+=path("M694 128 H948 V186 H694 Z",DARK,5)+stripes(720,144,7,30,0,0,26,4)
			s+=path("M948 146 H1126 V170 H948 Z",STEEL,5)
			s+=path("M564 196 Q582 284 636 356 L696 332 Q648 274 644 196 Z",STEEL,6)
			s+=grip_std(392,196)+trigger_guard(436,196)+irons(388,912,126)
		"m4":
			s+=path("M58 136 H348 V194 H96 L58 278 Z",STEEL,6)
			s+=path("M348 124 H684 V198 H348 Z",STEEL,6)
			s+=path("M684 126 H932 V190 H684 Z",DARK,5)+stripes(706,142,8,26,0,0,34,4)
			s+=path("M932 146 H1122 V170 H932 Z",STEEL,5)+path("M948 146 L970 86 H990 V146 Z",DARK,5) # A-frame sight
			s+=path("M562 198 Q582 286 638 358 L698 332 Q648 274 644 198 Z",STEEL,6)
			s+=grip_std(392,198)+trigger_guard(436,198)+irons(390,962,124)
		# ---- Snipers ----
		"kar98":
			s+=path("M42 272 L46 168 H366 L396 142 H946 V186 H430 L348 206 L82 282 Z",STEEL,6)
			s+=path("M946 146 H1156 V170 H946 Z",STEEL,5)+path("M594 142 V192 M792 142 V192","none",5)
			s+=dot(486,164,9)+path("M486 164 L468 206","none",5)+irons(526,1124,142)
		"ax50":
			s+=path("M48 124 H338 V212 H96 L48 278 Z",DARK,6)+path("M282 212 L338 268","none",5)
			s+=path("M338 122 H848 V192 H338 Z",STEEL,6)+stripes(624,138,7,28,0,0,36,4)
			s+=path("M848 144 H1082 V170 H848 Z",STEEL,5)+path("M1082 128 H1164 V186 H1082 Z",DARK,6) # Tank brake
			s+=path("M542 192 H648 V292 H542 Z",DARK,6)+grip_std(390,192)+trigger_guard(434,192)+irons(372,812,122)
		"hdr":
			s+=path("M56 128 H892 V202 H356 L112 286 H56 Z",STEEL,6)
			s+=path("M142 178 H278 L254 226 H142 Z",DARK,4) # Thumbhole
			s+=path("M892 146 H1136 V172 H892 Z",STEEL,5)+path("M558 202 H666 V302 H558 Z",DARK,6)
			s+=grip_std(390,202)+trigger_guard(434,202)+irons(378,864,128)
		"ebr14":
			s+=path("M62 144 H378 V206 H98 L62 282 Z",DARK,6)
			s+=path("M378 134 H928 V186 H378 Z",STEEL,6)+stripes(672,144,8,28,0,0,28,4)
			s+=path("M928 146 H1148 V170 H928 Z M716 186 H1014 V204 H716 Z",DARK,5)
			s+=path("M556 186 Q568 256 606 312 L662 296 Q628 248 624 186 Z",STEEL,6)
			s+=grip_std(394,186)+trigger_guard(438,186)+irons(392,1096,134,true)
		# ---- LMGs ----
		"m249":
			s+=path("M56 138 H344 V196 H96 L56 276 Z",DARK,6)
			s+=path("M344 114 H736 V206 H344 Z",STEEL,6)+path("M646 92 H764 V114 H646 Z",DARK,4) # Carry handle
			s+=path("M736 132 H968 V192 H736 Z",DARK,5)+path("M968 146 H1138 V174 H968 Z",STEEL,5)
			s+=path("M748 192 L958 228","none",6) # Folded bipod
			s+=path("M544 206 H722 V352 H544 Z",STEEL,6)+stripes(570,236,6,22,0,0,84,3)
			s+=grip_std(390,206)+trigger_guard(434,206)+irons(372,1062,114)
		"pkm":
			s+=path("M66 136 H344 V170 L108 264 Z",DARK,6)
			s+=path("M344 118 H736 V206 H344 Z",STEEL,6)
			s+=path("M736 144 H1048 V174 H736 Z",STEEL,5)+path("M1048 144 L1154 126 V192 L1048 174 Z",DARK,6) # Cone hider
			s+=path("M546 206 H712 L688 358 H546 Z",STEEL,6)+path("M1006 116 H1026 V148 H1006 Z",DARK,4)
			s+=grip_std(392,206)+trigger_guard(436,206)+irons(382,1008,118)
		"holger":
			s+=path("M64 138 H348 V198 H96 L64 276 Z",DARK,6)
			s+=path("M348 118 H942 V198 H348 Z",STEEL,6)+stripes(706,140,7,30,0,0,40,4)
			s+=path("M942 146 H1126 V174 H942 Z",STEEL,5)
			s+=dot(584,264,58)+dot(664,264,58) # Twin-drum Beta-C mag!
			s+=grip_std(392,198)+trigger_guard(436,198)+irons(390,912,118)
		# ---- Specials ----
		"railgun":
			s+=path("M78 136 H362 V202 H98 L78 278 Z",DARK,6)
			s+=path("M362 118 H718 V208 H362 Z",STEEL,6)
			s+=path("M718 122 H1118 V150 H718 Z M718 172 H1118 V200 H718 Z",STEEL,6) # Twin parallel rails
			s+=path("M718 154 H1110 V168 H718 Z",INK,2)
			s+=stripes(752,118,5,68,0,0,84,8,FADE)+grip_std(394,206)+trigger_guard(438,206)+irons(388,1068,118)
		"needler":
			s+=path("M84 140 H364 V206 H96 L84 276 Z",DARK,6)
			s+=path("M364 126 H954 V212 H364 Z",STEEL,6)+path("M954 140 H1126 V196 H954 Z",DARK,5)
			s+=stripes(448,124,7,34,0,22,-54,8,INK) # Top crystal needle rack
			s+=grip_std(392,208)+trigger_guard(436,208)+irons(388,918,126)
		"flak":
			s+=path("M66 138 H344 V204 H96 L66 280 Z",DARK,6)
			s+=path("M344 122 H728 V214 H344 Z",STEEL,6)
			s+=path("M728 130 H1022 V204 H728 Z",DARK,6)+stripes(758,124,4,60,0,0,88,10,FADE)
			s+=path("M1022 130 L1146 106 V228 L1022 204 Z",STEEL,6) # Flared bell muzzle
			s+=dot(618,268,68)+dot(618,268,36)+grip_std(392,212)+trigger_guard(436,212)+irons(372,988,122)
	return s

static func material(id,pattern,vintage=false):
	var key=str(id)+("_v" if vintage else "")
	if prints.has(key): return prints[key]
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="410" viewBox="0 0 1200 410"><g stroke-linejoin="round" stroke-linecap="round">'
	svg+=plate(id)+'</g></svg>'
	var image=Image.new()
	if image.load_svg_from_string(svg)!=OK:
		push_error("Cannot draw wall plate "+str(id))
		return null
	image.generate_mipmaps()
	var mat=ShaderMaterial.new()
	mat.shader=BLUEPRINT
	mat.set_shader_parameter("drawing",ImageTexture.create_from_image(image))
	mat.set_shader_parameter("grain",pattern)
	mat.set_shader_parameter("vintage",vintage)
	prints[key]=mat
	return mat
