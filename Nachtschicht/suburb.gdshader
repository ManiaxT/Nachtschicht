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
	vec2 gx=dFdx(p), gy=dFdy(p);
	float px_scale=length(gx+gy);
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
	vec3 sand=vec3(.54,.368,.216);
	float lawn=smoothstep(.22,.78,.62*broad+.38*patch);
	vec3 grass=mix(vec3(.062,.118,.030),vec3(.142,.236,.064),lawn);
	float mow=smoothstep(.38,.62,abs(fract((p.x+p.y*.23)*.21)-.5)*2.);
	float blade_fade=1.-smoothstep(.04,.22,px_scale);
	float blades=texture(grain,p*vec2(22.,6.)+patch*.08).r;
	float blades2=texture(grain,p*vec2(8.,26.)+grit*.06).r;
	float straw=smoothstep(.60,.82,.60*broad+.32*patch+.08*blades);
	grass=mix(grass,vec3(.228,.198,.082),straw*.30);
	grass*=.84+.075*mow+.055*(grit-.5)+(.085*(blades-.5)+.05*(blades2-.5))*blade_fade;
	// Lush green lawn cleanly inside the entire playable fence (incl. angled NW corner z=-35.1) + curved South neighborhood lots.
	float yard_n=broad*5.5+patch*2.2;
	float playable_box=max(abs(p.x)-62.,max(-p.y-36.5,p.y-26.));
	float suburb_curve=max(abs(p.x)-92.,max(abs(p.y-z_curve)-29.5,20.-p.y));
	float cul_lawns=min(length(p-vec2(-62.0,49.6))-31.0,length(p-vec2(62.0,60.4))-31.0);
	float edge=min(playable_box,min(suburb_curve,cul_lawns));
	float desert_blend=smoothstep(-5.,8.,edge+yard_n);
	// Variant C Mojave desert sand (50% calmer broad colour clouds, subtle wind ripples & local grit).
	vec3 clay=vec3(.455,.282,.166);
	vec3 dry_soil=vec3(.445,.348,.224);
	float ripple=sin(p.x*1.45+p.y*.38+broad*3.8)*.5+.5;
	vec3 desert=mix(sand*(.91+.16*patch+.055*ripple),clay*(.90+.18*grit),smoothstep(.46,.86,broad*.72+patch*.28));
	desert=mix(desert,dry_soil,.18*smoothstep(.38,.74,patch*.7+speck*.3));
	desert*=.90+.10*grit+.07*speck+.04*micro;
	// Weathered Nevada Test-Site service road safely NORTH of the entire playable fence (z=-46.0, >6m clear!).
	float srv_d=abs(p.y-(-46.0+sin(p.x*.022)*1.4));
	float srv_mask=(1.-smoothstep(2.9,3.8,srv_d))*(1.-smoothstep(84.,98.,abs(p.x)));
	float srv_ruts=band(srv_d-1.05,.30);
	float srv_dash=band(srv_d,.075)*step(.45,fract(p.x*.18));
	vec3 srv_road=vec3(.22,.21,.20)*(.85+.12*patch+.08*grit-.16*srv_ruts);
	srv_road=mix(srv_road,vec3(.78,.58,.24),srv_dash*.68*mix(.34,.90,smoothstep(.28,.68,grit*.65+speck*.35)));
	desert=mix(desert,srv_road,srv_mask*.86);
	vec2 slope=vec2(0.);
	float cavity=1.;
	float soil_rough=.91;
	float soil_mask=desert_blend*(1.-srv_mask);
	if(has_desert && soil_mask>.001 && d>2.0){
		vec2 uv=p/4.6;
		vec3 soil=textureGrad(soil_albedo,uv,gx/4.6,gy/4.6).rgb;
		vec3 packed_soil=textureGrad(soil_orm,uv,gx/4.6,gy/4.6).rgb;
		vec3 mean_soil=OUTPUT_IS_SRGB ? vec3(.518,.475,.412) : vec3(.231,.191,.141);
		desert*=mix(vec3(1.),clamp(soil/mean_soil,vec3(.55),vec3(1.42)),.46*(1.-srv_mask));
		slope=(textureGrad(soil_normal,uv,gx/4.6,gy/4.6).rg*2.-1.)*.42*soil_mask;
		cavity=mix(1.,packed_soil.r,.32*soil_mask);
		soil_rough=mix(.91,packed_soil.g,.75*soil_mask);
	}
	vec3 ground=mix(grass,desert,desert_blend);
	ground=mix(ground,sand,.11*smoothstep(.74,.92,broad*.6+patch*.4));
	// Variant C Sidewalk & Concrete Curb (65% calmer clouds, per-slab subtle tint & crisp anti-aliased Betonfugen).
	vec2 tile_p=p*.44;
	vec2 tile=abs(fract(tile_p)-.5);
	float j_aa=min(.035,px_scale*.38);
	float joint=1.-smoothstep(.005,.013+j_aa,min(tile.x,tile.y));
	float ang_p=atan(p.y,p.x+0.00001);
	float s_arc=sin(ang_p*28.0);
	float arc=1.-smoothstep(.016,.044+j_aa*.9,abs(s_arc));
	float jointwalk=mix(arc,joint,smoothstep(8.5,9.5,p.y));
	vec2 slab_id=floor(tile_p);
	float slab_tone=fract(sin(dot(slab_id,vec2(127.1,311.7)))*43758.5453)-.5;
	float broom=texture(grain,p*vec2(2.2,18.5)).r-.5;
	float walk_uneven=(patch-.5)*.20+(broad-.5)*.08;
	float walk_grain=(grit-.5)*.085+(speck-.5)*.09+(micro-.5)*.055;
	vec3 curb=vec3(.435,.408,.354)*(.92+walk_uneven+.055*slab_tone+walk_grain+.075*broom-.35*jointwalk-.38*band(d-.26,.020));
	// Clean red fire-lane curb paint with subtle concrete grain bleed.
	float curb_paint=(.80+.20*smoothstep(.24,.76,patch*.55+grit*.45))*band(d-.122,.102)*step(p.y,38.0);
	curb=mix(curb,vec3(.47,.115,.048),.85*curb_paint);
	float on_walk=1.-smoothstep(2.07,2.19,d+grit*.055);
	ground=mix(ground,curb,on_walk);
	vec2 walk_bump=vec2(patch-.5,grit-.5)*.13+vec2(speck-.5,broom)*.085;
	slope=mix(slope,walk_bump,on_walk);
	cavity=mix(cavity,1.-.10*jointwalk,on_walk);
	// Variant C Asphalt & Road Markings (45% calmer asphalt clouds, 75% cleaner lane markings, genuinely matte!).
	float lane=abs(abs(p.x)-3.36+(patch-.45)*.008);
	float main_line=band(lane,.040)*smoothstep(10.55,10.95,p.y)*(1.-smoothstep(47.5,49.0,p.y));
	float cross_center=band(abs(p.y-z_curve),.065)*step(.35,fract(p.x*.16))*smoothstep(7.2,8.4,abs(p.x))*(1.-smoothstep(51.0,54.0,abs(p.x)));
	float cross_edge=band(abs(abs(p.y-z_curve)-4.45),.034)*smoothstep(7.2,8.4,abs(p.x))*(1.-smoothstep(51.0,54.0,abs(p.x)));
	float tires=band(d+2.67,.17)+band(d+4.49,.18);
	float agg=smoothstep(.60,.88,speck*.55+micro*.45);
	vec3 road=vec3(.112,.118,.126)*(.80+.14*patch+.14*broad+.11*grit+.09*speck-.17*tires);
	road+=vec3(.042,.043,.045)*agg;
	float on_road=1.-smoothstep(-.05,.0,d);
	float asphalt_rough=.88;
	float asphalt_pores=grit*.58+speck*.28+micro*.14;
	float asphalt_tint=1.;
	if(has_road && on_road>.0){
		// Rotate the crack pattern away from the straight lane. Keep the existing
		// tyre tracks, sand, spills and markings above the scanned surface.
		mat2 turn=mat2(vec2(.96,.28),vec2(-.28,.96));
		vec2 uv=turn*p/3.6;
		vec2 ux=turn*gx/3.6, uy=turn*gy/3.6;
		vec3 scan=textureGrad(road_albedo,uv,ux,uy).rgb;
		vec3 packed_road=textureGrad(road_orm,uv,ux,uy).rgb;
		vec3 road_mean=OUTPUT_IS_SRGB ? vec3(.353,.353,.333) : vec3(.102,.102,.091);
		road*=mix(vec3(1.),clamp(scan/road_mean,vec3(.38),vec3(1.52)),.58);
		float scan_luma=clamp(dot(scan/max(road_mean,vec3(.01)),vec3(.333)),.45,1.45);
		asphalt_pores=mix(asphalt_pores,clamp((scan_luma-.55)*1.15,0.,1.),.45);
		asphalt_tint=mix(1.,clamp(scan_luma,.72,1.22),.48);
		vec2 bump=textureGrad(road_normal,uv,ux,uy).rg*2.-1.;
		slope=transpose(turn)*vec2(bump.x,-bump.y)*.52*on_road;
		cavity=mix(1.,packed_road.r,.42*on_road);
		asphalt_rough=mix(.88,max(packed_road.g,.74),.75);
	}
	// Weathered 1957 road markings with underlying asphalt grain & pores visibly showing through.
	float mark_wear=mix(.28,.90,smoothstep(.28,.68,asphalt_pores))*(1.-.18*clamp(tires,0.,1.));
	vec3 yellow_paint=vec3(.88,.65,.23)*(.88+.16*speck)*asphalt_tint;
	vec3 white_paint=vec3(.82,.80,.74)*(.88+.14*speck)*asphalt_tint;
	road=mix(road,yellow_paint,clamp(main_line+cross_center,0.,1.)*mark_wear);
	road=mix(road,white_paint,cross_edge*.76*mark_wear);
	// Subtle Mojave sand drift along curb gutters.
	road+=vec3(.042,.029,.018)*smoothstep(-1.35,.0,d+.22*patch);
	// Restrained tar repair seams and subtle worn skid marks from the cul-de-sac turn.
	vec2 fault=p+vec2(grit,patch)*.09+vec2(patch,broad)*.48;
	float fissure=abs(texture(grain,fault*.165).r-.52);
	float footprint=min(.1,px_scale*.3);
	float crack=(1.-smoothstep(.0015,.0045+footprint,fissure))*(.0045/(.0045+footprint))*smoothstep(.54,.72,patch);
	if(has_road){crack*=.34;}
	float skid=abs(length(vec2(p.x-1.6,p.y-2.7))-5.68);
	float rubber=band(skid-.853,.128)*smoothstep(-3.,3.,p.y)*smoothstep(.30,.66,patch);
	float oil=smoothstep(.70,.86,broad*.5+patch*.5)*(1.-smoothstep(2.0,9.2,length(p)));
	road*=1.-.48*crack-.36*rubber-.14*oil-.10*smoothstep(.66,.82,speck);
	road+=vec3(.026,.028,.030)*smoothstep(.72,.88,micro);
	ground=mix(ground,road,on_road);
	ground*=1.-.46*band(d,.096)-.20*band(d-2.125,.092);
	// The ground is horizontal. Reconstruct in world space with a positive up component.
	vec2 detail = vec2(grit-.5, speck-.5)*.085;
	vec3 surface_normal = normalize(vec3(slope.x+detail.x,1.,slope.y+detail.y));
	NORMAL = normalize(mat3(VIEW_MATRIX)*surface_normal);
	AO = clamp(cavity, .22, 1.);
	ALBEDO = clamp(ground,vec3(.001),vec3(1.));
	// Keep dry desert asphalt genuinely matte (Grafikleitfaden: matte road readability at night).
	float road_rough=mix(mix(asphalt_rough,.76,clamp(tires,0.,1.)),.58,clamp(crack*.9+oil*.55,0.,1.));
	float walk_rough=clamp(.86+(grit-.5)*.09+(patch-.5)*.06,.78,.94);
	ROUGHNESS=clamp(mix(mix(soil_rough,walk_rough,on_walk),road_rough,on_road),.56,1.);
	SPECULAR=mix(.28,mix(.32,.44,clamp(crack+oil,0.,1.)),on_road);
}
