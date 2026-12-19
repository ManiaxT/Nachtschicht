shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap_anisotropic;
uniform int kind;
uniform vec3 tint : source_color;
varying vec2 plane;
varying vec3 world;

void vertex(){
	vec3 p=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	plane=abs(NORMAL.y)>.8?p.xz:(abs(NORMAL.x)>.8?p.zy:p.xy);
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float line(float u,float width){
	return 1.-smoothstep(width,width+max(.004,fwidth(u)),abs(fract(u+.5)-.5));
}
void fragment(){
	vec2 p=plane;
	vec2 q=world.xz+world.yy*vec2(.4,.71);
	float fine=texture(grain,q*2.7).r;
	float wear=texture(grain,q*.147).r;
	vec3 c=tint*(.81+.21*wear+.17*fine);
	float shine=.81;
	if(kind==1 || kind==2) {
		vec2 uv=p/(kind==1?vec2(.52,.232):vec2(.436,.28));
		uv.x+=.5*mod(floor(uv.y),2.);
		float grout=max(line(uv.x,.012),line(uv.y,.026));
		float variation=texture(grain,floor(uv)*.061).r;
		c*=.77+.39*variation;
		c=mix(c,kind==1?vec3(.30,.219,.156):vec3(.018,.021,.029),grout*.69);
	} else if(kind==3){
		float streak=texture(grain,p*vec2(.16,2.38)+wear*.033).r;
		c*=.55+.81*streak-.32*line(p.y*4.,.012);
	} else if(kind==7){
		vec2 board=p/vec2(2.1,.24);
		board.x+=.39*floor(board.y);
		float joint=max(line(board.x,.002),line(board.y,.013));
		float stripe=texture(grain,p*vec2(.09,1.48)+wear*.029).r;
		float tone=texture(grain,floor(board)*.094).r;
		c*=(.52+.58*stripe+.51*tone)*(1.-.49*joint);
		shine=.53;
	} else if(kind==4){
		vec3 r=reflect(-VIEW,NORMAL);
		float y=(INV_VIEW_MATRIX*vec4(r,0.)).y;
		c+=vec3(.095,.177,.214)*smoothstep(-.2,.59,y);
		shine=.18;
	} else if(kind==5){
		float leaves=texture(grain,p*.966+fine*.059).r;
		c*=.42+1.41*smoothstep(.28,.72,leaves)+.21*fine;
	} else if(kind==6){
		float course=p.y/.265;
		c*=(.88+.20*fract(course)-.34*line(course,.022));
		shine=.59;
	}
	ALBEDO=c*mix(.60,1.,smoothstep(.0,.58,world.y+wear*.24));
	ROUGHNESS=shine;
}
