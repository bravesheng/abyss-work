shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never, cull_front;
// Open water around the camera: brighter towards the surface, falling into the dark below
uniform vec3 mid : source_color = vec3(0.02, 0.3, 0.4); uniform vec3 up : source_color = vec3(0.2, 0.7, 0.8); uniform vec3 down : source_color = vec3(0.0, 0.1, 0.18);
void fragment() {
	vec3 d = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz); vec3 c = mix(mid, up, smoothstep(0.05, 0.95, d.y)); c = mix(c, down, smoothstep(0.0, -0.8, d.y));
	ALBEDO = c + (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.0022;
}
