shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform bool scope=false;
uniform sampler2D view_color : hint_screen_texture, filter_linear;
uniform float aiming=0.;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float r=length(p);
	if(scope && r>.99) discard;
	if(!scope && length(vec2(p.x,min(p.y+.19,0.)))>1.) discard;
	vec3 ray=reflect(-VIEW,NORMAL);
	float edge=smoothstep(.57,1.08,r);
	float streak=pow(max(0.,1.-abs(p.y+.65*p.x+.6*ray.x+.35)),11.);
	ALBEDO=mix(vec3(.016,.14,.152),vec3(.39,.66,.92),streak);
	ALPHA=.048+.16*edge+.11*streak;
	if(scope){
		vec3 magnified=textureLod(view_color,vec2(.5)+(SCREEN_UV-vec2(.5))*.395,0.).rgb;
		float rim_shadow=1.-.48*edge-.38*smoothstep(.84,.99,r);
		ALBEDO=mix(ALBEDO,magnified*max(rim_shadow,0.08)+vec3(.017,.029,.035)*streak,aiming);
		ALPHA=mix(ALPHA,1.,aiming);
		vec2 q=abs(p);
		float wire=min(q.x,q.y);
		float d=max(q.x,q.y);
		float line=(1.-smoothstep(.004,.012,wire))*smoothstep(.04,.08,d);
		line+=step(.58,d)*(1.-smoothstep(.013,.029,wire));
		line+=step(.1,d)*step(d,.55)*step(abs(fract(d*8.+.5)-.5),.045)*step(wire,.038);
		ALBEDO*=1.-clamp(line,0.,1.);
		ALPHA=clamp(ALPHA+line,.0,1.);
	}
}
