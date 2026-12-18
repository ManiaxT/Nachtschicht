shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform bool amber;
void fragment(){
	vec2 q=(UV-vec2(.5,.46))*vec2(1.,1.78);
	float aa=max(.002,.52*length(fwidth(q)));
	float grit=texture(patina,q*.54).r;
	vec2 lead=abs(fract(vec2(q.x+q.y*.74,q.x-q.y*.74)*5.0+.5)-.5);
	float lattice=smoothstep(.018,.04+aa*4.,min(lead.x,lead.y));
	vec2 p=vec2(abs(q.x)-.22,q.y);
	float arch=length(vec2(p.x,max(.0,-p.y-.14)*.55));
	float light=smoothstep(.0,.018,.193-arch);
	float rose=length(q+vec2(.0,.523));
	light+=1.-smoothstep(.087,.091+aa,rose);
	float band=abs(fract((q.y+.21)*2.52+.5)-.5);
	float frame=smoothstep(.014,.023+aa*1.6,band);
	float rim=1.-smoothstep(.011,.015+aa,abs(arch-.156));
	float diamond=abs(abs(p.x)+abs(q.y-.144)*.44-.115);
	rim+=1.-smoothstep(.009,.013+aa,diamond);
	vec3 gold=vec3(1.,.51,.118);
	vec3 glass=amber ? vec3(.99,.31,.069) : vec3(.054,.35,.54);
	glass=mix(glass,gold,clamp(rim+step(rose,.08),0.,1.));
	float flame=light*(.34+grit*.93)*(.17+.83*lattice)*(.14+.86*frame);
	ALBEDO=mix(vec3(.013,.012,.023),glass*.44,flame);
	EMISSION=glass*flame;
	ROUGHNESS=.21;
}
