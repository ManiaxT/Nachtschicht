shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// A continuous field deforms neighbouring billows and advects the fine ash upwards.
uniform sampler3D vapor : filter_linear, repeat_enable;
uniform vec3 origin;
uniform float age;
uniform float altitude;
varying vec3 position;
varying vec3 flow;
varying float swell;

float gas(vec3 p) {
	return textureLod(vapor, p*(1.0/32.0), 0.0).r;
}

void vertex() {
	vec3 local = VERTEX;
	vec3 center = MODEL_MATRIX[3].xyz-origin;
	vec3 p = (MODEL_MATRIX*vec4(local,1.)).xyz-origin;
	flow = p - vec3(1.,5.,-.45)*age;
	vec3 q = flow*.18 + vec3(4.,8.,12.);
	float rolls = gas(q)*.65 + gas(q*2.15)*.35;
	swell = gas(local*3.1+center*.05+age*.16)*.55 + rolls*.45;
	VERTEX *= .71 + .62*swell;
	position = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz-origin;
}

void fragment() {
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz);
	vec3 p = flow*.31;
	float a = gas(p);
	float b = gas(p*2.17 + a*.70);
	float c = gas(p*4.38 + b*.66);
	float d = gas(p*9.15 + c*.44);
	float ash = .3*a+.26*b+.21*c+.11*d+.12*swell;
	float relief = (ash-.5)*1.58;
	vec3 view = normalize(CAMERA_POSITION_WORLD-origin-position);
	float edge = pow(1.-clamp(dot(n,view),0.,1.),2.);
	float y = position.y-altitude;
	float sun = dot(n,vec3(-.72,.67,.18));
	float top = smoothstep(-8.,17.,y+relief*16.);
	float light = clamp(.24+sun*.38+relief*.92+top*.26,0.,1.);
	float scatter = edge*(.34+top*.35);
	vec3 shadow = vec3(.105,.068,.075);
	vec3 smoke = mix(shadow,vec3(.62,.425,.30),light);
	smoke = mix(smoke,vec3(.99,.835,.61),smoothstep(.64,1.3,light+scatter)*(.40+.60*top));
	// Fire trapped below the rolling lip, exposed only between folds of ash.
	float radius = length(position.xz);
	float head = 1.-smoothstep(-6.,10.,y+relief*12.);
	float lip = head*(.46-.31*n.y) + .1*edge;
	float core = 1.-smoothstep(4.,24.,radius);
	float column = 1.-smoothstep(0.,19.,position.y);
	float heat = .17+lip+.11*core+.12*column;
	heat -= .24*(1.-smoothstep(-18.,-7.,y))*smoothstep(1.3,3.8,age);
	heat += .84*(1.-smoothstep(.23,2.38,age))-.21*smoothstep(2.2,5.25,age);
	heat += (.5-ash)*1.53 + (.5-b)*.17 + (.5-d)*.09;
	heat = clamp(heat,0.,1.24);
	vec3 lava = mix(vec3(.48,.086,.038),vec3(1.,.31,.045),smoothstep(.34,.72,heat));
	lava = mix(lava,vec3(1.,.79,.215),smoothstep(.69,.98,heat));
	lava = mix(lava,vec3(1.,.988,.82),smoothstep(.93,1.23,heat));
	vec3 col = mix(smoke,lava,smoothstep(.22,.62,heat));
	col += vec3(.21,.105,.044)*edge*head;
	ALBEDO = OUTPUT_IS_SRGB ? col : pow(max(col,vec3(0.)),vec3(2.2))*1.36;
}
