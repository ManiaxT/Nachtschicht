shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

// All traces and discharge ribbons share a single transparent surface.
// Each panel occupies one of three two-unit UV intervals.
uniform vec3 bench;
uniform float powered = 1.0;
varying float activity;

void vertex() {
	vec3 center = (MODEL_MATRIX * vec4(bench,1.)).xyz;
	activity = 1. - smoothstep(4.,8.,distance(CAMERA_POSITION_WORLD,center));
}

float line(float y, float w) {
	return w / max(w, abs(y));
}

float arc(float x, float t) {
	float k=floor(t*13.);
	float offset=sin(k*37.97);
	float pulse=.183*sin(x*9.+offset*6.)+.076*sin(x*27.+k)+.036*sin(x*60.-k*5.);
	return pulse*sin(x*3.141593);
}

void fragment() {
	float mode=floor(UV.x*.5);
	vec2 uv=UV-vec2(mode*2.,0.);
	vec3 tint=OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb,vec3(2.2));
	float x=uv.x;
	float y=uv.y-.5;
	float t=TIME;
	float power=0.;
	float core=0.;
	if (mode<.5) {
		// Moving phosphor trace and faint graticule on the curved CRT face.
		float phase=COLOR.b*13.;
		float fn=.196*sin(x*18.+phase+t*2.7)+.031*sin(x*51.-t*5.);
		float sweep=1.-fract(t*.48-x+phase);
		vec2 grid=abs(fract(uv*vec2(12.,8.))-.5);
		float edge=1.-smoothstep(.42,.51,length(pow(abs(uv-.5),vec2(4.)))*8.);
		power=(.056+.13*step(min(grid.x,grid.y),.04)+line(y-fn,.011)*(.39+.72*sweep))*edge;
		power*=.94+.06*sin(y*273.);
	} else if (mode<1.5) {
		// Two opposite electrodes brighten when viewed from the work area.
		float d=y-arc(x,t+COLOR.r*4.);
		float e=y-.89*arc(x,t*.78+2.);
		float amount=mix(.12,1.,activity)*smoothstep(.0,.11,min(x,1.-x))*powered;
		power=(line(d,.029)+.56*line(e,.013)+.15)*amount*(1.-smoothstep(.22,.49,abs(y)));
		core=amount*line(d,.008);
	} else {
		// Helical field inside the pressure vessel.
		float a=abs(x-.5-.285*sin(y*20.+t*2.9));
		float b=abs(x-.5-.285*cos(y*20.+t*2.9));
		power=(.21+line(a,.018)+.67*line(b,.012))*(1.-smoothstep(.29,.49,abs(x-.5)));
		core=.58*line(a,.007);
	}
	ALBEDO=tint*power+vec3(core);
	ALPHA=1.;
}
