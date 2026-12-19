shader_type spatial;
render_mode cull_disabled;
uniform sampler2D silk : repeat_enable,filter_linear_mipmap;
void vertex(){
	float t=UV.x;
	float phase=dot(MODEL_MATRIX[3].xz,vec2(.31,.21));
	float u=8.5*t-3.4*TIME+phase+UV.y*.83;
	float wind=.15*sin(u)+.037*sin(2.4*u);
	VERTEX=vec3(2.04*t,(.5-UV.y)*.86+t*(.054*sin(u)-.092*t),wind*t);
	NORMAL=normalize(vec3(-t*1.38*cos(u),.14*t*cos(u),1.));
}
void fragment(){
	float wear=texture(silk,UV*vec2(.67,.34)).r;
	if(UV.x>1.-.21*(1.-abs(UV.y*2.-1.))-.037*wear) discard;
	vec2 q=(UV-vec2(.31,.5))*vec2(2.36,1.);
	float trim=1.-smoothstep(.019,.032,abs(abs(UV.y-.5)-.423));
	float rim=1.-smoothstep(.016,.029,abs(length(q)-.303));
	float star=1.-smoothstep(.26,.31,max(abs(q.x),abs(q.y))+min(abs(q.x),abs(q.y))*3.);
	float mark=max(star,max(rim,trim));
	ALBEDO=mix(vec3(.39,.009,.025),vec3(.98,.56,.165),mark)*(.54+wear);
	if(!FRONT_FACING) NORMAL=-NORMAL;
	EMISSION=ALBEDO*.23;
	ROUGHNESS=.72;
}
