shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D road_albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D road_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D road_orm : repeat_enable, filter_linear_mipmap;
uniform sampler2D soil_albedo : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D soil_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D soil_orm : repeat_enable, filter_linear_mipmap;
uniform bool has_road;
uniform bool has_desert;
varying vec2 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float band(float x, float w) {
	return 1.0 - smoothstep(w, w + .025, abs(x));
}
void fragment(){
	vec2 p=pos;
	float broad=texture(grain,p*.043).r;
	float patch=texture(grain,p*.285).r;
	float grit=texture(grain,p*3.93).r;
	float speck=texture(grain,p*12.33).r;
	float micro=texture(grain,p*29.5).r;
	// Playable cul-de-sac + curving suburban Trinity Drive terminating in two neighbor cul-de-sacs!
	float d_main=min(length(p)-10.85,max(abs(p.x)-5.66,max(-p.y,p.y-57.0)));
	float z_curve=55.0+sin(p.x*0.032)*5.8;
	float d_curve=max(abs(p.y-z_curve)-5.4,abs(p.x)-62.0);
	float d_cul_w=length(p-vec2(-62.0,49.6))-10.85;
	float d_cul_e=length(p-vec2(62.0,60.4))-10.85;
	float d=min(min(d_main,d_curve),min(d_cul_w,d_cul_e));
	vec3 sand=vec3(.53,.351,.198);
	float lawn=smoothstep(.20,.78,.32*broad+.46*patch+.22*grit);
	vec3 grass=mix(vec3(.044,.088,.020),vec3(.148,.262,.064),lawn);
	float mow=smoothstep(.42,.58,abs(fract((p.x+p.y*.23)*.21)-.5)*2.);
	float blades=texture(grain,p*vec2(26.,7.)+patch*.11).r;
	float blades2=texture(grain,p*vec2(9.,31.)+grit*.08).r;
	float straw=smoothstep(.58,.76,.39*broad+.45*patch+.16*blades);
	float clover=smoothstep(.76,.92,speck*.6+micro*.4);
	grass=mix(grass,vec3(.236,.209,.072),straw*.46);
	grass+=vec3(.028,.045,.012)*clover;
	grass*=.64+.18*grit+.16*speck+.105*mow+.18*blades+.10*blades2;
	// Lush green lawn cleanly inside the entire playable fence (incl. angled NW corner z=-35.1) + curved South neighborhood lots.
	float yard_n=broad*5.5+patch*2.2;
	float playable_box=max(abs(p.x)-62.,max(-p.y-36.5,p.y-26.));
	float suburb_curve=max(abs(p.x)-92.,max(abs(p.y-z_curve)-29.5,20.-p.y));
	float cul_lawns=min(length(p-vec2(-62.0,49.6))-31.0,length(p-vec2(62.0,60.4))-31.0);
	float edge=min(playable_box,min(suburb_curve,cul_lawns));
	float desert_blend=smoothstep(-5.,8.,edge+yard_n);
	vec3 clay=vec3(.41,.23,.13);
	vec3 dry_soil=vec3(.38,.31,.20);
	float ripple=sin(p.x*1.6+p.y*.4+broad*5.2)*.5+.5;
	vec3 desert=mix(sand*(.72+.40*patch+.08*ripple),clay*(.76+.40*grit),smoothstep(.48,.82,broad*.65+patch*.35));
	desert=mix(desert,dry_soil,.28*smoothstep(.35,.72,patch*.7+speck*.3));
	desert*=.80+.20*grit+.14*speck+.06*micro;
	// Weathered Nevada Test-Site service road safely NORTH of the entire playable fence (z=-46.0, >6m clear!).
	float srv_d=abs(p.y-(-46.0+sin(p.x*.022)*1.4));
	float srv_mask=(1.-smoothstep(2.9,3.8,srv_d))*(1.-smoothstep(84.,98.,abs(p.x)));
	float srv_ruts=band(srv_d-1.05,.30);
	float srv_dash=band(srv_d,.075)*step(.45,fract(p.x*.18));
	vec3 srv_road=vec3(.21,.20,.19)*(.74+.24*patch+.16*grit-.20*srv_ruts);
	srv_road=mix(srv_road,vec3(.76,.56,.22),srv_dash*.55*smoothstep(.32,.66,grit));
	desert=mix(desert,srv_road,srv_mask*.86);
	// Compute gradients before branching so the road/soil boundaries keep correct mips.
	vec2 gx=dFdx(p), gy=dFdy(p);
	vec2 slope=vec2(0.);
	float cavity=1.;
	float soil_rough=.90;
	float soil_mask=desert_blend*(1.-srv_mask);
	if(has_desert && soil_mask>.001 && d>2.0){
		vec2 uv=p/4.;
		vec3 soil=textureGrad(soil_albedo,uv,gx/4.,gy/4.).rgb;
		vec3 packed_soil=textureGrad(soil_orm,uv,gx/4.,gy/4.).rgb;
		vec3 mean_soil=OUTPUT_IS_SRGB ? vec3(.518,.475,.412) : vec3(.231,.191,.141);
		desert*=mix(vec3(1.),clamp(soil/mean_soil,vec3(.35),vec3(1.7)),.72*(1.-srv_mask));
		slope=(textureGrad(soil_normal,uv,gx/4.,gy/4.).rg*2.-1.)*.58*soil_mask;
		cavity=mix(1.,packed_soil.r,.45*soil_mask);
		soil_rough=mix(.90,packed_soil.g,soil_mask);
	}
	vec3 ground=mix(grass,desert,desert_blend);
	ground=mix(ground,sand,.20*smoothstep(.76,.92,broad*.5+patch*.5));
	vec2 tile=abs(fract(p*.44)-.5);
	float joint=1.-smoothstep(.006,.014,min(tile.x,tile.y));
	float s_arc=sin(atan(p.y,p.x+0.00001)*28.0);
	float arc=1.-smoothstep(.018,.052,abs(s_arc));
	float jointwalk=mix(arc,joint,smoothstep(8.5,9.5,p.y));
	float broom=texture(grain,p*vec2(2.2,18.5)).r;
	float slab_var=patch;
	vec3 curb=vec3(.425,.398,.342)*(.82+patch*.16+.09*slab_var+.09*speck+.06*broom-.38*jointwalk-.42*band(d-.26,.020));
	curb=mix(curb,vec3(.46,.104,.04),.84*band(d-.122,.102)*smoothstep(.34,.48,patch)*step(p.y,38.0));
	float on_walk=1.-smoothstep(2.07,2.19,d+grit*.085);
	ground=mix(ground,curb,on_walk);
	slope*=1.-on_walk;
	cavity=mix(cavity,1.,on_walk);
	float lane=abs(abs(p.x)-3.36+(patch-.45)*.021);
	float main_line=band(lane,.038)*smoothstep(10.55,10.95,p.y)*(1.-smoothstep(47.5,49.0,p.y));
	float cross_center=band(abs(p.y-z_curve),.065)*step(.35,fract(p.x*.16))*smoothstep(7.2,8.4,abs(p.x))*(1.-smoothstep(51.0,54.0,abs(p.x)));
	float cross_edge=band(abs(abs(p.y-z_curve)-4.45),.032)*smoothstep(7.2,8.4,abs(p.x))*(1.-smoothstep(51.0,54.0,abs(p.x)));
	float tires=band(d+2.67,.17)+band(d+4.49,.18);
	float agg=smoothstep(.58,.86,speck*.55+micro*.45);
	vec3 road=vec3(.102,.108,.116)*(.64+.28*patch+.28*broad+.18*grit+.14*speck-.22*tires);
	road+=vec3(.058,.059,.060)*agg;
	float on_road=1.-smoothstep(-.05,.0,d);
	float asphalt_rough=.85;
	if(has_road && on_road>.0){
		// Rotate the crack pattern away from the straight lane. Keep the existing
		// tyre tracks, sand, spills and markings above the scanned surface.
		mat2 turn=mat2(vec2(.96,.28),vec2(-.28,.96));
		vec2 uv=turn*p/3.6;
		vec2 ux=turn*gx/3.6, uy=turn*gy/3.6;
		vec3 scan=textureGrad(road_albedo,uv,ux,uy).rgb;
		vec3 packed_road=textureGrad(road_orm,uv,ux,uy).rgb;
		vec3 road_mean=OUTPUT_IS_SRGB ? vec3(.353,.353,.333) : vec3(.102,.102,.091);
		road*=mix(vec3(1.),clamp(scan/road_mean,vec3(.18),vec3(1.9)),.82);
		vec2 bump=textureGrad(road_normal,uv,ux,uy).rg*2.-1.;
		slope=transpose(turn)*vec2(bump.x,-bump.y)*.65*on_road;
		cavity=mix(1.,packed_road.r,.54*on_road);
		asphalt_rough=mix(.85,packed_road.g,.8);
	}
	road=mix(road,vec3(.86,.62,.22),clamp(main_line+cross_center,0.,1.)*smoothstep(.32,.62,grit));
	road=mix(road,vec3(.78,.76,.70),cross_edge*.72*smoothstep(.36,.64,grit));
	road+=vec3(.050,.034,.021)*smoothstep(-1.45,.0,d+.31*patch);
	// Crushed aggregate, glossy branching tar repair seams and worn skid marks from the turn.
	vec2 fault=p+vec2(grit,patch)*.107+vec2(patch,broad)*.59;
	float fissure=abs(texture(grain,fault*.165).r-.52);
	// Fade subpixel seams instead of widening them into dark patches at distance.
	float footprint=min(.1,length(gx+gy)*.3);
	float crack=(1.-smoothstep(.0015,.0045+footprint,fissure))*(.0045/(.0045+footprint))*smoothstep(.52,.70,patch);
	if(has_road){crack*=.36;}
	float skid=abs(length(vec2(p.x-1.6,p.y-2.7))-5.68);
	float rubber=band(skid-.853,.128)*smoothstep(-3.,3.,p.y)*smoothstep(.29,.64,patch);
	float oil=smoothstep(.68,.84,broad*.5+patch*.5)*(1.-smoothstep(2.0,9.5,length(p)));
	road*=1.-.62*crack-.46*rubber-.20*oil-.16*smoothstep(.65,.8,speck);
	road+=vec3(.036,.038,.040)*smoothstep(.70,.88,micro);
	ground=mix(ground,road,on_road);
	ground*=1.-.52*band(d,.096)-.22*band(d-2.125,.092);
	// The ground is horizontal. Reconstruct in world space with a positive
	// up component instead of normalizing a near-zero screen derivative.
	vec2 detail = vec2(grit-.5, speck-.5)*.11;
	vec3 surface_normal = normalize(vec3(slope.x+detail.x,1.,slope.y+detail.y));
	NORMAL = normalize(mat3(VIEW_MATRIX)*surface_normal);
	AO = clamp(cavity, .1, 1.);
	ALBEDO = clamp(ground,vec3(.001),vec3(1.));
	float road_rough=mix(mix(asphalt_rough,.72,clamp(tires,0.,1.)),.26,clamp(crack*1.1+oil*.65,0.,1.));
	ROUGHNESS=clamp(mix(mix(soil_rough,.80,on_walk),road_rough,on_road),.24,1.);
	SPECULAR=mix(.38,mix(.48,.74,clamp(crack+oil,0.,1.)),on_road);
}
