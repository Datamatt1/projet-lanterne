shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec4 pigment : source_color = vec4(.25,.42,.29,1);
uniform float directionnel = 0.0;
uniform bool prairie = false;
varying vec3 world_p;
varying vec3 tint;
float fleck(vec2 p) {
	return fract(sin(dot(mod(p, 211.0),vec2(21.33,67.63)))*4571.417);
}
float wash(vec2 p){
	vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(fleck(i),fleck(i+vec2(1,0)),f.x),mix(fleck(i+vec2(0,1)),fleck(i+vec2(1)),f.x),f.y);
}
void vertex() {
	world_p=(MODEL_MATRIX*vec4(VERTEX,1)).xyz;
	tint=COLOR.rgb;
}
void fragment() {
	vec2 p=world_p.xz;
	float islands=wash(p*.62+vec2(wash(p*1.1))*1.62);
	float fibre=wash(vec2(p.x*45.0,p.y*24.0));
	float dust=wash(p*13.0);
	float specks=smoothstep(.73,.88,dust)*.115;
	float grain=.85+.24*islands+.045*fibre+specks*.68;
	
	vec3 paint=pigment.rgb;
	if (prairie) {
		float pools=wash(p*.28+vec2(wash(p*.57))*.56);
		float moss=smoothstep(.35,.68,islands)*smoothstep(.22,.72,pools);
		paint=mix(paint*.73,paint+vec3(.048,.038,.010),moss);
	}
	ALBEDO=paint*grain*mix(vec3(1),tint,directionnel);
	EMISSION=ALBEDO*.07;
	ROUGHNESS=.98;
}
