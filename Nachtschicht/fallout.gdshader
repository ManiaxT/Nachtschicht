shader_type sky;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float dusk;
uniform float night;
uniform float dust;
uniform float horizon_glow;
uniform vec3 sun_dir = vec3(-0.56, 0.63, -0.65);

float star_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void sky() {
	vec3 d = EYEDIR;
	float elevation = max(d.y, 0.0);
	vec3 sdir = normalize(sun_dir);
	float sun = max(0.0, dot(d, sdir));
	vec2 uv = (d.xz + vec2(0.1, 0.04)) * 0.15 / (elevation + 0.065);
	float low = texture(grain, uv).r;
	float high = texture(grain, uv * 3.6 + low * 0.087).r;
	float density = smoothstep(0.511, 0.736, low * 0.72 + high * 0.28) * smoothstep(0.025, 0.176, elevation);

	vec3 result = vec3(0.);
	if (dusk < 1.) {
		// Bright Sunny Nevada Afternoon (Default).
		vec3 base = mix(vec3(0.94, 0.77, 0.57), vec3(0.06, 0.236, 0.51), smoothstep(0.0, 0.68, pow(elevation, 0.63)));
		vec3 white = mix(vec3(1.02, 0.92, 0.79), vec3(0.54, 0.65, 0.76), smoothstep(0.42, 0.85, high));
		base = mix(base, white, density);
		base += vec3(1.0, 0.82, 0.53) * (0.22 * pow(sun, 9.0) + 0.52 * pow(sun, 85.0) + 6.0 * smoothstep(0.9993, 0.9996, sun));
		result = mix(base,vec3(.92,.57,.30), dust*.42*(1.-smoothstep(.0,.32,elevation)));
	}
	if (dusk > 0. && night < 1.) {
		// Dramatic Mojave Desert Golden Hour / Sunset!
		vec3 horiz = vec3(1.02, 0.44, 0.24);
		vec3 mid_c = vec3(0.58, 0.28, 0.36);
		vec3 zen = vec3(0.09, 0.11, 0.26);
		vec3 base = mix(horiz, mid_c, smoothstep(0.0, 0.28, elevation));
		base = mix(base, zen, smoothstep(0.22, 0.78, elevation));
		vec3 cloud_col = mix(vec3(1.08, 0.56, 0.30), vec3(0.26, 0.18, 0.30), smoothstep(0.32, 0.84, high));
		cloud_col += vec3(1.0, 0.52, 0.20) * pow(sun, 5.0) * 0.55;
		base = mix(base, cloud_col, density * 0.92);
		base += vec3(1.0, 0.62, 0.28) * (0.34 * pow(sun, 7.0) + 0.72 * pow(sun, 58.0) + 6.5 * smoothstep(0.9990, 0.9995, sun));
		result = mix(result,base,dusk);
	}
	if (night > 0.) {
		// Crisp Starlit & Moonlit Mojave Desert Night!
		vec3 horiz = vec3(0.055, 0.085, 0.145);
		vec3 zen = vec3(0.010, 0.018, 0.045);
		vec3 base = mix(horiz, zen, smoothstep(0.0, 0.62, pow(elevation, 0.65)));
		// Crisp pinpoint desert stars across the upper dome (circular sub-cell falloff, no blocky squares).
		vec2 st_p = (d.xz / (elevation + 0.24)) * 220.0;
		vec2 suv = floor(st_p);
		vec2 sf = fract(st_p) - 0.5;
		float sh = star_hash(suv);
		float s_dot = (1.0 - smoothstep(0.04, 0.32, length(sf)));
		float star = smoothstep(0.993, 0.9996, sh) * s_dot * smoothstep(0.06, 0.30, elevation) * (1.0 - density * 0.9);
		vec3 s_tint = mix(vec3(0.78, 0.88, 1.0), vec3(1.0, 0.92, 0.80), fract(sh * 53.7));
		base += s_tint * star * 1.85;
		// Moonlit dark cloud wisps + cool silver-blue full moon disc.
		vec3 cloud_col = mix(vec3(0.11, 0.16, 0.24), vec3(0.03, 0.05, 0.09), smoothstep(0.35, 0.82, high));
		cloud_col += vec3(0.45, 0.62, 0.85) * pow(sun, 12.0) * 0.35;
		base = mix(base, cloud_col, density * 0.78);
		base += vec3(0.68, 0.82, 1.0) * (0.14 * pow(sun, 10.0) + 0.42 * pow(sun, 95.0) + 4.2 * smoothstep(0.9991, 0.9995, sun));
		result = mix(result,base,night);
	}
	// A single warm bloom above the distant test range. No full-screen flash.
	float cone = max(0.,dot(d,normalize(vec3(.35,.17,-1.))));
	COLOR = result + vec3(1.,.51,.18)*horizon_glow*(.54*pow(cone,32.)+1.35*pow(cone,176.));
}
