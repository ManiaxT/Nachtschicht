shader_type sky;
uniform sampler2D wisps : repeat_enable, filter_linear_mipmap;
float hash(vec2 p){
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void sky(){
	vec3 d=EYEDIR;
	float alt=max(0.,d.y);
	vec3 col=mix(vec3(.119,.197,.34),vec3(.002,.006,.034),smoothstep(.03,.61,alt));
	vec2 stars=d.xz/(1.+alt)*246.;
	vec2 id=floor(stars);
	float s=hash(id);
	float pinpoint=length(fract(stars)-.24-.52*vec2(hash(id+1.),hash(id-1.)));
	col+=vec3(.8,.87,1.)*smoothstep(.943,1.,s)*(1.-smoothstep(.008,.137,pinpoint))*smoothstep(.19,.46,alt);
	// The lower rim of each auroral curtain is sharply defined over a diffuse violet veil.
	vec2 v=d.xz/max(length(d.xz),.001);
	for(int i=0;i<2;i++){
		float j=float(i);
		vec2 uv=v*vec2(.83,.64)+vec2(.13,.41)*j;
		float a=texture(wisps,uv*.43).r;
		float arc=.45+j*.137+.102*sin(v.x*6.+v.y*3.+j)+.25*(a-.5);
		float y=alt-arc;
		float ray=texture(wisps,uv*2.7+vec2(y*.22,.0)).r;
		float silk=texture(wisps,uv*9.+vec2(y*.36,.0)).r;
		float fade=smoothstep(-.031,.006,y)*exp(-max(0.,y)*10.);
		vec3 hue=mix(vec3(.019,.54,.35),vec3(.245,.063,.43),smoothstep(-.03,.168,y));
		col+=hue*fade*(.085+.54*ray+.36*silk)*smoothstep(.19,.67,a)*(1.-.41*j);
	}
	vec3 moon_dir=normalize(vec3(-.72,.67,-1.));
	float moon=length(d-moon_dir);
	vec2 q=vec2(dot(d,normalize(cross(moon_dir,vec3(0.,1.,0.)))),d.y-moon_dir.y)/.047;
	float rock=.62*texture(wisps,q*.16).r+.26*texture(wisps,q*.51).r+.12*texture(wisps,q*2.).r;
	float maria=smoothstep(.414,.613,rock);
	float disk=1.-smoothstep(.045,.047,moon);
	col+=vec3(.34,.54,.97)*(.24*exp(-moon*5.)+.57*exp(-moon*23.));
	col=mix(col,vec3(1.48,1.81,2.1)*(.46+.6*maria+.29*rock)*(.87-.25*q.x),disk);
	vec2 fog=d.xz/(alt+.12)*vec2(.116,.17);
	float cloud=texture(wisps,fog).r*.68+texture(wisps,fog*3.4).r*.32;
	col=mix(col,vec3(.101,.147,.26)*(.57+cloud),smoothstep(.46,.79,cloud)*(1.-smoothstep(.14,.53,alt)));
	COLOR=col;
}
