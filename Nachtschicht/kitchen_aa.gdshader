shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Low-cost contrast filter for Compatibility, before the HUD.
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
float luma(vec3 c) { return dot(c,vec3(.299,.587,.114)); }
void fragment() {
	vec2 uv=SCREEN_UV;
	vec2 dx=vec2(SCREEN_PIXEL_SIZE.x,0.);
	vec2 dy=vec2(0.,SCREEN_PIXEL_SIZE.y);
	vec3 center=textureLod(scene,uv,0.).rgb;
	float north=luma(textureLod(scene,uv-dy,0.).rgb);
	float south=luma(textureLod(scene,uv+dy,0.).rgb);
	float east=luma(textureLod(scene,uv+dx,0.).rgb);
	float west=luma(textureLod(scene,uv-dx,0.).rgb);
	float mid=luma(center);
	float peak=max(mid,max(max(north,south),max(east,west)));
	float low=min(mid,min(min(north,south),min(east,west)));
	float span=peak-low;
	vec3 result=center;
	if (span>max(.055,peak*.12)) {
		vec2 slope=vec2(east-west,south-north);
		vec2 along=vec2(-slope.y,slope.x)/max(.001,max(abs(slope.x),abs(slope.y)));
		vec2 delta=along*SCREEN_PIXEL_SIZE*.85;
		vec3 adjacent=.5*(textureLod(scene,uv+delta,0.).rgb+textureLod(scene,uv-delta,0.).rgb);
		float coverage=abs((north+south+east+west)*.25-mid)/span;
		result=mix(center,adjacent,smoothstep(.15,.55,coverage)*.84);
	}
	COLOR=vec4(result,1.);
}
