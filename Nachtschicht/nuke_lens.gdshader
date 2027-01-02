shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 source;
uniform float blast;
uniform float flash;
uniform float flare;
uniform float fade;

void fragment() {
	vec2 ratio = vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.);
	vec2 p = (SCREEN_UV-source)*ratio;
	float r = length(p);
	float wave = smoothstep(2.61,3.54,blast);
	float front = 1.-smoothstep(.0,.11,abs(r-wave*1.35));
	vec2 offset = p*(.04*front*wave);
	float split = .008*wave*front;
	vec3 scene = texture(frame,SCREEN_UV-offset).rgb;
	scene.r = texture(frame,SCREEN_UV-offset+p*split).r;
	scene.b = texture(frame,SCREEN_UV-offset-p*split).b;
	// Keep the skyline in silhouette once the fireball fills the sky.
	float burn = smoothstep(-.05,.24,blast);
	float after = smoothstep(2.4,5.2,blast);
	float dust = smoothstep(3.62,4.78,blast);
	float shade = 1.-smoothstep(.02,.85,max(scene.r,scene.g));
	scene = (scene-.45)*1.13+.44;
	scene *= mix(vec3(1.,1.,1.02),vec3(.95,.77,.64),burn);
	scene *= 1.-.44*shade*burn;
	scene += shade*(1.-burn)*vec3(.0,.028,.05);
	float halo = exp(-r*4.6)+.25*exp(-abs(p.y)*77.-abs(p.x)*2.8);
	scene += flare*vec3(1.,.51,.14)*halo;
	scene += burn*(1.-.68*after)*vec3(.95,.39,.075)*exp(-r*3.1);
	scene += front*wave*.24;
	scene = mix(scene,vec3(1.,.96,.79),flash);
	vec2 edge = (SCREEN_UV-.5)*vec2(1.3,1.52);
	scene *= 1.-.38*dot(edge,edge);
	scene = mix(scene,vec3(.38,.20,.095),dust*.54);
	COLOR=vec4(scene*(1.-fade),1.);
}
