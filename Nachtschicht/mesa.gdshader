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

	// Geometric facet normal blended slightly for crisp craggy cliff planes.
	vec3 geo_n=normalize(cross(dFdx(world_p),dFdy(world_p)));
	if(dot(geo_n,n)<0.0) geo_n=-geo_n;

	// Projected canyon & cliff coordinates (horizontal tilted sedimentary beds + vertical erosion gullies).
	float elev=clamp(UV.x,0.0,1.0);
	float tier=clamp(UV.y,0.0,1.0);
	vec2 horiz=world_p.xz;
	float az=dot(horiz,vec2(0.76,0.65));
	float az2=dot(horiz,vec2(-0.65,0.76));

	float macro=texture(strata,horiz*0.0085).r;
	float crag=texture(strata,vec2(az*0.022,world_p.y*0.055)+macro*0.24).r;
	float gully=texture(strata,vec2(az2*0.048,world_p.y*0.012)+crag*0.18).r;
	float detail=texture(strata,vec2(az*0.11,world_p.y*0.18)+gully*0.12).r;
	float micro=texture(strata,horiz*0.19+world_p.y*0.08).r;

	// Tilted geological rock strata (Mojave / Red Rock Canyon sandstone bands).
	float bed_y=world_p.y*0.26+macro*3.2+sin(az*0.025)*1.4+crag*0.85;
	float band1=sin(bed_y*3.4)*0.5+0.5;
	float band2=sin(bed_y*9.2+crag*2.2)*0.5+0.5;
	float ledge=smoothstep(0.68,0.88,band1*0.65+band2*0.35);

	// Perturb normal with rock ledges, vertical erosion ribs & fine stone grain.
	float bump=ledge*0.09+crag*0.065+gully*0.05+detail*0.032+micro*0.015;
	vec3 dx=dFdx(world_p),dy=dFdy(world_p);
	vec3 rx=cross(dy,n),ry=cross(n,dx);
	float det=dot(dx,rx);
	vec3 n_pert=normalize(max(abs(det),0.000001)*n-sign(det)*(dFdx(bump)*rx+dFdy(bump)*ry)*6.5);
	n=normalize(mix(n_pert,geo_n,0.28)+vec3((crag-0.5)*0.42,(detail-0.5)*0.22,(gully-0.5)*0.42));

	// Slope classification: steep stratified sandstone cliffs vs sandy scree/talus aprons & valley washes.
	float steep=1.0-smoothstep(0.46,0.86,n.y);
	float talus=smoothstep(0.42,0.84,n.y)*(1.0-smoothstep(0.18,0.72,elev));

	// Authentic Mojave / Nevada desert sandstone palette.
	vec3 deep_red=vec3(0.36,0.165,0.105);
	vec3 rust_ochre=vec3(0.60,0.34,0.205);
	vec3 buff_sand=vec3(0.76,0.56,0.38);
	vec3 pale_cap=vec3(0.84,0.70,0.52);
	vec3 scree_col=vec3(0.58,0.40,0.25)*(0.80+0.34*micro+0.16*gully);

	vec3 cliff=mix(deep_red,rust_ochre,smoothstep(0.22,0.78,band1));
	cliff=mix(cliff,buff_sand,ledge*0.72);
	cliff=mix(cliff,pale_cap,smoothstep(0.62,0.95,elev+crag*0.18)*0.48);

	// Dark desert-varnish mineral streaks running vertically down steep rock faces.
	float varnish=smoothstep(0.56,0.84,gully*0.65+detail*0.35)*steep;
	cliff=mix(cliff,vec3(0.18,0.11,0.095),varnish*0.52);

	// Subtle dry desert sagebrush scrub clinging to lower valley slopes & crevices.
	float scrub_zone=smoothstep(0.52,0.82,n.y)*(1.0-smoothstep(0.14,0.48,elev));
	float scrub=smoothstep(0.62,0.82,detail*0.55+micro*0.45)*scrub_zone;
	vec3 rock_base=mix(scree_col,cliff,clamp(steep*1.15+0.22-talus*0.55,0.0,1.0));
	rock_base=mix(rock_base,vec3(0.24,0.28,0.15),scrub*0.55);
	rock_base*=0.74+0.36*detail+0.18*micro;

	// Time-of-day aware Nevada lighting matching town.gd directional light & sky dome.

	vec3 shadow_tint=vec3(0.30,0.23,0.31); // Cool dusty violet-ochre desert canyon shadow
	vec3 sun_tint=vec3(1.18,1.02,0.86);    // Warm Nevada afternoon sunlight
	vec3 rim_col=vec3(0.18,0.13,0.08);
	vec3 valley_air=vec3(0.80,0.65,0.50);
	vec3 far_air=vec3(0.68,0.61,0.62);
	vec3 desert_floor=vec3(0.55,0.38,0.23)*(0.86+0.24*micro);
	shadow_tint=mix(shadow_tint,vec3(0.20,0.13,0.24),dusk);
	sun_tint=mix(sun_tint,vec3(1.26,0.66,0.38),dusk);
	rim_col=mix(rim_col,vec3(0.32,0.14,0.06),dusk);
	valley_air=mix(valley_air,vec3(0.76,0.44,0.32),dusk);
	far_air=mix(far_air,vec3(0.46,0.28,0.38),dusk);
	desert_floor=mix(desert_floor,vec3(0.44,0.25,0.17)*(0.86+0.24*micro),dusk);
	shadow_tint=mix(shadow_tint,vec3(0.055,0.075,0.135),night);
	sun_tint=mix(sun_tint,vec3(0.22,0.29,0.44),night);
	rim_col=mix(rim_col,vec3(0.06,0.09,0.16),night);
	valley_air=mix(valley_air,vec3(0.075,0.11,0.185),night);
	far_air=mix(far_air,vec3(0.045,0.07,0.135),night);
	desert_floor=mix(desert_floor,vec3(0.095,0.11,0.145)*(0.86+0.24*micro),night);
	float ndl=dot(n,sun_dir);
	float sun_lit=smoothstep(-0.18,0.82,ndl+(crag-0.5)*0.24);
	float cavity=clamp(0.48+0.52*smoothstep(0.05,0.55,elev)+0.22*(gully-0.5)-0.20*varnish,0.35,1.15);

	vec3 lit=rock_base*mix(shadow_tint,sun_tint,sun_lit)*cavity;

	// Subtle sunlit / moonlit rim highlight on high ridge crests.
	float crest_rim=smoothstep(0.65,0.98,elev)*smoothstep(0.25,0.90,sun_lit)*(1.0-tier*0.5);
	lit+=rim_col*crest_rim;

	// Multi-tier atmospheric desert haze & valley mist between mountain ranges!
	float valley_mist=(1.0-smoothstep(0.0,0.52,elev+0.12*(macro-0.5)))*(0.24+0.34*tier);
	float dist_haze=clamp(0.04+0.22*tier+0.12*tier*tier,0.0,0.54);
	vec3 air=mix(valley_air,far_air,tier);

	// Blend seamlessly into desert floor at the very base of Tier 0 so there is zero hard seam.
	float base_blend=1.0-smoothstep(0.0,0.085,elev);
	lit=mix(lit,desert_floor,base_blend*(1.0-tier)*0.75);

	ALBEDO=mix(lit,air,clamp(dist_haze+valley_mist*0.52,0.0,0.68));
}
