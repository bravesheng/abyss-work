shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// 魚環: UV = local xy (-1.6..1.6) for the disc; the wall uses UV.x = angle, UV.y = height with is_wall
uniform float is_wall = 0.0;
uniform vec3 col_a : source_color = vec3(1.0); uniform vec3 col_b : source_color = vec3(0.8, 0.9, 1.0); uniform vec3 col_edge : source_color = vec3(1.0);
uniform float gain = 1.0; uniform float dark = 0.0; uniform float sheen = 0.0; uniform float crack = 0.0; uniform float twist = 0.0; uniform float aurora = 0.0; uniform float glitch = 0.0; uniform float void_k = 0.0; uniform float metal = 0.0; uniform float broken = 0.0;
uniform float stars = 0.0; // 合成星級, 0..3
uniform float fade = 1.0; uniform float spin = 0.12; uniform float burst = 0.0; uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
float h1(float n) { return fract(sin(n * 91.17) * 43758.5453); }
vec3 hue(float h) { return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }
float line(float d, float w, float aa) { return 1.0 - smoothstep(w, w + aa, abs(d)); }
float drop_sd(vec2 q, float L, float W) { // teardrop, tip at +x
	float t = clamp(q.x / L, 0.0, 1.0); float w = W * sqrt(max(t * 2.4, 0.0)) * pow(1.0 - t, 0.85) * 1.35; return max(abs(q.y) - w, max(-q.x, q.x - L));
}
float star_sd(vec2 p, float r, float rf) { // five-pointed star, tip at -y
	const vec2 k1 = vec2(0.809016994375, -0.587785252292); const vec2 k2 = vec2(-0.809016994375, -0.587785252292); p.x = abs(p.x); p -= 2.0 * max(dot(k1, p), 0.0) * k1; p -= 2.0 * max(dot(k2, p), 0.0) * k2; p.x = abs(p.x); p.y -= r;
	vec2 ba = rf * vec2(-k1.y, k1.x) - vec2(0.0, 1.0); float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r); return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}
void fragment() {
	float t = TIME; float ang, r;
	if (is_wall > 0.5) { ang = UV.x; r = 1.0; } else { r = length(UV); ang = atan(UV.y, UV.x) / 6.2831853 + 0.5; }
	float a0 = ang; ang = fract(ang + t * spin * 0.12);
	// per-grade distortion
	float rr = r + crack * 0.018 * sin(ang * 6.2831 * 18.0 + t * 5.0) * sin(t * 2.3 + ang * 12.566);
	float seg = floor(ang * 28.0); float tick = floor(t * 7.0); float gk = step(0.62, h1(seg + tick * 3.7)) * glitch; rr += gk * (h1(seg * 2.3 + tick) - 0.5) * 0.10;
	vec3 A = col_a, B = col_b;
	if (glitch > 0.0) { float hs = h1(seg + floor(t * 2.0) * 0.37); A = mix(hue(hs + t * 0.07), vec3(1.0), 0.15); B = hue(hs + 0.45 + t * 0.05); }
	vec2 nuv = vec2(ang * 5.0, r * 0.7 - t * 0.10); float nz = texture(noise_t, nuv).g; float nz2 = texture(noise_t, vec2(ang * 9.0 + t * 0.05, r * 1.4 - t * 0.21)).b;
	if (broken > 0.0) { float bs = floor(ang * 17.0); rr += broken * (h1(bs * 1.9) - 0.5) * 0.075 * (0.8 + 0.2 * sin(t * 1.7 + bs)); } // shards drift apart
	float mixv = 0.5 + 0.5 * sin(ang * 6.2831 * 3.0 + t * 0.6);
	if (twist > 0.0) mixv = smoothstep(0.25, 0.75, 0.5 + 0.5 * sin(ang * 6.2831 * 10.0 + (r - 1.0) * 34.0 - t * 2.4));
	if (aurora > 0.0) mixv = smoothstep(0.3, 0.75, texture(noise_t, vec2(ang * 2.0 - t * 0.05, t * 0.03 + r * 0.25)).r + 0.18 * sin(ang * 25.13 + t));
	vec3 C = mix(A, B, clamp(mixv, 0.0, 1.0) * 0.85); vec3 col = vec3(0.0); float occ = 0.0;
	if (is_wall > 0.5) {
		float v = UV.y; float fl = smoothstep(v * 1.0, v * 1.0 + 0.7, nz * 1.25) * pow(1.0 - v, 1.9);
		float ray = pow(texture(noise_t, vec2(ang * 7.0 - t * 0.03, 0.3)).b, 2.0) * 2.0; col = C * fl * (0.35 + 0.85 * ray) * 0.75 * (1.0 + 1.2 * broken) + col_edge * exp(-v * 26.0) * 0.8; col = mix(col, col_edge * (exp(-v * 16.0) * 0.9 + pow(ray, 2.0) * fl * 0.9), metal); occ = dark * exp(-v * 5.0) * 0.8;
	} else {
		float aa = max(fwidth(r) * 1.1, 0.0015);
		float inner = 0.90, outer = 1.12; float band = smoothstep(inner - aa, inner + aa, rr) * (1.0 - smoothstep(outer - aa, outer + aa, rr));
		// scale teeth drawn on the design sheet: overlapping zig-zag rows
		float u = (rr - inner) / (outer - inner); float k = ang * 44.0; float z1 = abs(fract(k) - 0.5) * 2.0; float z2 = abs(fract(k + 0.5) - 0.5) * 2.0; float w = aa * 6.0;
		float teeth = max(line(u - z1 * 0.92, 0.045, w), line(u - z2 * 0.55 - 0.05, 0.03, w) * 0.65); float fillv = smoothstep(z1 * 0.92 + 0.02, z1 * 0.92 - 0.25, u);
		float l1 = line(rr - inner, 0.0085, aa), l2 = line(rr - outer, 0.006, aa), l3 = line(rr - 0.855, 0.003, aa);
		// four leaf-shaped fins at N/E/S/W, each with an inner drop
		float q4 = fract(a0 * 4.0 + 0.5 + t * spin * 0.0) - 0.5; float th = q4 * 1.5707963; vec2 lp = vec2(cos(th), sin(th)) * rr - vec2(outer + 0.015, 0.0);
		float d1 = drop_sd(lp, 0.34, 0.085), d2 = drop_sd(lp - vec2(0.055, 0.0), 0.19, 0.040); float pa = 1.0 - smoothstep(-aa, aa, d1);
		float pl = line(d1, 0.006, aa) + pa * line(d2, 0.004, aa) + pa * (1.0 - smoothstep(0.0, 0.05, d2)) * 0.25;
		// flames licking outwards, soft halo
		float o = rr - outer; float fl = smoothstep(o * 2.2, o * 2.2 + 0.75, nz * 0.95 + nz2 * 0.25) * step(0.0, o) * exp(-o * 6.5) * 1.35;
		float ii = inner - rr; float fi = step(0.0, ii) * exp(-ii * 13.0) * (0.45 + 0.6 * nz);
		float halo = exp(-abs(rr - 1.0) * 6.5) * 0.22;
		float body = band * (0.16 + 0.42 * fillv * (0.55 + 0.75 * nz2));
		vec3 EC = mix(col_edge, vec3(1.0), 0.25 * (1.0 - void_k)); float lines = l1 * 1.15 + l2 * 0.85 + l3 * 0.45 + band * teeth * 0.85 + pl * 0.9;
		col = C * (body + fl * 0.75 + fi * 0.65 + halo + pa * 0.18) * (1.0 - void_k * 0.92) + mix(C, EC, 0.6) * lines * mix(1.0, 0.75, void_k);
		if (metal > 0.0) { // 金: facets that catch the light one after another, double rim, four-point glints
			float fc = ang * 36.0; float fi2 = floor(fc); float row = step(0.5, u); float tilt = h1(fi2 * 1.31 + row * 7.0); float refl = 0.5 + 0.5 * sin(tilt * 6.2831 + (a0 * 2.0 - t * 0.10) * 6.2831 + row * 2.1); vec3 g = mix(vec3(0.16, 0.065, 0.010), vec3(1.0, 0.60, 0.13), smoothstep(0.10, 0.70, refl)); g = mix(g, vec3(1.0, 0.95, 0.72) * 1.35, smoothstep(0.86, 0.99, refl));
			float seam = max(line(fract(fc) - 0.5, 0.0, 0.0) , max(1.0 - smoothstep(0.0, 0.10, min(fract(fc), 1.0 - fract(fc))), line(u - 0.5, 0.02, w))); g *= 1.0 - 0.55 * seam; float rims = line(rr - 1.150, 0.0065, aa) + line(rr - 0.872, 0.0065, aa); col = mix(col * 0.35, g, band * metal) + vec3(1.0, 0.80, 0.36) * rims * metal; col += mix(vec3(0.35, 0.16, 0.03), vec3(1.0, 0.72, 0.24), 0.5 + 0.5 * sin(lp.x * 60.0 + t)) * pa * 0.55 * metal;
			for (int i = 0; i < 5; i++) { float ga = (float(i) + h1(float(i))) / 5.0 * 6.2831853 + floor(t * 0.4 + float(i) * 0.2) * 2.4; vec2 q2 = UV - vec2(cos(ga), sin(ga)) * 1.03; float life = pow(sin(fract(t * 0.4 + float(i) * 0.2) * 3.14159), 6.0); float sp = 0.0009 / (abs(q2.x) * abs(q2.y) + 0.0009) * exp(-dot(q2, q2) * 260.0); col += vec3(1.0, 0.95, 0.75) * sp * life * 1.8 * metal; } }
		if (sheen > 0.0) { float s = pow(max(cos((a0 - t * 0.17) * 6.2831853), 0.0), 26.0) + pow(max(cos((a0 - t * 0.17 + 0.5) * 6.2831853), 0.0), 40.0) * 0.6; col += EC * s * (band * 1.1 + lines * 0.8 + pa * 0.5) * sheen; }
		if (crack > 0.0) { float cr = texture(noise_t, vec2(ang * 13.0, rr * 2.3)).b; float ck = 1.0 - smoothstep(0.0, 0.03, abs(cr - 0.5)); float pulse = 0.55 + 0.45 * sin(t * 3.0 + ang * 18.85); col += mix(B, vec3(1.0), 0.45) * ck * (band + pa) * crack * 1.7 * pulse; float so = fract(t * 0.45); col += B * line(rr - (0.88 + so * 0.62) - 0.012 * sin(ang * 125.66 + t * 9.0), 0.004, aa) * (1.0 - so) * crack * 0.9; }
		if (broken > 0.0) { // 蝕紫: gaps between the shards glow, the shell itself is almost black
			float bf = fract(ang * 17.0); float gap = 1.0 - smoothstep(0.02, 0.055, min(bf, 1.0 - bf)); col = mix(col, vec3(0.020, 0.004, 0.030) * (1.0 + 2.0 * teeth), band * broken * 0.62); col += col_b * (gap * band * 1.7 + line(rr - 1.26 - 0.022 * sin(ang * 6.2831 * 24.0 + t * 7.0) * sin(ang * 6.2831 * 3.0 + t), 0.0045, aa) * 0.95 + line(rr - 0.80 + 0.016 * sin(ang * 6.2831 * 24.0 - t * 6.0), 0.0035, aa) * 0.8) * broken; float cr2 = texture(noise_t, vec2(ang * 17.0, rr * 3.1 + 0.4)).b; col += mix(col_b, vec3(1.0), 0.35) * (1.0 - smoothstep(0.0, 0.035, abs(cr2 - 0.5))) * band * broken * 1.3; }
		if (void_k > 0.0) { float g = line(rr - inner, 0.006, aa) + line(rr - outer, 0.006, aa) + line(d1, 0.005, aa); col += col_edge * g * 1.4; col += col_edge * pow(nz2, 7.0) * 9.0 * band; }
		occ = dark * clamp(band + pa + fl * 0.8 + fi * 0.55 + halo * 1.6, 0.0, 1.0);
		if (stars > 0.5) { // spread around the band as on the design sheet: upper left, right, lower left
			for (int i = 0; i < 3; i++) { if (float(i) >= stars) break; float sa = i == 0 ? 3.75 : (i == 1 ? 1.45 : 5.70); { vec2 dir = vec2(sin(sa), cos(sa)); vec2 q = UV - dir * 1.01; vec2 lq = vec2(dot(q, vec2(dir.y, -dir.x)), -dot(q, dir)); float sd = star_sd(lq, 0.155, 0.46); float ed = 1.0 - smoothstep(0.018, 0.018 + aa * 1.5, sd); float fl2 = 1.0 - smoothstep(-aa, aa, sd); float gl = exp(-max(sd, 0.0) * 22.0) * 0.35;
				vec3 gold = mix(vec3(1.0, 0.62, 0.10), vec3(1.0, 0.95, 0.62), smoothstep(0.0, -0.07, sd)) * (1.15 + 0.25 * sin(t * 2.6 + float(i) * 1.7)); col = mix(col, vec3(0.05, 0.025, 0.0), ed); col = mix(col, gold, fl2) + vec3(1.0, 0.72, 0.2) * gl * (1.0 - ed); occ = max(occ, ed); } }
		}
		if (burst > 0.0) col += C * exp(-pow((rr - 0.95 - burst * 0.6) * 22.0, 2.0)) * (1.0 - burst) * 2.2;
	}
	ALBEDO = col * gain * fade; ALPHA = clamp(occ * fade, 0.0, 1.0);
}
