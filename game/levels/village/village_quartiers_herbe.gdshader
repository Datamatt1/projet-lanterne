shader_type spatial;
varying vec3 world_at;
void vertex() { world_at = VERTEX; }
float hash(vec2 p) { return fract(sin(dot(p,vec2(142.55,87.11)))*43758.54); }
float noise(vec2 p) {
	vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
	vec2 p=world_at.xz;
	float field=noise(p*.29)*.52+noise(p*.91)*.32+noise(p*6.0)*.16;
	float grain=noise(vec2(p.x*54.0,p.y*23.0))*.033;
	ALBEDO=mix(vec3(.25,.36,.34),vec3(.41,.44,.28),smoothstep(.2,.82,field))+grain;
	ROUGHNESS=.95;
}
