shader_type spatial;
render_mode specular_schlick_ggx;

uniform sampler2D wear : repeat_enable, filter_linear_mipmap_anisotropic;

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
		float vein = smoothstep(0.72, 0.90, abs(sin((p.x + p.y * 1.4 + macro * 1.6) * 26.0)) * med);
		base = dye * (0.76 + 0.42 * med + 0.22 * grain);
		base = mix(base, base * vec3(0.62, 0.50, 0.52), blotch * 0.55);
		base = mix(base, vec3(0.18, 0.12, 0.15), vein * 0.32);
		rough = clamp(0.60 + 0.18 * macro + 0.14 * grain, 0.58, 0.80);
		metal = 0.02;
		rim_extra = vec3(0.32, 0.14, 0.10) * rim * 0.22;
	} else if (k == 1.0) {
		// WOUND: glistening dark crimson wet gore & muscle striations.
		float crease = smoothstep(0.28, 0.76, med * 0.65 + macro * 0.35);
		float stria = sin((p.y * 65.0 + med * 6.0)) * 0.08;
		base = mix(dye * vec3(0.55, 0.32, 0.30), dye * (1.12 + stria), crease);
		base *= (0.90 + 0.20 * micro);
		rough = clamp(0.16 + 0.12 * macro + 0.06 * grain, 0.15, 0.30);
		metal = 0.04;
		coat = 0.85;
		coat_rough = 0.18;
		spec = 0.68;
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
		rough = clamp(0.78 + 0.14 * macro + 0.08 * grain, 0.76, 0.94);
		metal = 0.03;
		spec = 0.26;
	} else if (k == 4.0) {
		// LEATHER: wet dark rubber/leather boots, straps, hoses, harness.
		float crack = smoothstep(0.68, 0.86, abs(sin((p.x * 32.0 + p.y * 19.0 + med * 4.5))));
		base = dye * (0.80 + 0.34 * med + 0.22 * grain);
		base = mix(base, base * 0.52, crack * 0.28);
		rough = clamp(0.34 + 0.16 * macro + 0.10 * grain, 0.32, 0.52);
		metal = 0.06;
		coat = 0.25;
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
		metal = mix(0.85, 0.36, pit * 0.65);
		spec = 0.65;
	} else if (k == 6.0) {
		// GLOW: pulsing bioluminescent eyes, visors, echo capacitor cores.
		glow = 1.15 + 0.20 * sin(TIME * 3.4 + local.y * 6.0);
		base = dye * (0.95 + 0.12 * micro);
		rough = 0.24;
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
	vec3 harbor_rim = vec3(0.36, 0.56, 0.74) * rim * (0.08 + metal * 0.12);

	ALBEDO = base;
	METALLIC = metal;
	SPECULAR = spec;
	ROUGHNESS = rough;
	CLEARCOAT = coat;
	CLEARCOAT_ROUGHNESS = coat_rough;
	EMISSION = base * (glow + 0.03) + spec_env + harbor_rim + rim_extra;
}
