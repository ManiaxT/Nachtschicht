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
	float layer=UV.y;
	vec3 facets=normalize(cross(dFdx(pos),dFdy(pos)));
	if(dot(facets,n)<0.) facets=-facets;
	n=normalize(mix(n,facets,.42)+vec3(.67*(ridge-.5),scree-.5,.49*(grit-.5)));
	float light=smoothstep(-.38,.94,dot(n,normalize(vec3(-.72,.59,-1.)))+.76*(scree-.5)+.39*(grit-.5));
	float snow=smoothstep(.57,.74,.33*UV.x+.39*n.y+.19*layer+.92*(ridge-.5)+.75*(scree-.5)+.36*(grit-.5));
	vec3 rock=mix(vec3(.006,.013,.03),vec3(.047,.086,.165),light);
	vec3 ice=mix(vec3(.053,.102,.21),vec3(.27,.39,.59),light);
	vec3 face=mix(rock,ice,snow)*(.52+.65*scree+.24*grit);
	float valley=1.-smoothstep(.0,.83,UV.x+.24*(ridge-.5));
	vec3 air=mix(vec3(.047,.092,.17),vec3(.168,.24,.392),layer);
	ALBEDO=mix(face,air,clamp(.22+.32*layer+.57*valley,.0,.93));
}
