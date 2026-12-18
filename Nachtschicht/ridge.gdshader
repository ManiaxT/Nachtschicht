shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D strata : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 facet;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	facet=NORMAL;
}
void fragment(){
	// Narrow vertical gullies gather snow even below the exposed ridgeline.
	vec2 p=vec2(dot(pos.xz,normalize(vec2(.73,.45))),pos.y);
	vec2 q=vec2(dot(pos.xz,vec2(-.64,.77)),pos.y);
	float ravine=texture(strata,q*vec2(.037,.009)+p*.007).r;
	float scree=texture(strata,(q+pos.zx*.33)*.139).r;
	float groove=texture(strata,p*vec2(.31,.075)).r;
	vec3 face=normalize(facet)*sign(facet.y);
	float sun=smoothstep(-.25,.84,dot(face,normalize(vec3(.83,.58,-.54)))+.4*(scree-.5));
	float edge=.666*UV.x+.383*face.y+.69*(ravine-.5)+.5*(scree-.5)+.28*(groove-.5);
	float cap=smoothstep(.785,.895,edge);
	vec3 shale=mix(vec3(.014,.028,.066),vec3(.115,.174,.276),sun)*(.44+.92*ravine+.28*groove);
	vec3 ice=mix(vec3(.108,.177,.307),vec3(.31,.48,.74),sun)*(.68+.56*scree);
	vec3 surface=mix(shale,ice,cap);
	float mist=.16+.32*UV.y+.51*(1.-smoothstep(.0,.84,UV.x))+.13*ravine;
	ALBEDO=mix(surface,vec3(.142,.217,.368),mist);
}
