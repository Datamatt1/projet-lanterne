shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 ink : source_color;
uniform vec4 paper : source_color;
uniform bool soft_edge = false;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash21(vec2 p) {
	return fract(sin(dot(mod(p, 251.0), vec2(127.1, 311.7))) * 43758.5453);
}

float field(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i), hash21(i+vec2(1.0,0.0)), f.x),
		mix(hash21(i+vec2(0.0,1.0)), hash21(i+vec2(1.0,1.0)), f.x), f.y);
}

void fragment() {
	vec3 axis = normalize(abs(mat3(INV_VIEW_MATRIX) * NORMAL));
	vec2 p = mix(world.xz, vec2(world.x + world.z, world.y), 1.0-axis.y);
	float wash = field(p*0.68)*0.63 + field(p*3.1)*0.26 + field(p*13.0)*0.11;
	float fibre = field(p*vec2(53.0,31.0));
	ALBEDO = mix(ink.rgb, paper.rgb, wash) * (0.96 + 0.07*fibre);
	ROUGHNESS = 0.96;
	if (soft_edge) {
		float margin = min(UV.x, 1.0-UV.x) - (field(p*12.0)-0.25)*0.095;
		margin = min(margin, min(UV.y,1.0-UV.y)*8.0);
		if (margin < 0.045) { discard; }
		ALBEDO *= mix(0.78, 1.0, smoothstep(0.045,0.18,margin));
	}
}
