shader_type sky;
uniform sampler2D wisps : repeat_enable, filter_linear_mipmap;
void sky(){
	vec3 d=EYEDIR;
	float alt=max(0.,d.y);
	vec3 col=mix(vec3(.24,.34,.56),vec3(.008,.015,.077),smoothstep(.0,.63,alt));
	vec2 uv=d.xz/(alt+.14);
	float stars=texture(wisps,uv*2.9).r;
	col+=vec3(.7,.82,.98)*smoothstep(.84,.9,stars)*smoothstep(.25,.68,alt);
	float arc=.52+.17*sin(uv.x*2.+uv.y*1.1)+.09*sin(uv.x*4.5-uv.y);
	float noise=texture(wisps,uv*vec2(.32,.08)).r;
	float wav=alt-arc-.17*(noise-.5);
	float glow=smoothstep(-.075,.008,wav)*(1.-smoothstep(.0,.35,wav));
	col+=mix(vec3(.012,.39,.33),vec3(.19,.035,.28),smoothstep(.0,.26,wav))*glow*(noise+.14);
	float moon=length(d-normalize(vec3(-.72,.59,-1.)));
	col+=vec3(.38,.65,1.)*(.33*exp(-moon*5.)+.72*exp(-moon*18.)+2.6*(1.-smoothstep(.052,.055,moon)));
	vec2 fog=d.xz/(alt+.1)*.12;
	float cloud=texture(wisps,fog).r*.68+texture(wisps,fog*3.4).r*.32;
	col=mix(col,vec3(.17,.204,.33)*(.52+cloud),smoothstep(.49,.77,cloud)*(1.-smoothstep(.0,.4,alt)));
	COLOR=col;
}
