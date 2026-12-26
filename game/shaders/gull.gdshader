shader_type spatial;
render_mode diffuse_lambert, cull_back;
uniform float phase = 0.0;
void vertex() { float w = max(abs(VERTEX.x) - 0.06, 0.0); float gl = smoothstep(-0.3, 0.5, sin(TIME * 0.7 + phase * 2.0)); float f = sin(TIME * 7.5 + phase); VERTEX.y += w * (0.18 + f * 0.75 * gl) + w * w * (-0.25 + 0.5 * cos(TIME * 7.5 + phase) * gl); }
void fragment() { ALBEDO = COLOR.rgb * mix(0.7, 1.0, COLOR.a); ROUGHNESS = 0.8; BACKLIGHT = vec3(0.25); }
