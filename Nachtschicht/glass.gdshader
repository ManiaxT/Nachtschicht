shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform bool amber;

void fragment(){
	vec2 q = (UV - vec2(0.5, 0.46)) * vec2(1.0, 1.78);
	float aa = max(0.0016, 0.48 * length(fwidth(q)));
	float grit = texture(patina, q * 0.68).r;
	float micro = texture(patina, q * 2.4).r;
	vec2 lead = abs(fract(vec2(q.x + q.y * 0.74, q.x - q.y * 0.74) * 5.2 + 0.5) - 0.5);
	float lattice = smoothstep(0.020, 0.044 + aa * 3.8, min(lead.x, lead.y));
	vec2 p = vec2(abs(q.x) - 0.22, q.y);
	float arch = length(vec2(p.x, max(0.0, -p.y - 0.14) * 0.55));
	float light = smoothstep(0.0, 0.018, 0.195 - arch);
	float rose = length(q + vec2(0.0, 0.523));
	light += 1.0 - smoothstep(0.088, 0.094 + aa, rose);
	float band = abs(fract((q.y + 0.21) * 2.52 + 0.5) - 0.5);
	float frame = smoothstep(0.015, 0.025 + aa * 1.6, band);
	float rim = 1.0 - smoothstep(0.011, 0.016 + aa, abs(arch - 0.156));
	float diamond = abs(abs(p.x) + abs(q.y - 0.144) * 0.44 - 0.115);
	rim += 1.0 - smoothstep(0.009, 0.014 + aa, diamond);
	float warm_grad = smoothstep(-0.85, 0.75, q.y);
	vec3 gold = vec3(1.0, 0.64, 0.22);
	vec3 glass = amber
		? mix(vec3(0.95, 0.24, 0.05), vec3(1.0, 0.58, 0.14), warm_grad)
		: mix(vec3(0.06, 0.28, 0.58), vec3(0.18, 0.62, 0.84), warm_grad);
	glass = mix(glass, gold, clamp(rim + step(rose, 0.082), 0.0, 1.0));
	float glow_pulse = 0.94 + 0.06 * sin(TIME * 2.3 + q.x * 7.0);
	float flame = light * (0.42 + grit * 0.68 + micro * 0.22) * (0.14 + 0.86 * lattice) * (0.14 + 0.86 * frame) * glow_pulse;
	ALBEDO = mix(vec3(0.015, 0.016, 0.028), glass * 0.52, flame);
	EMISSION = glass * flame * (amber ? 1.15 : 0.95);
	ROUGHNESS = 0.18;
	CLEARCOAT = 0.45;
	CLEARCOAT_ROUGHNESS = 0.15;
}
