shader_type canvas_item;
// 拔河條: pink share is mine, orange share is the fish's.
uniform vec2 size = vec2(900.0, 74.0); uniform float me = 0.3; uniform float surge = 0.0; uniform float kick = 0.0; uniform float flow = 0.0;
float box(vec2 p, vec2 b, float r) { vec2 q = abs(p) - b + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }
void fragment() {
	vec2 p = (UV - 0.5) * size; float h = size.y * 0.5 - 8.0; float d = box(p, vec2(size.x * 0.5 - 8.0, h), h); float inn = box(p, vec2(size.x * 0.5 - 15.0, h - 7.0), h - 7.0);
	float x = (UV.x * size.x - 15.0) / (size.x - 30.0); float wv = 0.0035 * sin(p.y * 0.25 + TIME * 14.0) * (1.0 + surge * 2.0); float k = smoothstep(me - 0.0015, me + 0.0015, x + wv);
	float st = smoothstep(0.42, 0.5, abs(fract((p.x + p.y * 0.9) / 34.0 - flow) - 0.5) * 1.0 + 0.0) ; float st2 = smoothstep(0.42, 0.5, abs(fract((p.x - p.y * 0.9) / 34.0 + TIME * (0.4 + surge * 1.6)) - 0.5));
	vec3 pink = mix(vec3(1.0, 0.36, 0.55), vec3(0.86, 0.16, 0.42), UV.y) + st * 0.10 + kick * 0.18; vec3 org = mix(vec3(1.0, 0.63, 0.24), vec3(0.93, 0.36, 0.10), UV.y) + st2 * 0.10; org = mix(org, vec3(1.0, 0.16, 0.08), surge * (0.35 + 0.25 * sin(TIME * 22.0)));
	vec3 c = mix(pink, org, k); c += 0.22 * smoothstep(0.10, 0.0, abs(UV.y - 0.30)) ; float b = exp(-abs(x + wv - me) * 110.0); c = mix(c, vec3(1.0, 0.98, 0.90), clamp(b * 1.3, 0.0, 1.0));
	float fr = 1.0 - smoothstep(-1.0, 0.6, d); float fi = 1.0 - smoothstep(-1.0, 0.6, inn); vec3 frame = mix(vec3(0.97, 0.93, 0.84), vec3(0.80, 0.74, 0.62), UV.y); float sh = (1.0 - smoothstep(0.0, 8.0, d)) * 0.35;
	COLOR = vec4(mix(mix(vec3(0.0, 0.03, 0.05), frame, fr), c, fi), max(fr, sh));
}
