shader_type sky;
uniform sampler2D wisps : repeat_enable, filter_linear_mipmap;
uniform vec3 zenith : source_color;
uniform vec3 horizon : source_color;
uniform vec3 clouds : source_color;
uniform vec3 source_dir = vec3(-0.45,0.32,-0.83);
uniform float cover = 0.45;
uniform bool is_night = false;
void sky(){
	vec3 d=EYEDIR;
	float elevation=max(0.0,d.y);
	float alignment=max(0.,dot(normalize(source_dir),d));
	vec3 hue=mix(horizon,zenith,smoothstep(0.02,0.86,pow(elevation,0.75)));
	vec2 p=d.xz/(elevation+0.09)*vec2(0.11,0.28);
	float w=texture(wisps,p*0.48).r;
	float edge=texture(wisps,p*1.6+w*0.08).r;
	float a=smoothstep(0.38,0.69,0.7*w+0.3*edge+cover-0.48);
	vec3 warm=is_night ? vec3(0.42,0.68,0.92) : vec3(1.,0.53,0.25);
	hue+=warm*(0.29*pow(alignment,8.)+0.62*pow(alignment,55.));
	vec3 cloud=clouds*(1.15-w*0.55)+warm*pow(alignment,9.)*max(0.,0.69-w)*0.8;
	hue=mix(hue,cloud,a*smoothstep(0.0,0.17,elevation));
	hue+=warm*(1.-a*0.85)*(3.*smoothstep(0.9988,0.9991,alignment)+0.4*pow(alignment,270.));
	if (d.y < 0.0) {
		vec3 gnd = is_night ? vec3(0.015, 0.025, 0.045) : vec3(0.14, 0.12, 0.10);
		hue = mix(hue, gnd, smoothstep(0.0, -0.32, d.y));
	}
	COLOR=hue;
}
