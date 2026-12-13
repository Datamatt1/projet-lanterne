shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
varying vec3 world_p;
void vertex() { world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = world_p.xz;
	float a = sin(p.y*6.0 + p.x*5.2 - TIME*2.35 + sin(p.x*3.1 + TIME*0.4)*1.6);
	float b = sin(p.y*3.1 - p.x*8.6 + TIME*1.35);
	float line = smoothstep(0.78, 0.96, a) * smoothstep(0.42, 0.78, b);
	float longwave = sin(p.x*8.0 + p.y*0.65 + TIME*1.1 + sin(p.y*2.0)*0.46);
	ALBEDO = mix(vec3(0.046,0.13,0.24),vec3(0.12,0.33,0.47), 0.46 + 0.17 * longwave + 0.24 * line);
	float pools = exp(-abs(p.y-1.10)*1.12) * (0.43 + 0.57 * pow(abs(b),4.0));
	EMISSION = vec3(0.04,0.13,0.27) * (0.30 + line * 0.67) + vec3(0.45,0.18,0.04) * pools * (0.09+0.29*line);
	ROUGHNESS = 0.48;
	SPECULAR = 0.38;
}