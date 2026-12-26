shader_type canvas_item;
// Round HUD button drawn as a 魚環: dark glass disc, scale-tooth band, four fin tips.
uniform vec4 col : source_color = vec4(0.80, 0.94, 1.0, 1.0); uniform vec4 disc : source_color = vec4(0.02, 0.10, 0.15, 0.62);
uniform float press = 0.0; uniform float glow = 0.0; uniform float on = 0.0; uniform float alpha = 1.0;
float line(float d, float w, float aa) { return 1.0 - smoothstep(w, w + aa, abs(d)); }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float aa = fwidth(r) * 1.2; float a = atan(p.y, p.x) / 6.2831853 + 0.5; float t = TIME;
	float s = 1.0 + press * 0.05; r *= s; float inner = 0.74, outer = 0.88; vec3 c = col.rgb;
	float band = smoothstep(inner - aa, inner, r) * (1.0 - smoothstep(outer, outer + aa, r)); float u = (r - inner) / (outer - inner);
	float k = (a + t * (0.006 + on * 0.02)) * 40.0; float z = abs(fract(k) - 0.5) * 2.0; float z2 = abs(fract(k + 0.5) - 0.5) * 2.0;
	float teeth = max(line(u - z * 0.92, 0.07, aa * 7.0), 0.55 * line(u - z2 * 0.55, 0.05, aa * 7.0));
	float q = fract(a * 4.0 + 0.5) - 0.5; vec2 lp = vec2(cos(q * 1.5708), sin(q * 1.5708)) * r - vec2(outer, 0.0); float w = 0.085 * pow(max(1.0 - lp.x / 0.115, 0.0), 1.2); float tip = (1.0 - smoothstep(w - aa, w + aa, abs(lp.y))) * step(0.0, lp.x) * step(lp.x, 0.115);
	float d = 1.0 - smoothstep(inner - aa, inner, r); vec3 dc = mix(disc.rgb * 1.55, disc.rgb * 0.75, smoothstep(-0.7, 0.7, p.y)); dc = mix(dc, c * 0.55, clamp(press * 0.7 + on * 0.55, 0.0, 1.0)); dc += c * glow * (0.35 + 0.25 * sin(t * 9.0));
	float da = mix(disc.a, 0.92, max(press, max(on * 0.6, glow)));
	float ln = max(max(line(r - inner, 0.012, aa), line(r - outer, 0.010, aa)), max(teeth * band * 0.85, tip * 0.9));
	float halo = exp(-max(r - outer, 0.0) * 22.0) * step(outer, r) * (glow * 0.8 + press * 0.35 + on * 0.25);
	vec3 rgb = mix(dc, c, clamp(ln + halo, 0.0, 1.0)); float al = max(max(d * da, band * 0.42), max(ln * 0.95, halo));
	rgb = mix(rgb, vec3(1.0), d * 0.10 * smoothstep(0.0, -0.7, p.y) * (1.0 - press)); COLOR = vec4(rgb, al * alpha);
}
