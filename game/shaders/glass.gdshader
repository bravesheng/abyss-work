shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_never, shadows_disabled, specular_schlick_ggx;
// acrylic dome of the submarines: almost clear in the middle, milky towards the edge
uniform vec3 tint : source_color = vec3(0.62, 0.92, 1.0); uniform float clear = 0.07;
void fragment() { float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float f = pow(1.0 - nv, 2.4); ALBEDO = tint * 0.35; ROUGHNESS = 0.06; SPECULAR = 0.9; EMISSION = tint * f * 0.30; ALPHA = clamp(clear + f * 0.62, 0.0, 1.0); }
