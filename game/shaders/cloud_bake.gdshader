shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform vec3 sun_dir;
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y), mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z); }
float fbm(vec3 p, int o) { float a = 0.5, s = 0.0; for (int i = 0; i < o; i++) { s += a * vn(p); p = p * 2.03 + vec3(11.3, 5.7, 3.1); a *= 0.5; } return s; }
float bil(vec3 p, int o) { float a = 0.5, s = 0.0; for (int i = 0; i < o; i++) { s += a * (1.0 - abs(2.0 * vn(p) - 1.0)); p = p * 2.07 + vec3(4.3, 9.1, 2.7); a *= 0.5; } return s; }
float dens(vec3 p, bool hi) { float h = (p.y - 1.0) / 0.95; if (h < 0.0 || h > 1.0) return 0.0;
	vec3 q = p; q.xz += 0.22 * vec2(vn(p * 1.3), vn(p * 1.3 + 7.0)); float cov = fbm(vec3(q.x * 0.52 + 1.7, 0.0, q.z * 0.52 + 4.2), 2) * 1.12 + 0.10 * (vn(vec3(q.x * 1.7, 3.0, q.z * 1.7)) - 0.5); float base = smoothstep(0.50, 0.74, cov); if (base <= 0.0) return 0.0;
	float prof = smoothstep(0.0, 0.07, h) * (1.0 - smoothstep(base * 0.25, base * 1.0 + 0.03, h)); float sh = prof * sqrt(base);
	float n1 = 1.0 - bil(p * 3.4 + vec3(0.0, 1.3, 0.0), hi ? 6 : 3); float er = smoothstep(0.12, 0.62, n1); float d = (sh * 1.12 - er * 0.78) / 0.34; if (hi) d -= (1.0 - bil(p * 17.0, 3)) * 0.55 * (1.0 - sh * 0.5); return clamp(d * 1.7, 0.0, 1.0); }
void fragment() {
	float az = (UV.x - 0.5) * 6.2831853, el = (1.0 - UV.y) * 1.5707963; vec3 d = vec3(cos(az) * cos(el), sin(el), sin(az) * cos(el));
	float y = max(d.y, 0.035); float t0 = 1.0 / y, t1 = 1.95 / y; t0 = min(t0, 26.0); t1 = min(t1, 30.0); int N = 110; float dt = (t1 - t0) / float(N); float T = 1.0; vec3 L = vec3(0.0); float t = t0 + dt * h3(vec3(FRAGCOORD.xy, 1.0));
	float mu = dot(d, sun_dir); float ph = mix(0.75, 1.0, pow(0.5 + 0.5 * mu, 2.0)) + 0.5 * pow(max(mu, 0.0), 20.0);
	for (int i = 0; i < N; i++) { vec3 p = d * t; float q = dens(p, true);
		if (q > 0.002) { float od = 0.0; for (int j = 1; j <= 6; j++) od += dens(p + sun_dir * 0.055 * float(j) * float(j) * 0.45, false) * 0.055 * float(j); float sh = max(exp(-od * 4.2), exp(-od * 0.9) * 0.62); float pw = 1.0 - exp(-q * 6.0);
			vec3 sun = vec3(1.02, 0.96, 0.86) * sh * mix(0.75, 1.0, pw) * ph; float hh = clamp((p.y - 1.0) / 0.95, 0.0, 1.0); vec3 amb = mix(vec3(0.60, 0.70, 0.82), vec3(0.78, 0.88, 0.98), hh) * 0.62; float s = 1.0 - exp(-q * dt * 13.0); L += T * s * (sun * 0.78 + amb * 0.75); T *= 1.0 - s; if (T < 0.01) break; }
		t += dt; }
	// thin high cirrus so the upper sky is not empty
	vec2 q = d.xz / max(d.y, 0.08) * 0.55; vec2 w = vec2(fbm(vec3(q * 0.8, 1.0), 4), fbm(vec3(q * 0.8, 5.0), 4)); float ci = fbm(vec3(q.x * 0.9 + w.x * 2.2, q.y * 4.2 + w.y * 1.6, 3.0), 6); ci = smoothstep(0.50, 0.80, ci) * smoothstep(0.42, 0.62, fbm(vec3(q * 0.45, 8.0), 3)) * smoothstep(0.10, 0.35, d.y) * 0.62;
	L += T * ci * vec3(0.98, 0.99, 1.0); T *= 1.0 - ci;
	float a = 1.0 - T; COLOR = vec4(a > 0.001 ? L / a : vec3(0.9), a);
}
