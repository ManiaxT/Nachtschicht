shader_type sky;
uniform sampler2D wisps : repeat_enable, filter_linear_mipmap;

float hash(vec2 p){
	vec3 v = fract(p.xyx * vec3(0.1031, 0.103, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

void sky(){
	vec3 d = EYEDIR;
	float alt = max(0.0, d.y);
	vec3 col = mix(vec3(0.115, 0.192, 0.335), vec3(0.003, 0.008, 0.038), smoothstep(0.03, 0.64, alt));

	// Two-layer crisp starfield with subtle cool/warm star temperature variation.
	for (int tier = 0; tier < 2; tier++) {
		float scale = tier == 0 ? 280.0 : 520.0;
		vec2 stars = d.xz / (1.0 + alt) * scale + vec2(float(tier) * 37.3);
		vec2 id = floor(stars);
		float s = hash(id);
		float pinpoint = length(fract(stars) - 0.22 - 0.56 * vec2(hash(id + 1.0), hash(id - 1.0)));
		vec3 star_tint = mix(vec3(0.76, 0.88, 1.0), vec3(1.0, 0.91, 0.76), hash(id + 19.7));
		float thresh = tier == 0 ? 0.946 : 0.968;
		float bright = tier == 0 ? 1.05 : 0.58;
		col += star_tint * bright * smoothstep(thresh, 1.0, s) * (1.0 - smoothstep(0.006, 0.125, pinpoint)) * smoothstep(0.15, 0.44, alt);
	}

	// Luminous layered auroral curtains with emerald-cyan lower rim and violet upper veil.
	vec2 v = d.xz / max(length(d.xz), 0.001);
	for (int i = 0; i < 3; i++) {
		float j = float(i);
		vec2 uv = v * vec2(0.84, 0.66) + vec2(0.14, 0.37) * j;
		float a = texture(wisps, uv * 0.42 + vec2(TIME * 0.004 * (j + 1.0), 0.0)).r;
		float arc = 0.42 + j * 0.115 + 0.095 * sin(v.x * 6.0 + v.y * 3.0 + j * 1.4) + 0.23 * (a - 0.5);
		float y = alt - arc;
		float ray = texture(wisps, uv * 2.9 + vec2(y * 0.20, TIME * 0.008)).r;
		float silk = texture(wisps, uv * 10.5 + vec2(y * 0.34, -TIME * 0.012)).r;
		float fade = smoothstep(-0.028, 0.006, y) * exp(-max(0.0, y) * 9.5);
		vec3 hue = mix(vec3(0.03, 0.64, 0.42), vec3(0.28, 0.09, 0.52), smoothstep(-0.02, 0.165, y));
		hue = mix(hue, vec3(0.06, 0.78, 0.72), smoothstep(0.55, 0.92, silk) * 0.35);
		col += hue * fade * (0.10 + 0.54 * ray + 0.38 * silk) * smoothstep(0.18, 0.66, a) * (1.0 - 0.28 * j);
	}

	// Crisp moonlit disk with maria detail and soft ice-crystal atmospheric halo.
	vec3 moon_dir = normalize(vec3(-0.72, 0.67, -1.0));
	float moon = length(d - moon_dir);
	vec2 q = vec2(dot(d, normalize(cross(moon_dir, vec3(0.0, 1.0, 0.0)))), d.y - moon_dir.y) / 0.047;
	float rock = 0.58 * texture(wisps, q * 0.17).r + 0.28 * texture(wisps, q * 0.54).r + 0.14 * texture(wisps, q * 2.3).r;
	float maria = smoothstep(0.41, 0.61, rock);
	float disk = 1.0 - smoothstep(0.045, 0.047, moon);
	col += vec3(0.34, 0.54, 0.96) * (0.22 * exp(-moon * 5.0) + 0.54 * exp(-moon * 22.0));
	col = mix(col, vec3(1.45, 1.76, 2.08) * (0.46 + 0.58 * maria + 0.30 * rock) * (0.87 - 0.25 * q.x), disk);

	// High-altitude winter cirrus wisps.
	vec2 fog = d.xz / (alt + 0.12) * vec2(0.116, 0.17);
	float cloud = texture(wisps, fog).r * 0.64 + texture(wisps, fog * 3.6).r * 0.36;
	col = mix(col, vec3(0.098, 0.145, 0.255) * (0.58 + cloud), smoothstep(0.46, 0.79, cloud) * (1.0 - smoothstep(0.14, 0.53, alt)));
	if (d.y < 0.0) {
		col = mix(col, vec3(0.035, 0.055, 0.095), smoothstep(0.0, -0.32, d.y));
	}
	COLOR = col;
}
