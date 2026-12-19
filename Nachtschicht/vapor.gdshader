shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D vapor : repeat_enable,filter_linear_mipmap;
uniform vec3 smoke_tint : source_color;
varying float phase;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	phase=dot(p.xz,vec2(.13,.41));
	float h=1.-UV.y;
	vec3 side=normalize(INV_VIEW_MATRIX[0].xyz);
	vec3 at=p+side*(UV.x-.5)*(.17+.86*h)*length(MODEL_MATRIX[0].xyz);
	at.y+=h*length(MODEL_MATRIX[1].xyz);
	at.x+=h*h*13.+h*.64*sin(TIME*.54+phase);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at,1.);
}
void fragment(){
	float h=1.-UV.y;
	vec2 q=vec2(UV.x-.5,h);
	vec2 uv=q*vec2(.41,.84)-vec2(.0,TIME*.082+phase);
	float drift=texture(vapor,uv).r;
	float eddy=texture(vapor,uv*2.7+vec2(TIME*.032,.0)).r;
	float shape=1.-smoothstep(.12,.48,abs(q.x+.26*(drift-.5)));
	ALBEDO=smoke_tint*(.42+.64*drift+.4*eddy);
	ALPHA=.62*shape*smoothstep(.28,.65,.6*drift+.4*eddy)*smoothstep(0.,.04,h)*(1.-smoothstep(.12,1.,h));
}
