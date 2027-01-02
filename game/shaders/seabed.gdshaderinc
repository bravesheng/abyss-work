// Depth field shared by the sea bed and the chart. Mirrors scripts/sea.gd depth() and floor_y().
uniform sampler2D height_tex : filter_linear, repeat_disable; // island height in metres, 240 m square
const float LIMIT = 430.0; const float SHELF = 1500.0; const float TIDE = 2300.0; const float DEAD = 3700.0; const float EDGE = 4800.0;
float sea_depth(vec2 p) {
	float r = length(p); float near = -textureLod(height_tex, clamp((p / 240.0 + 0.5) * (480.0 / 481.0) + 0.5 / 481.0, 0.0, 1.0), 0.0).r; float t = clamp((r - 90.0) / (LIMIT - 90.0), 0.0, 1.0);
	float far = mix(20.0, 200.0, pow(t, 1.15)) + sin(p.x * 0.021 + 1.3) * cos(p.y * 0.017) * 9.0 * (1.0 - t) * min(t * 6.0, 1.0);
	if (r > LIMIT) { float u = clamp((r - LIMIT) / (SHELF - LIMIT), 0.0, 1.0); far = 200.0 + 800.0 * pow(u, 0.9) + sin(p.x * 0.011) * cos(p.y * 0.013 + 0.7) * 46.0 * u * (1.0 - u) * 4.0; }
	if (r > SHELF) { float w = clamp((r - SHELF) / (TIDE - SHELF), 0.0, 1.0); far = 1000.0 + 800.0 * w + sin(p.x * 0.009 + 0.4) * cos(p.y * 0.010) * 60.0 * w * (1.0 - w) * 4.0; }
	if (r > TIDE) { float q = clamp((r - TIDE) / (DEAD - TIDE), 0.0, 1.0); far = 1800.0 + 1400.0 * q + sin(p.x * 0.007 + 1.1) * cos(p.y * 0.008 + 0.5) * 70.0 * q * (1.0 - q) * 4.0; }
	if (r > DEAD) { float g = clamp((r - DEAD) / (EDGE - DEAD), 0.0, 1.0); far = 3200.0 + 1000.0 * pow(g, 0.85) + sin(p.x * 0.008 + 0.3) * cos(p.y * 0.009 + 1.2) * 60.0 * g * (1.0 - g) * 4.0; }
	return mix(near, far, smoothstep(84.0, 112.0, max(abs(p.x), abs(p.y))));
}
float floor_y(vec2 p) {
	float d = sea_depth(p); float k = smoothstep(5.0, 30.0, d); return -d + k * (sin(p.x * 0.11 + 1.3 * sin(p.y * 0.053)) * cos(p.y * 0.09 + 0.8 * sin(p.x * 0.041)) * 1.5 + sin(p.x * 0.031 + 2.0) * sin(p.y * 0.027) * 3.5);
}
