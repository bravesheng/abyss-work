shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// 雷雲: clouds winding into an eye right above the altar. UV is the local xz, 0..1
uniform float k = 0.0; uniform float flash = 0.0; uniform vec3 col : source_color = vec3(0.6, 0.8, 1.0); uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; global uniform float sea_time; global uniform float sea_night;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float a = atan(p.y, p.x) / 6.2831853; float w = a + 0.42 / (r + 0.13) - sea_time * 0.018 / (r + 0.25);
	float n = texture(noise_t, vec2(w * 3.0, r * 1.1 - sea_time * 0.010)).r * 0.62 + texture(noise_t, vec2(w * 7.0 + 0.3, r * 2.6 - sea_time * 0.022)).g * 0.38; float d = smoothstep(0.30, 0.68, n);
	vec3 c = mix(vec3(0.055, 0.065, 0.090), vec3(0.24, 0.27, 0.33), d * d) * mix(1.0, 0.34, sea_night); float eye = exp(-pow(r * 6.5, 2.0));
	c += col * (eye * 0.75 + smoothstep(0.62, 0.40, n) * exp(-r * 4.5) * 0.35) * k; c += vec3(0.65, 0.75, 1.0) * flash * (0.20 + 0.9 * exp(-r * 3.5)) * (0.35 + 0.65 * d);
	ALBEDO = c; ALPHA = k * (1.0 - smoothstep(0.42, 0.98, r)) * mix(0.62, 0.97, d);
}
