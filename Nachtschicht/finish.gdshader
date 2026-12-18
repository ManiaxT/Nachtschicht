shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform float current = 1.0;
varying vec3 local;
varying vec3 axis;
void vertex() {
	local=VERTEX;
	axis=NORMAL;
}
void fragment() {
	vec3 v=abs(axis);
	vec2 p=v.x>max(v.y,v.z) ? local.zy : (v.y>v.z ? local.zx : local.xy);
	vec3 dye=pow(max(COLOR.rgb,vec3(.001)),vec3(2.2));
	float k=round(UV.x);
	float edge=UV.y;
	float m=texture(wear,p*.63+vec2(.17,.33)).r;
	float cloud=texture(wear,p*1.93).r;
	float grit=texture(wear,p*42.).r;
	float brush=texture(wear,p*vec2(4.,65.)).r;
	float grain=grit-.5;
	float rough=.35+.26*grain+.22*(m-.5);
	float metal=.74;
	vec3 base=dye*(.78+.45*cloud+.34*grain+.27*(brush-.5));
	float chip=smoothstep(.64,.8,.44*cloud+.37*m+.19*grit);
	float scratch=smoothstep(.66,.79,brush)*smoothstep(.39,.66,cloud);
	float polish=.4*edge;
	float coat=0.;
	float glow=0.;
	if (k==1. || k==8.) {
		metal=.04;
		rough=.74+.25*grain;
		vec2 weave=p*(k==8.?540.:246.);
		float cut=1.-smoothstep(.15,.55,length(fwidth(weave)));
		float stitch=sin((weave.x+weave.y)*6.28)*sin((weave.y-weave.x)*6.28);
		base*=.85+.22*grit+stitch*cut*.16;
		polish=0.;
	} else if (k==2.) {
		metal=.85;
		rough-=.087;
		base=mix(base,vec3(.04,.096,.088),chip*.72);
		polish*=.42;
	} else if (k==3.) {
		metal=.24;
		rough=.234+.13*grain+.102*cloud;
		coat=.69;
		polish*=.17;
		base=mix(base,vec3(.08,.042,.023),smoothstep(.62,.85,chip+.17*edge));
	} else if (k==4.) {
		metal=.02;
		vec2 uv=vec2(p.x*1.6,p.y*18.+.4*cloud+.33*m);
		float w=texture(wear,uv).r;
		float grainline=sin(uv.y*44.+w*11.);
		base*=.42+1.23*w+.075*grainline;
		rough=.49+.16*grain;
		polish=0.;
	} else if (k==5.) {
		metal=.93;
		rough=.185+.21*grain+.09*chip;
	} else if (k==6. || k==7.) {
		metal=.08;
		glow=k==6.?1.55:current*1.7;
		rough=.24;
		polish=0.;
	} else if (k==9.) {
		metal=.1;
		rough=.56+.2*grain;
		polish=.0;
	} else if (k==10.) {
		metal=.27;
		rough=.14;
		coat=.96;
		glow=.27*current;
		polish=0.;
	}
	float scuff=(.25*chip+.16*scratch)*metal+polish*(.68+grain);
	base=mix(base,vec3(.48,.49,.5),clamp(scuff,0.,.61));
	// Soft highlights from broad light sources on the rounded metal and enamel.
	vec3 ref=reflect(-VIEW,NORMAL);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float high=smoothstep(.06,.9,ref.y)*.141;
	float softbox=pow(max(0.,dot(ref,normalize(vec3(-.72,.63,.4)))),13.)*.58;
	float glint=pow(max(0.,dot(ref,normalize(vec3(.74,.4,.7)))),22.)*.4;
	float strip=pow(max(0.,1.-abs(ref.y-.32)),18.)*.235;
	vec3 light=(softbox+strip+high)*vec3(.7,.82,1.)+glint*vec3(1.,.7,.34);
	ALBEDO=base;
	METALLIC=metal;
	SPECULAR=.5;
	ROUGHNESS=clamp(rough-.09*edge,.12,.92);
	CLEARCOAT=coat;
	CLEARCOAT_ROUGHNESS=.23;
	EMISSION=base*(glow+.115)+(.17+metal*.68+coat*.24)*light*(1.-rough)*(.55+.35*grit)
		+vec3(.46,.61,.8)*rim*(metal*.103+.054);
	if(k==12.) {
		// Matte, bead-blasted controls just below the sight line.
		ALBEDO=dye*(.9+.3*grain);
		ROUGHNESS=.78;
		METALLIC=.075;
		SPECULAR=.09;
		EMISSION=dye*.085+.01*light;
	}
	if(k==11.) {
		// The anti-reflection face stays legible when pointed at the sky.
		ALBEDO=dye*.12;
		ROUGHNESS=.85;
		METALLIC=.0;
		SPECULAR=.0;
		EMISSION=dye*(.54+.15*grit)+vec3(.007,.01,.014);
	}
}
