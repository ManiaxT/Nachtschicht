shader_type spatial;
render_mode specular_schlick_ggx;
uniform vec3 paint : source_color;
uniform float metal=0.56;
varying vec3 local;
float grain(vec3 v) {
	v=fract(v*vec3(0.103,0.109,0.113));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.z)*v.y);
}
void vertex() {
	local=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz))*4.35;
}
void fragment() {
	float fine=grain(floor(local*670.0));
	float brush=grain(floor(local*vec3(260.0,480.0,29.0)));
	float wear=smoothstep(0.976,1.0,brush)*0.20;
	float rim=pow(1.0-max(0.0,dot(NORMAL,VIEW)),3.0);
	ALBEDO=paint*(0.89+0.12*fine+0.17*brush)+vec3(0.51,0.58,0.65)*wear;
	ROUGHNESS=0.29+0.12*fine+0.09*brush;
	METALLIC=metal;
	EMISSION=paint*0.17+vec3(0.072,0.09,0.11)*rim;
}
