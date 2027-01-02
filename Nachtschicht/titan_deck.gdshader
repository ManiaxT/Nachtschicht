shader_type spatial;
render_mode specular_schlick_ggx;

// Room-local concrete and linoleum. Narrow joints are filtered at grazing angles.
uniform sampler2D pattern : repeat_enable, filter_linear_mipmap;
uniform vec4 finish;
uniform int zone;
uniform vec2 launch_desk;
uniform vec3 concrete : source_color = vec3(.32,.365,.396);
uniform vec3 mint : source_color = vec3(.24,.45,.422);
uniform vec3 cream : source_color = vec3(.855,.786,.605);
varying vec2 p;
void vertex(){p=VERTEX.xz;}

float pad(vec2 center,vec2 size){
	return length(max(abs(p-center)-.5*size,vec2(0.)));
}

void fragment(){
	vec2 tile=p;
	float spacing=1.65;
	float dist=2.;
	float rough=finish.x;
	vec3 tint=concrete;
	vec3 spill=vec3(0.);
	vec2 uv_width=max(fwidth(p),vec2(.0001));
	vec2 dining=p-vec2(46.4,24.8);
	float grain=texture(pattern,p*3.).r-.5;
	if(zone==3){
		dist=min(pad(vec2(44.75,8.),vec2(6.15,4.85)),pad(vec2(44.75,.91),vec2(18.,1.24)));
		vec2 service=abs(p-vec2(44.75,8.));
		if(service.x<3.63 && service.y<3.1)tint*=.62;
		float glow=exp(-.10*dot(service,service));
		spill=vec3(.11,.29,.26)*glow;
	} else if(zone==4){
		float radius=length(p-vec2(15.5,17.));
		dist=min(radius-5.45,pad(launch_desk,vec2(3.9,1.32)));
		dist=min(dist,length(max(abs(abs(p-vec2(16.8,17.))-vec2(10.,10.4))-.78,vec2(0.))));
		if(radius<6.13)tint*=.55;
		if(abs(radius-9.16)<.17)tint*=.70;
		spill=vec3(.5,.22,.038)*exp(-abs(radius-5.47)*1.17);
	} else if(zone==5){
		dist=min(pad(vec2(45.25,17.93),vec2(16.,1.18)),pad(vec2(34.75,32.36),vec2(5.47,2.1)));
		dist=min(dist,pad(vec2(46.4,24.8),vec2(6.14,2.82)));
		tint*=vec3(1.13,1.02,.92);
		if(abs(dining.x)<4.03 && abs(dining.y)<2.78){
			spacing=.56;
			tile=dining;
			float fade=smoothstep(.15,.55,max(uv_width.x,uv_width.y));
			vec2 cells=floor(tile/spacing);
			tint=mix(mint,cream,mix(mod(cells.x+cells.y,2.),.5,fade));
			if(abs(dining.x)>3.92 || abs(dining.y)>2.70)tint=mint*.62;
			rough=.39;
		}
	} else {
		dist=min(pad(vec2(71.75,26.45),vec2(5.56,1.76)),pad(vec2(72.5,33.15),vec2(23.,1.10)));
		vec2 work=abs(p-vec2(71.75,26.45));
		if(work.x<3.14 && work.y<1.38)tint*=.58;
		tint*=vec3(1.08,1.01,.92);
	}
	vec2 edges=(.5-abs(fract(tile/spacing)-.5))*spacing;
	vec2 aa=min(uv_width,vec2(spacing));
	float w=.0038*spacing;
	vec2 joint=clamp((w+.5*aa-edges)/aa,vec2(0.),min(vec2(1.),2.*w/aa));
	float seam=max(joint.x,joint.y);
	float ao=.43+.32*smoothstep(-.05,.32,dist)+.25*smoothstep(.05,1.23,dist);
	ALBEDO=tint*(1.+.28*finish.z*grain)*(1.-.495*seam)*ao;
	EMISSION=ALBEDO*(.07+spill);
	METALLIC=finish.y;
	SPECULAR=finish.w;
	ROUGHNESS=mix(rough+.04*grain,.88,seam);
}
