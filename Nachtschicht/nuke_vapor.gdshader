shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled;

// Camera-facing wisps, with separate physical centres and expansion for each particle.
uniform sampler3D vapor : filter_linear, repeat_enable;
uniform float clock;
varying vec4 data;

void vertex() {
	data = INSTANCE_CUSTOM;
	// A passing sheet dissipates before its billboard intersects the lens.
	data.x *= smoothstep(.8,8.,-(VIEW_MATRIX*MODEL_MATRIX[3]).z);
	mat4 facing = INV_VIEW_MATRIX;
	facing[0].xyz *= length(MODEL_MATRIX[0].xyz);
	facing[1].xyz *= length(MODEL_MATRIX[1].xyz);
	facing[3] = MODEL_MATRIX[3];
	MODELVIEW_MATRIX = VIEW_MATRIX*facing;
}

float gas(vec3 p) {
	return texture(vapor,p*(1./32.)).r;
}

void fragment() {
	vec2 at = UV*2.-1.;
	float r2 = dot(at,at);
	if (r2>1.) discard;
	vec3 p = vec3(at*3.1+vec2(.17,.58)*clock,data.z*28.+clock*.56);
	float a = gas(p);
	float b = gas(p*2.04+a*.98);
	float c = gas(p*4.24+b*.67);
	float d = gas(p*9.08+c*.41);
	float body = .44*a+.28*b+.18*c+.1*d;
	float density = smoothstep(0.,.78,.74-r2+(body-.5)*1.14);
	float shade = clamp(.48-at.y*.31+(body-.5)*1.25,0.,1.);
	vec3 cloud = mix(vec3(.31,.245,.21),vec3(.99,.91,.74),shade);
	cloud = mix(cloud,vec3(.14,.08,.063)+shade*vec3(.58,.42,.29),data.w);
	float hot = data.y*clamp(1.05-r2*.6+body-.49,0.,1.);
	vec3 flame = mix(vec3(1.,.36,.055),vec3(1.,.97,.65),hot*hot);
	vec3 col = mix(cloud,flame,hot);
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2))*1.32;
	ALPHA = density*data.x;
}
