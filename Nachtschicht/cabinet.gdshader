shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform bool clean = false;
void fragment() {
	vec2 p=UV-.5;
	float u=UV.x+.43*UV.y+.38*VIEW.x;
	float glint=smoothstep(.22,.235,u)*(1.-smoothstep(.38,.4,u));
	glint+=.9*smoothstep(.43,.438,u)*(1.-smoothstep(.464,.47,u));
	glint+=.64*smoothstep(.82,.87,u)*(1.-smoothstep(.98,1.04,u));
	float frost=smoothstep(.33,.56,max(abs(p.x),abs(p.y))+(clean?0.:.091*texture(grain,UV*3.).r));
	float dust=clean?0.:smoothstep(.67,.81,texture(grain,UV*vec2(12.,9.)).r);
	ALBEDO=mix(vec3(.067,.17,.19),vec3(.69,.86,.97),glint*.78+.61*frost);
	ALPHA=.066+.119*glint+.16*frost+.13*dust;
}
