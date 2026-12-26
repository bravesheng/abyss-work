shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
global uniform float sea_time; global uniform float sea_night;
uniform sampler2D ctl : filter_linear_mipmap, repeat_disable;
uniform sampler2D sand_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D sand_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D grass_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D rock_n : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; uniform sampler2D caustic_t : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; vec4 c = texture(ctl, p / 240.0 + 0.5); vec2 nn = c.rg * 2.0 - 1.0;
	vec3 N = normalize(vec3(nn.x, sqrt(max(1.0 - dot(nn, nn), 0.02)), nn.y));
	vec3 nz = texture(noise_t, p * 0.021).rgb; vec3 nz2 = texture(noise_t, p * 0.13).rgb;
	// weights: rock on slopes, sand by the shore and on trails, grass elsewhere
	float slope = 1.0 - N.y; float rk = smoothstep(0.13, 0.25, slope + (nz2.g - 0.5) * 0.12); rk = max(rk, smoothstep(26.0, 38.0, p.x) * smoothstep(-3.2, -0.6, wp.y) * smoothstep(1.4, 0.2, wp.y) * smoothstep(0.42, 0.56, nz2.r));
	vec4 sa = texture(sand_a, p * 0.17); vec4 ga = texture(grass_a, p * 0.52);
	float gr = smoothstep(1.12, 1.62, wp.y + (nz.g - 0.5) * 1.1 + (nz2.b - 0.5) * 0.5 + (ga.a - 0.5) * 0.35) * (1.0 - smoothstep(0.35, 0.75, c.a + (ga.a - 0.5) * 0.5));
	vec3 sn = texture(sand_n, p * 0.17).rgb; vec3 gn = texture(grass_n, p * 0.52).rgb;
	vec3 sand = sa.rgb * mix(vec3(1.02, 0.90, 0.72), vec3(1.14, 1.04, 0.88), nz.r); sand *= mix(1.0, 0.86, c.a * smoothstep(1.3, 1.8, wp.y));
	vec3 grass = ga.rgb * mix(vec3(0.82, 0.92, 0.62), vec3(1.25, 1.12, 0.78), nz.b) * mix(0.85, 1.12, nz2.g); 
	vec3 al = mix(sand, grass, gr); vec3 dn = mix(sn, gn, gr); float ro = mix(0.95, 0.88, gr);
	if (rk > 0.01) { // steep rock: side projection
		vec3 bw = pow(abs(N), vec3(6.0)); bw /= bw.x + bw.y + bw.z; vec3 q = wp * 0.17; vec4 ra = vec4(0.0); vec3 rn = vec3(0.0);
		if (bw.x > 0.08) { ra += texture(rock_a, q.zy) * bw.x; rn += texture(rock_n, q.zy).rgb * bw.x; }
		if (bw.y > 0.08) { ra += texture(rock_a, q.xz) * bw.y; rn += texture(rock_n, q.xz).rgb * bw.y; }
		if (bw.z > 0.08) { ra += texture(rock_a, q.xy) * bw.z; rn += texture(rock_n, q.xy).rgb * bw.z; }
		float ws = dot(step(vec3(0.08), bw), bw); ra /= ws; rn /= ws;
		float k = smoothstep(0.35, 0.65, rk + (ra.a - 0.5) * 0.5); vec3 rc = ra.rgb * mix(vec3(1.10, 1.08, 1.06), vec3(1.42, 1.28, 1.08), nz.g);
		rc = mix(rc, vec3(0.20, 0.32, 0.12), smoothstep(0.55, 0.75, nz2.b) * smoothstep(1.0, 2.0, wp.y) * 0.45); al = mix(al, rc, k); dn = mix(dn, rn, k); ro = mix(ro, 0.82, k);
	}
	float ao = c.b * mix(1.0, dn.b, 0.8);
	// wet sand + caustics below the waterline
	float wash = 0.20 + 0.10 * sin(sea_time * 0.9 + p.x * 0.35 + nz.r * 6.0); float wet = 1.0 - smoothstep(wash, wash + 0.28, wp.y); al *= mix(1.0, 0.62, wet); ro = mix(ro, 0.28, wet * step(-0.05, wp.y));
	if (wp.y < 0.1) {
		float dp = -wp.y; vec2 w = vec2(sin(p.y * 0.8 + sea_time * 0.7), cos(p.x * 0.7 + sea_time * 0.6)) * 0.12;
		vec3 a = texture(caustic_t, (p + w) * 0.21 + vec2(0.018, 0.011) * sea_time).rgb; vec3 b = texture(caustic_t, (p - w) * 0.16 - vec2(0.013, 0.017) * sea_time).rgb;
		al *= mix(vec3(1.0), vec3(0.52, 0.92, 0.94), min(dp * 0.6, 1.0)); EMISSION = al * min(a, b) * 1.9 * (1.0 - 0.93 * sea_night) * smoothstep(0.0, 0.5, dp) * exp(-dp * 0.22);
	}
	vec3 m = vec3(dn.xy * 2.0 - 1.0, 0.0) * mix(mix(0.7, 0.55, gr), 0.5, rk); vec3 WN = normalize(N + vec3(m.x, 0.0, -m.y));
	ALBEDO = al * mix(0.72, 1.0, ao); AO = ao; AO_LIGHT_AFFECT = 0.25; ROUGHNESS = ro; SPECULAR = 0.35; NORMAL = normalize((VIEW_MATRIX * vec4(WN, 0.0)).xyz);
}
