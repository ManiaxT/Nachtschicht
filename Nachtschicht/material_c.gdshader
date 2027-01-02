shader_type spatial;
render_mode specular_schlick_ggx;

// Linear data, one texel per material. Sample once per vertex for both renderers.
uniform sampler2D profiles : filter_nearest, repeat_disable;
uniform sampler2D pattern : filter_linear_mipmap, repeat_enable;
uniform int fixed_kind = -1;
uniform vec3 tint : source_color = vec3(1.);
uniform float ambient_fill = 1.0;
uniform float switch_power = 0.0;
varying vec4 profile;
varying vec3 local;
varying vec3 axis;
varying float kind;
varying float polish;

void vertex() {
	kind = fixed_kind < 0 ? round(UV.x) : float(fixed_kind);
	// Static weapons retain the sight flag used to exclude optics from skins.
	if (kind >= 40.) kind -= 40.;
	profile = texelFetch(profiles,ivec2(int(kind),0),0);
	polish = fixed_kind < 0 ? UV.y : 0.;
	if (polish >= 3.5) polish -= 4.;
	local = fixed_kind < 0 ? VERTEX : (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis = abs(NORMAL);
}

void fragment() {
	int id = int(round(kind));
	vec3 dye = fixed_kind < 0 ? COLOR.rgb : tint;
	if (!OUTPUT_IS_SRGB && fixed_kind < 0) dye=pow(max(dye,vec3(.001)),vec3(2.2));
	vec2 p = axis.x>max(axis.y,axis.z) ? local.zy : (axis.y>axis.z ? local.xz : local.xy);
	float grain = texture(pattern,p*3.).r-.5;
	float rough = profile.x-.055*min(polish,1.);
	float fuzz = 0.;
	float tone = 1.+grain*.28*profile.z;
	float band = 0.;
	if (id==4 || id==23) {
		// Long fibres run along the length of the chopping board.
		float wave = texture(pattern,p*vec2(.55,8.)+grain*.08).r-.5;
		tone += wave*.19;
		rough += wave*.08;
	} else if (id==0) {
		rough += .09*(texture(pattern,p*vec2(.4,48.)).r-.5);
	} else if (id==8) {
		// Filter warp and weft separately, so distant fabric does not shimmer.
		vec2 threads=p*vec2(125.,147.);
		vec2 fade=1.-smoothstep(vec2(.18),vec2(.48),fwidth(threads));
		vec2 weave=sin(threads*6.2831853+grain*.36)*fade;
		tone+=dot(weave,vec2(.038,.03))+.02*weave.x*weave.y;
		rough=.86+.025*weave.y;
		if (polish>1.5) {
			vec2 q=abs(vec2(COLOR.a,polish-2.)*2.-1.);
			float crown=(1.-q.x*q.x)*(1.-q.y*q.y);
			float edge=smoothstep(.72,1.,max(q.x,q.y));
			tone*=1.+.105*crown-.145*edge;
			float grazing=1.-clamp(dot(NORMAL,VIEW),0.,1.);
			fuzz=.027*grazing*grazing+.011*crown;
		}
	} else if (id==17) {
		// The glaze rounds off in the last few millimetres before the grout.
		vec2 pitch=vec2(.255,.207);
		vec2 d=pitch*(.5-abs(fract((p-vec2(30.799,1.26))/pitch+.5)-.5));
		float edge=1.-smoothstep(.002,.009+fwidth(p.x),min(d.x,d.y));
		tone-=.09*edge;
		band=.018*edge;
	} else if (id==20) {
		float fleck=texture(pattern,p*14.).r;
		tone+=.038*(smoothstep(.61,.74,fleck)-.2);
	} else if (id==21) {
		tone+=.08*sin((local.y-1.30)*16.);
	} else if (id==25) {
		// Fine brushed concrete aggregate pores for rendered masonry plinths.
		float pore=texture(pattern,p*18.).r-.5;
		tone+=pore*.085;
		rough+=pore*.06;
	} else if (id==28) {
		// Fine distance-filtered leaf veins + subtle waxy translucent grazing sheen.
		vec2 vein_uv=p*vec2(18.,72.);
		float fade=1.-smoothstep(.18,.48,length(fwidth(vein_uv)));
		float ribs=sin(vein_uv.y+grain*1.4)*.5+.5;
		tone+=(ribs-.5)*.065*fade;
		rough=.50+.06*(1.-ribs)*fade;
		float grazing=1.-clamp(dot(NORMAL,VIEW),0.,1.);
		fuzz=.032*grazing*grazing;
	} else if (id==29) {
		// Matte organic garden soil crumbs with zero glossy shine.
		float crumb=texture(pattern,p*16.).r-.5;
		float clod=texture(pattern,p*5.5).r-.5;
		tone+=crumb*.22+clod*.14;
		rough=clamp(.90+crumb*.07,.82,.97);
	} else if (id==30) {
		// Stratified fractured Mojave sandstone: crisp bedding seams + tactile matte mineral grit.
		float bed=sin(local.y*12.5+local.x*.9+grain*1.8)*.5+.5;
		float grit=texture(pattern,p*11.).r-.5;
		float fine=texture(pattern,p*26.).r-.5;
		float seam=smoothstep(.68,.90,bed);
		tone+=grit*.14+fine*.075+(seam-.38)*.11;
		rough=clamp(.88+grit*.06+fine*.04-.03*seam,.80,.96);
	}
	vec3 base=dye*tone;
	// Distance-filtered procedural micro-normal relief for tactile matte & natural surfaces.
	float bump_amp = 0.;
	vec2 bump_scale = vec2(10.);
	if (id==0) { bump_scale = vec2(1.5, 42.); bump_amp = .08; }
	else if (id==1) { bump_scale = vec2(18.); bump_amp = .14; }
	else if (id==4 || id==23) { bump_scale = vec2(.8, 12.); bump_amp = .22; }
	else if (id==8) { bump_scale = vec2(26.); bump_amp = .16; }
	else if (id==9 || id==12 || id==22) { bump_scale = vec2(10.); bump_amp = .04; }
	else if (id==13 || id==14) { bump_scale = vec2(12.); bump_amp = .09; }
	else if (id==17) { bump_scale = vec2(14.); bump_amp = .08; }
	else if (id==21) { bump_scale = vec2(24.); bump_amp = .06; }
	else if (id==24) { bump_scale = vec2(8.); bump_amp = .11; }
	else if (id==25) { bump_scale = vec2(16.); bump_amp = .22; }
	else if (id==26) { bump_scale = vec2(11.); bump_amp = .24; }
	else if (id==27) { bump_scale = vec2(14.); bump_amp = .24; }
	else if (id==28) { bump_scale = vec2(12., 44.); bump_amp = .12; }
	else if (id==29) { bump_scale = vec2(14.); bump_amp = .28; }
	else if (id==30) { bump_scale = vec2(6.5, 16.); bump_amp = .28; }
	else if (id==31) { bump_scale = vec2(14.); bump_amp = .12; }
	if (bump_amp > .001) {
		vec2 buv = p * bump_scale;
		float bfade = 1. - smoothstep(.06, .30, length(fwidth(buv)));
		if (bfade > .01) {
			float h0 = texture(pattern, buv).r;
			float hx = texture(pattern, buv + vec2(.018, 0.)).r;
			float hy = texture(pattern, buv + vec2(0., .018)).r;
			vec2 dh = vec2(hx - h0, hy - h0);
			vec3 u_dir = axis.x > max(axis.y, axis.z) ? vec3(0., 0., 1.) : vec3(1., 0., 0.);
			vec3 v_dir = axis.x > max(axis.y, axis.z) ? vec3(0., 1., 0.) : (axis.y > axis.z ? vec3(0., 0., 1.) : vec3(0., 1., 0.));
			mat3 basis_xf = fixed_kind < 0 ? (mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX)) : mat3(VIEW_MATRIX);
			vec3 tu_raw = basis_xf * u_dir;
			vec3 tv_raw = basis_xf * v_dir;
			tu_raw -= NORMAL * dot(tu_raw, NORMAL);
			tv_raw -= NORMAL * dot(tv_raw, NORMAL);
			vec3 tu = tu_raw / max(length(tu_raw), 1e-4);
			vec3 tv = tv_raw / max(length(tv_raw), 1e-4);
			NORMAL = normalize(NORMAL - (tu * dh.x + tv * dh.y) * (bump_amp * 2.2 * bfade));
		}
	}
	// Restrained broad studio reflections for chrome even without reflection probes.
	vec3 r=reflect(-VIEW,NORMAL);
	float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);
	float strip=pow(max(0.,1.-abs(r.y+.18*r.x-.31)),12.);
	float sky=smoothstep(-.32,.68,r.y);
	float gloss=(1.-rough)*(1.-rough);
	vec3 highlight=vec3(.87,.94,1.)*(strip*.20+sky*.16+rim*.27)*gloss;
	ALBEDO=base;
	METALLIC=profile.y;
	ROUGHNESS=clamp(rough,.09,.96);
	SPECULAR=profile.w;
	float spec_fill=mix(.24,1.,ambient_fill);
	float metal_fill=mix(.28,1.,ambient_fill);
	EMISSION=base*(.10*ambient_fill+band)+highlight*(.32+profile.y*1.35)*spec_fill+base*profile.y*(.075+.085*sky)*metal_fill;
	if (id==8 || id==28) EMISSION+=fuzz*sqrt(base)*ambient_fill;
	if (id==10) {
		// Subtle noise-free sky Fresnel sheen on automotive & architectural glass so shaded windshields stay readable.
		vec3 rw=normalize((INV_VIEW_MATRIX*vec4(r,0.)).xyz);
		float gf=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.2);
		vec3 gsky=mix(vec3(.07,.12,.17),vec3(.24,.36,.48),smoothstep(-.18,.62,rw.y));
		vec3 gcol=gsky*(.26+.58*gf)*spec_fill;
		if (OUTPUT_IS_SRGB) gcol=pow(max(gcol,vec3(.0001)),vec3(1./2.2))*.72;
		EMISSION+=gcol;
	}
	if (id==6) EMISSION+=base*1.5;
	if (id==7) EMISSION+=base*switch_power*1.7;
}
