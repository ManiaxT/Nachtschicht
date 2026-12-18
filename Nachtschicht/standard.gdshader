shader_type spatial;
render_mode cull_disabled;
uniform sampler2D silk : repeat_enable, filter_linear_mipmap;
float line(float d,float w,float aa){
	return 1.-smoothstep(w,w+aa,abs(d));
}
void vertex(){
	float y=UV.y;
	float x=UV.x-.5;
	float phase=dot(MODEL_MATRIX[3].xz,vec2(.51,.28));
	float wave=23.*x+phase+y*1.83+y*sin(TIME*1.93+phase);
	float billow=sin(10.*x+phase-2.23*TIME+y*3.);
	VERTEX.x=1.38*x+.054*y*y*billow;
	VERTEX.y=-2.56*y+.93*abs(x)*pow(y,6.);
	VERTEX.z=.07+.044*sin(wave)+y*(.08+.063*billow);
	NORMAL=normalize(vec3(-.72*cos(wave)-y*.46*cos(10.*x+phase-2.23*TIME+y*3.),.04,1.));
}
void fragment(){
	vec2 p=(UV-vec2(.5,.444))*vec2(1.,1.85);
	float aa=max(.001,length(fwidth(p))*.47);
	vec2 q=abs(p);
	float r=length(p);
	float a=atan(p.y,p.x+.0001);
	float silk_n=texture(silk,UV*vec2(1.7,2.4)).r;
	float edge=min(.5-q.x,min(UV.y,1.-UV.y)*1.85);
	float trim=line(edge-.034,.012,aa)+line(edge-.075,.003,aa);
	trim+=line(edge-.055,.009,aa)*step(.53,fract(UV.y*26.));
	float circle=line(r-.285,.012,aa)+line(r-.336,.004,aa);
	float jewels=line(r-.31,.018,aa)*line(sin(a*12.),.23,aa*6.);
	float spike=max(q.x,q.y*.77)+min(q.x,q.y*.77)*3.1;
	float star=(1.-smoothstep(.365,.365+aa*3.,spike));
	float ray=abs(fract(a*1.27324+.5)-.5);
	star=max(star,(1.-smoothstep(.205,.205+aa*2.,r+ray*.52)));
	float gem=line(r-.055,.021,aa);
	float gilded=clamp(trim+circle+jewels+star,0.,1.);
	gilded*=1.-line(r-.078,.008,aa);
	float shaft=line(q.x,.009,aa)*line(q.y-.52,.075,aa);
	gilded=max(gilded,shaft+line(q.x+abs(q.y-.612)-.065,.009,aa));
	vec3 velvet=mix(vec3(.101,.004,.013),vec3(.39,.016,.046),silk_n);
	ALBEDO=mix(velvet,vec3(.81,.496,.152),gilded)*(.63+.65*silk_n);
	METALLIC=.32*gilded;
	ROUGHNESS=.82-.46*gilded;
	EMISSION=vec3(.21,.089,.014)*gilded+vec3(.38,.21,.046)*gem;
}
