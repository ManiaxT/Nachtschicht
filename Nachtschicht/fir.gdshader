shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=pos.xz+pos.y*vec2(.21,-.37);
	float fleck=texture(grain,p*1.35).r;
	float drift=texture(grain,p*.31).r;
	float cap=smoothstep(.35,.52,UV.x+.56*(fleck-.5)+.4*(drift-.5));
	vec3 pine=mix(vec3(.006,.026,.032),vec3(.035,.124,.106),fleck);
	vec3 snow=mix(vec3(.24,.39,.53),vec3(.77,.87,.96),drift);
	ALBEDO=mix(pine,snow,cap)*(.65+.37*UV.y);
	ROUGHNESS=.9;
	BACKLIGHT=vec3(.035,.064,.08);
}
