shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

uniform sampler2D atlas : source_color, filter_linear;
varying vec4 rect;
varying float flashv;

// COLOR = (desplazamiento x, desplazamiento y, ancho, alto) en unidades del mundo
// INSTANCE_CUSTOM = rectángulo UV del frame en el atlas
void vertex() {
	vec4 g = COLOR;
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 p = right * (g.x + UV.x * g.z) + vec3(0.0, 1.0, 0.0) * (-g.y - UV.y * g.w);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(origin + p, 1.0);
	rect = INSTANCE_CUSTOM;
}

void fragment() {
	vec4 c = texture(atlas, rect.xy + UV * rect.zw);
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
