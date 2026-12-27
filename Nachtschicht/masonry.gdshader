shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cracks : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 court_center = vec2(0.0);
uniform vec3 tint : source_color;
uniform bool paving;
uniform bool outside;
uniform bool bridge = false;
uniform bool planks;
uniform bool forging;
// 0 = ashlar/paving/timber/forging, 1 = slate shingles, 2 = oxidized copper, 3 = alpine snow/ice, 4 = royal velvet
uniform int surface_kind = 0;
varying vec3 world_p;
varying vec3 world_n;

void vertex(){
	world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float noise_at(vec2 p){ return texture(patina, p).r; }
float crack_at(vec2 p){ return texture(cracks, p).r; }

float hash21(vec2 p){
	vec3 z = fract(vec3(p.xyx) * vec3(0.1031, 0.103, 0.0973));
	z += dot(z, z.yzx + 33.33);
	return fract((z.x + z.y) * z.z);
}

float band(float x, float width, float aa){
	return 1.0 - smoothstep(width, width + aa, abs(x));
}

// The star repeats the gatehouse dial, worn away along the routes through the court.
float compass(vec2 p, float aa){
	float r = length(p);
	vec2 a = abs(p);
	vec2 b = abs(vec2(p.x - p.y, p.x + p.y)) * 0.707107;
	float ray = min(max(a.x, a.y) + min(a.x, a.y) * 4.65, max(b.x, b.y) * 1.31 + min(b.x, b.y) * 5.35);
	float dial = max(band(r - 2.15, 0.017, aa), band(r - 1.96, 0.011, aa));
	float ticks = abs(fract(atan(p.y, p.x + 0.00001) * 7.63944 + 0.5) - 0.5);
	dial = max(dial, band(ticks, 0.034, aa * 3.6) * band(r - 2.055, 0.052, aa));
	dial = max(dial, band(r - 0.69, 0.012, aa));
	dial = max(dial, band(ray - 1.72, 0.056, aa * 5.0));
	float rays = 1.0 - smoothstep(1.48, 1.48 + aa * 5.0, ray);
	float split = step(0.0, sin(8.0 * atan(p.y, p.x + 0.00001)));
	return max(dial, rays * (0.39 + 0.61 * split));
}

void fragment(){
	vec3 n = abs(world_n);
	vec2 uv = n.y > 0.6 ? world_p.xz : (n.z > n.x ? world_p.xy : world_p.zy);
	float aa = max(0.00065, length(fwidth(uv)) * 0.42);
	float bump_fade = 1.0 / (1.0 + aa * 24.0);
	float grain = noise_at(uv * 0.74);
	float damp = noise_at(uv * 0.077);
	float fine = noise_at(uv * 3.65);
	float grit = noise_at(uv * 9.40);
	float micro = crack_at(uv * 1.45);
	float cuts = noise_at(uv * vec2(0.65, 0.041));

	vec3 out_albedo = tint;
	float out_height = 0.0;
	float out_rough = 0.8;
	float out_metal = 0.0;
	float out_clear = 0.0;
	float out_clear_rough = 0.22;
	float out_ao = 1.0;

	if (surface_kind == 1) {
		// Coursed castle slate shingles with frosty seams and light rime on upper slopes.
		vec2 suv = n.y > 0.45 ? world_p.xz : uv;
		float row_s = 0.42;
		float ry = floor(suv.y / row_s);
		float stagger = mod(ry, 2.0) * 0.5;
		vec2 cell = vec2(0.36, row_s);
		vec2 sp = vec2(suv.x / cell.x + stagger, suv.y / cell.y);
		vec2 sid = floor(sp);
		vec2 sf = fract(sp);
		float var_tile = hash21(sid);
		float edge_x = smoothstep(0.0, 0.08 + aa * 1.5, min(sf.x, 1.0 - sf.x));
		float lip = smoothstep(0.0, 0.14 + aa * 1.5, sf.y);
		float chip = smoothstep(0.58, 0.88, fine * 0.6 + micro * 0.4);
		vec3 base = tint * (0.68 + 0.34 * var_tile + 0.22 * (grain - 0.5) - 0.12 * chip);
		base *= mix(vec3(0.84, 0.92, 1.08), vec3(1.06, 1.0, 0.94), hash21(sid + vec2(17.0, 41.0)));
		base *= 0.62 + 0.38 * edge_x;
		base *= 0.66 + 0.34 * lip;
		float rime = smoothstep(0.56, 0.80, damp * 0.52 + grain * 0.32 + (1.0 - lip) * 0.38) * smoothstep(0.25, 0.72, world_n.y);
		out_albedo = mix(base, vec3(0.70, 0.81, 0.94), rime * 0.62);
		out_height = (0.028 * sf.y * edge_x + 0.010 * grain + 0.006 * fine) * (1.0 - rime * 0.65);
		out_rough = mix(0.46 + 0.18 * grain, 0.82, rime);
		out_metal = 0.08;
		out_clear = 0.16 * (1.0 - rime);
		out_clear_rough = 0.28;
		out_ao = 0.58 + 0.42 * lip * edge_x;
	} else if (surface_kind == 2) {
		// Standing-seam oxidized verdigris copper with warm bronze gleaming along ribs & worn edges.
		vec2 d_obs = world_p.xz - vec2(23.0, -26.0);
		float pole_fade = smoothstep(0.35, 1.35, length(d_obs));
		vec2 cuv = vec2(atan(d_obs.y, d_obs.x) * 3.8, world_p.y);
		if (world_p.x < 16.5) { cuv = world_p.xz * 0.9; pole_fade = 1.0; }
		float rib = (1.0 - smoothstep(0.03, 0.09 + aa * 2.0, abs(fract(cuv.x * 1.15) - 0.5))) * pole_fade;
		float seam_h = 1.0 - smoothstep(0.02, 0.06 + aa * 2.0, abs(fract(cuv.y * 0.68) - 0.5));
		float patina_mask = smoothstep(0.24, 0.78, damp * 0.48 + grain * 0.36 + fine * 0.16 - rib * 0.35);
		vec3 bronze = vec3(0.44, 0.28, 0.16) * (0.76 + 0.48 * fine);
		vec3 verdigris = tint * (0.78 + 0.42 * grain + 0.16 * micro);
		vec3 col = mix(bronze, verdigris, patina_mask);
		col = mix(col, vec3(0.68, 0.48, 0.26) * (0.8 + 0.35 * grit), rib * 0.58);
		out_albedo = col * (1.0 - 0.28 * seam_h);
		out_height = 0.024 * rib - 0.012 * seam_h + 0.008 * grain + 0.005 * micro;
		out_metal = mix(0.76, 0.36, patina_mask);
		out_rough = mix(0.26, 0.54, patina_mask) + 0.08 * fine;
		out_clear = 0.22 * (1.0 - patina_mask * 0.6);
		out_clear_rough = 0.24;
		out_ao = 0.74 + 0.26 * (1.0 - seam_h);
	} else if (surface_kind == 3) {
		// Crystalline alpine snow & packed winter ice cap with subtle wind ripples & micro-glints.
		float drift = noise_at(uv * vec2(0.42, 0.18));
		float ripple = noise_at(uv * vec2(1.9, 0.62) + drift * 0.25);
		float sparkle = smoothstep(0.78, 0.94, grit * 0.55 + crack_at(uv * 6.5) * 0.45) * (1.0 - smoothstep(0.003, 0.016, aa));
		vec3 shadow_snow = vec3(0.46, 0.61, 0.78);
		vec3 bright_snow = vec3(0.86, 0.92, 0.99);
		float mix_t = clamp(0.32 + 0.44 * drift + 0.24 * ripple + 0.12 * (world_n.y - 0.5), 0.0, 1.0);
		out_albedo = mix(shadow_snow, bright_snow, mix_t) + vec3(0.28, 0.38, 0.48) * sparkle;
		out_height = 0.018 * drift + 0.012 * ripple + 0.005 * fine;
		out_rough = mix(0.78, 0.32, sparkle);
		out_metal = 0.0;
		out_clear = 0.14 + 0.28 * sparkle;
		out_clear_rough = 0.26;
		out_ao = 0.84 + 0.16 * drift;
	} else if (surface_kind == 4) {
		// Royal woven burgundy velvet & wool runner with fine fabric twill & subtle damask pattern.
		vec2 wuv = uv * 18.0;
		float weave = 0.5 + 0.5 * sin(wuv.x * 3.14159 + sin(wuv.y * 1.57)) * cos(wuv.y * 3.14159);
		vec2 duv = abs(fract(uv * 0.85) - 0.5);
		float damask = 1.0 - smoothstep(0.16, 0.24, abs(duv.x + duv.y - 0.32));
		vec3 deep_red = tint * (0.58 + 0.34 * grain + 0.14 * fine);
		vec3 plush = tint * vec3(1.18, 0.92, 0.96) * (0.76 + 0.24 * weave);
		vec3 col = mix(deep_red, plush, 0.45 + 0.35 * damask);
		out_albedo = mix(col, vec3(0.68, 0.46, 0.18), damask * 0.10 * smoothstep(0.45, 0.75, fine));
		out_height = 0.007 * weave + 0.008 * damask + 0.006 * grain;
		out_rough = 0.86 - 0.10 * damask;
		out_metal = 0.05 * damask;
		out_ao = 0.78 + 0.22 * (0.6 + 0.4 * grain);
	} else {
		// Ashlar Masonry, Flagstones, Weathered Alpine Timber & Forged Metal.
		vec2 local = bridge ? UV : uv - court_center;
		vec2 tile = uv + vec2(grain + fine * 0.34, noise_at(uv * 0.38) + grit * 0.22) * 0.022;
		float row_h = planks ? 5.6 : (paving ? 0.48 : 0.397);
		float row = floor(tile.y / row_h);
		float bond = hash21(vec2(row, 6.41));
		float w = planks ? 0.265 : (paving ? 0.52 + bond * 0.32 : 0.57 + bond * 0.67);
		vec2 cell = vec2(w, row_h);
		vec2 p = tile / cell;
		p.x += planks ? 0.0 : bond * 2.7;
		vec2 idx = floor(p);
		float block = hash21(idx);
		float mineral = hash21(idx + vec2(57.0, -34.0));
		vec2 d = abs(fract(p) - 0.5) * cell - cell * 0.5;
		float chip = smoothstep(0.56, 0.84, 0.54 * grain + 0.30 * fine + 0.16 * micro);
		float radius = planks ? 0.006 : 0.018 + block * 0.038 + chip * 0.026;
		vec2 rounded = d + radius;
		float gap = (planks ? 0.005 : 0.0085) + 0.013 * chip + 0.008 * (fine - 0.5);
		float seam = radius - length(max(rounded, vec2(0.0))) - min(0.0, max(rounded.x, rounded.y));
		float bevel = smoothstep(gap - aa, gap + 0.028 + aa, seam);
		float mortar = smoothstep(-aa, gap + aa, seam);
		float hairline = smoothstep(0.04, 0.18, micro) * 0.22;
		float pits = smoothstep(0.64, 0.84, 0.44 * fine + 0.36 * grit + 0.20 * (1.0 - micro));
		float body = 0.74 + 0.36 * block + 0.42 * (grain - 0.5) + 0.28 * (fine - 0.5) + 0.34 * (damp - 0.5) - pits * 0.22 - (1.0 - hairline) * 0.05;
		vec3 stone = tint * body * mix(vec3(0.82, 0.91, 1.07), vec3(1.16, 1.0, 0.88), mineral);
		stone *= 0.56 + 0.44 * bevel;
		stone += vec3(0.085, 0.074, 0.062) * smoothstep(0.42, 0.80, grain) * (1.0 - bevel) * mortar;
		stone = mix(tint * (0.20 + 0.22 * grain), stone, mortar);

		float snow = 0.0;
		float metal = 0.0;
		float slick = 0.0;

		if (forging) {
			float oxide = smoothstep(0.50, 0.72, grain * 0.36 + cuts * 0.30 + damp * 0.34);
			float hammer = 0.86 + 0.24 * micro;
			stone = mix(tint * (0.64 + 0.48 * fine + 0.24 * cuts) * hammer, vec3(0.05, 0.095, 0.098), oxide * 0.62);
			mortar = 1.0;
			bevel = 1.0;
			metal = 1.0;
			slick = 0.62;
		} else if (planks) {
			float knots = noise_at(uv * vec2(0.56, 0.16));
			float fibres = noise_at(vec2(uv.x * 5.4 + 0.16 * knots + 0.05 * grain, uv.y * 0.22));
			float micro_grain = noise_at(vec2(uv.x * 16.0, uv.y * 0.75));
			stone *= 0.24 + 1.06 * fibres + 0.32 * cuts + 0.14 * (micro_grain - 0.5);
			vec2 fp = fract(p);
			float nail_y = min(fp.y, 1.0 - fp.y) * row_h;
			float nail_x = abs(fp.x - 0.5) * w;
			float nail = 1.0 - smoothstep(0.012, 0.022 + aa, length(vec2(nail_x - 0.06, nail_y - 0.09)));
			stone = mix(stone, vec3(0.06, 0.06, 0.07), nail * 0.85);
			metal = nail * 0.65;
		} else if (paving && world_n.y > 0.68) {
			vec2 edge = abs(local);
			float rail = bridge ? edge.x : min(edge.x, edge.y);
			float path = smoothstep(0.58, 3.69, rail + (damp - 0.5) * 1.48 + (grain - 0.5) * 0.51);
			float wear = noise_at(uv * 0.209);
			float crust = 0.50 * damp + 0.26 * wear + 0.16 * grain + 0.08 * fine;
			if (outside) {
				snow = smoothstep(0.47, 0.62, crust + path * 0.22 - 0.115 * (1.0 - path) + 0.082 * (1.0 - bevel));
				slick = smoothstep(0.42, 0.62, crust + 0.05 * cuts) * (1.0 - snow);
				stone *= mix(vec3(1.0), vec3(0.56, 0.67, 0.78), slick);
				float border = band(rail - 1.753, 0.014, aa) + band(rail - 1.93, 0.009, aa);
				float zone = bridge ? 1.0 : smoothstep(2.07, 2.38, max(edge.x, edge.y));
				float along = bridge ? local.y : max(edge.x, edge.y);
				float diamonds = abs(fract((along + 0.11) / 0.34) - 0.5);
				border += band(abs(rail - 1.84) + diamonds * 0.34 - 0.068, 0.008, aa);
				stone *= 1.0 - 0.49 * band(rail - 1.84, 0.109, aa) * zone;
				float ring = length(local);
				float inlay = border * zone;
				if (!bridge && ring < 2.27) {
					inlay = compass(local, aa);
					stone *= 1.0 - 0.45 * band(ring - 2.055, 0.114, aa);
				}
				metal = clamp(inlay, 0.0, 1.0) * smoothstep(0.24, 0.50, 0.50 * grain + 0.35 * fine + 0.15 * grit) * (1.0 - snow);
				stone = mix(stone, vec3(0.72, 0.45, 0.16) * (0.64 + grain), metal);
				vec3 powder = mix(vec3(0.42, 0.57, 0.74), vec3(0.86, 0.92, 0.99), 0.24 + 0.54 * grain + 0.24 * fine);
				stone = mix(stone, powder, snow);
				if (!bridge) stone *= 0.86 + 0.14 * smoothstep(0.0, 0.8, 22.0 - length(edge));
				float crystal = smoothstep(0.74, 0.88, grit * 0.65 + micro * 0.35) * snow * (1.0 - smoothstep(0.002, 0.012, aa));
				stone += vec3(0.30, 0.42, 0.54) * crystal;
			} else {
				slick = smoothstep(0.46, 0.76, crust + 0.06 * cuts) * 0.28;
				stone *= mix(vec3(1.0), vec3(0.78, 0.84, 0.92), slick);
				if (!bridge && length(local) < 2.27 && world_p.z > 37.0 && world_p.x < 35.0) {
					float inlay = compass(local, aa);
					stone *= 1.0 - 0.45 * band(length(local) - 2.055, 0.114, aa);
					metal = clamp(inlay, 0.0, 1.0) * smoothstep(0.26, 0.51, 0.51 * grain + 0.34 * fine + 0.15 * grit);
					stone = mix(stone, vec3(0.70, 0.44, 0.16) * (0.64 + grain), metal);
				}
			}
		} else {
			float streak = noise_at(uv * vec2(2.55, 0.105) + grain * 0.025);
			float stain = smoothstep(0.53, 0.78, damp * 0.38 + cuts * 0.32 + 0.30 * streak + 0.055 * (1.0 - mortar));
			stone *= 0.64 + 0.58 * cuts + 0.18 * streak;
			stone = mix(stone, vec3(0.052, 0.072, 0.056) * (0.56 + grain), stain * 0.68);
			slick = 0.26 * stain;
			float salt = smoothstep(0.58, 0.79, 0.26 * fine + 0.44 * grain + 0.30 * streak);
			stone += vec3(0.085, 0.098, 0.112) * salt * (1.0 - 0.72 * bevel);
			float frost_top = smoothstep(0.62, 0.92, world_n.y) * smoothstep(0.48, 0.74, grain * 0.6 + damp * 0.4);
			stone = mix(stone, vec3(0.76, 0.85, 0.95), frost_top * 0.45);
		}

		out_height = (0.030 * bevel + 0.015 * mortar + 0.020 * grain + 0.008 * fine + 0.005 * micro - 0.004 * pits) * (1.0 - snow * 0.90) * (1.0 - 0.60 * slick) + snow * 0.020;
		float wall_ao = world_n.y > 0.68 ? 1.0 : mix(0.68, 1.0, smoothstep(0.0, 0.65, world_p.y + 0.25 * grain));
		out_ao = mix(0.48 + 0.52 * bevel, 1.0, snow) * wall_ao;
		out_albedo = stone;
		out_metal = (forging ? 0.74 : 0.56) * metal;
		out_clear = slick * 0.32;
		out_clear_rough = 0.22;
		out_rough = forging ? 0.26 + 0.14 * grain : mix(mix(paving ? (outside ? 0.42 + 0.24 * grain : 0.56 + 0.18 * grain) : 0.80, 0.22, slick), 0.86, snow) - metal * 0.10;
	}

	float h = out_height * bump_fade;
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
	vec3 a = cross(dy, NORMAL), b = cross(NORMAL, dx);
	float det = dot(dx, a);
	NORMAL = normalize(max(abs(det), 0.0000001) * NORMAL - sign(det) * (clamp(dFdx(h), -0.09, 0.09) * a + clamp(dFdy(h), -0.09, 0.09) * b));
	AO = out_ao;
	ALBEDO = out_albedo;
	METALLIC = out_metal;
	CLEARCOAT = out_clear;
	CLEARCOAT_ROUGHNESS = out_clear_rough;
	ROUGHNESS = out_rough;
}
