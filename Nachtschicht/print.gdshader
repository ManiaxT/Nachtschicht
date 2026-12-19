shader_type spatial;
render_mode unshaded;
uniform sampler2D drawing : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool vintage = false;
void fragment() {
	vec2 uv=UV;
	vec4 draft=texture(drawing,uv);
	float patina=texture(grain,uv*vec2(2.4,.8)).r;
	float dust=texture(grain,uv*vec2(52.,16.)).r;
	if (vintage) {
		// 1950s Nuketown Civil Defense chalkboard pegboard with hand-drawn warm ivory chalk outline!
		vec2 pgrid=uv*vec2(42.,14.);
		float hole=1.-smoothstep(.12,.22,length(fract(pgrid)-.5));
		float chalk_smudge=smoothstep(.30,.85,patina*.65+dust*.35);
		vec3 board=mix(vec3(.042,.056,.044),vec3(.076,.092,.072),chalk_smudge);
		board*=(1.-.58*hole);
		// Subtle warm cream vintage double-border pinstripe.
		vec2 edge=min(uv,1.-uv)*vec2(3.0,1.0);
		float border=smoothstep(.026,.020,min(edge.x,edge.y))-smoothstep(.016,.010,min(edge.x,edge.y));
		board=mix(board,vec3(.55,.46,.28),clamp(border,0.,1.)*.45);
		float lum=dot(draft.rgb,vec3(.299,.587,.114));
		vec3 chalk=mix(vec3(.62,.54,.36),vec3(1.0,.94,.78),smoothstep(.15,.72,lum));
		float chalk_grain=.78+.22*dust;
		ALBEDO=mix(board,chalk*chalk_grain,draft.a*(.78+.22*patina));
	} else {
		vec2 field=uv*vec2(36.,12.);
		vec2 coord=abs(fract(field+.5)-.5);
		vec2 grid=1.-smoothstep(vec2(.003),vec2(.014)+fwidth(field)*.64,coord);
		float ink=1.-.4*smoothstep(.57,.83,.5*patina+.5*dust);
		vec3 plate=vec3(.006,.018,.024)*(.65+.7*patina);
		plate+=vec3(.006,.018,.019)*max(grid.x,grid.y)*.87;
		float hatch=smoothstep(.43,.49,abs(fract(field.x*3.+field.y*3.)-.5));
		vec3 print_color=draft.rgb*1.52+vec3(.008,.045,.049)*hatch;
		ALBEDO=mix(plate,print_color,draft.a*ink);
	}
}
