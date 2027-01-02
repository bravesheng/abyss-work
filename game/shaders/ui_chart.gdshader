shader_type canvas_item;
// Round nautical chart drawn from the same depth formula as the sea bed
#include "seabed.gdshaderinc"
uniform vec2 center = vec2(0.0); uniform float span = 170.0; // metres from side to side
 uniform float mask = 0.0; uniform float blind = 0.0; // 死音盲區: the sounder gets nothing back
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float aa = fwidth(r); float dd = sea_depth(center + p * 0.5 * span); float d = max(dd, 0.0); float land = max(-dd, 0.0) / 10.0; vec3 c;
	c = mix(vec3(0.62, 0.88, 0.86), vec3(0.36, 0.72, 0.78), smoothstep(4.0, 7.0, d)); c = mix(c, vec3(0.20, 0.54, 0.66), smoothstep(38.5, 41.5, d)); c = mix(c, vec3(0.11, 0.37, 0.52), smoothstep(88.0, 92.0, d)); c = mix(c, vec3(0.05, 0.20, 0.33), smoothstep(196.0, 200.0, d)); c = mix(c, vec3(0.035, 0.13, 0.25), smoothstep(398.0, 402.0, d)); c = mix(c, vec3(0.03, 0.075, 0.18), smoothstep(598.0, 602.0, d)); c = mix(c, vec3(0.05, 0.035, 0.13), smoothstep(797.0, 803.0, d)); c = mix(c, vec3(0.012, 0.010, 0.022), smoothstep(996.0, 1004.0, d)); c = mix(c, vec3(0.085, 0.008, 0.020), smoothstep(1396.0, 1404.0, d)); c = mix(c, vec3(0.13, 0.14, 0.15), smoothstep(1794.0, 1806.0, d)); c = mix(c, vec3(0.07, 0.075, 0.08), smoothstep(2194.0, 2206.0, d)); c = mix(c, vec3(0.018, 0.105, 0.080), smoothstep(3194.0, 3206.0, d)); c = mix(c, vec3(0.125, 0.020, 0.012), smoothstep(3744.0, 3756.0, d));
	float w = fwidth(d) * 1.1; float ln = 0.0; float L[13] = {6.0, 40.0, 90.0, 198.0, 400.0, 600.0, 800.0, 1000.0, 1400.0, 1800.0, 2200.0, 3200.0, 3750.0}; for (int i = 0; i < 13; i++) ln = max(ln, 1.0 - smoothstep(w * 0.5, w * 1.4, abs(d - L[i]))); c = mix(c, vec3(0.93, 0.98, 0.98), ln * 0.45);
	c = mix(c, vec3(0.93, 0.85, 0.66), smoothstep(0.0, 0.03, land)); c = mix(c, vec3(0.45, 0.66, 0.36), smoothstep(0.17, 0.22, land));
	if (blind > 0.0) { vec2 g = floor(UV * vec2(62.0, 46.0)); float n = fract(sin(dot(g + floor(TIME * 9.0) * 3.7, vec2(12.9898, 78.233))) * 43758.5453); float bar = smoothstep(0.92, 1.0, sin(UV.y * 9.0 - TIME * 1.7)); c = mix(c, vec3(0.52, 0.55, 0.56) * (0.25 + 0.75 * n) + bar * 0.12, blind * (0.50 + 0.18 * n)); }
	float rim = smoothstep(0.90 - aa, 0.90, r); c = mix(c, vec3(0.97, 0.94, 0.86), rim); float tk = step(0.93, r) * step(abs(fract((atan(p.y, p.x) / 6.28318) * 36.0 + 0.5) - 0.5), 0.10); c = mix(c, vec3(0.07, 0.20, 0.26), tk * 0.8 + (1.0 - smoothstep(0.0, aa * 1.6, abs(r - 0.905))) * 0.8);
	COLOR = vec4(c, (1.0 - smoothstep(1.0 - aa * 1.5, 1.0, r)) * 0.94);
}
