shader_type spatial;
render_mode unshaded;
uniform vec3 edge : source_color = vec3(0.075,0.080,0.135);
uniform vec3 center : source_color = vec3(0.19,0.19,0.31);
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	float f = smoothstep(4.0, 25.0, length((wp.xz - vec2(-1.0,1.0)) * vec2(0.73,1.06)));
	float grain = fract(sin(dot(mod(floor(wp.xz * 115.0), 73.0),vec2(12.971,76.31))) * 415.3443);
	ALBEDO = mix(center,edge,f) * (0.96 + 0.08 * grain);
}