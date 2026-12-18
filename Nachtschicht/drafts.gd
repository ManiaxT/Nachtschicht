extends RefCounted

# Original vector plates for the armoury. Each drawing uses a 1200 by 410
# viewBox. Generate mipmaps once, so the fine ink strokes survive oblique views.
const BLUEPRINT=preload("res://print.gdshader")
static var prints={}
const STOCK="M53 135 Q48 135 48 142 L44 276 Q44 290 58 287 L98 278 L248 199 L308 196 L321 186 L380 186 L380 145 L297 145 L286 131 L78 131 L70 137 Z"
const STOCK_LINES="M69 137 L63 277 M94 145 H280 L294 160 H347 M289 182 H232 L99 251 H85 L88 172 H203 M121 201 L168 196 L114 224 H103 Z M242 155 L267 155 L260 168 H234 Z M312 146 V185 M330 146 V185"
const GUARD="M442 192 L463 221 Q474 238 494 238 H548 Q566 235 568 218 V184 M499 203 Q488 220 506 225"
const GRIP="M411 192 Q421 213 408 235 L373 314 L383 325 L449 324 L454 315 L449 305 L478 228 L473 199 Z"
const UPPER="M341 139 H357 L361 124 H390 L397 107 H669 L680 120 H742 V182 L663 186 L653 212 L564 221 L550 205 H484 L474 215 H413 L397 196 H349 L342 174 Z"
const RECEIVER="M356 168 H660 L682 153 H722 M393 123 H633 L655 143 L639 156 H488 M501 134 H615 V146 H501 Z M383 174 L418 177 L426 189 H400 M450 183 L471 193 M581 182 H631 V198 H581 Z M461 121 V155 M702 132 V165"
const REFLEX="M429 105 V88 H451 L458 71 Q460 43 482 41 H519 L530 81 H546 V104 Z"
const DOT="M419 92 V57 H447 L458 66 H526 V57 H568 V94 H541 L527 86 H458 L449 92 Z M450 93 V110 H541 V92"
const SCOPE="M295 91 V40 H361 L383 51 H499 V33 H535 V51 H601 L648 32 H724 V98 H648 L601 81 H536 V90 H501 V81 H385 L363 92 Z"
const BARREL="M911 137 H1058 V129 H1145 V168 H1059 V162 H910 Z"
const SHOTGUN="M44 210 L48 195 L226 158 L282 173 L348 160 L369 139 H416 V127 H471 V139 H1026 L1040 126 H1059 V140 H1069 V134 H1147 V164 H991 V186 H909 V201 H649 L629 214 H567 L547 231 H409 L386 217 L330 222 Q302 225 309 251 L327 273 L291 285 L247 247 L80 347 L59 343 Z"
const INK="e4fff6"
const FADE="82b7bc"
const STEEL="284856"
const DARK="132933"

static func path(data,fill="none",width=4,color=INK):
	return '<path d="'+data+'" fill="'+("none" if fill=="none" else "#"+fill)+'" stroke="#'+color+'" stroke-width="'+str(width)+'"/>'

static func dot(x,y,r):
	return '<circle cx="%d" cy="%d" r="%d" stroke="#c4eee5" stroke-width="3" fill="#15222a"/>'%[x,y,r]

static func stripes(x,y,count,dx,dy,len_x,len_y,w=3,c=FADE):
	var d=""
	for i in count:
		d+="M%d %d l%d %d "%[x+dx*i,y+dy*i,len_x,len_y]
	return path(d,"none",w,c)

static func plate(group):
	if group==2:
		var s=path(SHOTGUN,STEEL,6)
		s+=path("M69 196 L88 340 M94 215 L227 177 L276 190 L233 188 L116 267 M353 162 L356 214 M379 194 H576 M397 227 L391 243 Q389 262 415 262 H465 Q477 262 481 230 M438 234 Q428 248 445 252 M583 156 H1072 M615 163 V211 M1075 137 V164 M991 164 V186 M923 174 H979")
		s+=path("M644 175 H913 L923 207 Q919 226 884 227 H676 Q651 227 640 207 Z",DARK,5)
		s+=stripes(677,186,15,14,0,-4,30,4)
		s+=stripes(1089,143,4,14,0,0,14)
		s+=stripes(99,296,12,10,-6,16,-24,3)
		s+=path("M403 160 H569 V219 H404 Z",DARK)
		for j in 5:
			var x=416+j*32
			s+=path("M%d 157 h20 v54 h-20 Z M%d 166 h20"%[x,x],"466875",3)
		s+=dot(378,210,6)+dot(593,186,7)
		return s
	var small=group==1
	var d=path(BARREL,STEEL,5)
	d+=stripes(1083,138,4,15,0,-4,21,5)
	d+=path("M1059 136 V159 M1038 137 V162")
	if small:
		d+=path("M108 143 H352 V166 H311 L122 273 V289 H88 V133 H108 Z",DARK,6)
		d+=path("M121 167 H258 L121 245 Z M101 158 V270")
		d+=path("M565 205 L637 201 Q627 292 676 359 L609 380 Q562 302 565 205 Z",STEEL,6)
		d+=path("M590 239 Q592 308 622 358 M608 237 Q611 305 641 351 M603 364 L664 348 M562 240 L634 235")
	elif group==4:
		d+=path("M40 265 L43 121 H235 L253 141 H391 L462 188 L365 206 L342 181 H235 L79 269 Z",STEEL,6)
		d+=path("M65 124 L62 266 M87 151 H220 L108 224 H87 Z M267 145 V181 M303 144 V185")
		d+=path("M562 189 H649 V272 H562 Z M569 257 H645",DARK,5)+stripes(580,225,4,15,0,0,25)
	else:
		d+=path(STOCK,STEEL,6)+path(STOCK_LINES)
		if group==5:
			d+=path("M565 191 L733 177 V343 H565 Z M563 311 H732 M573 235 H725",STEEL,6)
			d+=stripes(587,248,7,19,0,0,53)
		elif group==6:
			d+=path("M566 193 H682 L706 253 L687 286 H595 Z",STEEL,5)+stripes(608,225,5,14,0,14,48)
		else:
			d+=path("M557 204 L661 191 Q673 277 731 331 L646 383 Q572 306 557 204 Z",STEEL,6)
			d+=path("M591 230 Q601 285 652 353 M626 226 Q636 276 681 338 M635 365 L717 320 M574 248 L663 233")
	d+=path(GRIP,STEEL,5)+stripes(421,238,7,-4,11,30,-5,3)+path(GUARD,"none",5)
	d+=path(UPPER,STEEL,6)+path(RECEIVER)
	d+=dot(380,149,7)+dot(439,183,8)+dot(553,177,6)+dot(674,136,6)
	if group==4:
		d+=path(SCOPE,STEEL,5)+stripes(310,44,4,12,0,0,43)+stripes(665,36,3,19,0,0,58)
		d+=path("M415 51 V107 H446 V51 Z M569 51 V108 H590 V51 Z M353 43 V89 M601 51 V81",DARK,4)
		d+=dot(517,66,16)
	elif group==1:
		d+=path(REFLEX,STEEL,5)+path("M449 86 H522 M472 76 L476 58 L506 55 L512 77 Z",DARK,3)+dot(467,95,5)
	else:
		d+=path(DOT,STEEL,5)+stripes(432,61,2,9,0,0,26)+stripes(545,61,2,11,0,0,26)+dot(490,76,15)
	d+=path("M685 117 H938 V130 H958 V179 H941 V193 H683 Z",STEEL,5)
	if group==6:
		d+=stripes(703,121,11,22,0,0,69,7,INK)+path("M682 155 H947 M1033 128 H1149 V174 H1033 Z",DARK,4)
	else:
		d+=stripes(705,135,9,26,0,-4,24,7,INK)
		d+=path("M700 175 H934 M709 185 H915 M932 121 V191 M966 138 L981 89 H999 V140",DARK,4)
	if group==5: d+=stripes(566,145,10,12,0,10,71,7,INK)
	d+=stripes(402,101,21,13,0,0,7,7)+stripes(695,112,19,13,0,0,7,7)
	return d

static func material(group,pattern):
	if prints.has(group): return prints[group]
	var svg='<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="410" viewBox="0 0 1200 410"><g stroke-linejoin="round" stroke-linecap="round">'
	svg+=plate(group)+'</g></svg>'
	var image=Image.new()
	if image.load_svg_from_string(svg)!=OK:
		push_error("Cannot draw wall plate "+str(group))
		return null
	image.generate_mipmaps()
	var mat=ShaderMaterial.new()
	mat.shader=BLUEPRINT
	mat.set_shader_parameter("drawing",ImageTexture.create_from_image(image))
	mat.set_shader_parameter("grain",pattern)
	prints[group]=mat
	return mat
