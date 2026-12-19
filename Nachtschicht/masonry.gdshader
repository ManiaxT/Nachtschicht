shader_type spatial;
uniform sampler2D patina : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec2 court_center = vec2(0.0);
uniform vec3 tint : source_color;
uniform bool paving;
uniform bool outside;
uniform bool bridge=false;
uniform bool planks;
uniform bool forging;
varying vec3 world_p;
varying vec3 world_n;
void vertex(){
	world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	world_n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float noise_at(vec2 p){return texture(patina,p).r;}
float hash21(vec2 p){
	vec3 z=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	z+=dot(z,z.yzx+33.33);
	return fract((z.x+z.y)*z.z);
}
float band(float x, float width, float aa){
	return 1.-smoothstep(width,width+aa,abs(x));
}

// The star repeats the gatehouse dial, worn away along the routes through the court.
float compass(vec2 p,float aa){
	float r=length(p);
	vec2 a=abs(p);
	vec2 b=abs(vec2(p.x-p.y,p.x+p.y))*.707107;
	float ray=min(max(a.x,a.y)+min(a.x,a.y)*4.65,max(b.x,b.y)*1.31+min(b.x,b.y)*5.35);
	float dial=max(band(r-2.15,.017,aa),band(r-1.96,.011,aa));
	float ticks=abs(fract(atan(p.y,p.x+.00001)*7.63944+.5)-.5);
	dial=max(dial,band(ticks,.034,aa*3.6)*band(r-2.055,.052,aa));
	dial=max(dial,band(r-.69,.012,aa));
	dial=max(dial,band(ray-1.72,.056,aa*5.));
	float rays=1.-smoothstep(1.48,1.48+aa*5.,ray);
	float split=step(0.,sin(8.*atan(p.y,p.x+.00001)));
	return max(dial,rays*(.39+.61*split));
}

void fragment(){
	vec3 n=abs(world_n);
	vec2 uv=n.y>.6 ? world_p.xz : (n.z>n.x ? world_p.xy : world_p.zy);
	float aa=max(.00065,length(fwidth(uv))*.42);
	float grain=noise_at(uv*.74);
	float damp=noise_at(uv*.077);
	float fine=noise_at(uv*3.47);
	float grit=noise_at(uv*8.15);
	float cuts=noise_at(uv*vec2(.65,.041));
	vec2 local=bridge ? UV : uv-court_center;
	vec2 tile=uv+vec2(grain+fine*.34,noise_at(uv*.38)+grit*.22)*.024;
	float row_h=planks ? 5.6 : (paving ? .48 : .397);
	float row=floor(tile.y/row_h);
	float bond=hash21(vec2(row,6.41));
	// Broken bond with different coursing in the stonework and on the path.
	float w=planks ? .265 : (paving ? .52+bond*.32 : .57+bond*.67);
	vec2 cell=vec2(w,row_h);
	vec2 p=tile/cell;
	p.x+=planks ? 0. : bond*2.7;
	vec2 idx=floor(p);
	float block=hash21(idx);
	float mineral=hash21(idx+vec2(57.,-34.));
	vec2 d=abs(fract(p)-.5)*cell-cell*.5;
	float chip=smoothstep(.57,.84,.59*grain+.41*fine);
	float radius=planks ? .006 : .02+block*.041+chip*.028;
	vec2 rounded=d+radius;
	float gap=(planks?.005:.009)+.014*chip+.009*(fine-.5);
	float seam=radius-length(max(rounded,vec2(0.)))-min(0.,max(rounded.x,rounded.y));
	float bevel=smoothstep(gap-aa,gap+.031+aa,seam);
	float mortar=smoothstep(-aa,gap+aa,seam);
	float pits=smoothstep(.645,.84,.5*fine+.5*grit);
	float body=.73+.38*block+.45*(grain-.5)+.28*(fine-.5)+.37*(damp-.5)-pits*.24;
	vec3 stone=tint*body*mix(vec3(.81,.91,1.08),vec3(1.18,1.,.88),mineral);
	stone*=.57+.43*bevel;
	stone+=vec3(.079,.067,.055)*smoothstep(.44,.82,grain)*(1.-bevel)*mortar;
	stone=mix(tint*(.22+.24*grain),stone,mortar);
	float snow=0.;
	float metal=0.;
	float slick=0.;
	if(forging){
		float oxide=smoothstep(.51,.69,grain*.37+cuts*.32+damp*.31);
		stone=mix(tint*(.58+.58*fine+.27*cuts),vec3(.04,.084,.085),oxide*.75);
		mortar=1.;
		bevel=1.;
		metal=1.;
		slick=.74;
	} else if(planks){
		float knots=noise_at(uv*vec2(.56,.16));
		float fibres=noise_at(vec2(uv.x*4.6+.15*knots+.04*grain,uv.y*.19));
		stone*=.18+1.18*fibres+.39*cuts;
	} else if(paving && world_n.y>.68){
		vec2 edge=abs(local);
		float rail=bridge ? edge.x : min(edge.x,edge.y);
		float path=smoothstep(.58,3.69,rail+(damp-.5)*1.48+(grain-.5)*.51);
		float wear=noise_at(uv*.209);
		float crust=.52*damp+.26*wear+.15*grain+.07*fine;
		if(outside){
			snow=smoothstep(.48,.62,crust+path*.219-.115*(1.-path)+.082*(1.-bevel));
		}
		slick=smoothstep(.41,.6,crust+.05*cuts)*(1.-snow);
		stone*=mix(vec3(1.),vec3(.54,.65,.76),slick);
		// Inset brass borders and a diagonal band of slate on the approaches.
		float border=band(rail-1.753,.014,aa)+band(rail-1.93,.009,aa);
		float zone=bridge ? 1. : smoothstep(2.07,2.38,max(edge.x,edge.y));
		float along=bridge ? local.y : max(edge.x,edge.y);
		float diamonds=abs(fract((along+.11)/.34)-.5);
		border+=band(abs(rail-1.84)+diamonds*.34-.068,.008,aa);
		stone*=1.-.49*band(rail-1.84,.109,aa)*zone;
		float ring=length(local);
		float inlay=border*zone;
		if(!bridge && ring<2.27 && (outside || (world_p.z>37. && world_p.x<35.))){
			inlay=compass(local,aa);
			stone*=1.-.45*band(ring-2.055,.114,aa);
		}
		metal=clamp(inlay,0.,1.)*smoothstep(.26,.51,.51*grain+.34*fine+.15*grit)*(1.-snow);
		stone=mix(stone,vec3(.67,.415,.143)*(.61+grain),metal);
		vec3 powder=mix(vec3(.39,.55,.72),vec3(.84,.9,.98),.22+.57*grain+.25*fine);
		stone=mix(stone,powder,snow);
		if(!bridge) stone*=.83+.17*smoothstep(.0,.8,16.-length(edge));
		float crystal=smoothstep(.72,.86,grit)*snow*(1.-smoothstep(.002,.011,aa));
		stone+=vec3(.31,.44,.55)*crystal;
	} else {
		// Traces of thaw below joints and green mineral staining on sheltered blocks.
		float streak=noise_at(uv*vec2(2.55,.105)+grain*.025);
		float stain=smoothstep(.51,.76,damp*.38+cuts*.32+.3*streak+.056*(1.-mortar));
		stone*=.61+.62*cuts+.2*streak;
		stone=mix(stone,vec3(.045,.065,.044)*(.54+grain),stain*.76);
		slick=.47*stain;
		float salt=smoothstep(.583,.78,.26*fine+.44*grain+.3*streak);
		stone+=vec3(.08,.091,.1)*salt*(1.-.73*bevel);
	}
	float height=(.032*bevel+.016*mortar+.022*grain+.008*fine-.004*pits)*(1.-snow*.92)*(1.-.68*slick)+snow*.022;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 a=cross(dy,NORMAL),b=cross(NORMAL,dx);
	float det=dot(dx,a);
	NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(height)*a+dFdy(height)*b));
	float wall_ao=world_n.y>.68 ? 1.0 : mix(.68,1.0,smoothstep(.0,.65,world_p.y+.25*grain));
	AO=mix(.48+.52*bevel,1.,snow)*wall_ao;
	ALBEDO=stone;
	METALLIC=(forging?.72:.52)*metal;
	CLEARCOAT=slick*.38;
	CLEARCOAT_ROUGHNESS=.18;
	ROUGHNESS=forging?.26+.14*grain:mix(mix(paving?.44+.26*grain:.82,.15,slick),.86,snow)-metal*.08;
}
