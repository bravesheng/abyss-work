shader_type canvas_item;
// Round nautical chart drawn from the same depth formula as the sea bed
#include "seabed.gdshaderinc"
uniform vec2 center = vec2(0.0); uniform float span = 170.0; // metres from side to side
 uniform float mask = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float aa = fwidth(r); float dd = sea_depth(center + p * 0.5 * span); float d = max(dd, 0.0); float land = max(-dd, 0.0) / 10.0; vec3 c;
	c = mix(vec3(0.62, 0.88, 0.86), vec3(0.36, 0.72, 0.78), smoothstep(4.0, 7.0, d)); c = mix(c, vec3(0.20, 0.54, 0.66), smoothstep(38.5, 41.5, d)); c = mix(c, vec3(0.11, 0.37, 0.52), smoothstep(88.0, 92.0, d)); c = mix(c, vec3(0.05, 0.20, 0.33), smoothstep(196.0, 200.0, d)); c = mix(c, vec3(0.035, 0.13, 0.25), smoothstep(398.0, 402.0, d)); c = mix(c, vec3(0.03, 0.075, 0.18), smoothstep(598.0, 602.0, d)); c = mix(c, vec3(0.05, 0.035, 0.13), smoothstep(797.0, 803.0, d)); c = mix(c, vec3(0.012, 0.010, 0.022), smoothstep(996.0, 1004.0, d)); c = mix(c, vec3(0.085, 0.008, 0.020), smoothstep(1396.0, 1404.0, d));
	float w = fwidth(d) * 1.1; float ln = 0.0; float L[9] = {6.0, 40.0, 90.0, 198.0, 400.0, 600.0, 800.0, 1000.0, 1400.0}; for (int i = 0; i < 9; i++) ln = max(ln, 1.0 - smoothstep(w * 0.5, w * 1.4, abs(d - L[i]))); c = mix(c, vec3(0.93, 0.98, 0.98), ln * 0.45);
	c = mix(c, vec3(0.93, 0.85, 0.66), smoothstep(0.0, 0.03, land)); c = mix(c, vec3(0.45, 0.66, 0.36), smoothstep(0.17, 0.22, land));
	float rim = smoothstep(0.90 - aa, 0.90, r); c = mix(c, vec3(0.97, 0.94, 0.86), rim); float tk = step(0.93, r) * step(abs(fract((atan(p.y, p.x) / 6.28318) * 36.0 + 0.5) - 0.5), 0.10); c = mix(c, vec3(0.07, 0.20, 0.26), tk * 0.8 + (1.0 - smoothstep(0.0, aa * 1.6, abs(r - 0.905))) * 0.8);
	COLOR = vec4(c, (1.0 - smoothstep(1.0 - aa * 1.5, 1.0, r)) * 0.94);
}
