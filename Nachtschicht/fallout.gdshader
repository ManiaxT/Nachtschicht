shader_type sky;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float dusk;
uniform float night;
uniform float dust;
uniform float horizon_glow;
uniform vec3 sun_dir = vec3(-0.56, 0.63, -0.65);
uniform bool compact = false;

float star_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float elevation = max(d.y, 0.0);
	vec3 sdir = normalize(sun_dir);
	float sun = max(0.0, dot(d, sdir));

	// Variant C Sky (100% clean gradient) & Broad Calm Cloud Banks (75% calmer, large sculptural forms).
	vec2 uv = (d.xz + vec2(0.08, 0.03)) * 0.085 / (elevation + 0.115);
	float c1 = texture(grain, uv).r;
	float c2 = texture(grain, uv * 2.15 + vec2(c1 * 0.14, -c1 * 0.11)).r;
	float c3 = texture(grain, uv * 0.48 - vec2(0.19, 0.31)).r;
	float shape = c1 * 0.56 + c3 * 0.28 + c2 * 0.16;
	float horizon_fade = smoothstep(0.018, 0.21, elevation);
	float density = smoothstep(0.495, 0.705, shape) * horizon_fade;
	float cloud_shade = smoothstep(0.32, 0.78, c1 * 0.65 + c2 * 0.35);

	vec3 result = vec3(0.0);
	if (dusk < 1.0) {
		// Smooth sunny Nevada sky gradient with warm horizon & clean rich Kodachrome azure zenith.
		vec3 horiz = vec3(0.78, 0.75, 0.70);
		vec3 mid_sky = vec3(0.18, 0.44, 0.78);
		vec3 zen = vec3(0.052, 0.205, 0.51);
		vec3 base = mix(horiz, mid_sky, smoothstep(0.0, 0.26, elevation));
		base = mix(base, zen, smoothstep(0.16, 0.80, pow(elevation, 0.72)));
		vec3 cloud_lit = vec3(1.00, 0.95, 0.88);
		vec3 cloud_belly = vec3(0.56, 0.67, 0.78);
		vec3 white = mix(cloud_lit, cloud_belly, cloud_shade * 0.84);
		white += vec3(1.0, 0.88, 0.68) * pow(sun, 6.0) * 0.22 * (1.0 - cloud_shade * 0.6);
		base = mix(base, white, density * 0.90);
		base += vec3(1.0, 0.85, 0.58) * (0.20 * pow(sun, 8.0) + 0.48 * pow(sun, 72.0) + 5.5 * smoothstep(0.9993, 0.9996, sun));
		result = mix(base, vec3(0.88, 0.60, 0.38), dust * 0.36 * (1.0 - smoothstep(0.0, 0.34, elevation)));
	}
	if (dusk > 0.0 && night < 1.0) {
		// Calm Mojave Golden Hour / Sunset with smooth horizon glow & sculptural sunlit clouds.
		vec3 horiz = vec3(1.00, 0.46, 0.26);
		vec3 mid_c = vec3(0.56, 0.30, 0.40);
		vec3 zen = vec3(0.085, 0.115, 0.28);
		vec3 base = mix(horiz, mid_c, smoothstep(0.0, 0.28, elevation));
		base = mix(base, zen, smoothstep(0.22, 0.78, elevation));
		vec3 cloud_col = mix(vec3(1.04, 0.58, 0.34), vec3(0.28, 0.20, 0.34), cloud_shade * 0.88);
		cloud_col += vec3(1.0, 0.54, 0.22) * pow(sun, 5.0) * 0.48 * (1.0 - cloud_shade * 0.5);
		base = mix(base, cloud_col, density * 0.88);
		base += vec3(1.0, 0.64, 0.30) * (0.30 * pow(sun, 7.0) + 0.68 * pow(sun, 56.0) + 6.0 * smoothstep(0.9990, 0.9995, sun));
		result = mix(result, base, dusk);
	}
	if (night > 0.0) {
		// Entwurf 3 Night: deep velvety midnight-navy dome, delicate pinpoint stars & calm moonlit cloud banks.
		vec3 horiz = vec3(0.048, 0.088, 0.165);
		vec3 mid_n = vec3(0.020, 0.044, 0.098);
		vec3 zen = vec3(0.009, 0.020, 0.052);
		vec3 base = mix(horiz, mid_n, smoothstep(0.0, 0.26, elevation));
		base = mix(base, zen, smoothstep(0.18, 0.76, pow(elevation, 0.70)));
		// Delicate pinpoint stars cleanly visible in clear sky gaps.
		vec2 st_p = (d.xz / (elevation + 0.26)) * 235.0;
		vec2 suv = floor(st_p);
		vec2 sf = fract(st_p) - 0.5;
		float sh = star_hash(suv);
		float s_dot = 1.0 - smoothstep(0.03, 0.28, length(sf));
		float star = smoothstep(0.9935, 0.9995, sh) * s_dot * smoothstep(0.08, 0.32, elevation) * (1.0 - density * 0.92);
		vec3 s_tint = mix(vec3(0.76, 0.88, 1.0), vec3(1.0, 0.93, 0.82), fract(sh * 53.7));
		base += s_tint * star * 1.65;
		// Broad calm moonlit night clouds with cool silver-blue rims near the moon.
		vec3 cloud_lit = vec3(0.115, 0.175, 0.275);
		vec3 cloud_dark = vec3(0.024, 0.046, 0.092);
		vec3 cloud_col = mix(cloud_lit, cloud_dark, cloud_shade * 0.85);
		cloud_col += vec3(0.46, 0.66, 0.92) * pow(sun, 8.0) * 0.36 * (1.0 - cloud_shade * 0.45);
		base = mix(base, cloud_col, density * 0.76);
		// Luminous silver-blue full moon disc + soft atmospheric halo matching Entwurf 3.
		base += vec3(0.70, 0.84, 1.0) * (0.16 * pow(sun, 9.0) + 0.45 * pow(sun, 80.0) + 4.4 * smoothstep(0.9990, 0.99945, sun));
		result = mix(result, base, night);
	}
	// A single warm bloom above the distant test range on boss wave start.
	float cone = max(0.0, dot(d, normalize(vec3(0.35, 0.17, -1.0))));
	vec3 col = result + vec3(1.0, 0.51, 0.18) * horizon_glow * (0.54 * pow(cone, 32.0) + 1.35 * pow(cone, 176.0));
	// Lower hemisphere ground bounce for Sky IBL & reflections (invisible above horizon).
	if (d.y < 0.0) {
		vec3 gnd_day = vec3(0.24, 0.17, 0.11);
		vec3 gnd_dusk = vec3(0.18, 0.10, 0.07);
		vec3 gnd_night = vec3(0.012, 0.022, 0.042);
		vec3 gnd = mix(mix(gnd_day, gnd_dusk, dusk), gnd_night, night);
		col = mix(col, gnd, smoothstep(0.0, -0.32, d.y));
	}
	// OpenGL Compatibility parity: exposure-matched tone curve + sRGB encode matching Forward+ saturation.
	if (compact) {
		col = max(col, vec3(0.0)) * mix(0.76, 0.96, night);
		col = col / (col + vec3(0.56)) * 1.24;
		col = pow(clamp(col, vec3(0.0), vec3(1.0)), vec3(1.0 / 2.2));
	}
	COLOR = col;
}
