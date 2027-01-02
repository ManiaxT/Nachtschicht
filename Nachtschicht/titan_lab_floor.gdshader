shader_type spatial;
render_mode specular_schlick_ggx;

// Seamless local coordinates. The floor is shared by the two wide aisles.
uniform sampler2D pattern : repeat_enable, filter_linear_mipmap;
uniform vec4 floor_profile;
uniform vec2 bench;
uniform vec3 resin : source_color = vec3(.34,.42,.45);
uniform vec3 inlay : source_color = vec3(.20,.35,.36);
varying vec2 p;

void vertex() {
	p = VERTEX.xz;
}

float footprint(vec2 pos, vec2 extent) {
	return length(max(abs(pos)-extent,vec2(0.)));
}

void fragment() {
	vec2 rel=p-bench;
	vec2 panel=rel/1.26+.5;
	vec2 edge=(.5-abs(fract(panel)-.5))*1.26;
	vec2 aa=clamp(fwidth(p),vec2(.0001),vec2(1.26));
	vec2 coverage=clamp((.007+aa*.5-edge)/aa,vec2(0.),min(vec2(1.),.014/aa));
	float joint=max(coverage.x,coverage.y);
	vec2 bevel=(1.-smoothstep(vec2(.009),vec2(.017)+aa*.5,edge))*min(vec2(1.),.018/aa);
	float rim=max(bevel.x,bevel.y);
	float fleck=texture(pattern,p*9.).r-.5;
	float band=step(3.21,abs(rel.x))*step(abs(rel.x),3.49);
	float bay=step(max(abs(rel.x)/3.17,abs(rel.y)/1.51),1.);
	float grain=.96+.28*floor_profile.z*fleck;
	vec3 base=mix(resin,inlay,max(band,bay))*grain;
	base*=1.+.15*rim-.72*joint;
	// Contact shadows stay stable in the three-light compatibility profile.
	float d=footprint(rel,vec2(2.36,.91));
	d=min(d,footprint(p-vec2(71.75,.91),vec2(7.43,.681)));
	d=min(d,length(p-vec2(84.396,5.356))-1.19);
	d=min(d,footprint(p-vec2(85.1,5.36),vec2(.65,4.35)));
	d=min(d,footprint(p-vec2(60.62,.94),vec2(1.33,.41)));
	d=min(d,footprint(p-vec2(71.75,11.6),vec2(3.25,.25)));
	float ao=.32+.46*smoothstep(-.02,.37,d)+.22*smoothstep(.15,1.4,d);
	// Broad pools from the two rows of fluorescent fittings.
	vec2 lamp=vec2(mod(rel.x+3.875,7.75)-3.875,abs(p.y-5.392)-3.062);
	float pool=exp(-dot(lamp,lamp)*.19);
	float plasma=exp(-.55*dot(p-vec2(83.,5.36),p-vec2(83.,5.36)));
	vec3 spill=vec3(.62,.85,.85)*pool+vec3(.1,1.3,1.7)*plasma;
	ALBEDO=base*ao*(.86+.25*pool);
	EMISSION=base*ao*spill*(OUTPUT_IS_SRGB?.48:.73);
	ROUGHNESS=mix(floor_profile.x-.15+.044*fleck,.81,joint);
	METALLIC=floor_profile.y;
	SPECULAR=floor_profile.w;
}
