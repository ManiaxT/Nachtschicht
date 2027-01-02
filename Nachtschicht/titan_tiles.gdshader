shader_type spatial;
render_mode specular_schlick_ggx;

// Metre-aligned glaze shared by the wash bays and the shell. Tile size and
// grout stay continuous across dividers, independent of the mesh UVs.
uniform vec4 wall_profile;
uniform vec4 floor_profile;
uniform vec3 porcelain : source_color = vec3(0.81,0.87,0.82);
uniform vec3 lagoon : source_color = vec3(0.12,0.42,0.44);
uniform vec3 slate : source_color = vec3(0.29,0.43,0.46);
varying vec3 position_m;
varying vec3 axis;

void vertex() {
	position_m = VERTEX;
	axis = NORMAL;
}

void fragment() {
	vec3 p = position_m;
	bool ground = axis.y > 0.9 && p.y < 0.1;
	vec2 uv = abs(axis.y)>0.9 ? p.xz : (abs(axis.x)>0.9 ? p.zy : p.xy);
	float size = ground ? 0.5 : 0.25;
	vec2 cell = uv/size;
	vec2 local = fract(cell)-0.5;
	vec2 dist = (0.5-abs(local))*size;
	// Integrate the 6 mm joint across one pixel so it thins out in the distance.
	vec2 aa = clamp(fwidth(uv),vec2(.0001),vec2(size));
	vec2 edge = clamp((.003+aa*.5-dist)/aa,vec2(0.),min(vec2(1.),.006/aa));
	float joint = max(edge.x,edge.y);
	float variation = fract(dot(fract(floor(cell)*vec2(.7147,.3931)),vec2(19.73,87.29)));
	vec4 profile = ground ? floor_profile : wall_profile;
	float band = floor(p.y*4.);
	vec3 paint = band < 7. ? lagoon : porcelain;
	if (band==0. || band==7.) paint = lagoon*.47;
	float ao = .51+.49*smoothstep(.02,.58,p.y);
	if (ground) {
		paint = slate;
		if (p.x < 61.5) paint=mix(lagoon,porcelain,.3);
		// Darken the foot of the lockers and the junctions with shower walls.
		vec2 lockers = max(abs(vec2(p.x-71.75,abs(p.z-17.)-4.))-vec2(2.35,.49),vec2(0.));
		float seam = min(length(lockers),p.x-58.82);
		ao=.48+.52*smoothstep(.0,.73,seam);
	}
	// Glaze varies slightly between tiles. Water changes gloss only at the
	// three showers and directly below the spray arch.
	float wet = ground ? max(1.-smoothstep(60.2,61.55,p.x),
		1.-smoothstep(.72,1.52,abs(p.x-83.94))) : 0.;
	vec3 base = paint*(1.+.21*profile.z*(variation-.5));
	ALBEDO = mix(base,paint*.38,joint)*ao;
	ROUGHNESS = mix(profile.x-.12*wet+.026*(variation-.5),.86,joint);
	SPECULAR = profile.w;
	METALLIC = profile.y;
	vec2 rim = (1.-smoothstep(vec2(.003),vec2(.009)+aa*.5,dist))*sign(local);
	vec2 slope = .085*rim*(1.-joint)*(1.-smoothstep(vec2(.01),vec2(.04),aa));
	vec3 tilt = abs(axis.y)>.9 ? vec3(slope.x,0.,slope.y) :
		(abs(axis.x)>.9 ? vec3(0.,slope.y,slope.x) : vec3(slope,0.));
	NORMAL = normalize(NORMAL+mat3(VIEW_MATRIX)*tilt);
}
