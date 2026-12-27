shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cracks : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 world_p;
varying vec3 world_n;

void vertex(){
	world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment(){
	vec3 n = normalize(world_n);
	vec2 uv = world_p.xz;
	float aa = max(0.0008, length(fwidth(uv)) * 0.42);
	float bump_fade = 1.0 / (1.0 + aa * 18.0);

	float macro = texture(patina, uv * 0.014).r;
	float drift = texture(patina, uv * vec2(0.065, 0.032)).r;
	float fine = texture(patina, uv * 0.34).r;
	float grit = texture(patina, uv * 1.45).r;
	float crk = texture(cracks, uv * 0.11).r;
	float strata = texture(patina, vec2(uv.x * 0.035 + uv.y * 0.028, world_p.y * 0.16)).r;

	// Steep alpine slate cliffs with stratified crevices vs snow-drifted slopes.
	float slope = clamp(n.y, 0.0, 1.0);
	float snow_mask = smoothstep(0.56, 0.78, slope + 0.16 * (drift - 0.5) + 0.08 * (fine - 0.5));
	// Deep gorge frozen glacial stream bed below y = -16.2.
	float river_mask = (1.0 - smoothstep(-17.4, -15.6, world_p.y + (drift - 0.5) * 1.2)) * smoothstep(0.55, 0.85, slope);

	// Winding snowy mountain pass road leading south from the bridge outpost (z > 59).
	float road_center = 18.0 * sin(max(0.0, world_p.z - 60.0) * 0.032);
	float road_dist = abs(world_p.x - road_center + (drift - 0.5) * 1.4);
	float road_zone = smoothstep(59.0, 64.0, world_p.z) * (1.0 - smoothstep(155.0, 190.0, world_p.z));
	float road_mask = (1.0 - smoothstep(3.2, 5.4, road_dist)) * road_zone * smoothstep(0.65, 0.85, slope);
	// Dual tire tracks pressed into the snow along the pass road.
	float ruts = (1.0 - smoothstep(0.45, 0.95, abs(abs(world_p.x - road_center) - 1.45))) * road_zone;

	// Cliff rock albedo: cold layered alpine granite & dark slate crevices.
	vec3 cliff_dark = vec3(0.115, 0.152, 0.220);
	vec3 cliff_mid = vec3(0.215, 0.275, 0.365);
	vec3 rock_col = mix(cliff_dark, cliff_mid, clamp(0.32 + 0.45 * strata + 0.25 * fine, 0.0, 1.0));
	rock_col *= 0.74 + 0.36 * smoothstep(0.08, 0.42, crk);
	// Light frost clinging to rocky ledges.
	rock_col = mix(rock_col, vec3(0.55, 0.68, 0.84), smoothstep(0.42, 0.62, slope) * smoothstep(0.45, 0.75, fine) * 0.48);

	// Alpine snow blanket with cerulean blue shadowed hollows and crisp crystal glints.
	vec3 snow_shadow = vec3(0.42, 0.56, 0.74);
	vec3 snow_bright = vec3(0.84, 0.90, 0.98);
	vec3 snow_col = mix(snow_shadow, snow_bright, clamp(0.28 + 0.48 * drift + 0.22 * macro + 0.14 * fine, 0.0, 1.0));
	float sparkle = smoothstep(0.79, 0.94, grit * 0.6 + crk * 0.4) * (1.0 - smoothstep(0.004, 0.022, aa));
	snow_col += vec3(0.26, 0.36, 0.48) * sparkle;

	// Mountain pass gravel/packed-ice road.
	vec3 road_col = mix(vec3(0.18, 0.23, 0.31), vec3(0.34, 0.41, 0.50), fine * 0.65 + grit * 0.35);
	road_col = mix(road_col, vec3(0.12, 0.16, 0.23), ruts * 0.55);

	// Frozen glacial stream ice in the gorge floor.
	vec3 ice_col = mix(vec3(0.09, 0.26, 0.40), vec3(0.36, 0.64, 0.78), 0.35 + 0.45 * drift + 0.25 * (1.0 - crk));

	vec3 col = mix(rock_col, snow_col, snow_mask);
	col = mix(col, road_col, road_mask * 0.82);
	col = mix(col, ice_col, river_mask);

	float h = (mix(0.045 * strata + 0.025 * crk, 0.016 * drift + 0.008 * fine, snow_mask) * (1.0 - river_mask * 0.85)) * bump_fade;
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
	vec3 a = cross(dy, NORMAL), b = cross(NORMAL, dx);
	float det = dot(dx, a);
	NORMAL = normalize(max(abs(det), 0.0000001) * NORMAL - sign(det) * (clamp(dFdx(h), -0.07, 0.07) * a + clamp(dFdy(h), -0.07, 0.07) * b));

	ALBEDO = col;
	ROUGHNESS = mix(mix(0.84, 0.78 - 0.35 * sparkle, snow_mask), 0.16, river_mask);
	CLEARCOAT = river_mask * 0.75 + road_mask * ruts * 0.28 + sparkle * 0.25;
	CLEARCOAT_ROUGHNESS = mix(0.24, 0.10, river_mask);
	METALLIC = river_mask * 0.12;
	AO = mix(0.68 + 0.32 * smoothstep(0.05, 0.38, crk), 0.86 + 0.14 * drift, snow_mask);
}
