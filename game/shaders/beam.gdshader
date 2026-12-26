shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Fake volumetric cone in front of a lamp. UV.y runs from the lamp (0) to the far end (1)
uniform vec3 col : source_color = vec3(0.75, 0.95, 1.0); uniform float k = 0.2; uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
void fragment() { float f = pow(abs(dot(normalize(NORMAL), VIEW)), 1.8); float n = 0.75 + 0.5 * texture(noise_t, vec2(UV.x * 2.0, UV.y * 0.7 - TIME * 0.04)).r; ALBEDO = col * k * f * pow(1.0 - UV.y, 2.2) * n * smoothstep(0.0, 0.03, UV.y); }
