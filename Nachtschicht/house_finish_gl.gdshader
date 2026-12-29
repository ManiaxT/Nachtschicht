shader_type spatial;
// Compatibility only. The static furniture batch uses the workshop surface
// IDs, with no weapon finishes, animated effects or anisotropic texture reads.
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;
varying vec3 local;
varying vec3 axis;

void vertex() {
	local = VERTEX;
	axis = NORMAL;
}

void fragment() {
	vec3 v = abs(axis);
	vec2 p = v.x > max(v.y,v.z) ? local.zy : (v.y > v.z ? local.zx : local.xy);
	float kind = round(UV.x);
	float edge = UV.y;
	float cloud = texture(wear,p*1.93).r;
	float grain = texture(wear,p*42.).r-.5;
	float wood = texture(wear,vec2(p.x*1.6,p.y*18.+.4*cloud)).r;
	vec3 dye = COLOR.rgb;
	vec3 base = dye*(.78+.45*cloud+.34*grain);
	float metal = .81;
	float rough = .35+.26*grain;
	float glow = .115;
	if (kind==1. || kind==8.) {
		float fold = kind==8. ? .019*sin(62.*p.y+5.*cloud) : .08*edge;
		base = dye*(.88+.13*(cloud-.5)+.09*grain+fold);
		rough = .76+.1*grain;
		metal = .02;
	} else if (kind==2. || kind==5.) {
		metal = .88;
		rough = .26+.12*grain;
	} else if (kind==3. || kind==10.) {
		if (kind==3.) base = dye*(.97+.1*(cloud-.5)+.07*grain);
		metal = .22;
		rough = .21+.1*grain;
		if (kind==10.) glow+=.27;
	} else if (kind==4.) {
		base = dye*(.54+.78*wood+.08*grain);
		metal = .02;
		rough = .48+.11*grain-.1*edge;
	} else if (kind==6.) {
		metal = .08;
		glow += 1.55;
		rough = .24;
	} else if (kind==9. || kind==12.) {
		metal = .1;
		rough = .56+.2*grain;
	} else if (kind==11.) {
		base = dye*.12;
		rough = .85;
		metal = 0.;
		glow = 4.5;
	}
	ALBEDO = mix(base,vec3(.49),metal*edge*.30);
	METALLIC = metal;
	ROUGHNESS = clamp(rough-.09*edge,.12,.92);
	float rim = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	EMISSION = base*glow+vec3(.46,.61,.8)*rim*rim*rim*(metal*.142+.055)+metal*(.065+.09*edge);
}
