shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
uniform bool paving;
uniform bool outside;
uniform bool planks;
varying vec3 world_p;
varying vec3 world_n;
void vertex(){
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float noise_at(vec2 p){return texture(patina,p).r;}
float hash21(vec2 p){
	vec3 z=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	z+=dot(z,z.yzx+33.33);
	return fract((z.x+z.y)*z.z);
}
void fragment(){
	vec3 n=abs(world_n);
	vec2 uv=n.y>0.6 ? world_p.xz : (n.z>n.x ? world_p.xy : world_p.zy);
	float grain=noise_at(uv*.74);
	float damp=noise_at(uv*.084);
	float fine=noise_at(uv*3.47);
	vec2 cell=planks ? vec2(.31,5.6) : (paving?vec2(.73,.56):vec2(.92,.44));
	vec2 p=(uv+vec2(grain,fine)*.032)/cell;
	p.x+=planks?0.:.5*mod(floor(p.y),2.);
	float block=hash21(floor(p));
	vec2 d=abs(fract(p)-.5)*cell;
	vec2 edge=cell*.5-d;
	float seam=min(edge.x,edge.y);
	float gap=.008+.016*grain;
	float bevel=smoothstep(gap,gap+.045,seam);
	float mortar=smoothstep(.002,gap,seam);
	float cuts=noise_at(uv*vec2(.9,.055));
	float structure=.55+.47*block+.58*(grain-.5)+.46*(fine-.5)+.54*(damp-.5);
	vec3 stone=tint*structure*(.71+.55*cuts)*(.65+.35*bevel);
	if(planks) stone*=.4+1.12*noise_at(uv*vec2(4.,.14));
	stone*=.27+.73*mortar;
	float snow=0.;
	if(outside && world_n.y>.68){
		vec2 local=abs(mod(uv+7.,14.)-7.);
		float path=smoothstep(.65,3.8,min(local.x,local.y));
		float crust=.62*damp+.28*noise_at(uv*.21)+.16*grain+.07*fine;
		snow=smoothstep(.46,.61,crust+path*.24-.11*(1.-path));
		stone=mix(stone,vec3(.72,.83,.94)*(.61+grain*.35+fine*.12),snow);
	}
	float height=(.022*bevel+.009*mortar+.023*grain+.007*fine)*(1.-snow*.88)+snow*.024;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 a=cross(dy,NORMAL),b=cross(NORMAL,dx);
	float det=dot(dx,a);
	NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(height)*a+dFdy(height)*b));
	ALBEDO=stone;
	ROUGHNESS=mix(paving?.36+.33*grain:.86,.85,snow);
}
