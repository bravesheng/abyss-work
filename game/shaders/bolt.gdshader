shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Lightning ribbon: UV.x runs across, COLOR.a is the strength of the branch
uniform vec3 col : source_color = vec3(0.55, 0.80, 1.0); uniform float k = 1.0;
void fragment() { float x = abs(UV.x - 0.5) * 2.0; float core = 1.0 - smoothstep(0.05, 0.13, x); float glow = pow(1.0 - x, 3.2); ALBEDO = (vec3(1.0) * core * 3.0 + col * glow * 0.85) * k * COLOR.a; }
