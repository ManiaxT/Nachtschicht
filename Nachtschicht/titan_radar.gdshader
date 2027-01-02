shader_type spatial;
render_mode unshaded;

// Phosphor instrument on the launch console. A rotating sweep illuminates
// the graticule. Static silhouette remains readable throughout the cycle.
float segment(vec2 q,vec2 a,vec2 b){
	vec2 ab=b-a;
	return length(q-a-ab*clamp(dot(q-a,ab)/dot(ab,ab),0.,1.));
}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	if(r>1.) discard;
	vec2 q=vec2(abs(p.x),p.y);
	float d=segment(q,vec2(0.,-.71),vec2(.144,-.403));
	d=min(d,segment(q,vec2(.144,-.403),vec2(.144,.472)));
	d=min(d,segment(q,vec2(.144,.224),vec2(.312,.544)));
	d=min(d,segment(q,vec2(.312,.544),vec2(0.,.441)));
	d=min(d,segment(q,vec2(.144,-.092),vec2(0.,-.092)));
	float grid=1.-smoothstep(.007,.018,min(abs(fract(r*3.)-.5)/3.,min(q.x,abs(q.y))));
	float a=fract((atan(p.y,p.x+.00001)+TIME*1.3)/6.283185);
	float sweep=pow(a,9.)*.45;
	float target=1.-smoothstep(.014,.025,d);
	float glow=.07+.227*grid+sweep+target+.174*exp(-d*19.);
	ALBEDO=vec3(.11,.98,.536)*glow*(.94+.06*sin(p.y*134.))*(1.-smoothstep(.88,1.,r));
}
