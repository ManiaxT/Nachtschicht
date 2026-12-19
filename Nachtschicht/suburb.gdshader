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
	float lawn=smoothstep(.20,.78,.32*broad+.46*patch+.22*grit);
	vec3 grass=mix(vec3(.048,.092,.022),vec3(.142,.252,.062),lawn);
	float mow=smoothstep(.42,.58,abs(fract((p.x+p.y*.23)*.21)-.5)*2.);
	float blades=texture(grain,p*vec2(23.,5.)+patch*.094).r;
	float straw=smoothstep(.57,.74,.39*broad+.45*patch+.16*blades);
	grass=mix(grass,vec3(.236,.209,.072),straw*.53);
	grass*=.67+.21*grit+.18*speck+.112*mow+.156*blades;
	// Soft noise-warped suburban yard envelope covering outer bungalow blocks before fading to Mojave desert.
	float yard_n=broad*9.0+patch*3.5;
	float edge=max(abs(p.x)-70.,max(-p.y-46.,p.y-62.));
	float desert_blend=smoothstep(-6.,10.,edge+yard_n);
	vec3 clay=vec3(.41,.23,.13);
	vec3 dry_soil=vec3(.38,.31,.20);
	vec3 desert=mix(sand*(.72+.44*patch),clay*(.76+.40*grit),smoothstep(.48,.82,broad*.65+patch*.35));
	desert=mix(desert,dry_soil,.28*smoothstep(.35,.72,patch*.7+speck*.3));
	desert*=.82+.22*grit+.12*speck;
	// Subtle dusty east-west desert perimeter track behind the Firehouse connecting bunker & towers.
	float track_d=abs(p.y-(-33.5+sin(p.x*.04)*2.2));
	float track_mask=(1.-smoothstep(1.3,2.8,track_d))*(1.-smoothstep(78.,96.,abs(p.x)));
	float ruts=band(track_d-.68,.24);
	desert=mix(desert,vec3(.50,.39,.27)*(.82+.18*grit-.16*ruts),track_mask*.68);
	vec3 ground=mix(grass,desert,desert_blend);
	ground=mix(ground,sand,.20*smoothstep(.76,.92,broad*.5+patch*.5));
	vec2 tile=abs(fract(p*.5)-.5);
	float joint=band(min(tile.x,tile.y),.005);
	float s_arc=sin(atan(p.y,p.x)*9.0*3.14159265);
	float arc=1.-smoothstep(.018,.042+max(.01,fwidth(s_arc)),abs(s_arc));
	float jointwalk=mix(arc,joint,smoothstep(8.5,9.5,p.y));
	vec3 curb=vec3(.415,.389,.332)*(.86+patch*.18+.10*speck-.32*jointwalk-.38*band(d-.26,.018));
	curb=mix(curb,vec3(.46,.104,.04),.81*band(d-.122,.102)*smoothstep(.36,.49,patch));
	float on_walk=1.-smoothstep(2.07,2.19,d+grit*.085);
	ground=mix(ground,curb,on_walk);
	float lane=abs(abs(p.x)-3.36+(patch-.45)*.021);
	float tires=band(d+2.67,.17)+band(d+4.49,.18);
	vec3 road=vec3(.105,.111,.118)*(.68+.28*patch+.30*broad+.16*grit+.10*speck-.22*tires);
	road=mix(road,vec3(.84,.61,.23),band(lane,.036)*smoothstep(10.55,10.95,p.y)*smoothstep(.34,.64,grit));
	road+=vec3(.047,.031,.02)*smoothstep(-1.45,.0,d+.31*patch);
	// Aggregate, fine branching tar seams and worn skid marks from the turn.
	vec2 fault=p+vec2(grit,patch)*.107+vec2(patch,broad)*.59;
	float fissure=abs(texture(grain,fault*.165).r-.52);
	float crack=(1.-smoothstep(.001,.003+fwidth(fissure),fissure))*smoothstep(.56,.73,patch);
	float skid=abs(length(vec2(p.x-1.6,p.y-2.7))-5.68);
	float rubber=band(skid-.853,.128)*smoothstep(-3.,3.,p.y)*smoothstep(.29,.64,patch);
	road*=1.-.56*crack-.46*rubber-.19*smoothstep(.65,.8,speck);
	road+=vec3(.044,.045,.045)*smoothstep(.69,.86,grit);
	float on_road=1.-smoothstep(-.05,.0,d);
	ground=mix(ground,road,on_road);
	ground*=1.-.49*band(d,.093)-.18*band(d-2.125,.089);
	float h=.007*patch+.0035*grit+.0022*speck-.0065*jointwalk*on_walk*(1.-on_road)-.007*on_road*crack;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 rx=cross(dy,NORMAL),ry=cross(NORMAL,dx);
	float det=dot(dx,rx);
	NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(h)*rx+dFdy(h)*ry));
	ALBEDO=ground;
	ROUGHNESS=mix(.88,mix(.84,.74,tires),on_road);
}
