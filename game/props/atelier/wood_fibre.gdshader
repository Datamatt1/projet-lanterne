shader_type spatial;
uniform vec4 timber : source_color = vec4(0.52,0.28,0.14,1.0);
uniform bool vertical = false;
uniform float cut_marks = 0.0;
varying vec3 local_pos;

float hash_lattice(vec2 p) {
	return fract(sin(dot(mod(p, 127.0), vec2(27.13, 61.89))) * 18131.11);
}
float wash(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash_lattice(i), hash_lattice(i+vec2(1.0,0.0)), f.x),
		mix(hash_lattice(i+vec2(0.0,1.0)), hash_lattice(i+vec2(1.0,1.0)), f.x), f.y);
}
void vertex(){
	local_pos = VERTEX;
}
void fragment() {
	vec3 p = local_pos;
	float along = vertical ? p.y : p.x;
	float crosswise = vertical ? p.x + 0.71*p.z : p.z + 0.87*p.y;
	vec2 q = vec2(along, crosswise);
	float undulate = 0.032*wash(q*vec2(6.7,16.0)) + .014*sin(q.x*4.3);
	float grain = wash(vec2(q.x*2.7,(q.y+undulate)*74.0));
	float cloud = wash(q*vec2(7.0,15.0));
	float wear = smoothstep(.49,.53,abs(sin(q.x*84.0 + q.y*29.0)))*cut_marks
		* smoothstep(.6,.81,wash(q*vec2(32.0,11.0)));
	ALBEDO = timber.rgb*(0.62 + 0.32*grain + 0.19*cloud) + wear*.029;
	ROUGHNESS = 0.9;
}
