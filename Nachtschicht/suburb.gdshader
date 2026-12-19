shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec2 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float band(float x,float w){
	return 1.-smoothstep(w,w+max(.01,fwidth(x)),abs(x));
}
void fragment(){
	vec2 p=pos;
	float broad=texture(grain,p*.043).r;
	float patch=texture(grain,p*.285).r;
	float grit=texture(grain,p*3.93).r;
	float speck=texture(grain,p*12.33).r;
	float d=min(length(p)-10.85,max(abs(p.x)-5.66,-p.y));
	vec3 sand=vec3(.53,.351,.198);
	float lawn=smoothstep(.22,.74,.38*broad+.45*patch+.17*grit);
	vec3 grass=mix(vec3(.034,.069,.016),vec3(.135,.244,.056),lawn);
	grass*=.58+.47*grit+.42*speck+.072*step(.5,fract((p.x+p.y*.23)*.21));
	float edge=max(abs(p.x)-66.,abs(p.y)-31.);
	vec3 ground=mix(grass,sand*(.52+.78*patch),smoothstep(-3.,3.,edge+broad*4.));
	ground=mix(ground,sand,.46*smoothstep(.68,.84,broad*.5+patch*.5));
	vec2 tile=abs(fract(p*.5)-.5);
	float joint=band(min(tile.x,tile.y),.004);
	float arc=band(fract(atan(p.y,p.x)*9.55)-.5,.008);
	float jointwalk=mix(arc,joint,step(9.,p.y));
	vec3 curb=vec3(.405,.379,.32)*(.87+patch*.26-.27*jointwalk-.36*band(d-.26,.018));
	curb=mix(curb,vec3(.46,.104,.04),.81*band(d-.122,.102)*smoothstep(.36,.49,patch));
	ground=mix(ground,curb,1.-smoothstep(2.07,2.19,d+grit*.085));
	float lane=abs(abs(p.x)-3.36+(patch-.45)*.021);
	float tires=band(d+2.67,.17)+band(d+4.49,.18);
	vec3 road=vec3(.10,.106,.112)*(.5+.39*patch+.54*broad+.19*grit-.2*tires);
	road=mix(road,vec3(.82,.59,.22),band(lane,.036)*step(10.,p.y)*smoothstep(.36,.66,grit));
	road+=vec3(.047,.031,.02)*smoothstep(-1.45,.0,d+.31*patch);
	ground=mix(ground,road,1.-smoothstep(-.05,.0,d));
	ground*=1.-.49*band(d,.093)-.18*band(d-2.125,.089);
	ALBEDO=ground*(.52+.41*grit+.38*speck+.14*patch);
	ROUGHNESS=.88;
	NORMAL_MAP=vec3(.5+(grit-.5)*.49,.5+(speck-.5)*.42,1.);
}
