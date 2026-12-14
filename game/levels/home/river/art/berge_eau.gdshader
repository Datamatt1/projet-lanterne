shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
varying vec3 position_world;
const vec3 SILL = vec3(.088, .40, .32);
const vec3 DEEP = vec3(.038, .24, .24);

float flow(float z) {
	return .48*sin(z*.55)-.42*cos(z*.26+.5);
}
float grain(vec2 p) {
	return fract(sin(dot(mod(p, 127.0), vec2(27.1,81.7)))*1048.27);
}
float paper(vec2 p) {
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	vec2 i=floor(p);
	return mix(mix(grain(i),grain(i+vec2(1,0)),f.x),mix(grain(i+vec2(0,1)),grain(i+vec2(1)),f.x),f.y);
}
void vertex() {
	position_world=VERTEX;
}
void fragment() {
	vec2 p=position_world.xz;
	float off=p.x-flow(p.y);
	float bank=abs(off)/2.25;
	float t=TIME*.24;
	float wash=paper(vec2(off*2.7,p.y*.65-t));
	float brushed=paper(vec2(off*8.0,p.y*3.1-t*.7));
	float line=sin(p.y*8.3-t*7.0+sin(off*6.2+p.y*.41)*.95+wash*4.8);
	float thin=smoothstep(.88,.997,line)*smoothstep(.51,.83,wash);
	float shore=smoothstep(.72,1.0,bank);
	float lip=(1.0-smoothstep(.013,.041,abs(bank-(.946+.010*sin(p.y*4.4-t*3.0)))))*smoothstep(.37,.63,brushed);
	vec3 dye=mix(DEEP,SILL,shore*.74+wash*.19);
	dye=mix(dye,vec3(.31,.55,.49),thin*.38+lip*.31);
	ALBEDO=dye*(.91+brushed*.20);
	EMISSION=dye*.20;
	ROUGHNESS=.57;
	SPECULAR=.26;
}
