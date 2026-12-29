shader_type spatial;
// Project in metres on the axes of each rotated box. MultiMesh instance
// scales vary widely, so never use the stretched unit-box UVs for these maps.
uniform sampler2D base_albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D base_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D base_orm : repeat_enable, filter_linear_mipmap;
uniform sampler2D pave_albedo : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D pave_normal : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D pave_orm : repeat_enable, filter_linear_mipmap;
uniform vec3 tint : source_color;
uniform vec3 reference_color : source_color;
uniform float repeat_m = 1.0;
uniform float vertical_scale = 1.0;
uniform float relief = 0.6;
uniform float variation = 0.5;
uniform bool vertical_boards;
uniform bool paving;
uniform bool painted;
uniform bool varnished;
uniform bool steel;
uniform bool interior_plaster = false;
uniform bool smooth_paint = false;
varying vec3 world;
varying vec3 axis_u;
varying vec3 axis_up;
varying float facing;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	facing = n.y;
	// Walls follow the horizon. Floor boards and sloped tiles follow the house.
	vec3 along = normalize(MODEL_MATRIX[0].xyz);
	if (abs(n.y) < 0.7) {
		along = normalize(cross(vec3(0.,1.,0.), n));
	} else if (abs(dot(along, n)) > 0.95) {
		along = normalize(MODEL_MATRIX[2].xyz);
	}
	vec3 up = normalize(cross(n, along));
	axis_u = vertical_boards ? up : along;
	axis_up = vertical_boards ? -along : up;
}

void fragment() {
	bool patio = paving && facing > 0.92;
	vec2 uv = vec2(dot(world, axis_u), -dot(world, axis_up)) / (patio ? 2.5 : repeat_m);
	if (painted && abs(facing) < 0.7) {
		uv.y *= vertical_scale;
	}
	vec3 pigment;
	vec3 orm;
	vec2 slope;
	vec3 ref = reference_color;
	if (patio) {
		pigment = texture(pave_albedo, uv).rgb;
		orm = texture(pave_orm, uv).rgb;
		slope = texture(pave_normal, uv).rg * 2.0 - 1.0;
		ref = OUTPUT_IS_SRGB ? vec3(.416,.388,.345) : vec3(.144,.125,.098);
	} else {
		pigment = texture(base_albedo, uv).rgb;
		orm = texture(base_orm, uv).rgb;
		slope = texture(base_normal, uv).rg * 2.0 - 1.0;
	}
	// Preserve landmark colours and remove the source wood's brown cast.
	vec3 ratio = pigment / max(ref, vec3(.01));
	if (painted || steel) {
		ratio = vec3(dot(ratio, vec3(.25,.60,.15)));
	}
	float occlusion = mix(1., orm.r, painted ? .42 : .64);
	float contact = mix(.78, 1., smoothstep(0., .45, world.y));
	vec3 color = tint * mix(vec3(1.), clamp(ratio, vec3(.24), vec3(2.0)), variation);
	if (painted && abs(facing) < 0.7) {
		// Subtle crisp clapboard overlap shadow & bevel light catch aligned to the 14 texture courses.
		float course = uv.y * 14.0;
		float fw = fwidth(course);
		float fade = 1. - smoothstep(.18, .55, fw);
		float cf = fract(course);
		float lap = (1. - smoothstep(.0, .095 + fw * .5, cf)) * fade;
		float lip = smoothstep(.86, .98, cf) * fade;
		color *= (1. - .13 * lap + .045 * lip);
	}
	ALBEDO = min(color, vec3(1.)) * ((facing > .7 || smooth_paint) ? 1. : contact);
	AO = smooth_paint ? mix(1., occlusion, .12) : (interior_plaster ? mix(1., occlusion, .16) : occlusion);
	ROUGHNESS = smooth_paint ? .56 : (interior_plaster ? .85 : clamp(orm.g * (painted ? .74 : 1.), .26, .97));
	METALLIC = steel ? orm.b : 0.;
	CLEARCOAT = varnished ? .24 : (painted ? .08 : (smooth_paint ? .06 : 0.));
	CLEARCOAT_ROUGHNESS = .32;
	vec3 bump = axis_u * slope.x + axis_up * slope.y;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * bump * relief);
}
