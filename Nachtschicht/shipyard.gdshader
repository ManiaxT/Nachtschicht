shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D patina : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 court_center = vec2(0.0);
uniform vec3 tint : source_color;
uniform bool floor_slab = false;
uniform bool metal = false;
uniform bool bridge = false;
uniform bool rain = false;

float hash(vec2 p){
	vec3 z=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	z+=dot(z,z.yzx+33.33);
	return fract((z.x+z.y)*z.z);
}
float ripple(vec2 p){
	vec2 id=floor(p);
	float seed=hash(id);
	vec2 center=.3+.4*vec2(seed,hash(id+3.26));
	float r=length(fract(p)-center);
	float t=fract(TIME*1.35+seed*37.);
	float wave=r-t*.27;
	return sin(wave*155.)*(1.-smoothstep(.0,.072,abs(wave)))*(1.-t);
}
uniform float water_level = 0.53;
varying vec3 world_p;
varying vec3 world_n;

void vertex(){
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float noise_at(vec2 p) { return texture(patina,p).r; }
void fragment(){
	vec3 n=abs(world_n);
	vec2 uv=n.y>0.6 ? world_p.xz : (n.z>0.6 ? world_p.xy : world_p.zy);
	float grain=noise_at(uv*0.68);
	float stain=noise_at(uv*0.065);
	float fine=noise_at(uv*3.13);
	float grit=noise_at(uv*8.15);
	float dust=(grain-.5)*.51+(fine-.5)*.53+(grit-.5)*.27;
	float aa=max(.0003,length(fwidth(uv))*.42);
	vec3 base=tint*(0.66+stain*0.66+dust);
	float h=0.009*grain+0.0015*fine;
	if(floor_slab) {
		// Inset seams on cast concrete and weathered painted lane markings.
		vec2 local=bridge ? UV : uv-court_center;
		vec2 grid=abs(fract((uv+7.)/3.5+0.5)-0.5)*3.5;
		float line=min(grid.x,grid.y)+.015*(fine-.5);
		vec2 id=floor((uv+7.)/3.5);
		float slab=hash(id);
		float pits=smoothstep(.64,.79,fine*.47+grit*.53);
		base*=.85+.24*slab-.33*pits;
		float crack=abs(noise_at(uv*.139+grain*.007)+.068*(grain-.5)+.026*(fine-.5)-.511);
		float split=(1.-smoothstep(.002,.006+aa*.65,crack))*smoothstep(.49,.65,stain);
		base*=1.-.78*split;
		h-=.005*split+.002*pits;
		// Dark worn wheel tracks with a broken chevron tread and lighter edges.
		float track=abs(local.x+.28*sin(local.y*.37)+.067*stain)-1.064;
		float trace=1.-smoothstep(.142,.181+aa,abs(track));
		float blocks=1.-smoothstep(.24,.316+aa*4.,abs(fract((local.y+abs(track)*.68)*5.47)-.5));
		float rubber=trace*(.17+.28*blocks)*smoothstep(.36,.65,stain+.16*(grain-.5));
		base*=1.-rubber;
		h+=.0009*rubber;
		float seam=1.0-smoothstep(0.004,0.013+fwidth(line),line);
		float edge=1.0-smoothstep(0.0,0.06,line);
		float border=bridge ? max(0.0,2.65-abs(local.x)) : 16.0-length(local);
		float gate_mark=float(!bridge);
		float paint=1.0-smoothstep(0.035,0.042,abs(abs(local.x)-2.69));
		paint+=gate_mark*step(5.78,abs(local.y))*step(abs(local.y),6.1)*step(abs(local.x),2.22)*step(0.46,fract((uv.x+uv.y)*2.1));
		float dashed=step(.24,fract((local.y+.23)*.86))*(1.-smoothstep(.02,.031+aa,abs(abs(local.x)-2.51)));
		float stops=gate_mark*(1.-smoothstep(.059,.066+aa,abs(abs(local.y)-5.49)))*step(abs(local.x),2.34);
		paint+=dashed+stops;
		paint*=smoothstep(.347,.528,.42*grain+.39*fine+.19*grit);
		base=mix(base,vec3(0.76,0.41,0.085),clamp(paint,0.,1.));
		float pool=stain*.61+noise_at(uv*.18)*.265+grain*.105+fine*.02;
		float water=1.0-smoothstep(water_level-.027,water_level+.024,pool);
		float damp=1.-smoothstep(water_level,water_level+.095,pool);
		base*=1.-.24*damp;
		base+=vec3(.052,.042,.032)*smoothstep(.635,.716,.67*fine+.33*grit)*(1.-water);
		base*=mix(1.,0.46,water)*(1.-seam*0.75-edge*0.12);
		base*=0.43+0.57*smoothstep(0.,1.4,border);
		ROUGHNESS=mix(0.74+0.12*dust,0.095+0.05*grain,water);
		SPECULAR=0.56+water*.24;
		CLEARCOAT=.62*water;
		CLEARCOAT_ROUGHNESS=.12;
		AO=1.-seam*.58;
		METALLIC=0.03;
		h=(h+.0022*grit)*mix(1.,.035,water)-seam*.010;
		h+=water*.00082*noise_at(uv*vec2(.31,1.8)+vec2(.0,TIME*.049));
		if(rain){
			float rings=ripple(uv*1.07)+ripple(uv*1.66+.231);
			h+=water*rings*.0019*(1.-smoothstep(.006,.02,aa));
		}
	} else {
		float drip=noise_at(uv*vec2(.65,.028));
		float runoff=0.59+0.71*drip+.13*grit;
		float corrosion=smoothstep(0.56,0.70,stain*0.54+grain*0.19+drip*0.27);
		base=mix(base*runoff,vec3(0.21,0.067,0.025)*(0.5+grain),corrosion*(metal ? 0.84 : 0.39));
		if(metal){
			float oxide=smoothstep(.55,.74,.29*fine+.35*drip+.36*grain);
			vec2 panel=abs(fract(uv/vec2(1.45,2.2))-0.5);
			float weld=1.-smoothstep(.004,.014,min(panel.x,panel.y));
			base=mix(base,vec3(.177,.048,.013),.67*oxide)*(1.-.32*weld);
			h+=oxide*.0028-weld*.004;
		} else {
			float leaks=noise_at(uv*vec2(2.6,.063)+grain*.031);
			float salt=smoothstep(.54,.77,.53*leaks+.36*drip+.11*fine);
			float fouling=1.-smoothstep(1.05,1.78,world_p.y+.48*(grain-.5));
			base=mix(base,vec3(.046,.063,.061),.48*salt+.33*fouling);
			base+=.068*smoothstep(.60,.75,grit*.41+fine*.59);
			vec2 joint=abs(fract(uv/vec2(2.33,1.15))-0.5);
			float j_groove=1.-smoothstep(0.,0.015,min(joint.x,joint.y));
			base*=1.-0.48*j_groove;
			float hole=length((joint-vec2(0.074,0.14))*vec2(2.33,1.15));
			base*=0.42+0.58*smoothstep(0.022,0.038,hole);
			h+=grit*.0025-j_groove*.007;
		}
		base*=0.32+0.68*smoothstep(0.,1.,world_p.y);
		METALLIC=metal ? 0.58 : 0.0;
		ROUGHNESS=metal ? 0.34+stain*0.21 : 0.78;
		h*=metal ? .36 : 1.05;
	}
	// Perturb the actual surface normal, independent of the mesh UV scale.
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 rx=cross(dy,NORMAL),ry=cross(NORMAL,dx);
	float det=dot(dx,rx);
	vec3 grad=sign(det)*(dFdx(h)*rx+dFdy(h)*ry);
	NORMAL=normalize(max(abs(det),0.0000001)*NORMAL-grad);
	ALBEDO=base;
}
