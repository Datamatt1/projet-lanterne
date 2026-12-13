shader_type spatial;
render_mode diffuse_burley;
uniform vec4 paper : source_color = vec4(1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float grain(vec3 p) {
	return fract(sin(dot(mod(p, 73.0), vec3(12.971, 76.31, 51.72))) * 415.3443);
}
void fragment() {
	float g = grain(floor(wp * 85.0));
	float fibers = grain(floor(wp * vec3(51.0, 115.0, 11.0)));
	float card = 0.955 + 0.065 * g + 0.033 * fibers;
	ALBEDO = paper.rgb * card * 0.72;
	ROUGHNESS = 0.92;
	SPECULAR = 0.23;
}