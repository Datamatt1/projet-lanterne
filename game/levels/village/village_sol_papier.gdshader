shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform sampler2D plan : filter_linear, repeat_disable;
uniform vec3 ink_grass : source_color = vec3(.24,.34,.29);
uniform vec3 paper_grass : source_color = vec3(.40,.46,.34);
uniform vec3 ink_path : source_color = vec3(.56,.47,.39);
uniform vec3 paper_path : source_color = vec3(.77,.68,.57);
varying vec3 paper_pos;
void vertex() { paper_pos=VERTEX; }
float hash21(vec2 p) { return fract(sin(dot(mod(p,251.0),vec2(127.1,311.7)))*43758.5453); }
float fibres(vec2 p) {
	vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
	vec2 p=paper_pos.xz;
	float f1=fibres(p*.57);
	float f2=fibres(p*2.9);
	float wash=f1*.61+f2*.29+fibres(p*12.7)*.10;
	float grain=.96+.07*fibres(p*vec2(53,31));
	vec2 uv=(p-vec2(-28.,-22.))/vec2(62.,44.);
	float stamp=texture(plan,uv).r;
	// Un seul mélange, jamais deux surfaces superposées aux embranchements.
	float earth=smoothstep(.22,.79,stamp+(f2-.5)*.24+(.5-fibres(p*13.0))*.17);
	vec3 meadow=mix(ink_grass,paper_grass,wash);
	vec3 trail=mix(ink_path,paper_path,wash);
	ALBEDO=mix(meadow,trail,earth)*grain;
	ROUGHNESS=.96;
}
