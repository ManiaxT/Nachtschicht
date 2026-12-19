shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform sampler2D smoke : repeat_enable, filter_linear;
instance uniform float seed = 0.0;
varying float phase;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	phase=seed>0.0 ? seed : dot(p,vec3(3.1,1.4,6.3));
	vec3 side=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
	vec3 at=p+side*(UV.x-.5)*length(MODEL_MATRIX[0].xyz);
	at.y+=(1.-UV.y)*length(MODEL_MATRIX[1].xyz);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at,1.);
}
void fragment(){
	vec2 q=vec2(UV.x-.5,1.-UV.y);
	float t=TIME+phase;
	float plume=texture(smoke,vec2(q.x*.38,q.y*.27-t*.44)).r;
	float flick=texture(smoke,vec2(q.x*.81+t*.1,q.y*.43-t*.73)).r;
	q.x-=(plume-.52)*q.y*.37+.067*q.y*sin(q.y*11.-6.*t);
	float shape=1.-length(vec2(q.x*4.4,q.y*1.51+.16));
	float f=shape+(.65*(plume-.48)+.35*(flick-.5))*(.36+1.31*q.y);
	float spark=0.;
	for(int i=0;i<4;i++){
		float age=fract(t*.77+float(i)*.27);
		vec2 ember=vec2(sin(t*4.+float(i)*31.+age*2.)*.19,.13+age*.82);
		spark+=(1.-smoothstep(.002,.021,length((q-ember)*vec2(1.55,.65))))*(1.-age);
	}
	vec3 flame=mix(vec3(2.5,.19,.012),vec3(3.4,1.48,.21),smoothstep(.02,.42,f));
	flame=mix(flame,vec3(4.,3.1,1.5),smoothstep(.43,.88,f));
	float corona=exp(-length(vec2(q.x*9.,q.y*5.-.87)));
	ALBEDO=flame*smoothstep(-.1,.08,f)+vec3(1.,.192,.02)*(corona+.97*spark);
	ALPHA=smoothstep(.0,.04,q.y)*(1.-smoothstep(.92,1.,q.y))*(1.-smoothstep(.37,.5,abs(q.x)));
}
