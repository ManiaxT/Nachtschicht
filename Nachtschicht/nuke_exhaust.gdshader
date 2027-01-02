shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, fog_disabled, depth_draw_never, shadows_disabled;

uniform sampler3D vapor : repeat_enable, filter_linear;
uniform float clock;

void vertex() {
	// Keep the root at the nozzle, even as the vehicle pitches over.
	vec3 up = normalize(MODEL_MATRIX[1].xyz);
	vec3 axis = normalize(cross(up,CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz));
	vec3 p = MODEL_MATRIX[3].xyz + axis*VERTEX.x + up*VERTEX.y;
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}

void fragment() {
	vec2 p = vec2(UV.x*2.-1.,UV.y);
	float n = texture(vapor,vec3(p.x*.16,p.y*.50-clock*1.41,clock*.27)).r;
	float f = texture(vapor,vec3(p.x*.37,p.y*.97-clock*2.78,clock*.45)).r;
	float radius = .14+.16*p.y+.055*sin(p.y*24.)+.23*(n-.5)*p.y;
	float center = p.x+(f-.5)*p.y*.19;
	float taper = smoothstep(0.,.64,1.-p.y+(n-.55)*.32);
	float core = exp(-abs(center)*1.07/max(.012,radius))*taper*(.88+.39*f);
	vec3 col = mix(vec3(1.,.19,.018),vec3(1.,.99,.74),smoothstep(.14,.76,core+(.42-p.y)*.86));
	col += vec3(.14,.13,.34)*(1.-smoothstep(.0,.18,p.y));
	float halo = exp(-abs(p.x)*4.)*max(0.,1.-p.y);
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2))*1.85;
	ALPHA = min(1.,2.34*core+.29*halo);
}
