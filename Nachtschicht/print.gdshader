shader_type spatial;
render_mode unshaded;
uniform sampler2D drawing : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 uv=UV;
	vec4 draft=texture(drawing,uv);
	vec2 field=uv*vec2(36.,12.);
	vec2 coord=abs(fract(field+.5)-.5);
	vec2 grid=1.-smoothstep(vec2(.003),vec2(.014)+fwidth(field)*.64,coord);
	float patina=texture(grain,uv*vec2(2.4,.8)).r;
	float dust=texture(grain,uv*vec2(52.,16.)).r;
	float ink=1.-.4*smoothstep(.57,.83,.5*patina+.5*dust);
	vec3 plate=vec3(.006,.018,.024)*(.65+.7*patina);
	plate+=vec3(.006,.018,.019)*max(grid.x,grid.y)*.87;
	float hatch=smoothstep(.43,.49,abs(fract(field.x*3.+field.y*3.)-.5));
	vec3 print_color=draft.rgb*1.52+vec3(.008,.045,.049)*hatch;
	ALBEDO=mix(plate,print_color,draft.a*ink);
}
