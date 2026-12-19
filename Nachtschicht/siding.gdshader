shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
uniform int kind;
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
	float wear=texture(grain,q*.147).r;
	vec3 c=tint*(.81+.21*wear+.17*fine);
	float shine=.81;
	float h=(kind==0)?fine*.0032:fine*.011;
	if(kind==0){
		c=tint*(.88+.12*wear+.07*fine);
		shine=.76;
	} else if(kind==1 || kind==2) {
		vec2 uv=p/(kind==1?vec2(.52,.232):vec2(.436,.28));
		uv.x+=.5*mod(floor(uv.y),2.);
		float grout=max(line(uv.x,.012),line(uv.y,.026));
		float variation=textureLod(grain,floor(uv)*.061,0.0).r;
		c*=.77+.39*variation;
		if(kind==1){
			c*=1.+smoothstep(.04,.18,fract(uv.y))*.06;
			c=mix(c,vec3(.28,.205,.148),grout*.76);
			h-=grout*.009;
		} else {
			c*=(.86+.20*fract(uv.y));
			c=mix(c,vec3(.018,.021,.029),grout*.72);
			h-=grout*.008-.003*fract(uv.y);
		}
	} else if(kind==3){
		// Vertical grain on sawn fence planks and poles, with sun-worn fibres.
		float streak=texture(grain,p*vec2(2.38,.16)+wear*.033).r;
		float fibre=texture(grain,p*vec2(15.,.41)+streak*.093).r;
		c*=.47+.68*streak+.36*fibre;
		h+=streak*.006+fibre*.002;
	} else if(kind==7){
		vec2 board=p/vec2(2.1,.24);
		board.x+=.39*floor(board.y);
		float joint=max(line(board.x,.002),line(board.y,.013));
		float stripe=texture(grain,p*vec2(.09,1.48)+wear*.029).r;
		float tone=textureLod(grain,floor(board)*.094,0.0).r;
		c*=(.52+.58*stripe+.51*tone)*(1.-.49*joint);
		shine=.53;
		h-=joint*.005;
	} else if(kind==4){
		vec3 r=reflect(-VIEW,NORMAL);
		float y=(INV_VIEW_MATRIX*vec4(r,0.)).y;
		float fresnel=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),2.5);
		float blinds=0.84+0.16*sin(p.y*50.0);
		c=c*blinds+vec3(.13,.22,.27)*(smoothstep(-.15,.62,y)*.85+fresnel*.55);
		shine=.10;
	} else if(kind==5){
		float leaves=texture(grain,p*.966+fine*.059).r;
		float dapple=texture(grain,p*4.2).r;
		c*=.40+1.22*smoothstep(.24,.74,leaves)+.34*dapple+.14*fine;
		h+=leaves*.016+dapple*.006;
	} else if(kind==6){
		float course=p.y/.25;
		float lap=line(course,.024);
		float plank=p.x*.252+.37*floor(course);
		float seam=line(plank,.0013);
		float fibre=texture(grain,p*vec2(.17,7.44)+wear*.047).r;
		vec2 fastener=vec2((abs(fract(plank+.5)-.5)-.013)*3.97,(fract(course)-.28)*.25);
		float nail=(1.-smoothstep(.006,.011,length(fastener)))*(1.-smoothstep(.006,.027,fwidth(p.y)));
		c*=(.79+.24*fract(course)-.38*lap-.25*seam-.36*nail+.118*fibre);
		h+=fibre*.0018-.003*seam;
		shine=.50;
		h-=.007*lap-.003*fract(course);
	} else if(kind==8){
		float ripple=sin(p.x*9.+wear*6.)*.08+fine*.14;
		c=tint*(.84+ripple+.12*wear);
		shine=.94;
		h=ripple*.009;
	}
	float ao=wn.y>.75 ? 1.0 : mix(.60,1.,smoothstep(.0,.58,world.y+wear*.24));
	ALBEDO=c*ao;
	ROUGHNESS=shine;
	if(kind==4){
		SPECULAR=.86;
		CLEARCOAT=.85;
		CLEARCOAT_ROUGHNESS=.08;
	} else {
		vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
		vec3 rx=cross(dy,NORMAL),ry=cross(NORMAL,dx);
		float det=dot(dx,rx);
		NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(h)*rx+dFdy(h)*ry));
	}
}
