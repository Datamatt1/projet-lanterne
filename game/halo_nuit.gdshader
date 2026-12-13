shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0,0.54,0.16);
uniform float strength = 1.0;
uniform bool face_camera = true;
void vertex() {
	if (face_camera) {
		MODELVIEW_MATRIX = mat4(vec4(length(MODEL_MATRIX[0].xyz),0.0,0.0,0.0),
			vec4(0.0,length(MODEL_MATRIX[1].xyz),0.0,0.0),
			vec4(0.0,0.0,1.0,0.0),VIEW_MATRIX * MODEL_MATRIX[3]);
	}
}
void fragment() {
	float r = length((UV - 0.5) * 2.0);
	float fall = pow(max(1.0 - r, 0.0), 2.2);
	ALBEDO = tint;
	ALPHA = fall * strength;
}