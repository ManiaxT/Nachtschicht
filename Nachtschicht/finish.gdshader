shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap_anisotropic;
instance uniform float current = 1.0;
instance uniform float grade=0.;
instance uniform float element=0.;
instance uniform vec3 resonance=vec3(0.);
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
		float folds=sin(104.*p.y+10.*m+7.*cloud+4.*grain);
		base*=.79+.41*grit+stitch*cut*.21;
		if(k==8.) {
			base*=.78+.38*cloud+.13*folds;
			rough=.64+.15*grain;
		}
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
	// Fine directional abrasion and polished edges on blued metal.
	float scuff=(.24*chip+.185*scratch)*metal+polish*(.71+grain);
	if(k==0. || k==5. || k==2.) {
		float honing=texture(wear,p*vec2(2.4,116.)).r;
		float score=smoothstep(.71,.84,honing)*smoothstep(.42,.66,grit);
		float film=smoothstep(.33,.64,m+.21*grain);
		base*=mix(vec3(.77,.85,1.04),vec3(1.13,1.05,.94),film);
		scuff+=score*.24+edge*.117*grit;
		rough=clamp(rough+.16*(honing-.5)-.08*film,.2,.6);
	}
	base=mix(base,vec3(.48,.49,.5),clamp(scuff,0.,.61));
	// Soft highlights from broad light sources on the rounded metal and enamel.
	vec3 ref=reflect(-VIEW,NORMAL);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float high=smoothstep(.06,.9,ref.y)*.141;
	float softbox=pow(max(0.,dot(ref,normalize(vec3(-.72,.63,.4)))),13.)*.58;
	float glint=pow(max(0.,dot(ref,normalize(vec3(.74,.4,.7)))),22.)*.4;
	float strip=pow(max(0.,1.-abs(ref.y-.32)),18.)*.285;
	float bevel_light=pow(max(0.,1.-abs(ref.x+.585*ref.y+.26)),28.)*.24*metal;
	strip+=bevel_light;
	vec3 light=(softbox+strip+high)*vec3(.7,.82,1.)+glint*vec3(1.,.7,.34);
	ALBEDO=base;
	METALLIC=metal;
	SPECULAR=.5;
	ROUGHNESS=clamp(rough-.09*edge,.12,.92);
	CLEARCOAT=coat;
	CLEARCOAT_ROUGHNESS=.23;
	EMISSION=base*(glow+.115)+(.17+metal*.68+coat*.24)*light*(1.-rough)*(.55+.35*grit)
		+vec3(.46,.61,.8)*rim*(metal*.142+.055)+vec3(.07,.1,.132)*edge*metal;
	// Local-space pattern follows the moving slide, receiver and magazine.
	if (grade>0. && (k==0. || k==3. || k==4. || k==5. || k==9.)) {
		vec2 uv=vec2(local.z+local.x*.73,local.y+local.x*.48);
		float t=TIME*(.27+.21*grade);
		float grain2=texture(wear,uv*5.4).r;
		float dist=0.;
		if (element<.5) {
			// Intersecting crystalline facets.
			vec2 a=uv*17.;
			dist=min(abs(fract(a.x+.58*a.y)-.5),abs(fract(a.x-.58*a.y)-.5));
			dist=min(dist,abs(fract(1.16*a.y)-.5))+.085*grain2;
		} else if (element<1.5) {
			// Moving seams in oxidized lava.
			float heat=texture(wear,uv*vec2(2.4,4.2)+vec2(.0,-t*.12)).r;
			dist=abs(.52-.54*heat-.46*grain2)*1.6;
		} else if (element<2.5) {
			// Branching arcs.
			float wave=texture(wear,uv*vec2(6.7,1.8)+vec2(t*.28,.0)).r;
			dist=abs(fract(uv.y*20.+wave*.86+grain2*.5)-.5);
			dist=min(dist,abs(fract(uv.x*10.+2.*grain2+.35*wave)-.5)+.047);
		} else if (element<3.5) {
			// Pressure waves engraved into the casing.
			dist=abs(fract(uv.x*12.-abs(uv.y)*11.+t)-.5);
			dist=min(dist,abs(dist-.19)+.043);
		} else {
			// Wavy layers of forged steel.
			float folds=uv.y*26.+.34*sin(uv.x*72.+grain2)+.55*cloud+.3*grain2;
			dist=abs(fract(folds)-.5);
			dist=min(dist,abs(dist-.15)+.061);
		}
		float width=.036+.042*grade;
		float etch=1.-smoothstep(width*.45,width+.018,dist);
		float flare=.52+.48*sin(uv.x*32.+t*5.+cloud*4.);
		float enamel=.23+.38*grade;
		float fade=1.-smoothstep(.002,.014,length(fwidth(uv)));
		vec3 patina=resonance*(.034+.126*grain2+.047*flare)+vec3(.008,.012,.022);
		ALBEDO=mix(ALBEDO,patina,enamel);
		ROUGHNESS=mix(ROUGHNESS,.26+.14*grit,.62);
		CLEARCOAT=max(coat,.34+.43*grade);
		EMISSION+=resonance*(.023+.052*grade+fade*etch*(.27+.68*grade)*(.42+.75*flare));
		if(grade>=.5) EMISSION+=vec3(.72,.37,.09)*edge*(.08+.22*grade);
	}
	if(k==14.) {
		// Suede panels on the player's gloves. Continuous across rounded edges.
		vec2 uv=local.xy+local.z*vec2(.48,-.86);
		float nap=texture(wear,uv*64.).r;
		float seam=abs(sin(uv.x*211.+uv.y*117.+cloud*4.));
		ALBEDO=dye*(.63+.46*nap+.22*seam+.22*grain+.15*edge);
		EMISSION=dye*.088+rim*vec3(.014,.013,.011);
		METALLIC=0.;
		ROUGHNESS=.76+.13*grain;
		SPECULAR=.21;
	}
	if(k==13.) {
		vec2 uv=local.xz+local.y*vec2(.65,-.59);
		float island=texture(wear,uv*2.35).r;
		float fleck=texture(wear,uv*vec2(8.,13.)).r;
		float tone=.62*island+.28*fleck+.10*grit;
		vec3 cloth=mix(dye*.41,dye,smoothstep(.419,.454,tone));
		cloth=mix(cloth,vec3(.195,.143,.082),smoothstep(.535,.56,tone));
		cloth=mix(cloth,vec3(.033,.035,.025),smoothstep(.61,.65,tone));
		ALBEDO=cloth*(.59+.66*grit+.18*cloud);
		EMISSION=cloth*.067;
		ROUGHNESS=.88;
		METALLIC=0.;
		SPECULAR=.16;
	}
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
