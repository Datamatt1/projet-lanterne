shader_type spatial;
render_mode cull_disabled, diffuse_burley;
varying vec3 world_at;
void vertex() { world_at = VERTEX; }
float hash(vec2 p) { return fract(sin(dot(p,vec2(123.34,76.52)))*43758.54); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
	vec2 p=world_at.xz;
	float bank=smoothstep(0.0,1.08,min(p.x-14.5,18.48-p.x));
	float run=noise(vec2(p.x*3.1,p.y*.31+TIME*.24));
	float fine=noise(vec2(p.x*11.5,p.y*1.22+TIME*.44));
	float lines=smoothstep(.57,.72,run+fine*.22);
	float grains=noise(p*33.0)*.014;
	ALBEDO=mix(vec3(.24,.45,.43),vec3(.105,.27,.34),bank)+vec3(.075,.12,.12)*lines+grains;
	ROUGHNESS=.72;
}
