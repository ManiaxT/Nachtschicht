shader_type spatial;
render_mode specular_schlick_ggx;

uniform sampler2D wear : repeat_enable, filter_linear_mipmap_anisotropic;

instance uniform float weathering = 0.0;
varying vec3 local;
varying vec3 axis;

void vertex() {
	local = VERTEX;
	axis = NORMAL;
}

void fragment() {
	vec3 v = abs(axis);
	vec2 p = v.x > max(v.y, v.z) ? local.zy : (v.y > v.z ? local.zx : local.xy);
	vec3 dye = pow(max(COLOR.rgb, vec3(0.001)), vec3(2.2));
	float k = round(UV.x);
	float edge = clamp(UV.y, 0.0, 1.0);

	float macro = texture(wear, p * 1.15 + vec2(0.19, 0.41)).r;
	float med = texture(wear, p * 3.8 + vec2(0.63, 0.17)).r;
	float micro = texture(wear, p * 22.0 + vec2(0.07, 0.53)).r;
	float grain = micro - 0.5;

	vec3 base = dye;
	float rough = 0.68;
	float metal = 0.02;
	float coat = 0.0;
	float coat_rough = 0.25;
	float glow = 0.0;
	float spec = 0.45;
	vec3 rim_extra = vec3(0.0);

	vec3 ref = reflect(-VIEW, NORMAL);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);

	if (k == 0.0) {
		// FLESH: mottled decaying necrotic skin with subtle vein noise & warm scatter rim.
		float blotch = smoothstep(0.32, 0.78, macro * 0.62 + med * 0.38);
		float vein = smoothstep(0.58, 0.86, abs(sin((p.x + p.y * 1.4 + macro * 1.6) * 26.0)) * med);
		base = dye * (0.76 + 0.42 * med + 0.22 * grain);
		base = mix(base, base * vec3(0.62, 0.50, 0.52), blotch * 0.55);
		base = mix(base, vec3(0.18, 0.12, 0.15), vein * 0.32);
		float bruising=smoothstep(.5,.71,med*.41+macro*.33+micro*.26);
		base=mix(base,vec3(.081,.018,.017),bruising*.68);
		// Irregular bruising concentrated around the lips and exposed hands.
		vec2 uv=local.xy+local.zz*vec2(.53,.19)+weathering*.31;
		float detail=texture(wear,uv*7.2).r;
		float scab=texture(wear,uv*18.6+detail*.055).r;
		float mouth=(1.-smoothstep(.043,.092,length((local.xy-vec2(.0,-.091))*vec2(.94,1.05))))*step(local.z,-.061);
		float dried=smoothstep(.488,.669,detail*.42+scab*.23+macro*.35+mouth*.214);
		base*=.75+.18*scab;
		base=mix(base,vec3(.073,.009,.006)*(.24+.67*micro),dried*.76*smoothstep(.011,.09,dye.r));
		base*=1.-.26*smoothstep(.511,.62,med*.41+detail*.59);
		spec=.23;
		rough = clamp(0.56 + 0.18 * macro + 0.14 * grain, 0.52, 0.78);
		metal = 0.02;
		rim_extra = vec3(0.32, 0.14, 0.10) * rim * 0.22;
	} else if (k == 1.0) {
		// WOUND: glistening dark crimson wet gore & muscle striations.
		float crease = smoothstep(0.28, 0.76, med * 0.65 + macro * 0.35);
		float stria = sin((p.y * 65.0 + med * 6.0)) * 0.08;
		base = mix(dye * vec3(0.55, 0.32, 0.30), dye * (1.12 + stria), crease);
		base *= (0.90 + 0.20 * micro);
		rough = clamp(0.37 + 0.14 * macro + 0.09 * grain, 0.29, 0.57);
		metal = 0.04;
		coat = 0.34;
		coat_rough = 0.18;
		spec = 0.39;
		rim_extra = vec3(0.45, 0.12, 0.10) * rim * 0.20;
	} else if (k == 2.0) {
		// BONE: dry weathered ivory teeth, ribs, and exposed skull.
		float grime = smoothstep(0.45, 0.85, macro * 0.7 + med * 0.3);
		base = dye * (0.86 + 0.26 * med + 0.18 * grain);
		base = mix(base, base * vec3(0.62, 0.55, 0.42), grime * 0.48);
		rough = clamp(0.54 + 0.16 * macro + 0.10 * grain, 0.52, 0.72);
		metal = 0.02;
	} else if (k == 3.0) {
		// CLOTH: salt-stained torn dockworker fabric & vulcanized canvas.
		vec2 weave = p * 220.0;
		float cut = 1.0 - smoothstep(0.16, 0.60, length(fwidth(weave)));
		float warp = sin((weave.x + weave.y) * 6.28318) * sin((weave.y - weave.x) * 6.28318);
		float salt = smoothstep(0.66, 0.88, macro * 0.55 + med * 0.45);
		base = dye * (0.72 + 0.44 * macro + 0.20 * grain + warp * cut * 0.14);
		base = mix(base, base * vec3(0.58, 0.56, 0.52) + vec3(0.03, 0.035, 0.032), salt * 0.42);
		vec2 patch=p+vec2(weathering,weathering*.24);
		float grime=texture(wear,patch*vec2(5.1,2.4)).r;
		float streak=texture(wear,patch*vec2(14.,1.4)).r;
		float stain=smoothstep(.475,.643,.33*grime+.35*streak+.19*macro+.13*micro);
		float pleat=abs(sin(local.y*81.+local.x*15.+med*7.+macro*6.));
		base*=.52+.64*grime+.33*pleat;
		base=mix(base,vec3(.053,.006,.003)*(.5+micro),stain*.73);
		base*=mix(vec3(.74,.83,1.),vec3(1.36,1.09,.75),weathering);
		rough=clamp(.65+.16*macro+.08*grain-.24*stain,.38,.9);
		metal = 0.03;
		spec = 0.26;
	} else if (k == 4.0) {
		// LEATHER: wet dark rubber/leather boots, straps, hoses, harness.
		float crack = smoothstep(0.68, 0.86, abs(sin((p.x * 32.0 + p.y * 19.0 + med * 4.5))));
		base = dye * (0.80 + 0.34 * med + 0.22 * grain);
		base = mix(base, base * 0.52, crack * 0.28);
		rough = .61 + .22 * macro + .13 * grain;
		metal = 0.06;
		coat = 0.08;
		coat_rough = 0.34;
		spec = 0.52;
	} else if (k == 5.0) {
		// METAL: pitted rusted steel / bronze / verdigris armor & Mark V helmet.
		float pit = smoothstep(0.56, 0.84, macro * 0.52 + med * 0.30 + micro * 0.18);
		float patina_t = clamp((dye.r - dye.b) * 1.6, 0.0, 1.0);
		vec3 patina = mix(vec3(0.24, 0.10, 0.05), vec3(0.10, 0.26, 0.21), patina_t);
		base = dye * (0.78 + 0.42 * med + 0.26 * grain);
		base = mix(base, patina, pit * 0.48);
		base = mix(base, vec3(0.58, 0.56, 0.52), edge * 0.38);
		rough = clamp(0.26 + 0.22 * pit + 0.12 * grain - 0.10 * edge, 0.18, 0.54);
		metal = mix(0.66, 0.32, pit * 0.65);
		rough=max(rough,.54-.22*edge);
		spec = 0.65;
	} else if (k == 6.0) {
		// GLOW: pulsing bioluminescent eyes, visors, echo capacitor cores.
		glow = 1.48 + 0.26 * sin(TIME * 3.4 + local.y * 6.0);
		base = dye * (0.95 + 0.12 * micro);
		rough = 0.46;
		metal = 0.04;
	} else if (k == 7.0) {
		// GLASS: dark scratched diving-helmet / gasmask lens.
		float scratch = smoothstep(0.76, 0.90, med * 0.6 + micro * 0.4);
		base = mix(dye * 0.80, vec3(0.28, 0.36, 0.40), scratch * 0.24);
		rough = clamp(0.14 + 0.10 * scratch, 0.12, 0.28);
		metal = 0.25;
		coat = 0.92;
		coat_rough = 0.14;
		glow = 0.22;
	}

	float softbox = pow(max(0.0, dot(ref, normalize(vec3(-0.68, 0.65, 0.42)))), 18.0) * 0.22;
	float glint = pow(max(0.0, dot(ref, normalize(vec3(0.72, 0.38, 0.68)))), 26.0) * 0.16;
	vec3 spec_env = (softbox * vec3(0.68, 0.82, 1.0) + glint * vec3(1.0, 0.72, 0.42)) * (0.10 + metal * 0.42 + coat * 0.24) * (1.0 - rough);
	vec3 harbor_rim = vec3(0.36, 0.56, 0.74) * rim * (0.14 + metal * 0.12);

	// Keep silhouettes readable in shade without fighting directional shadows.
	float fill=.02;
	if (k==0. || k==3.) {
		base*=k==0. ? 1.08 : 1.12;
		fill=k==0. ? .065 : .075;
	} else if (k==4. || k==5.) {
		base*=1.04;
		fill=.045;
	}
	ALBEDO = base;
	METALLIC = metal;
	SPECULAR = spec;
	ROUGHNESS = rough;
	CLEARCOAT = coat;
	CLEARCOAT_ROUGHNESS = coat_rough;
	EMISSION = base * (glow + fill) + spec_env + harbor_rim + rim_extra;
}
