shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform float current = 1.0;
instance uniform float grade=0.;
instance uniform float camo=0.;
instance uniform float fracture=0.;
instance uniform float element=0.;
instance uniform vec3 resonance=vec3(0.);
varying vec3 local;
varying vec3 axis;
void vertex() {
	local=VERTEX;
	axis=NORMAL;
}
void fragment() {
	vec3 v=abs(axis);
	vec2 p=v.x>max(v.y,v.z) ? local.zy : (v.y>v.z ? local.zx : local.xy);
	vec3 dye=pow(max(COLOR.rgb,vec3(.001)),vec3(2.2));
	float k=round(UV.x);
	float edge=UV.y;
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
		if (k==7. && length(resonance)>0.01) base=mix(base,resonance,0.72);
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
	// Field finishes stay in object space and leave sights and controls clear.
	if (camo>0. && grade==0. && (k<=5. || k==9.)) {
		vec2 q=local.zy+local.x*vec2(.45,.7);
		vec2 cell=floor(q*92.)/92.;
		float pattern=texture(wear,cell*5.).r+.16*sin(47.*cell.x+93.*cell.y);
		vec3 light_tone=camo<1.5 ? vec3(.52,.73,.8) : vec3(.83,.12,.028);
		vec3 dark_tone=camo<1.5 ? vec3(.045,.15,.23) : vec3(.2,.028,.018);
		vec3 paint=mix(dark_tone,light_tone,step(.57,pattern));
		if (camo>2.5) {
			float vein=abs(sin(q.x*70.+q.y*38.+4.*cloud+1.2*m));
			paint=mix(vec3(.026,.034,.048),vec3(.98,.55,.09),smoothstep(.72,.79,vein));
			METALLIC=.82;
			ROUGHNESS=.29;
		}
		ALBEDO=mix(ALBEDO,paint*(.88+.20*grain),.8*smoothstep(.22,.31,pattern));
	}
	// Dark Matter / Cosmic Nebula Pack-a-Punch camo on weapon body and all attachments.
	if (grade>0. && fracture<.5 && (k==0. || k==1. || k==2. || k==3. || k==4. || k==5. || k==8. || k==9. || k==10. || k==12.)) {
		float cmul = (k == 10.) ? 0.48 : ((k == 2.) ? 0.72 : 1.0);
		vec2 q = vec2(local.z * 2.2 + local.x * 0.85, local.y * 2.6 + local.x * 0.65);
		float t = TIME * (0.022 + 0.016 * grade);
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
		float s_dot = (1.0 - smoothstep(0.06, 0.16, length(sf))) * step(0.92, sr);
		float top_grad = smoothstep(-0.008, 0.040, local.y + (f1 - 0.5) * 0.045);
		vec3 void_col, mid_col, top_col, vein_col, core_col;
		if (element < 0.5) {
			// Frost: Top reference — deep navy void, royal indigo/violet nebula, cyan top, bright violet-white veins.
			void_col = vec3(0.004, 0.007, 0.032);
			mid_col = vec3(0.14, 0.04, 0.62);
			top_col = vec3(0.008, 0.58, 0.68);
			vein_col = vec3(0.42, 0.18, 0.95);
			core_col = vec3(0.88, 0.84, 1.0);
		} else if (element < 1.5) {
			// Feuer: dark obsidian-crimson void, deep ember nebula, bright orange-amber veins.
			void_col = vec3(0.022, 0.003, 0.009);
			mid_col = vec3(0.55, 0.04, 0.09);
			top_col = vec3(0.92, 0.24, 0.03);
			vein_col = vec3(1.0, 0.36, 0.06);
			core_col = vec3(1.0, 0.88, 0.68);
		} else if (element < 2.5) {
			// Blitz: Bottom reference — deep plum void, rich magenta-violet nebula, hot-pink veins.
			void_col = vec3(0.020, 0.003, 0.028);
			mid_col = vec3(0.48, 0.025, 0.44);
			top_col = vec3(0.88, 0.06, 0.46);
			vein_col = vec3(0.98, 0.18, 0.72);
			core_col = vec3(1.0, 0.82, 0.94);
		} else if (element < 3.5) {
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
		vec3 base_neb = mix(mid_col, top_col, top_grad);
		vec3 cosmic = mix(void_col, base_neb, neb);
		cosmic = mix(cosmic, vein_col, vein * 0.75);
		cosmic = mix(cosmic, core_col, core * 0.85);
		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.8);
		float cover = (0.90 + 0.10 * grade) * cmul;
		ALBEDO = mix(ALBEDO, void_col * 0.9 + cosmic * 0.12, cover);
		METALLIC = mix(METALLIC, 0.38, cmul);
		ROUGHNESS = mix(ROUGHNESS, 0.22 + 0.10 * (1.0 - vein), cmul);
		CLEARCOAT = max(coat, 0.82 * cmul);
		CLEARCOAT_ROUGHNESS = mix(CLEARCOAT_ROUGHNESS, 0.14, cmul);
		vec3 neb_emit = base_neb * (0.04 + 0.22 * neb)
			+ vein_col * (vein * (0.34 + 0.28 * grade))
			+ core_col * (core * (0.58 + 0.38 * grade))
			+ core_col * (s_dot * (0.35 + 0.25 * grade))
			+ mix(vein_col, top_col, top_grad) * (fresnel * 0.16 + edge * 0.06);
		EMISSION = mix(EMISSION, neb_emit, cmul);
	}
	// Keep fractures fixed in model space. Only light travels through the cuts.
	if (grade > 0. && fracture > .5 && (k <= 5. || k == 9. || k == 12.)) {
		vec3 energy = vec3(.026, .56, 1.);
		if (element > 3.5) energy = vec3(1., .57, .055);
		else if (element > 2.5) energy = vec3(.014, 1., .48);
		else if (element > 1.5) energy = vec3(.71, .052, 1.);
		else if (element > .5) energy = vec3(1., .095, .009);

		vec2 uv = vec2(local.z + .63 * local.x, local.y - .77 * local.x);
		vec2 field = uv * vec2(16., 21.);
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
		float power = (.64 + .56 * grade) * (.42 + .58 * strength);
		float mask = k == 1. ? .48 : (k == 2. || k == 5. ? .55 : 1.);
		vec3 gunmetal = vec3(.024, .031, .043) * (.62 + .64 * cloud + .38 * grain + .38 * edge);
		float cover = k == 1. ? .86 : .95 * mask;
		ALBEDO = mix(ALBEDO, gunmetal + energy * (.008 + .042 * halo), cover);
		METALLIC = mix(METALLIC, .84, mask);
		ROUGHNESS = mix(ROUGHNESS, .38 + .13 * grain - .12 * edge, mask);
		CLEARCOAT = max(coat, .24 * mask);
		vec3 hot = mix(energy, vec3(1.), .06 + .26 * pulse);
		EMISSION = mix(EMISSION, power * (hot * line * (1.42 + 2.8 * pulse)
			+ energy * (branch * (.65 + 1.35 * pulse) + halo * (.42 + .88 * pulse))), mask);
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
	if(k==11.) {
		// The anti-reflection face stays legible when pointed at the sky.
		ALBEDO=dye*.12;
		ROUGHNESS=.85;
		METALLIC=.0;
		SPECULAR=.0;
		EMISSION=dye*(.54+.15*grit)+vec3(.007,.01,.014);
	}
}
