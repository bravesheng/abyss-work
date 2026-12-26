shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never, cull_disabled;
// Underwater backdrop on a camera-locked quad: light falls off into the deep, with drifting shafts.
uniform vec3 top : source_color = vec3(0.16, 0.56, 0.66); uniform vec3 mid : source_color = vec3(0.03, 0.20, 0.30); uniform vec3 bot : source_color = vec3(0.004, 0.02, 0.045);
uniform float rays = 0.6; uniform vec2 src = vec2(0.36, 1.25); uniform float hor = 0.62; uniform float fall = 1.7; uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
void fragment() {
	vec2 u = vec2(UV.x, 1.0 - UV.y); vec3 c = mix(bot, mid, smoothstep(0.0, hor, u.y)); c = mix(c, top, smoothstep(hor * 0.7, 1.08, u.y) * (1.0 - 0.45 * abs(u.x - src.x)));
	vec2 d = u - src; float a = atan(d.x, -d.y); float l = length(d * vec2(1.6, 1.0)); float t = TIME;
	float n = texture(noise_t, vec2(a * 0.62 + t * 0.004, t * 0.011)).r * texture(noise_t, vec2(a * 1.5 - t * 0.007, 0.37 + t * 0.008)).g; float s = smoothstep(0.16, 0.55, n) * exp(-l * fall) * smoothstep(1.3, 0.5, abs(a));
	c += vec3(0.42, 0.86, 0.90) * s * rays * 2.2 + vec3(0.5, 0.95, 0.95) * exp(-l * l * 5.0) * 0.34 * rays; c += (texture(noise_t, UV * 7.0).b - 0.5) * 0.006; ALBEDO = c;
}
