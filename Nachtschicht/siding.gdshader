shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
uniform int kind;
uniform float course_m = .25;
uniform vec3 tint : source_color;
varying vec3 world;
varying vec3 world_n;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float line(float u,float width){
	return 1.-smoothstep(width,width+max(.004,fwidth(u)),abs(fract(u+.5)-.5));
}
void fragment(){
	vec3 wn=abs(world_n);
	vec2 p=wn.y>.7 ? world.xz : (wn.x>wn.z ? vec2(world.z,world.y) : vec2(world.x,world.y));
	vec2 q=world.xz+world.yy*vec2(.4,.71);
	float fine=texture(grain,q*2.7).r;
	float micro=texture(grain,p*11.5).r;
	float wear=texture(grain,q*.147).r;
	vec3 c=tint*(.81+.21*wear+.17*fine);
	float shine=.81;
	float coat=0.0;
	float h=(kind==0)?fine*.0055:fine*.011;
	if(kind==0){
		if(world_n.y>.7){
			// Broom-finished poured concrete slabs (patios, driveways, stepping stones).
			float broom=texture(grain,p*vec2(2.2,15.5)).r;
			float agg=smoothstep(.64,.88,micro*.6+fine*.4);
			c=tint*(.85+.10*wear+.08*broom+.06*micro)+vec3(.028,.026,.024)*agg;
			h=broom*.0045+micro*.003+agg*.002;
			shine=.78;
		} else if(world_n.y<-.7){
			// Stippled acoustic plaster ceiling with fine matte relief.
			float stipple=texture(grain,p*16.0).r;
			c=tint*(.89+.07*wear+.09*stipple);
			h=stipple*.006+fine*.002;
			shine=.88;
		} else {
			// Architectural troweled stucco / matte plaster walls with subtle fabric/plaster texture.
			float trowel=texture(grain,p*vec2(1.1,2.6)+wear*.06).r;
			float weave=sin(p.x*140.0)*sin(p.y*90.0)*.014;
			c=tint*(.85+.11*wear+.09*trowel+.06*micro+weave);
			h=trowel*.0065+micro*.003;
			shine=.76;
		}
	} else if(kind==1 || kind==2) {
		vec2 uv=p/(kind==1?vec2(.52,.232):vec2(.436,.28));
		uv.x+=.5*mod(floor(uv.y),2.);
		float grout=max(line(uv.x,.013),line(uv.y,.028));
		float variation=textureLod(grain,floor(uv)*.061,0.0).r;
		float kiln=textureLod(grain,floor(uv)*.19+vec2(.3,.7),0.0).r;
		c*=.74+.36*variation;
		if(kind==1){
			// Kiln-fired terracotta bricks with recessed sandy mortar & pitted edges.
			c*=mix(vec3(.88,.84,.82),vec3(1.12,1.02,.90),kiln);
			c*=1.+smoothstep(.04,.18,fract(uv.y))*.09-.08*(1.-micro);
			c=mix(c,vec3(.30,.24,.18)*(.85+.25*micro),grout*.82);
			h+=micro*.0045-grout*.015;
			shine=.82;
		} else {
			// Granular asphalt roof shingles with crisp overlap shadows.
			float grit=smoothstep(.45,.88,micro*.65+fine*.35);
			c*=(.80+.28*fract(uv.y)+.10*grit);
			c=mix(c,vec3(.015,.018,.024),grout*.78);
			h+=grit*.004-grout*.012-.005*fract(uv.y);
			shine=.86;
		}
	} else if(kind==3){
		// Rich sawn vertical fence/timber planks with individual board tones, grain, knots & deep joints.
		float board=p.x/.18;
		float bid=floor(board);
		float seam=line(board,.018);
		float btone=textureLod(grain,vec2(bid*.137,.27),0.0).r;
		float bwarm=textureLod(grain,vec2(bid*.291,.63),0.0).r;
		float streak=texture(grain,vec2(p.x*3.4+bid*.23,p.y*.22)+wear*.04).r;
		float fibre=texture(grain,vec2(p.x*22.0,p.y*.58)+streak*.12).r;
		float knot_d=length(fract(vec2(board*.5+btone,p.y*.62+bwarm))-.5);
		float knot=1.-smoothstep(.04,.14,knot_d)*smoothstep(.58,.76,btone);
		c*=mix(vec3(.88,.84,.80),vec3(1.12,1.02,.92),bwarm);
		c*=(.48+.42*streak+.26*fibre+.28*btone)*(1.-.50*seam)*(1.-.26*(1.-knot));
		h+=streak*.009+fibre*.004-seam*.013;
		shine=.74+.12*(1.-streak);
	} else if(kind==7){
		// Varnished mid-century oak hardwood planks with beveled grooves & satin clearcoat.
		vec2 board=p/vec2(2.1,.24);
		board.x+=.39*floor(board.y);
		float joint=max(line(board.x,.003),line(board.y,.015));
		float stripe=texture(grain,p*vec2(.09,1.65)+wear*.032).r;
		float grain_fine=texture(grain,p*vec2(.55,14.0)).r;
		float tone=textureLod(grain,floor(board)*.094,0.0).r;
		c*=(.56+.44*stripe+.18*grain_fine+.44*tone)*(1.-.56*joint);
		shine=mix(.36,.82,joint);
		coat=.28*(1.-joint);
		h+=grain_fine*.0022-joint*.009;
	} else if(kind==4){
		// Variant C glass: 100% free of artificial blotch noise, crisp sky Fresnel & subtle blinds.
		vec3 r=reflect(-VIEW,NORMAL);
		float y=(INV_VIEW_MATRIX*vec4(r,0.)).y;
		float fresnel=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.6);
		float blinds=0.86+0.14*sin(p.y*52.0);
		vec3 sky_ref=mix(vec3(.11,.19,.25),vec3(.34,.51,.66),smoothstep(-.10,.65,y));
		c=tint*blinds+sky_ref*(.48+fresnel*.62);
		shine=.06;
	} else if(kind==5){
		// Variant C manicured boxwood hedge core: broader foliage clusters, deep inner shadow, zero white static.
		float cluster=texture(grain,p*.85+wear*.08).r;
		float sprig=texture(grain,p*3.4+cluster*.12).r;
		float depth=smoothstep(.15,.78,cluster*.68+sprig*.32);
		float top_lift=smoothstep(.25,1.35,world.y);
		c=tint*mix(vec3(.56,.62,.52),vec3(1.02,1.06,.92),depth*.72+top_lift*.28);
		h=cluster*.011+sprig*.0045;
		shine=.72;
	} else if(kind==6){
		// Detailed vintage painted clapboard wood siding: per-plank variation, real wood grain, knots & shadow lips!
		float course=p.y/course_m;
		float cid=floor(course);
		float lap=line(course,.028);
		float plank=p.x*.28+.37*cid;
		float pid=floor(plank);
		float seam=line(plank,.0022);
		float board_var=textureLod(grain,vec2(pid*.173+cid*.071,cid*.193),0.0).r;
		float board_hue=textureLod(grain,vec2(cid*.217,pid*.131+.42),0.0).r;
		float grain_long=texture(grain,vec2(p.x*.32+board_var*.7,p.y*15.5+wear*.18)).r;
		float grain_fine=texture(grain,vec2(p.x*1.15,p.y*38.0)+grain_long*.08).r;
		float brush=sin(p.y*96.0+grain_long*7.5)*.5+.5;
		float drip=texture(grain,p*vec2(2.6,.14)).r;
		vec2 fastener=vec2((abs(fract(plank+.5)-.5)-.013)*3.57,(fract(course)-.28)*.25);
		float nail=(1.-smoothstep(.006,.012,length(fastener)))*(1.-smoothstep(.006,.027,fwidth(p.y)));
		float cf=fract(course);
		float lip=smoothstep(.0,.18,cf);
		float top_catch=smoothstep(.84,.98,cf)*.075;
		float sun_fade=smoothstep(.45,.88,wear*.6+drip*.4)*.08;
		c*=mix(vec3(.92,.90,.87),vec3(1.08,1.03,.96),board_hue);
		c*=(.66+.24*board_var+.24*lip+top_catch+.15*grain_long+.09*grain_fine+.045*brush-sun_fade-.52*lap-.34*seam-.42*nail-.09*(1.-drip));
		h+=grain_long*.0048+grain_fine*.0026+brush*.0012-.005*seam-.015*lap+.006*lip;
		shine=clamp(.40+.24*(1.-grain_long)+.14*wear,.28,.82);
		coat=.16*(1.-lap);
	} else if(kind==8){
		float ripple=sin(p.x*9.+wear*6.)*.07+fine*.12+micro*.06;
		c=tint*(.84+ripple+.10*wear);
		shine=.92;
		h=ripple*.010;
	} else if(kind==9){
		// Glossy 1950s waxed linoleum / terrazzo kitchen tiles aligned cleanly to each tile's UV.
		float edge=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
		float grout=1.-smoothstep(.018,.048,edge);
		float fleck=smoothstep(.68,.88,micro*.6+fine*.4);
		float scuff=texture(grain,p*.42).r;
		c=tint*(.90+.09*scuff+.08*fleck)*(1.-.28*grout);
		h=micro*.0015-grout*.005;
		shine=mix(.22+.08*scuff,.78,grout);
		coat=.60*(1.-grout);
	}
	float floor_ao=smoothstep(.0,.55,world.y+wear*.20);
	float ceil_ao=1.-.18*exp(-abs(world.y-3.22)*3.8)-.14*exp(-abs(world.y-6.65)*3.8);
	float ao=wn.y>.75 ? 1.0 : mix(.62,1.0,floor_ao)*ceil_ao;
	ALBEDO=c*ao;
	ROUGHNESS=shine;
	if(kind==4){
		SPECULAR=.88;
		CLEARCOAT=.88;
		CLEARCOAT_ROUGHNESS=.07;
	} else {
		CLEARCOAT=coat;
		CLEARCOAT_ROUGHNESS=.20;
		vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
		vec3 rx=cross(dy,NORMAL),ry=cross(NORMAL,dx);
		float det=dot(dx,rx);
		NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(h)*rx+dFdy(h)*ry));
	}
}
