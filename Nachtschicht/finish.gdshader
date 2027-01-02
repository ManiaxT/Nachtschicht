shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform float current = 1.0;
instance uniform float grade=0.;
instance uniform float camo=0.;
instance uniform float fracture=0.;
instance uniform float element=0.;
instance uniform float element2 = -1.0;
instance uniform float overclock = 0.0;
instance uniform float pap_dark = 0.0;
instance uniform vec3 resonance=vec3(0.);
varying vec3 local;
varying vec3 axis;

vec2 camo_hash2(vec2 p) {
	vec3 h = fract(p.xyx * vec3(.1031, .1030, .0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.xx + h.yz) * h.zy);
}

// Exact hexagonal lattice SDF: returns vec3(edge_dist, cell_hash_x, cell_hash_y).
vec3 camo_hex(vec2 p) {
	const vec2 s = vec2(1.0, 1.7320508);
	vec4 hC = floor(vec4(p, p - vec2(0.5, 1.0)) / s.xyxy) + 0.5;
	vec4 h = vec4(p - hC.xy * s, p - (hC.zw + 0.5) * s);
	vec4 res = dot(h.xy, h.xy) < dot(h.zw, h.zw) ? vec4(h.xy, hC.xy) : vec4(h.zw, hC.zw + 0.5);
	vec2 a = abs(res.xy);
	float d = max(dot(a, normalize(s)), a.x);
	vec2 id = camo_hash2(res.zw);
	return vec3(0.5 - d, id.x, id.y);
}

// 3x3 Voronoi crystal / Kintsugi fracture helper: returns vec4(edge_gap, f1_dist, cell_hash_x, cell_hash_y).
vec4 camo_voronoi(vec2 uv) {
	vec2 g = floor(uv);
	vec2 f = fract(uv);
	float d1 = 8.0;
	float d2 = 8.0;
	vec2 best_id = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 rnd = camo_hash2(g + o);
			vec2 r = o + 0.14 + 0.72 * rnd - f;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				best_id = rnd;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	float s1 = sqrt(d1);
	float s2 = sqrt(d2);
	return vec4(s2 - s1, s1, best_id.x, best_id.y);
}

// The second UV set follows the skinned mesh in rest space. Hard gear
// uses local coordinates. Neither print slides when the character moves.
vec3 uniform_cloth(vec2 uv, vec3 tint, int design, bool suit) {
	vec2 footprint = fwidth(uv);
	float px = max(.0001, max(footprint.x, footprint.y));
	float wide = texture(wear, uv * 1.34 + vec2(.37,.81)).r;
	float small = texture(wear, uv * 5.2).r;
	float shade = 1.;
	if (design == 1) {
		float contour = .79 * wide + .21 * small;
		shade = .54 + .46*smoothstep(.401,.438,contour) + .32*smoothstep(.56,.60,contour);
	} else if (design == 2) {
		vec2 pixel = (floor(uv*52.)+.5)/52.;
		float tile = texture(wear, pixel*2.15).r;
		shade = .59 + .41*step(.43,tile) + .37*step(.58,tile);
	} else if (design == 3) {
		vec2 cell = mat2(vec2(1.,.58),vec2(-.37,1.)) * uv * 10.;
		vec2 id = floor(cell);
		id.x += step(fract(cell.y),fract(cell.x))*.53;
		shade = .58 + floor(camo_hash2(id).x*4.)*.24;
	} else if (design == 4) {
		float band = sin(uv.y*82. + uv.x*28. + 9.*wide + small);
		shade = .59+.43*smoothstep(-.66,-.49,band)+.26*smoothstep(.62,.85,band);
	} else if (design == 5) {
		float spot = texture(wear, uv*vec2(8.,6.)).r;
		shade = .67+.37*smoothstep(.38,.47,wide)+.32*smoothstep(.58,.65,spot)-.38*smoothstep(.60,.71,small);
	}
	float fine = 1.-smoothstep(.001,.004,px);
	vec2 thread = abs(cos(uv*vec2(402.,506.)));
	float rip = pow(max(thread.x,thread.y),18.)*fine;
	float textile = 1. + .11*(wide-.5) + .046*(small-.5) - .081*rip;
	if (suit) {
		// Double topstitching at the knee, upper sleeve, pocket and cuff.
		float seam = min(min(abs(uv.y-.568),abs(uv.y-.797)),min(abs(uv.y-1.228),abs(uv.y-.244)));
		float hem = 1.-smoothstep(.002,.003+px,seam);
		float stitch = 1.-smoothstep(.0008,.0016+px,abs(seam-.005));
		textile += (.14*stitch*(.78+.22*sin(uv.x*890.))-.19*hem)*(1.-smoothstep(.004,.012,px));
	}
	return tint * mix(1.,shade,1.-smoothstep(.010,.038,px)) * textile;
}

void elem_nebula(float el, out vec3 void_col, out vec3 mid_col, out vec3 top_col, out vec3 vein_col, out vec3 core_col) {
	if (el < 0.5) {
		// Frost: Top reference — deep navy void, royal indigo/violet nebula, cyan top, bright violet-white veins.
		void_col = vec3(0.004, 0.007, 0.032);
		mid_col = vec3(0.14, 0.04, 0.62);
		top_col = vec3(0.008, 0.58, 0.68);
		vein_col = vec3(0.42, 0.18, 0.95);
		core_col = vec3(0.88, 0.84, 1.0);
	} else if (el < 1.5) {
		// Feuer: dark obsidian-crimson void, deep ember nebula, bright orange-amber veins.
		void_col = vec3(0.022, 0.003, 0.009);
		mid_col = vec3(0.55, 0.04, 0.09);
		top_col = vec3(0.92, 0.24, 0.03);
		vein_col = vec3(1.0, 0.36, 0.06);
		core_col = vec3(1.0, 0.88, 0.68);
	} else if (el < 2.5) {
		// Blitz: Bottom reference — deep plum void, rich magenta-violet nebula, hot-pink veins.
		void_col = vec3(0.020, 0.003, 0.028);
		mid_col = vec3(0.48, 0.025, 0.44);
		top_col = vec3(0.88, 0.06, 0.46);
		vein_col = vec3(0.98, 0.18, 0.72);
		core_col = vec3(1.0, 0.82, 0.94);
	} else if (el < 3.5) {
		// Druck: deep abyssal teal void, emerald nebula, bright mint veins.
		void_col = vec3(0.003, 0.018, 0.022);
		mid_col = vec3(0.02, 0.36, 0.34);
		top_col = vec3(0.06, 0.78, 0.50);
		vein_col = vec3(0.18, 0.96, 0.68);
		core_col = vec3(0.82, 1.0, 0.90);
	} else {
		// Metall: deep amethyst-black void, violet-gold nebula, bright molten-gold veins.
		void_col = vec3(0.016, 0.009, 0.028);
		mid_col = vec3(0.32, 0.10, 0.52);
		top_col = vec3(0.88, 0.52, 0.06);
		vein_col = vec3(0.98, 0.68, 0.16);
		core_col = vec3(1.0, 0.92, 0.76);
	}
}

vec3 elem_energy(float el) {
	if (el > 3.5) return vec3(1., .57, .055);
	if (el > 2.5) return vec3(.014, 1., .48);
	if (el > 1.5) return vec3(.71, .052, 1.);
	if (el > .5) return vec3(1., .095, .009);
	return vec3(.026, .56, 1.);
}

vec3 pap_srgb(vec3 c, float dark) {
	// dark=0: luminous PC Forward+ look; dark=1: deep obsidian look matching Chromebook.
	// Chromebook/start.py automatically rewrites vec3(2.2) -> vec3(1.0) for OpenGL sRGB.
	vec3 g = mix(vec3(1.0), vec3(2.2), dark);
	return pow(max(c, vec3(0.0)), g);
}

vec3 pap_emit(vec3 c, float dark) {
	vec3 g = mix(vec3(1.0), vec3(2.2), dark);
	vec3 lo = pow(clamp(c, vec3(0.0), vec3(1.0)), g);
	vec3 hi = max(c - vec3(1.0), vec3(0.0));
	return lo + hi * mix(1.0, 0.72, dark);
}

void vertex() {
	local=VERTEX;
	axis=NORMAL;
}
void fragment() {
	vec3 v=abs(axis);
	vec2 p=v.x>max(v.y,v.z) ? local.zy : (v.y>v.z ? local.zx : local.xy);
	vec3 dye=pow(max(COLOR.rgb,vec3(.001)),vec3(2.2));
	float k=round(UV.x);
	bool sight=k>=40.;
	if (sight) k-=40.;
	bool m4 = UV.y >= 3.5;
	float edge=UV.y-(m4 ? 4. : 0.);
	float m=texture(wear,p*.63+vec2(.17,.33)).r;
	float cloud=texture(wear,p*1.93).r;
	float grit=texture(wear,p*42.).r;
	float brush=texture(wear,p*vec2(4.,65.)).r;
	float grain=grit-.5;
	float rough=.35+.26*grain+.22*(m-.5);
	float metal=.81;
	vec3 base=dye*(.78+.45*cloud+.34*grain+.27*(brush-.5));
	float chip=smoothstep(.64,.8,.44*cloud+.37*m+.19*grit);
	float scratch=smoothstep(.66,.79,brush)*smoothstep(.39,.66,cloud);
	float polish=.4*edge;
	float coat=0.;
	float glow=0.;
	if (k==1. || k==8.) {
		metal=.02;
		rough=.78+.18*grain;
		vec2 weave=p*(k==8.?520.:246.);
		float cut=1.-smoothstep(.15,.55,length(fwidth(weave)));
		float stitch=sin((weave.x+weave.y)*6.28)*sin((weave.y-weave.x)*6.28);
		if(k==8.) {
			// Crisp tailored upholstery / tweed fabric (clean weave, subtle folds, no muddy blotches!).
			float folds=sin(62.*p.y+4.*m+3.*cloud);
			base=dye*(.88+.13*(cloud-.5)+.09*grain+.055*folds+.11*stitch*cut);
			rough=.76+.10*grain;
		} else {
			// Molded polymer has fine stippling and a burnished rim.
			float pores=smoothstep(.57,.76,grit);
			base=dye*(.88+.20*cloud+.14*grain-.075*pores+.14*edge);
			rough=.76+.12*pores-.21*edge;
			metal=.015;
		}
		polish=0.;
	} else if (k==2.) {
		metal=.85;
		rough-=.087;
		base=mix(base,vec3(.04,.096,.088),chip*.72);
		polish*=.42;
	} else if (k==3.) {
		metal=.22;
		rough=.195+.10*grain+.08*cloud;
		coat=.78;
		polish*=.20;
		base=mix(base,vec3(.08,.042,.023),smoothstep(.65,.88,chip+.15*edge));
	} else if (k==4.) {
		metal=.02;
		vec2 uv=vec2(p.x*1.6,p.y*18.+.4*cloud+.33*m);
		float w=texture(wear,uv).r;
		float curl=sin(uv.x*22.+m*5.)*.18+.13*cloud;
		float grainline=sin((uv.y+curl)*46.+w*12.)*(1.-smoothstep(.028,.16,fwidth(uv.y)));
		base=dye*(.54+.78*w+.10*grainline+.08*grain);
		rough=.48+.11*grain-.07*grainline-.1*edge;
		coat=.18;
		polish=0.;
	} else if (k==5.) {
		metal=.93;
		rough=.185+.21*grain+.09*chip;
	} else if (k==6. || k==7.) {
		metal=.08;
		if (k==7. && length(resonance)>0.01) {
			vec3 r_col=resonance;
			if (element2>-0.5) r_col=mix(r_col,elem_energy(element2),0.5+0.5*sin(TIME*3.0+local.z*11.0));
			base=mix(base,r_col,0.72);
		}
		glow=k==6.?1.55:current*1.7;
		rough=.24;
		polish=0.;
	} else if (k==9.) {
		metal=.1;
		rough=.56+.2*grain;
		polish=.0;
	} else if (k==10.) {
		metal=.27;
		rough=.14;
		coat=.96;
		glow=.27*current;
		polish=0.;
	}
	// Fine directional abrasion and polished edges on blued metal.
	float scuff=(.24*chip+.185*scratch)*metal+polish*(.71+grain);
	if(k==0. || k==5. || k==2.) {
		float honing=texture(wear,p*vec2(2.4,116.)).r;
		float score=smoothstep(.71,.84,honing)*smoothstep(.42,.66,grit);
		float film=smoothstep(.33,.64,m+.21*grain);
		base*=mix(vec3(.77,.85,1.04),vec3(1.13,1.05,.94),film);
		scuff+=score*.24+edge*.117*grit;
		rough=clamp(rough+.16*(honing-.5)-.08*film,k==5.?.14:.2,.6);
	}
	base=mix(base,vec3(.48,.49,.5),clamp(scuff,0.,.61));
	// Subtle grain on the M4A1. Tint and polish are still overridden by skins.
	if (m4 && (k==0. || k==1.)) {
		bool polymer=k==1.;
		base=dye*(.99+.05*(cloud-.5)+.055*grain+.045*(brush-.5)+.08*edge);
		rough=(polymer ? .64 : .39)+.065*grain+.06*(brush-.5);
		metal=polymer ? .025 : .71;
	} else if (m4 && k==2.) {
		base=dye*(.96+.05*(cloud-.5)+.06*(brush-.5)+.04*grain+.08*edge);
		rough=.26+.06*(brush-.5)+.04*grain;
		metal=.86;
	} else if (m4 && k==4.) {
		vec2 uv=vec2(p.x*1.6,p.y*18.+.4*cloud+.33*m);
		float w=texture(wear,uv).r;
		float curl=sin(uv.x*22.+m*5.)*.18+.13*cloud;
		float grainline=sin((uv.y+curl)*46.+w*12.)*(1.-smoothstep(.028,.16,fwidth(uv.y)));
		base=dye*(.76+.36*w+.12*grainline+.04*grain+.06*edge);
		rough=.44+.08*grain-.06*grainline-.08*edge;
		metal=.02;
		coat=.22;
	} else if (m4 && k==5.) {
		base=dye*(.98+.04*(cloud-.5)+.055*(brush-.5)+.035*grain+.07*edge);
		rough=.20+.05*grain+.06*(brush-.5);
		metal=.92;
	}
	// Soft highlights from broad light sources on the rounded metal and enamel.
	vec3 ref=reflect(-VIEW,NORMAL);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float high=smoothstep(.06,.9,ref.y)*.141;
	float softbox=pow(max(0.,dot(ref,normalize(vec3(-.72,.63,.4)))),13.)*.58;
	float glint=pow(max(0.,dot(ref,normalize(vec3(.74,.4,.7)))),22.)*.4;
	float strip=pow(max(0.,1.-abs(ref.y-.32)),18.)*.285;
	float bevel_light=pow(max(0.,1.-abs(ref.x+.585*ref.y+.26)),28.)*.24*metal;
	strip+=bevel_light;
	vec3 light=(softbox+strip+high)*vec3(.7,.82,1.)+glint*vec3(1.,.7,.34);
	ALBEDO=base;
	METALLIC=metal;
	SPECULAR=.5;
	ROUGHNESS=clamp(rough-.09*edge,.12,.92);
	CLEARCOAT=coat;
	CLEARCOAT_ROUGHNESS=.23;
	EMISSION=base*(glow+.115)+(.17+metal*.68+coat*.24)*light*(1.-rough)*(.55+.35*grit)
		+vec3(.46,.61,.8)*rim*(metal*.142+.055)+vec3(.07,.1,.132)*edge*metal;
	if(k==12.) {
		// Matte, bead-blasted controls, optics and muzzles.
		ALBEDO=dye*(.9+.3*grain);
		ROUGHNESS=.78;
		METALLIC=.075;
		SPECULAR=.09;
		EMISSION=dye*.085+.01*light;
	}
	// High-detail anti-aliased procedural weapon camos (1..11) in triplanar object space.
	// Sights, muzzles & controls (k==12) remain crisp matte black for authentic weapon framing.
	if (camo > 0.5 && grade == 0. && (k <= 5. || k == 9.)) {
		int cid = int(round(camo));
		bool furniture = (k == 1. || k == 4.);
		bool accent_metal = (k == 2.);
		// Seamless undistorted triplanar surface coords across sides, top rail & receiver.
		vec2 cp = p + vec2(local.x * 0.17, local.z * 0.11);
		vec3 c_albedo = ALBEDO;
		float c_metal = METALLIC;
		float c_rough = ROUGHNESS;
		float c_coat = CLEARCOAT;
		float c_coat_r = CLEARCOAT_ROUGHNESS;
		vec3 c_extra_emit = vec3(0.0);
		float c_blend = furniture ? 0.78 : 0.96;

		if (cid == 1) {
			// GLETSCHER: crisp geometric alpine ice shards with frost clearcoat.
			vec2 sp = cp * 16.0;
			float a1 = sin(sp.x * 1.15 + sp.y * 0.72 + cloud * 1.4);
			float a2 = sin(sp.x * -0.84 + sp.y * 1.38 + m * 1.6);
			float a3 = sin(sp.x * 0.35 - sp.y * 1.85 + (cloud - m) * 1.2);
			float aa1 = clamp(fwidth(a1) * 1.2, 0.015, 0.28);
			float aa2 = clamp(fwidth(a2) * 1.2, 0.015, 0.28);
			float aa3 = clamp(fwidth(a3) * 1.2, 0.015, 0.28);
			float s1 = smoothstep(-aa1, aa1, a1 - 0.12);
			float s2 = smoothstep(-aa2, aa2, a2 + 0.08);
			float s3 = smoothstep(-aa3, aa3, a3 - 0.35);
			vec3 c0 = vec3(0.028, 0.095, 0.175);
			vec3 c1 = vec3(0.11, 0.31, 0.45);
			vec3 c2 = vec3(0.42, 0.69, 0.82);
			vec3 c3 = vec3(0.78, 0.90, 0.96);
			c_albedo = mix(c0, c1, s1);
			c_albedo = mix(c_albedo, c2, s2 * 0.85);
			c_albedo = mix(c_albedo, c3, s3 * 0.72);
			if (furniture) c_albedo *= 0.58;
			c_metal = furniture ? 0.12 : mix(0.28, 0.54, s2);
			c_rough = furniture ? 0.56 : mix(0.38, 0.20, s3);
			c_coat = furniture ? 0.22 : 0.62;
			c_extra_emit = vec3(0.22, 0.50, 0.68) * (rim * 0.16 + edge * 0.10);
		} else if (cid == 2) {
			// GLUT: dark volcanic basalt armor with sharp flowing magma veins.
			vec2 vp = cp * 18.0;
			vec2 wv = vec2(texture(wear, cp * 1.7).r, texture(wear, cp * 1.7 + 0.41).r) - 0.5;
			vec4 vr = camo_voronoi(vp * 0.58 + wv * 1.15);
			float aa = clamp(fwidth(vr.x) * 1.15, 0.006, 0.12);
			float crack = 1.0 - smoothstep(0.035 - aa, 0.035 + aa, vr.x);
			float heat_rim = exp(-vr.x * 11.0) * smoothstep(0.22, 0.72, vr.z + 0.28 * cloud);
			vec3 basalt = vec3(0.042, 0.036, 0.040) * (0.78 + 0.44 * vr.w + 0.22 * grain);
			vec3 crimson = vec3(0.56, 0.055, 0.025);
			vec3 molten = vec3(1.0, 0.34, 0.035);
			c_albedo = mix(basalt, crimson, heat_rim * 0.85);
			c_albedo = mix(c_albedo, molten, crack * 0.92);
			c_metal = furniture ? 0.08 : 0.42;
			c_rough = furniture ? 0.64 : mix(0.46, 0.22, crack);
			c_coat = crack * 0.55;
			float pulse = 0.82 + 0.18 * sin(TIME * 2.2 + vr.z * 6.28);
			c_extra_emit = (crimson * heat_rim * 0.48 + molten * crack * 1.25) * pulse * (furniture ? 0.45 : 1.0);
		} else if (cid == 3) {
			// GOLDADER (Prestige I): deep obsidian satin black with polished Kintsugi gold seams.
			vec2 kp = cp * 15.0;
			vec2 kw = vec2(texture(wear, cp * 1.45).r, texture(wear, cp * 1.45 + 0.37).r) - 0.5;
			vec4 kv = camo_voronoi(kp * 0.62 + kw * 0.95);
			float aa = clamp(fwidth(kv.x) * 1.2, 0.005, 0.10);
			float seam = 1.0 - smoothstep(0.032 - aa, 0.032 + aa, kv.x);
			float halo = exp(-kv.x * 16.0) * 0.35;
			vec3 obs = vec3(0.024, 0.028, 0.036) * (0.85 + 0.25 * kv.w + 0.12 * grain);
			vec3 gold_col = vec3(0.98, 0.73, 0.18);
			c_albedo = mix(obs, gold_col, clamp(seam + halo * 0.35, 0.0, 1.0));
			c_metal = mix(furniture ? 0.10 : 0.48, 0.96, seam);
			c_rough = mix(furniture ? 0.62 : 0.34, 0.14, seam);
			c_coat = mix(0.22, 0.82, seam);
			c_extra_emit = gold_col * (seam * (0.28 + 0.42 * glint + 0.35 * softbox) + edge * 0.06);
		} else if (cid == 4) {
			// WÜSTEN-SPLITTER: crisp M90 geometric triangular splinter camo in arid Cerakote tones.
			vec2 sp = cp * 15.5;
			float d1 = fract(sp.x * 0.86 + sp.y * 0.50);
			float d2 = fract(-sp.x * 0.62 + sp.y * 0.92 + 0.31);
			float d3 = fract(sp.x * 0.24 - sp.y * 1.18 + 0.67);
			float w1 = smoothstep(0.46 - clamp(fwidth(d1), 0.01, 0.12), 0.46 + clamp(fwidth(d1), 0.01, 0.12), d1);
			float w2 = smoothstep(0.54 - clamp(fwidth(d2), 0.01, 0.12), 0.54 + clamp(fwidth(d2), 0.01, 0.12), d2);
			float w3 = smoothstep(0.62 - clamp(fwidth(d3), 0.01, 0.12), 0.62 + clamp(fwidth(d3), 0.01, 0.12), d3);
			vec3 sand = vec3(0.58, 0.49, 0.34);
			vec3 coyote = vec3(0.37, 0.29, 0.19);
			vec3 olive = vec3(0.21, 0.24, 0.16);
			vec3 umber = vec3(0.095, 0.082, 0.068);
			c_albedo = mix(sand, coyote, w1);
			c_albedo = mix(c_albedo, olive, w2 * (1.0 - w1 * 0.35));
			c_albedo = mix(c_albedo, umber, w3 * 0.85);
			c_albedo *= (0.90 + 0.16 * grain + 0.08 * (cloud - 0.5));
			c_metal = 0.06;
			c_rough = furniture ? 0.74 : 0.62;
			c_coat = 0.0;
		} else if (cid == 5) {
			// NACHT-KARBON: true 2x2 twill carbon fiber weave with glossy clearcoat resin.
			vec2 cw = cp * 185.0;
			float fw = length(fwidth(cw));
			float fade = 1.0 - smoothstep(0.35, 1.35, fw);
			vec2 ci = floor(cw);
			vec2 cf = fract(cw);
			float twill = step(2.0, mod(ci.x + ci.y, 4.0));
			float strand = mix(
				sin(cf.x * 3.14159) * (0.55 + 0.45 * sin(cf.y * 3.14159)),
				sin(cf.y * 3.14159) * (0.55 + 0.45 * sin(cf.x * 3.14159)),
				twill
			);
			float aniso = mix(0.45 + 0.55 * abs(ref.x), 0.45 + 0.55 * abs(ref.y), twill);
			vec3 dark_f = vec3(0.022, 0.026, 0.034);
			vec3 lite_f = vec3(0.115, 0.130, 0.155) * (0.75 + 0.55 * aniso);
			c_albedo = mix(dark_f, lite_f, mix(0.38, strand, fade));
			if (accent_metal) {
				c_albedo = mix(c_albedo, vec3(0.16, 0.22, 0.27), 0.28);
			}
			c_metal = furniture ? 0.18 : 0.42;
			c_rough = furniture ? 0.42 : mix(0.28, 0.16, strand * fade);
			c_coat = furniture ? 0.35 : 0.88;
			c_coat_r = 0.12;
			c_extra_emit = vec3(0.22, 0.44, 0.56) * edge * 0.12;
		} else if (cid == 6) {
			// TOPOGRAPHIE: matte stealth black with razor-sharp smooth elevation contour rings.
			vec2 tp = cp * 9.5;
			float h_f = 0.42 * sin(tp.x * 1.15 + sin(tp.y * 0.92) * 1.1)
				+ 0.34 * cos(tp.y * 1.28 - sin(tp.x * 0.85) * 0.95)
				+ 0.24 * sin((tp.x + tp.y) * 0.78 + 1.1);
			float lv = (h_f * 0.5 + 0.5) * 11.0;
			float dist_l = abs(fract(lv) - 0.5);
			float aa = clamp(fwidth(lv) * 1.15, 0.015, 0.22);
			float line = 1.0 - smoothstep(0.075 - aa, 0.075 + aa, dist_l);
			float major = step(2.5, mod(floor(lv + 0.5), 4.0));
			vec3 bg_col = vec3(0.022, 0.027, 0.036) * (0.90 + 0.14 * grain);
			vec3 minor_c = vec3(0.50, 0.62, 0.72);
			vec3 major_c = vec3(0.96, 0.74, 0.24);
			vec3 lcol = mix(minor_c, major_c, major);
			c_albedo = mix(bg_col, lcol, line * (furniture ? 0.68 : 0.96));
			c_metal = mix(0.14, 0.90, line);
			c_rough = mix(0.68, 0.18, line);
			c_coat = mix(0.08, 0.68, line);
			c_extra_emit = lcol * line * (0.16 + 0.26 * softbox);
		} else if (cid == 7) {
			// BLUT-TIGER: razor-sharp flowing MW-style crimson & scarlet tiger stripes (zero blobs).
			vec2 tp = cp * 24.0;
			float flow = sin(tp.y * 0.55 + sin(tp.x * 0.35) * 1.4) * 1.35 + cos(tp.x * 0.42 - tp.y * 0.30) * 0.65;
			float diag = tp.x * 1.05 + tp.y * 0.78 + flow;
			float s1 = sin(diag * 1.65);
			float s2 = sin(diag * 3.30 + sin(tp.y * 0.85) * 0.9 + 1.2);
			float aa1 = clamp(fwidth(s1) * 1.15, 0.018, 0.22);
			float aa2 = clamp(fwidth(s2) * 1.15, 0.018, 0.22);
			float stripe_base = smoothstep(0.08 - aa1, 0.08 + aa1, s1);
			float stripe_core = smoothstep(0.46 - aa2, 0.46 + aa2, s1 * 0.68 + s2 * 0.52);
			float thin_slash = 1.0 - smoothstep(0.10 - aa2, 0.10 + aa2, abs(s2));
			vec3 charcoal = vec3(0.022, 0.020, 0.026) * (0.90 + 0.14 * grain);
			vec3 dark_red = vec3(0.48, 0.024, 0.032);
			vec3 scarlet = vec3(0.92, 0.075, 0.055);
			c_albedo = mix(charcoal, dark_red, stripe_base);
			c_albedo = mix(c_albedo, scarlet, clamp(stripe_core * 0.90 + thin_slash * stripe_base * 0.45, 0.0, 1.0));
			if (furniture) c_albedo *= 0.62;
			c_metal = furniture ? 0.12 : mix(0.24, 0.58, stripe_base);
			c_rough = furniture ? 0.58 : mix(0.44, 0.22, stripe_core);
			c_coat = furniture ? 0.16 : 0.52;
			c_extra_emit = scarlet * stripe_core * 0.15;
		} else if (cid == 8) {
			// ARKTIS-HEX: exact hexagonal armored plating with metallic bevels.
			vec3 hx = camo_hex(cp * 36.0);
			float aa = clamp(fwidth(hx.x) * 1.2, 0.006, 0.14);
			float groove = 1.0 - smoothstep(0.055 - aa, 0.055 + aa, hx.x);
			float bevel = smoothstep(0.055, 0.11, hx.x) * (1.0 - smoothstep(0.11, 0.19, hx.x));
			vec3 tile_dark = vec3(0.085, 0.145, 0.215);
			vec3 tile_mid = vec3(0.24, 0.36, 0.47);
			vec3 tile_hi = vec3(0.66, 0.78, 0.87);
			vec3 tile = mix(tile_dark, tile_mid, smoothstep(0.20, 0.70, hx.y));
			tile = mix(tile, tile_hi, smoothstep(0.72, 0.94, hx.z));
			vec3 seam_c = vec3(0.015, 0.042, 0.068);
			c_albedo = mix(tile + vec3(0.12, 0.20, 0.26) * bevel, seam_c, groove);
			if (furniture) c_albedo *= 0.58;
			c_metal = mix(furniture ? 0.14 : 0.74, 0.25, groove);
			c_rough = mix(furniture ? 0.54 : mix(0.36, 0.18, hx.y), 0.70, groove);
			c_coat = (1.0 - groove) * (furniture ? 0.18 : 0.52);
			c_extra_emit = vec3(0.14, 0.58, 0.72) * (bevel * 0.12 + groove * 0.05);
		} else if (cid == 9) {
			// STAHL-DAMAST: razor-sharp folded Damascus steel contour ripples (cobalt, ice-blue & crimson).
			vec2 dp = cp * 16.0;
			float warp_a = sin(dp.y * 0.72 + cos(dp.x * 0.55) * 1.35) * 1.9 + cos((dp.x - dp.y) * 0.48) * 1.2;
			float phase = dp.x * 1.45 + dp.y * 0.65 + warp_a;
			float ring1 = sin(phase * 3.1);
			float ring2 = sin(phase * 6.2 + cos(dp.y * 1.1) * 0.8);
			float aa_r = clamp(fwidth(ring1) * 1.15, 0.02, 0.24);
			float band_c = smoothstep(-0.10 - aa_r, -0.10 + aa_r, ring1);
			float band_hi = smoothstep(0.58 - aa_r, 0.58 + aa_r, ring1);
			float vein_r = 1.0 - smoothstep(0.16 - aa_r, 0.16 + aa_r, abs(ring2 - 0.55));
			vec3 deep_navy = vec3(0.018, 0.038, 0.115);
			vec3 cobalt = vec3(0.045, 0.22, 0.58);
			vec3 ice_blue = vec3(0.22, 0.66, 0.92);
			vec3 crimson_v = vec3(0.92, 0.12, 0.15);
			c_albedo = mix(deep_navy, cobalt, band_c);
			c_albedo = mix(c_albedo, ice_blue, band_hi * 0.85);
			c_albedo = mix(c_albedo, crimson_v, vein_r * (furniture ? 0.42 : 0.92));
			if (furniture) c_albedo *= 0.55;
			c_metal = furniture ? 0.22 : 0.92;
			c_rough = furniture ? 0.48 : mix(0.26, 0.14, band_hi);
			c_coat = furniture ? 0.25 : 0.76;
			c_extra_emit = mix(cobalt, crimson_v, vein_r) * (0.14 + 0.28 * softbox) + ice_blue * band_hi * 0.14;
		} else if (cid == 10) {
			// GOLD (Mastery): brushed 24k engraved gold receiver & rails with jet-black carbon furniture.
			if (furniture) {
				vec2 chk = cp * 180.0;
				float chk_f = 1.0 - smoothstep(0.35, 1.25, length(fwidth(chk)));
				float grip_pat = sin(chk.x * 6.283) * sin(chk.y * 6.283) * chk_f;
				c_albedo = vec3(0.016, 0.018, 0.023) * (0.90 + 0.22 * grip_pat + 0.08 * grain);
				c_metal = 0.16;
				c_rough = 0.54;
				c_coat = 0.26;
				c_extra_emit = vec3(0.95, 0.72, 0.18) * pow(edge, 3.0) * 0.14;
			} else {
				float scroll = abs(sin(cp.x * 36.0 + sin(cp.y * 26.0 + cos(cp.x * 14.0) * 1.4) * 1.8));
				float aa_s = clamp(fwidth(scroll) * 1.2, 0.015, 0.22);
				float etch = 1.0 - smoothstep(0.075 - aa_s, 0.075 + aa_s, scroll);
				float brushed = texture(wear, cp * vec2(3.5, 92.0)).r;
				vec3 gold_rich = vec3(0.96, 0.72, 0.17);
				vec3 gold_hi = vec3(1.00, 0.87, 0.42);
				vec3 gold_deep = vec3(0.46, 0.30, 0.045);
				c_albedo = mix(gold_rich, gold_hi, 0.35 * brushed + 0.35 * edge);
				c_albedo = mix(c_albedo, gold_deep, etch * 0.62);
				c_metal = mix(0.97, 0.78, etch);
				c_rough = mix(0.14 + 0.08 * (1.0 - brushed), 0.34, etch);
				c_coat = 0.84;
				c_coat_r = 0.09;
				float g_spec = softbox * 0.95 + glint * 1.15 + strip * 0.65 + high * 0.35;
				c_extra_emit = gold_rich * (0.15 * (1.0 - etch * 0.45) + g_spec * (0.44 - 0.16 * etch))
					+ gold_hi * (rim * 0.24 + edge * 0.22);
			}
			c_blend = 0.98;
		} else if (cid == 11) {
			// DIAMANT (Class Mastery): fine encrusted pavé diamonds + 24k gold chrome/rails + jet-black furniture.
			if (furniture) {
				// Crisp deep jet-black satin tactical stock & grip (zero brown wash).
				vec2 chk = cp * 185.0;
				float chk_f = 1.0 - smoothstep(0.35, 1.25, length(fwidth(chk)));
				float weave_g = sin(chk.x * 6.283) * sin(chk.y * 6.283) * chk_f;
				c_albedo = vec3(0.016, 0.018, 0.024) * (0.90 + 0.22 * weave_g + 0.08 * grain);
				c_metal = 0.20;
				c_rough = 0.48;
				c_coat = 0.32;
				c_extra_emit = vec3(0.92, 0.76, 0.26) * pow(edge, 3.0) * 0.14;
			} else if (accent_metal || k == 5.) {
				// Mirror-polished 24k gold trim on rails, buffer tube, bolts & secondary steel!
				vec3 gold_trim = vec3(0.98, 0.76, 0.22);
				c_albedo = gold_trim * (0.92 + 0.16 * brush);
				c_metal = 0.98;
				c_rough = 0.12;
				c_coat = 0.90;
				c_coat_r = 0.07;
				c_extra_emit = gold_trim * (0.20 + (softbox + glint * 1.25 + strip) * 0.48) + vec3(1.0, 0.92, 0.62) * (rim * 0.26 + edge * 0.24);
			} else {
				// Fine tight encrusted diamond pavé (108x scale) with bright platinum prongs & prismatic fire!
				vec4 dv = camo_voronoi(cp * 108.0);
				float aa_d = clamp(fwidth(dv.x) * 1.1, 0.010, 0.18);
				float prong = 1.0 - smoothstep(0.048 - aa_d, 0.048 + aa_d, dv.x);
				// Crisp faceted diamond table highlight + tilted pavilion facets.
				float table_f = 1.0 - smoothstep(0.16, 0.34, dv.y);
				vec2 tilt = (dv.zw - 0.5) * 1.45;
				vec3 f_norm = normalize(NORMAL + vec3(tilt.x, tilt.y, 0.0) * 0.68);
				vec3 f_ref = reflect(-VIEW, f_norm);
				float sp1 = pow(max(0.0, dot(f_ref, normalize(vec3(-0.58, 0.70, 0.42)))), 14.0);
				float sp2 = pow(max(0.0, dot(f_ref, normalize(vec3(0.76, 0.42, 0.50)))), 18.0);
				float sp3 = pow(max(0.0, dot(f_ref, normalize(vec3(0.15, 0.88, -0.45)))), 12.0);
				float twinkle = 0.68 + 0.32 * sin(TIME * 3.1 + dv.z * 42.0 + dv.w * 29.0);
				float flash = (sp1 * 1.45 + sp2 * 1.55 + sp3 * 1.20) * twinkle;
				// Prismatic rainbow dispersion on bright catching crystals.
				float disp = fract(dv.z * 5.3 + dv.w * 3.1 + dot(f_ref, vec3(0.7, 0.5, 0.4)));
				vec3 fire_col = 0.52 + 0.48 * cos(6.28318 * (disp + vec3(0.0, 0.33, 0.67)));
				vec3 crystal = mix(vec3(0.74, 0.82, 0.90), vec3(0.98, 0.99, 1.00), clamp(0.28 + table_f * 0.55 + dv.z * 0.35, 0.0, 1.0));
				vec3 platinum = vec3(0.64, 0.68, 0.74);
				c_albedo = mix(crystal, platinum, prong * 0.55);
				c_metal = mix(0.86, 0.96, prong);
				c_rough = mix(0.06 + 0.06 * dv.w, 0.18, prong);
				c_coat = 1.0;
				c_coat_r = 0.03;
				vec3 sparkle = vec3(1.0, 0.99, 1.0) * pow(clamp(flash, 0.0, 2.2), 1.35) * 1.35
					+ fire_col * smoothstep(0.22, 0.95, flash) * 0.72;
				c_extra_emit = (crystal * (0.24 + 0.14 * table_f) + sparkle * (1.0 - prong * 0.75))
					+ vec3(0.85, 0.95, 1.0) * (rim * 0.28 + edge * 0.22);
			}
			c_blend = 0.98;
		}

		ALBEDO = mix(ALBEDO, c_albedo, c_blend);
		METALLIC = mix(METALLIC, c_metal, c_blend);
		ROUGHNESS = clamp(mix(ROUGHNESS, c_rough, c_blend), 0.06, 0.90);
		CLEARCOAT = max(CLEARCOAT, c_coat * c_blend);
		CLEARCOAT_ROUGHNESS = mix(CLEARCOAT_ROUGHNESS, c_coat_r, c_blend);
		vec3 camo_lit = ALBEDO * 0.11 + (0.16 + METALLIC * 0.62 + CLEARCOAT * 0.24) * light * (1.0 - ROUGHNESS) * 0.72 + c_extra_emit;
		EMISSION = mix(EMISSION, camo_lit, c_blend);
	}
	// Dark Matter / Cosmic Nebula Pack-a-Punch camo on weapon body and all attachments.
	if (!sight && grade>0. && fracture<.5 && (k==0. || k==1. || k==2. || k==3. || k==4. || k==5. || k==8. || k==9. || k==10. || k==12.)) {
		float cmul = (k == 10.) ? 0.48 : ((k == 2.) ? 0.72 : 1.0);
		vec2 q = vec2(local.z * 2.2 + local.x * 0.85, local.y * 2.6 + local.x * 0.65);
		float t = TIME * (0.022 + 0.016 * grade + 0.018 * overclock);
		// Low-frequency domain warp from seamless fBm texture (no high-freq static snow).
		vec2 w1 = vec2(
			texture(wear, q * 0.14 + vec2(t * 0.045, -t * 0.030)).r,
			texture(wear, q * 0.14 + vec2(-t * 0.035 + 0.43, t * 0.050 + 0.19)).r
		) - 0.5;
		vec2 q2 = q * 0.22 + w1 * 0.92;
		vec2 w2 = vec2(
			texture(wear, q2 * 0.85 + vec2(-t * 0.040, t * 0.028)).r,
			texture(wear, q2 * 0.85 + vec2(t * 0.034 + 0.61, -t * 0.040 + 0.37)).r
		) - 0.5;
		float f1 = texture(wear, q * 0.18 + w1 * 0.55 + w2 * 0.35 + vec2(t * 0.024, -t * 0.018)).r;
		float f2 = texture(wear, q * 0.34 - w2 * 0.60 + vec2(-t * 0.028, t * 0.022)).r;
		// Smooth billowing nebula mask (~55% deep obsidian void, ~45% glowing cloud).
		float neb = smoothstep(0.45, 0.68, f1 * 0.62 + f2 * 0.38);
		// Smooth organic swirling tendrils (sine filaments warped by fBm), NOT mean-band noise.
		float sw1 = sin(q.x * 4.6 + w1.x * 9.2 + f2 * 7.2 - t * 0.42);
		float sw2 = sin(q.y * 5.2 + w2.y * 8.2 + f1 * 6.8 + t * 0.34);
		float ribbon = smoothstep(0.68, 0.96, 0.5 + 0.5 * (sw1 * 0.65 + sw2 * 0.35));
		float vein = ribbon * smoothstep(0.38, 0.66, f1);
		float core = smoothstep(0.76, 0.98, vein * (0.65 + 0.95 * smoothstep(0.48, 0.68, f2)));
		// Sparse crisp starlight pinpricks via low-res grid hash.
		vec2 sc = q * 24.0;
		vec2 sid = floor(sc);
		vec2 sf = fract(sc) - 0.5;
		float sr = fract(sin(dot(sid, vec2(127.1, 311.7))) * 43758.5453);
		// Reduce subpixel sparkles on the top rail at grazing angles.
		float footprint = length(fwidth(sc));
		float s_dot = (1.0 - smoothstep(0.06, 0.16, length(sf))) * step(0.92, sr)
			* (1.0 - smoothstep(0.09, 0.35, footprint));
		float top_grad = smoothstep(-0.008, 0.040, local.y + (f1 - 0.5) * 0.045);
		vec3 void_col, mid_col, top_col, vein_col, core_col;
		elem_nebula(element, void_col, mid_col, top_col, vein_col, core_col);
		if (element2 > -0.5) {
			vec3 v2, m2, t2, vn2, c2;
			elem_nebula(element2, v2, m2, t2, vn2, c2);
			float dual_m = smoothstep(0.30, 0.72, f2 * 0.62 + 0.38 * (0.5 + 0.5 * sin(q.x * 2.2 - q.y * 1.5 + w1.y * 5.4 - t * 0.65)));
			void_col = mix(void_col, v2, 0.45);
			mid_col = mix(mid_col, m2, dual_m * 0.55);
			top_col = mix(top_col, t2, 0.65 + 0.35 * dual_m);
			vein_col = mix(vein_col, vn2, smoothstep(0.28, 0.72, dual_m * 0.75 + 0.25 * (0.5 + 0.5 * sw2)));
			core_col = mix(core_col, c2, 0.5);
		}
		float oc_boost = 1.0 + 0.28 * overclock;
		vec3 base_neb = mix(mid_col, top_col, top_grad);
		vec3 cosmic = mix(void_col, base_neb, neb);
		cosmic = mix(cosmic, vein_col, vein * 0.75);
		cosmic = mix(cosmic, core_col, core * 0.85);
		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
		float cover = (0.90 + 0.10 * grade) * cmul;
		ALBEDO = mix(ALBEDO, pap_srgb(void_col * mix(0.90, 0.85, pap_dark) + cosmic * mix(0.12, 0.10, pap_dark), pap_dark), cover);
		METALLIC = mix(METALLIC, 0.38, cmul);
		ROUGHNESS = mix(ROUGHNESS, 0.22 + 0.10 * (1.0 - vein), cmul);
		CLEARCOAT = max(coat, 0.82 * cmul);
		CLEARCOAT_ROUGHNESS = mix(CLEARCOAT_ROUGHNESS, 0.14, cmul);
		vec3 neb_emit = base_neb * (0.04 + 0.22 * neb)
			+ vein_col * (vein * (0.34 + 0.28 * grade) * oc_boost)
			+ core_col * (core * (0.58 + 0.38 * grade) * oc_boost)
			+ core_col * (s_dot * (0.35 + 0.25 * grade) * oc_boost)
			+ mix(vein_col, top_col, top_grad) * ((fresnel * 0.16 + edge * 0.06) * oc_boost);
		EMISSION = mix(EMISSION * mix(1.0, 0.18, pap_dark), pap_emit(neb_emit, pap_dark), cmul);
	}
	// Keep fractures fixed in model space. Only light travels through the cuts.
	if (!sight && grade > 0. && fracture >= .5 && fracture < 1.5 && (k <= 5. || k == 9. || k == 12.)) {
		vec3 energy = elem_energy(element);

		vec2 uv = vec2(local.z + .63 * local.x, local.y - .77 * local.x);
		vec2 field = uv * vec2(16., 21.);
		float detail = 1. - smoothstep(.10, .48, length(fwidth(field)));
		vec2 warp = vec2(texture(wear, uv * .71).r, texture(wear, uv * .71 + .37).r);
		field += (warp - .5) * .76;
		field.y += (texture(wear, uv * 3.4).r - .5) * .14;
		// Gap between the two closest jittered seeds traces fractured plates.
		vec2 cell = floor(field);
		vec2 pos = fract(field);
		vec2 nearest = vec2(8.);
		float third = 8.;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 offset = vec2(float(x), float(y));
				vec3 h = fract((cell + offset).xyx * vec3(.1031, .1030, .0973));
				h += dot(h, h.yzx + 33.33);
				vec2 seed = fract((h.xx + h.yz) * h.zy);
				vec2 delta = offset + .13 + .74 * seed - pos;
				float d = dot(delta, delta);
				third = min(third, max(d, nearest.y));
				nearest.y = min(nearest.y, max(d, nearest.x));
				nearest.x = min(nearest.x, d);
			}
		}
		float gap = sqrt(nearest.y) - sqrt(nearest.x);
		float aa = clamp(.52 * fwidth(gap), .003, .13);
		float strength = smoothstep(.29, .64, texture(wear, uv * .39 + .16).r + .09 * grade);
		float width = (.018 + .014 * grade) * (.55 + .60 * strength);
		float line = (1. - smoothstep(width - aa, width + aa, gap)) * min(1., width / aa);
		// Fine secondary seams taper away from three-way junctions.
		float fork = sqrt(third) - sqrt(nearest.y);
		float taper = 1. - smoothstep(.02, .38, gap);
		float tip = (.01 + .009 * grade) * taper;
		float blur = clamp(.5 * fwidth(fork), .004, .12);
		float branch = (1. - smoothstep(tip-blur, tip+blur, fork)) * min(1., tip/blur);
		float halo = exp(-gap * 11.) + .42 * taper * exp(-fork * 18.);
		float wave = .5 + .5 * cos(local.z * 24. + local.y * 13. + warp.x * 2. + TIME * (2.1 + grade));
		float pulse = wave * wave * wave;
		float power = (.64 + .56 * grade) * (.42 + .58 * strength) * (1.0 + 0.30 * overclock);
		float mask = k == 1. ? .48 : (k == 2. || k == 5. ? .55 : 1.);
		vec3 gunmetal = vec3(.024, .031, .043) * (.62 + .64 * cloud + .38 * grain + .38 * edge);
		float cover = mix(k == 1. ? .86 : .95 * mask, k == 1. ? .95 : .97 * mask, pap_dark);
		vec3 main_col = energy;
		vec3 branch_col = energy;
		vec3 halo_col = energy;
		float p_glow = pulse;
		if (element2 > -0.5) {
			vec3 energy2 = elem_energy(element2);
			float wave2 = .5 + .5 * cos(-local.z * 22. + local.y * 15. + warp.y * 2.6 + TIME * (2.6 + grade + overclock));
			float pulse2 = wave2 * wave2 * wave2;
			float split = smoothstep(0.32, 0.68, 0.5 + 0.5 * sin(local.z * 8.5 + local.y * 6.0 + warp.y * 4.5 - TIME * 1.2));
			main_col = mix(energy, energy2, split);
			branch_col = mix(energy2, energy, 0.25 * (1.0 - split));
			halo_col = mix(main_col, energy2, 0.45 * pulse2);
			p_glow = max(pulse, pulse2);
		}
		ALBEDO = mix(ALBEDO, pap_srgb(gunmetal + halo_col * (.008 + .042 * halo), pap_dark), cover);
		METALLIC = mix(METALLIC, .84, mask);
		ROUGHNESS = mix(ROUGHNESS, .38 + .13 * grain - .12 * edge, mask);
		CLEARCOAT = max(coat, .24 * mask);
		vec3 hot = mix(main_col, vec3(1.), .06 + .26 * p_glow);
		vec3 crack_emit = power * (hot * detail * line * (1.42 + 2.8 * p_glow)
			+ branch_col * (detail * branch * (.65 + 1.35 * p_glow)) + halo_col * (halo * (.42 + .88 * p_glow)));
		EMISSION = mix(EMISSION * mix(1.0, 0.16, pap_dark), pap_emit(crack_emit, pap_dark), mask);
	}
	// TITAN Hochspannung (Overclock): brushed dark reactor metal, etched copper busbars, twin colliding electrical arcs.
	if (!sight && grade > 0. && fracture >= 1.5 && (k <= 5. || k == 9. || k == 12.)) {
		vec3 e1 = elem_energy(element);
		vec3 e2 = (element2 > -0.5) ? elem_energy(element2) : mix(e1, vec3(0.75, 0.92, 1.0), 0.35);
		float mask = k == 1. ? .55 : (k == 2. || k == 5. ? .65 : 1.);
		float cover = mix(k == 1. ? .84 : .94 * mask, k == 1. ? .95 : .97 * mask, pap_dark);
		vec3 hull = vec3(.018, .024, .034) * (.72 + .46 * cloud + .30 * grain + .34 * edge);
		vec2 g_uv = vec2(local.z * 28.0, local.y * 28.0 + local.x * 16.0);
		float g_detail = 1.0 - smoothstep(0.18, 0.62, length(fwidth(g_uv)));
		float bus_x = 1.0 - smoothstep(0.05, 0.14, abs(fract(g_uv.x * 0.5) - 0.5));
		float bus_y = 1.0 - smoothstep(0.06, 0.16, abs(fract(g_uv.y * 0.5) - 0.5));
		float bus_rib = max(bus_x * step(0.45, texture(wear, vec2(local.z * 1.1, local.y * 0.8)).r), bus_y * 0.72) * g_detail;
		vec3 copper = vec3(0.46, 0.25, 0.09);
		hull = mix(hull, copper * (mix(0.65, 0.55, pap_dark) + mix(0.55, 0.45, pap_dark) * edge), bus_rib * mix(0.42, 0.36, pap_dark) + edge * mix(0.18, 0.14, pap_dark));

		float z_pos = local.z * 7.8;
		float track = local.y * 14.0 + local.x * 9.1;
		float n1 = texture(wear, vec2(z_pos * 0.18 - TIME * 0.28, track * 0.09 + 0.17)).r - 0.5;
		float n2 = texture(wear, vec2(z_pos * 0.43 + TIME * 0.34, track * 0.15 + 0.63)).r - 0.5;
		float path1 = 0.58 * sin(z_pos * 1.15 - TIME * (2.8 + 1.4 * overclock) + n1 * 4.2) + n1 * 1.15;
		float path2 = 0.58 * sin(-z_pos * 1.32 + TIME * (3.2 + 1.6 * overclock) + 2.1 + n2 * 4.6) - n2 * 1.05;
		float dist1 = abs(fract(track * 0.22 - path1 * 0.35 + 0.5) - 0.5);
		float dist2 = abs(fract(track * 0.22 - path2 * 0.35 + 0.15) - 0.5);
		float arc1_core = exp(-dist1 * 34.0) * g_detail;
		float arc1_halo = exp(-dist1 * 9.0);
		float arc2_core = exp(-dist2 * 34.0) * g_detail;
		float arc2_halo = exp(-dist2 * 9.0);
		float node_hit = arc1_core * arc2_core;
		float surge = 0.68 + 0.32 * sin(TIME * (4.5 + 2.5 * overclock) + local.z * 16.0);
		float pwr = (0.78 + 0.52 * grade + 0.45 * overclock) * surge;
		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
		float edge_alt = 0.5 + 0.5 * sin(local.z * 12.0 - TIME * (2.0 + overclock));
		vec3 rim_col = mix(e1, e2, edge_alt);

		vec3 arc_glow = e1 * (arc1_core * 1.9 + arc1_halo * 0.32)
			+ e2 * (arc2_core * 1.9 + arc2_halo * 0.32)
			+ vec3(1.0, 0.96, 0.90) * (node_hit * 2.6)
			+ rim_col * (fresnel * 0.24 + edge * 0.18 + bus_rib * 0.12);
		ALBEDO = mix(ALBEDO, pap_srgb(hull + (e1 * arc1_halo + e2 * arc2_halo) * mix(0.08, 0.06, pap_dark), pap_dark), cover);
		METALLIC = mix(METALLIC, 0.88, mask);
		ROUGHNESS = mix(ROUGHNESS, 0.26 + 0.10 * grain - 0.10 * edge, mask);
		CLEARCOAT = max(coat, 0.35 * mask);
		EMISSION = mix(EMISSION * mix(1.0, 0.16, pap_dark), pap_emit(pwr * arc_glow, pap_dark), mask);
	}
	if(k==14.) {
		// Fine tactical suede & synthetic leather grain on smooth contoured gloves.
		vec2 uv=local.xy+local.z*vec2(.48,-.86);
		float nap=texture(wear,uv*5.2).r;
		float micro=texture(wear,uv*21.).r;
		float detail=1.-smoothstep(.00045,.0019,length(fwidth(uv)));
		float stitch=detail*sin(uv.x*1750.+uv.y*780.)*sin(uv.y*1900.-uv.x*780.);
		float pores=detail*smoothstep(.59,.80,micro);
		ALBEDO=dye*(.63+.59*nap+.47*(micro-.5)+.19*stitch+.09*edge-.36*pores);
		EMISSION=dye*.075+rim*vec3(.042,.038,.032);
		METALLIC=0.;
		ROUGHNESS=.68+.14*nap;
		SPECULAR=.28;
	}
	if(k==13.) {
		// Tailored ripstop combat sleeve with crisp camo & soft fabric sheen across smooth folds.
		vec2 uv=local.xz+local.y*vec2(.65,-.59);
		float island=texture(wear,uv*2.35).r;
		float fleck=texture(wear,uv*vec2(8.,13.)).r;
		float rip=(1.-smoothstep(.0008,.004,length(fwidth(uv))))*max(pow(abs(cos(uv.x*421.)),14.),pow(abs(cos(uv.y*421.)),14.));
		float tone=.62*island+.28*fleck+.10*grit;
		vec3 cloth=mix(dye*.44,dye,smoothstep(.415,.458,tone));
		// Winter and urban uniforms use cool highlights and slate flecks.
		float cool=smoothstep(.005,.04,dye.b-dye.r);
		vec3 patch=mix(vec3(.215,.158,.094),vec3(.13,.185,.23)+.16*dye,cool);
		cloth=mix(cloth,patch,smoothstep(.532,.562,tone));
		cloth=mix(cloth,mix(vec3(.042,.045,.033),vec3(.026,.039,.061),cool),smoothstep(.612,.652,tone));
		ALBEDO=cloth*(.72+.36*grit+.14*cloud-.17*rip);
		EMISSION=cloth*.062+rim*vec3(.028,.026,.020);
		ROUGHNESS=.84;
		METALLIC=0.;
		SPECULAR=.18;
	}
	if(k>=20. && k<=35.) {
		bool suit=k<30.;
		vec2 uv=suit ? UV2 : local.xy+local.z*vec2(.73,.41);
		vec3 textile=uniform_cloth(uv,dye,int(k)-(suit ? 20 : 30),suit);
		ALBEDO=textile;
		EMISSION=textile*.045+rim*vec3(.017,.019,.021);
		ROUGHNESS=.86;
		METALLIC=0.;
		SPECULAR=.19;
	}
	if(k==11.) {
		// The anti-reflection face stays legible when pointed at the sky.
		ALBEDO=dye*.12;
		ROUGHNESS=.85;
		METALLIC=.0;
		SPECULAR=.0;
		EMISSION=dye*(.54+.15*grit)+vec3(.007,.01,.014);
	}
	// Vertex alpha is local ambient visibility on the imported shell only.
	if (m4) {
		ALBEDO*=COLOR.a;
		EMISSION*=mix(1.,COLOR.a,.65);
	}
}
