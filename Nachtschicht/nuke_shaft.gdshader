shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform float ignition;
varying vec3 local_eye;
varying vec3 opening;

void vertex() {
	local_eye = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
	opening = VERTEX;
}

void fragment() {
	// Intersect the actual camera ray with the inside wall of a cylindrical shaft.
	float radius = 3.9;
	if (length(opening.xz)>radius) discard;
	vec3 dir = normalize(opening-local_eye);
	float a = max(dot(dir.xz,dir.xz),.0001);
	float b = dot(opening.xz,dir.xz);
	float c = dot(opening.xz,opening.xz)-radius*radius;
	vec3 wall = opening+dir*(sqrt(max(b*b-a*c,0.))-b)/a;
	float angle = atan(wall.z,wall.x);
	float depth = max(-wall.y,0.);
	float rib = step(.87,fract(depth*.82));
	float seam = step(.89,fract(angle*5.093));
	float strip = step(.73,fract(angle*2.5465))*step(.84,fract(depth*.82+.16));
	vec3 steel = vec3(.205,.246,.253)*(.84+.35*rib-.31*seam);
	vec3 col = (steel+vec3(1.,.317,.09)*strip)*exp(-depth*.40);
	col += vec3(1.,.32,.08)*(.12+ignition)*smoothstep(.0,4.9,depth);
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(col,vec3(2.2));
}
