shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D strata : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 facet;

void vertex(){
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facet = NORMAL;
}

void fragment(){
	vec3 n = normalize(facet);
	if (dot(n, vec3(14.0, 0.0, 21.0) - pos) < 0.0) n = -n;
	vec2 p = vec2(dot(pos.xz, vec2(0.63, 0.78)) + 0.31 * pos.y, pos.y);
	vec2 q = vec2(dot(pos.xz, vec2(-0.76, 0.65)) - 0.15 * pos.y, pos.y);
	float ridge = texture(strata, q * vec2(0.026, 0.007) + p * 0.005).r;
	float scree = texture(strata, p * 0.083 + q * 0.029).r;
	float grit = texture(strata, q * vec2(0.22, 0.094)).r;
	float fine = texture(strata, p * 0.38 + q * 0.15).r;
	float layer = UV.y;
	vec3 facets = normalize(cross(dFdx(pos), dFdy(pos)));
	if (dot(facets, n) < 0.0) facets = -facets;
	n = normalize(mix(n, facets, 0.46) + vec3(0.72 * (ridge - 0.5) + 0.24 * (fine - 0.5), scree - 0.5, 0.54 * (grit - 0.5)));
	vec3 moon_dir = normalize(vec3(-0.72, 0.67, -1.0));
	float light = smoothstep(-0.38, 0.90, dot(n, moon_dir) + 0.68 * (scree - 0.5) + 0.36 * (grit - 0.5) + 0.18 * (fine - 0.5));
	float snow = smoothstep(0.46, 0.69, 0.38 * UV.x + 0.44 * n.y + 0.16 * layer + 0.84 * (ridge - 0.5) + 0.68 * (scree - 0.5) + 0.34 * (grit - 0.5));
	// Deep moonlit slate-indigo rock & silvery snow slopes (never harsh pitch-black cutout teeth).
	vec3 rock = mix(vec3(0.026, 0.044, 0.082), vec3(0.088, 0.136, 0.228), light);
	vec3 ice = mix(vec3(0.095, 0.162, 0.285), vec3(0.42, 0.56, 0.78), light);
	vec3 face = mix(rock, ice, snow) * (0.58 + 0.52 * scree + 0.22 * grit + 0.12 * fine);
	// Smooth alpine valley fog & distance aerial perspective matched to winter twilight atmosphere.
	float valley = 1.0 - smoothstep(0.0, 0.78, UV.x + 0.20 * (ridge - 0.5));
	float dist_mist = smoothstep(140.0, 380.0, length(pos - vec3(0.0, 24.0, -10.0))) * 0.28;
	vec3 air = mix(vec3(0.11, 0.175, 0.285), vec3(0.24, 0.34, 0.49), layer);
	float haze = clamp(0.26 + 0.26 * layer + 0.58 * valley + dist_mist, 0.0, 0.93);
	ALBEDO = mix(face, air, haze);
}
