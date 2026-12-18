shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool winter;
void fragment(){
	vec2 p=(UV-.5)*vec2(.75,1.52);
	float stain=texture(patina,p*.43).r;
	float grain=texture(patina,p*2.7).r;
	float aa=max(.0006,.51*length(fwidth(p)));
	vec2 edge=vec2(.375,.76)-abs(p);
	float border=min(edge.x,edge.y);
	float bolt=1.-smoothstep(.019,.024+aa,length(edge-vec2(.051)));
	float groove=1.-smoothstep(.006,.009+aa,abs(border-.094));
	float trim=1.-smoothstep(.005,.007+aa,abs(border-.113));
	vec2 crosshatch=abs(fract(vec2(p.x+p.y,p.x-p.y)*(winter?3.9:8.))-.5);
	float ridge=1.-smoothstep(.024,.043+aa*4.,min(crosshatch.x,crosshatch.y));
	float inset=smoothstep(.115,.12+aa,border);
	vec3 steel=winter?vec3(.044,.045,.068):vec3(.04,.063,.078);
	vec3 trim_color=winter?vec3(.39,.212,.064):vec3(.19,.21,.23);
	ALBEDO=steel*(.32+.67*stain+grain)*(.93-.19*inset+.36*ridge*inset-.59*groove);
	ALBEDO=mix(ALBEDO,trim_color,clamp(trim+bolt,0.,1.));
	METALLIC=.49;
	ROUGHNESS=.35+.26*grain;
	float h=ridge*inset*.002+bolt*.005-groove*.003;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 a=cross(dy,NORMAL),b=cross(NORMAL,dx);
	float det=dot(dx,a);
	NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(h)*a+dFdy(h)*b));
}
