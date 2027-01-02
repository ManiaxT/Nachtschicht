shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform sampler2D sparks : repeat_enable,filter_linear_mipmap;
uniform float age=0.;
uniform float seed=0.;
uniform bool arc=false;
uniform vec4 tint : source_color=vec4(0.);
uniform vec4 tint2 : source_color=vec4(0.);

void fragment() {
	vec2 p=(UV-.5)*2.;
	float heat=1.-smoothstep(.006,.038,age);
	vec2 wind=vec2(.45*sin(seed)*age,-1.34*age);
	vec2 v=p-wind;
	vec2 warp=vec2(seed,.83*age);
	float m=texture(sparks,v*.46+warp).r;
	float grit=texture(sparks,v*1.7-warp).r;
	float plume=1.-smoothstep(.04,.44+age*.88,length(v)+.42*(m-.5));
	float smoke=plume*smoothstep(.35,.68,m*.75+grit*.25)*smoothstep(.0,.038,age)*(1.-smoothstep(.04,.29,age));
	float r=length(p);
	float a=atan(p.y,p.x+.00001)+seed;
	float fingers=pow(max(0.,cos(7.*a+.29*sin(a*3.))),8.);
	float burst=(.32+.23*fingers+.12*sin(3.*a+1.3))*(.6+.81*grit);
	float fire=1.-smoothstep(.02,burst+.047,r+.11*(m-.5));
	float bloom=exp(-r*4.5);
	vec3 orange=arc?vec3(.035,.48,1.):vec3(1.,.223,.022);
	if(tint.a>0.) orange=tint.rgb;
	vec3 outer=tint2.a>0.?mix(orange,tint2.rgb,smoothstep(0.18,0.72,r)*(0.55+0.45*fingers)):orange;
	vec3 light=mix(outer,vec3(1.,.92,.74),fire);
	ALBEDO=vec3(.34,.38,.43)*smoke*.4+light*(bloom*.81+fire*4.)*heat;
	ALPHA=1.-smoothstep(.78,.999,r);
}
