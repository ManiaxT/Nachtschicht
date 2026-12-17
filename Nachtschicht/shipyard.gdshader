shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D patina : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color;
uniform bool floor_slab = false;
uniform bool metal = false;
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
	float dust=(grain-0.5)*0.45+(fine-0.5)*0.42;
	vec3 base=tint*(0.66+stain*0.66+dust);
	float h=0.009*grain+0.0015*fine;
	if(floor_slab) {
		// Inset seams on cast concrete and weathered painted lane markings.
		vec2 local=mod(uv+7.,14.)-7.;
		vec2 grid=abs(fract((uv+7.)/3.5+0.5)-0.5)*3.5;
		float line=min(grid.x,grid.y);
		float seam=1.0-smoothstep(0.004,0.013+fwidth(line),line);
		float edge=1.0-smoothstep(0.0,0.06,line);
		float border=7.0-max(abs(local.x),abs(local.y));
		float paint=1.0-smoothstep(0.035,0.042,abs(abs(local.x)-2.69));
		paint+=step(5.78,abs(local.y))*step(abs(local.y),6.1)*step(abs(local.x),2.22)*step(0.46,fract((uv.x+uv.y)*2.1));
		paint*=smoothstep(0.33,0.47,grain*0.55+fine*0.45);
		base=mix(base,vec3(0.76,0.41,0.085),clamp(paint,0.,1.));
		float water=1.0-smoothstep(water_level-0.05,water_level+0.03,stain*0.75+noise_at(uv*0.18)*0.2+grain*0.05);
		base*=mix(1.,0.46,water)*(1.-seam*0.75-edge*0.12);
		base*=0.43+0.57*smoothstep(0.,1.4,border);
		ROUGHNESS=mix(0.76+0.12*dust,0.135+0.06*grain,water);
		SPECULAR=0.55+water*0.22;
		METALLIC=0.03;
		h=h*mix(1.,0.1,water)-seam*0.005;
	} else {
		float rain=noise_at(uv*vec2(0.65,0.028));
		float runoff=0.75+0.55*rain;
		float corrosion=smoothstep(0.56,0.70,stain*0.54+grain*0.19+rain*0.27);
		base=mix(base*runoff,vec3(0.21,0.067,0.025)*(0.5+grain),corrosion*(metal ? 0.84 : 0.39));
		if(!metal) {
			vec2 joint=abs(fract(uv/vec2(2.33,1.15))-0.5);
			base*=0.56+0.44*smoothstep(0.,0.013,min(joint.x,joint.y));
			float hole=length((joint-vec2(0.074,0.14))*vec2(2.33,1.15));
			base*=0.42+0.58*smoothstep(0.022,0.038,hole);
		}
		base*=0.32+0.68*smoothstep(0.,1.,world_p.y);
		METALLIC=metal ? 0.53 : 0.0;
		ROUGHNESS=metal ? 0.38+stain*0.21 : 0.81;
		h*=metal ? 0.22 : 0.6;
	}
	// Perturb the actual surface normal, independent of the mesh UV scale.
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 rx=cross(dy,NORMAL),ry=cross(NORMAL,dx);
	float det=dot(dx,rx);
	vec3 grad=sign(det)*(dFdx(h)*rx+dFdy(h)*ry);
	NORMAL=normalize(max(abs(det),0.0000001)*NORMAL-grad);
	ALBEDO=base;
}
