shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D caption : filter_linear_mipmap, repeat_disable;
uniform bool mint;

void fragment() {
	// Mid-century station card printed onto the curved phosphor surface.
	vec2 p = (UV - .5) * vec2(1.86, 1.);
	vec2 grid = abs(fract(p*10.+.5)-.5);
	float pixel = fwidth(p.x);
	float line = 1.-smoothstep(.012,.036+pixel*6.,min(grid.x,grid.y));
	vec3 phosphor = mix(vec3(.045,.073,.077),vec3(.18,.24,.22),line);
	float radius = length(p);
	if (radius<.443) {
		float grey = .24+.06*floor((p.x+.44)*6.);
		phosphor = vec3(grey*.92,grey,grey*.88);
		if (p.y<-.12) {
			float i = floor((p.x+.42)/.12);
			vec3 bar = vec3(.82,.76,.55);
			if (i==1.) bar=vec3(.77,.49,.11);
			if (i==2.) bar=vec3(.12,.48,.54);
			if (i==3.) bar=vec3(.21,.41,.19);
			if (i==4.) bar=vec3(.44,.16,.28);
			if (i==5.) bar=vec3(.62,.16,.085);
			if (i==6.) bar=vec3(.09,.17,.34);
			phosphor=mint ? bar : vec3(.72-.088*i)*vec3(.83,.96,1.);
		}
		if (p.y>.13 && p.y<.31) {
			float freq = p.x < 0. ? 28. : 53.;
			float amplitude = .19*(1.-smoothstep(.2,.48,pixel*freq));
			phosphor=vec3(.25+amplitude*sin(p.x*6.283*freq));
		}
	}
	float rim = abs(radius-.444);
	phosphor=mix(phosphor,vec3(.81,.8,.67),1.-smoothstep(.003,.004+fwidth(radius),rim));
	vec2 label = p/vec2(1.20,.142)+.5;
	float letters = texture(caption,clamp(label,0.,1.)).r;
	if (abs(p.y)<.101 && abs(p.x)<.65) {
		phosphor = mix(vec3(.018,.04,.05),vec3(.85,.83,.66),letters);
	}
	float raster = 1.-smoothstep(.21,.48,fwidth(UV.y)*174.);
	phosphor *= (.97+.065*raster*sin(UV.y*1093.27))*(1.-.43*dot(p,p));
	ALBEDO=vec3(.028,.046,.048);
	ROUGHNESS=.21;
	SPECULAR=.38;
	// Compatibility writes sRGB values, while Forward+ uses linear light.
	EMISSION=OUTPUT_IS_SRGB ? sqrt(phosphor)*.90 : phosphor*.82;
}
