shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
// Sea floor grid that follows the diver; height comes from the shared depth formula
#include "seabed.gdshaderinc"
global uniform float sea_time; global uniform float sea_night;
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D sand_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D rock_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; uniform sampler2D caustic_t : filter_linear_mipmap, repeat_enable;
varying vec3 wp; varying vec3 wn;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float h = floor_y(w.xz); float e = 0.8; wn = normalize(vec3(h - floor_y(w.xz + vec2(e, 0.0)), e, h - floor_y(w.xz + vec2(0.0, e))));
	w.y = h; wp = w; VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz; NORMAL = wn;
}
void fragment() {
	vec2 p = wp.xz; float d = -wp.y; vec3 nz = texture(noise_t, p * 0.023).rgb; vec3 n2 = texture(noise_t, p * 0.11).rgb; float deep = smoothstep(60.0, 320.0, d);
	vec4 sa = texture(sand_a, p * 0.16); vec4 ra = texture(rock_a, p * 0.13 + nz.xy * 0.05); vec3 sn = texture(sand_n, p * 0.16).rgb; vec3 rn = texture(rock_n, p * 0.13 + nz.xy * 0.05).rgb;
	float rk = smoothstep(0.46, 0.60, nz.g + (n2.r - 0.5) * 0.4 + (1.0 - wn.y) * 1.6 + deep * 0.05 + (ra.a - 0.5) * 0.25);
	vec3 sand = sa.rgb * mix(vec3(1.02, 0.94, 0.78), vec3(0.62, 0.66, 0.72), deep); vec3 rock = ra.rgb * mix(vec3(1.05, 1.0, 0.92), vec3(0.62, 0.60, 0.70), deep);
	vec3 al = mix(sand, rock, rk) * mix(0.75, 1.1, n2.g); vec3 dn = mix(sn, rn, rk) * 2.0 - 1.0; vec3 N = normalize(wn + vec3(dn.x, 0.0, -dn.y) * 0.7);
	vec2 w = vec2(sin(p.y * 0.8 + sea_time * 0.7), cos(p.x * 0.7 + sea_time * 0.6)) * 0.12; vec3 a = texture(caustic_t, (p + w) * 0.17 + vec2(0.018, 0.011) * sea_time).rgb; vec3 b = texture(caustic_t, (p - w) * 0.13 - vec2(0.013, 0.017) * sea_time).rgb;
	ALBEDO = al; EMISSION = al * min(a, b) * 2.2 * (1.0 - 0.93 * sea_night) * exp(-d * 0.055); ROUGHNESS = 0.95; SPECULAR = 0.15; NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
