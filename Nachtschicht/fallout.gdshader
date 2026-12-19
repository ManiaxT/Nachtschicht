shader_type sky;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;

void sky() {
	vec3 d=EYEDIR;
	float elevation=max(d.y,0.);
	float sun=max(0.,dot(d,normalize(vec3(-.56,.63,-.65))));
	vec3 base=mix(vec3(.94,.77,.57),vec3(.06,.236,.51),smoothstep(.0,.68,pow(elevation,.63)));
	vec2 uv=(d.xz+vec2(.1,.04))*.15/(elevation+.065);
	float low=texture(grain,uv).r;
	float high=texture(grain,uv*3.6+low*.087).r;
	float density=smoothstep(.511,.736,low*.72+high*.28)*smoothstep(.025,.176,elevation);
	vec3 white=mix(vec3(1.02,.92,.79),vec3(.54,.65,.76),smoothstep(.42,.85,high));
	base=mix(base,white,density);
	base+=vec3(1.,.82,.53)*(.22*pow(sun,9.)+.52*pow(sun,85.)+6.*smoothstep(.9993,.9996,sun));
	COLOR=base;
}
