shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D strata : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 facet;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facet=NORMAL;
}
void fragment(){
	vec3 n=normalize(facet);
	if (dot(n,vec3(14.,0.,21.)-pos)<0.) n=-n;
	vec2 p=vec2(dot(pos.xz,vec2(.63,.78))+.31*pos.y,pos.y);
	vec2 q=vec2(dot(pos.xz,vec2(-.76,.65))-.15*pos.y,pos.y);
	float ridge=texture(strata,q*vec2(.026,.007)+p*.005).r;
	float scree=texture(strata,p*.083+q*.029).r;
	float grit=texture(strata,q*vec2(.22,.094)).r;
	float fine=texture(strata,p*.36+q*.14).r;
	float layer=UV.y;
	vec3 facets=normalize(cross(dFdx(pos),dFdy(pos)));
	if(dot(facets,n)<0.) facets=-facets;
	n=normalize(mix(n,facets,.48)+vec3(.74*(ridge-.5)+.22*(fine-.5),scree-.5,.55*(grit-.5)));
	float light=smoothstep(-.34,.92,dot(n,normalize(vec3(-.72,.67,-1.)))+.72*(scree-.5)+.38*(grit-.5)+.16*(fine-.5));
	float snow=smoothstep(.54,.73,.34*UV.x+.41*n.y+.18*layer+.90*(ridge-.5)+.72*(scree-.5)+.34*(grit-.5));
	vec3 rock=mix(vec3(.006,.014,.032),vec3(.058,.098,.182),light);
	vec3 ice=mix(vec3(.058,.112,.225),vec3(.31,.44,.66),light);
	vec3 face=mix(rock,ice,snow)*(.50+.62*scree+.24*grit+.12*fine);
	float valley=1.-smoothstep(.0,.84,UV.x+.22*(ridge-.5));
	vec3 air=mix(vec3(.045,.094,.178),vec3(.175,.252,.410),layer);
	ALBEDO=mix(face,air,clamp(.18+.30*layer+.58*valley,.0,.92));
}
