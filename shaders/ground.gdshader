shader_type spatial;
render_mode unshaded;

uniform vec3 col_a : source_color = vec3(0.16, 0.22, 0.12);
uniform vec3 col_b : source_color = vec3(0.24, 0.30, 0.16);

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
varying vec3 wpos;
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float v = n(wpos.xz * 0.35) * 0.6 + n(wpos.xz * 1.7) * 0.3 + n(wpos.xz * 6.0) * 0.1;
	vec2 g = abs(fract(wpos.xz / 4.0) - 0.5);
	float line = smoothstep(0.48, 0.5, max(g.x, g.y)) * 0.12;
	ALBEDO = mix(col_a, col_b, v) - vec3(line);
}
