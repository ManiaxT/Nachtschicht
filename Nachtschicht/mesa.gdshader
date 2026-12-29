shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform sampler2D strata : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float dusk;
uniform float night;
uniform vec3 sun_dir = vec3(-.56,.63,-.65);

varying vec3 world_p;
varying vec3 world_n;

void vertex(){
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment(){
	vec3 n=normalize(world_n);
	vec3 to_center=normalize(vec3(-world_p.x,0.0,-world_p.z));
	if(dot(n,to_center)<-0.35) n=-n;

	// Subtle faceted cliff blend (calm Variant C mountains: 80% less grainy pixel noise).
	vec3 geo_n=normalize(cross(dFdx(world_p),dFdy(world_p)));
	if(dot(geo_n,n)<0.0) geo_n=-geo_n;

	float elev=clamp(UV.x,0.0,1.0);
	float tier=clamp(UV.y,0.0,1.0);
	vec2 horiz=world_p.xz;
	float az=dot(horiz,vec2(0.76,0.65));
	float az2=dot(horiz,vec2(-0.65,0.76));

	float macro=texture(strata,horiz*0.0068).r;
	float crag=texture(strata,vec2(az*0.015,world_p.y*0.040)+macro*0.20).r;
	float gully=texture(strata,vec2(az2*0.030,world_p.y*0.010)+crag*0.14).r;
	float detail=texture(strata,vec2(az*0.068,world_p.y*0.11)+gully*0.08).r;
	float micro=texture(strata,horiz*0.12+world_p.y*0.05).r;

	// Broad horizontal Mojave sandstone sedimentary strata (clean readable geological layers).
	float bed_y=world_p.y*0.22+macro*2.8+sin(az*0.020)*1.2+crag*0.55;
	float band1=sin(bed_y*3.0)*0.5+0.5;
	float band2=sin(bed_y*7.8+crag*1.4)*0.5+0.5;
	float ledge=smoothstep(0.64,0.88,band1*0.72+band2*0.28);

	// Calm macro cliff relief without noisy high-frequency speckling (fades smoothly with tier distance).
	float dist_calm=1.0-0.55*tier;
	float bump=(ledge*0.072+crag*0.042+gully*0.032+detail*0.012)*dist_calm;
	vec3 dx=dFdx(world_p),dy=dFdy(world_p);
	vec3 rx=cross(dy,n),ry=cross(n,dx);
	float det=dot(dx,rx);
	vec3 n_pert=normalize(max(abs(det),0.000001)*n-sign(det)*(dFdx(bump)*rx+dFdy(bump)*ry)*3.2);
	n=normalize(mix(n_pert,geo_n,0.16*dist_calm)+vec3((crag-0.5)*0.22,(detail-0.5)*0.08,(gully-0.5)*0.22)*dist_calm);

	// Slope classification: stratified sandstone cliff faces vs smooth sandy talus aprons.
	float steep=1.0-smoothstep(0.48,0.86,n.y);
	float talus=smoothstep(0.42,0.84,n.y)*(1.0-smoothstep(0.18,0.72,elev));

	// Cohesive Mojave / Red Rock Canyon sandstone palette (calm broad strata, 80% less grain).
	vec3 deep_red=vec3(0.40,0.20,0.13);
	vec3 rust_ochre=vec3(0.62,0.38,0.235);
	vec3 buff_sand=vec3(0.76,0.57,0.40);
	vec3 pale_cap=vec3(0.84,0.70,0.53);
	vec3 scree_col=vec3(0.60,0.43,0.28)*(0.94+0.09*micro+0.06*gully);

	vec3 cliff=mix(deep_red,rust_ochre,smoothstep(0.24,0.76,band1));
	cliff=mix(cliff,buff_sand,ledge*0.64);
	cliff=mix(cliff,pale_cap,smoothstep(0.60,0.94,elev+crag*0.14)*0.42);

	// Restrained vertical canyon erosion streaks on foreground/mid cliffs only.
	float varnish=smoothstep(0.60,0.86,gully*0.72+detail*0.28)*steep*dist_calm;
	cliff=mix(cliff,vec3(0.24,0.15,0.12),varnish*0.28);

	// Subtle desert scrub tone tucked near low valley bases.
	float scrub_zone=smoothstep(0.55,0.84,n.y)*(1.0-smoothstep(0.12,0.42,elev))*(1.0-tier*0.6);
	float scrub=smoothstep(0.66,0.84,detail*0.6+micro*0.4)*scrub_zone;
	vec3 rock_base=mix(scree_col,cliff,clamp(steep*1.12+0.24-talus*0.52,0.0,1.0));
	rock_base=mix(rock_base,vec3(0.28,0.31,0.18),scrub*0.35);
	rock_base*=0.93+0.08*detail+0.04*micro;

	// Time-of-day Nevada atmospheric lighting & strong 3-tier Tiefenstaffelung (aligned to Entwurf 3 at night).
	vec3 shadow_tint=vec3(0.38,0.31,0.39);
	vec3 sun_tint=vec3(1.12,0.98,0.84);
	vec3 rim_col=vec3(0.16,0.12,0.08);
	vec3 valley_air=vec3(0.82,0.69,0.55);
	vec3 far_air=vec3(0.66,0.67,0.74);
	vec3 desert_floor=vec3(0.55,0.39,0.25)*(0.94+0.08*micro);

	// Golden hour / Sunset transition
	shadow_tint=mix(shadow_tint,vec3(0.24,0.16,0.30),dusk);
	sun_tint=mix(sun_tint,vec3(1.20,0.64,0.38),dusk);
	rim_col=mix(rim_col,vec3(0.28,0.13,0.06),dusk);
	valley_air=mix(valley_air,vec3(0.78,0.46,0.34),dusk);
	far_air=mix(far_air,vec3(0.48,0.30,0.42),dusk);
	desert_floor=mix(desert_floor,vec3(0.45,0.27,0.18)*(0.94+0.08*micro),dusk);

	// Entwurf 3 Night: deep midnight slate-blue silhouetted mountain ranges with crisp cool moonlight rim!
	shadow_tint=mix(shadow_tint,vec3(0.022,0.042,0.085),night);
	sun_tint=mix(sun_tint,vec3(0.105,0.165,0.285),night);
	rim_col=mix(rim_col,vec3(0.042,0.072,0.140),night);
	valley_air=mix(valley_air,vec3(0.042,0.075,0.145),night);
	far_air=mix(far_air,vec3(0.026,0.052,0.112),night);
	desert_floor=mix(desert_floor,vec3(0.048,0.068,0.108)*(0.94+0.08*micro),night);

	float ndl=dot(n,sun_dir);
	float sun_lit=smoothstep(-0.20,0.84,ndl+(crag-0.5)*0.14);
	float cavity=clamp(0.62+0.38*smoothstep(0.06,0.58,elev)+0.10*(gully-0.5)-0.10*varnish,0.48,1.08);
	vec3 lit=rock_base*mix(shadow_tint,sun_tint,sun_lit)*cavity;

	// Subtle sunlit / moonlit ridge crest separation between overlapping tiers.
	float crest_rim=smoothstep(0.62,0.96,elev)*smoothstep(0.22,0.88,sun_lit)*(1.0-tier*0.42);
	lit+=rim_col*crest_rim;

	// Distinct 3-tier aerial perspective (Tiefenstaffelung): foreground warm, mid misty, far cool hazy silhouette.
	float valley_mist=(1.0-smoothstep(0.0,0.54,elev+0.08*(macro-0.5)))*(0.20+0.34*tier);
	float dist_haze=clamp(0.05+0.22*tier+0.15*tier*tier,0.0,0.60);
	vec3 air=mix(valley_air,far_air,clamp(tier*1.05,0.0,1.0));

	// Seamless blend into desert floor at Tier-0 base (zero hard horizon line).
	float base_blend=1.0-smoothstep(0.0,0.095,elev);
	lit=mix(lit,desert_floor,base_blend*(1.0-tier)*0.78);

	vec3 col=mix(lit,air,clamp(dist_haze+valley_mist*0.48,0.0,0.72));
	// OpenGL Compatibility (OUTPUT_IS_SRGB) outputs unshaded ALBEDO directly to sRGB; apply exposure-matched tone + gamma curve.
	if (OUTPUT_IS_SRGB) {
		col=max(col,vec3(0.0))*mix(0.74,0.96,night);
		col=col/(col+vec3(0.54))*1.22;
		col=pow(clamp(col,vec3(0.0),vec3(1.0)),vec3(1.0/2.2));
	}
	ALBEDO=col;
}
