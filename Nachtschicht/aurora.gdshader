shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform sampler2D pattern : repeat_enable, filter_linear_mipmap;
void fragment() {
	float h=1.-UV.y;
	float t=TIME*.24;
	float u=UV.x+.023*h*sin(t*3.+UV.x*11.);
	float streak=texture(pattern,vec2(u*2.46+.03*sin(t),h*.054-t*.24)).r;
	float haze=texture(pattern,vec2(u*.88,h*.56-t)).r;
	float shaft=pow(max(0.,.5+.5*sin(u*182.+t)),14.)*.28;
	float fade=1.-smoothstep(.28,.50,abs(UV.x-.5));
	float layer=(shaft+streak*streak+haze*.67)*pow(1.-h,3.);
	ALBEDO=mix(vec3(.05,.4,.91),vec3(.11,.91,.98),streak);
	ALPHA=.62*fade*(layer+.2*pow(1.-h,1.24)+.84*exp(-h*18.));
}
