shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// 護體: the shell a 渡劫果 leaves around the body; hit sends a ripple down from the top
uniform vec3 col : source_color = vec3(0.7, 0.9, 1.0); uniform float k = 1.0; uniform float hit = 1.0; uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
void fragment() { float nv = abs(dot(NORMAL, VIEW)); float rim = pow(1.0 - nv, 2.6); float n = texture(noise_t, vec2(UV.x * 4.0 + TIME * 0.03, UV.y * 2.0 - TIME * 0.09)).r; float cell = smoothstep(0.03, 0.0, abs(n - 0.5)); float wave = exp(-pow((UV.y - hit * 1.15) * 13.0, 2.0)) * (1.0 - hit); ALBEDO = col * (rim * 0.85 + cell * 0.30 * (0.3 + rim) + wave * 1.6 + 0.035) * k; }
