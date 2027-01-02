shader_type sky;
global uniform vec3 sky_sun; global uniform vec3 sky_moon; global uniform float sea_night; global uniform float sea_dusk; global uniform float sea_time; uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 zenith : source_color = vec3(0.10, 0.33, 0.70); uniform vec3 mid : source_color = vec3(0.30, 0.62, 0.88); uniform vec3 horizon : source_color = vec3(0.78, 0.90, 0.95); uniform vec3 below : source_color = vec3(0.10, 0.35, 0.44);
uniform vec3 bounce : source_color = vec3(0.80, 0.74, 0.60); uniform float cloud_rot = 0.0; global uniform float sea_gloom; global uniform float sea_tide; global uniform float sea_dead; global uniform float sea_toll; uniform float bake = 0.0; // touching "bake" refreshes the sky light; the visible sky follows sea_gloom by itself
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
vec3 stars(vec3 d) { // one star per cell of a grid laid over the sky, denser along a faint band
	vec3 q = d * 86.0; vec3 id = floor(q); float r = h3(id); float band = exp(-pow(dot(d, normalize(vec3(0.55, 0.42, -0.72))) * 3.2, 2.0)); float keep = step(0.965 - 0.045 * band, r);
	vec3 c = id + 0.35 + 0.30 * vec3(h3(id + 7.1), h3(id + 3.7), h3(id + 9.3)); float m = h3(id + 1.9); float s = exp(-dot(q - c, q - c) * mix(80.0, 26.0, m * m)) * keep; float tw = 0.75 + 0.25 * sin(sea_time * (1.0 + m * 2.5) + m * 40.0);
	return mix(vec3(0.75, 0.85, 1.0), vec3(1.0, 0.88, 0.72), h3(id + 5.3)) * s * (0.30 + 1.9 * m * m * m) * tw + vec3(0.016, 0.022, 0.042) * band;
}
void sky() {
	vec3 sun_dir = normalize(sky_sun);
	vec3 d = EYEDIR; float down = max(-d.y, 0.0); if (AT_CUBEMAP_PASS) d.y = abs(d.y); float y = d.y; /* mirrored for reflections and bounce light */ float s = max(dot(d, sun_dir), 0.0);
	vec3 c = mix(horizon, mid, smoothstep(0.0, 0.26, y)); c = mix(c, zenith, smoothstep(0.12, 0.85, y));
	float side = 0.5 + 0.5 * dot(normalize(vec3(d.x, 0.001, d.z)), normalize(vec3(sun_dir.x, 0.0, sun_dir.z))); // towards the sun, 0..1
	vec3 dk = mix(mix(vec3(0.40, 0.22, 0.30), vec3(0.92, 0.31, 0.07), side * side), mix(vec3(0.13, 0.115, 0.28), vec3(0.46, 0.19, 0.24), side), smoothstep(0.0, 0.34, y)); dk = mix(dk, vec3(0.040, 0.065, 0.20), smoothstep(0.22, 0.85, y)); c = mix(c, dk, sea_dusk * 0.92);
	vec3 ng = mix(vec3(0.026, 0.054, 0.100), vec3(0.0045, 0.0105, 0.030), smoothstep(0.0, 0.55, y)); c = mix(c, ng, sea_night);
	c += mix(vec3(1.0, 0.86, 0.62), vec3(1.0, 0.50, 0.20), sea_dusk) * (pow(s, 9.0) * 0.16 + pow(s, 90.0) * 0.35) * (1.0 - sea_night); c = mix(c, below * mix(1.0, 0.07, sea_night) * mix(vec3(1.0), vec3(1.1, 0.72, 0.62), sea_dusk), smoothstep(0.0, -0.10, y));
	float mo = max(dot(d, normalize(sky_moon)), 0.0); if (y > 0.0 && sea_night > 0.02 && !AT_CUBEMAP_PASS) c += stars(d) * sea_night * smoothstep(0.02, 0.22, y); c += vec3(0.42, 0.56, 0.85) * (pow(mo, 14.0) * 0.045 + pow(mo, 260.0) * 0.20) * sea_night;
	if (y > 0.0) { vec2 uv = vec2(atan(d.z, d.x) / 6.2831853 + 0.5 + cloud_rot, 1.0 - asin(clamp(y, 0.0, 1.0)) / 1.5707963); vec4 k = textureLod(clouds, uv, AT_CUBEMAP_PASS ? 3.0 : 0.0); float a = k.a * smoothstep(0.0, 0.05, y); vec3 kc = mix(horizon * 0.96, k.rgb * 1.18, smoothstep(0.0, 0.16, y)); float lum = dot(k.rgb, vec3(0.333)); kc = mix(kc, mix(vec3(0.34, 0.24, 0.36), vec3(1.25, 0.60, 0.34), clamp(lum * lum * (0.35 + side), 0.0, 1.0)), sea_dusk * 0.85); kc = mix(kc, mix(vec3(0.016, 0.028, 0.056), vec3(0.075, 0.105, 0.175), clamp(lum * lum * (0.55 + 1.6 * pow(mo, 6.0)), 0.0, 1.0)), sea_night); c = mix(c, kc, a * mix(1.0, 0.86, sea_night)); s *= 1.0 - a; mo *= 1.0 - a * 0.75; }
	if (!AT_CUBEMAP_PASS) c += mix(vec3(1.0, 0.93, 0.80), vec3(1.0, 0.55, 0.22), sea_dusk) * smoothstep(0.99955, 0.99985, s) * 6.0 * (1.0 - sea_night);
	if (!AT_CUBEMAP_PASS && sea_night > 0.02 && y > 0.0) { vec3 mu = normalize(cross(vec3(0.0, 1.0, 0.0), sky_moon)); vec2 mp = vec2(dot(d, mu), dot(d, cross(normalize(sky_moon), mu))) / 0.034; float disc = smoothstep(0.99942, 0.99950, mo); float mare = smoothstep(0.45, 0.72, 0.5 + 0.5 * sin(mp.x * 3.1 + 1.0) * cos(mp.y * 2.7 - 0.6) + 0.16 * sin(mp.x * 8.0 + mp.y * 6.0)); c = mix(c, vec3(1.45, 1.42, 1.28) * mix(1.0, 0.62, mare), disc * sea_night); }
	if (AT_CUBEMAP_PASS) c = mix(c, bounce * mix(1.0, 0.045, sea_night) * mix(vec3(1.0), vec3(0.80, 0.52, 0.42), sea_dusk), smoothstep(0.05, 0.7, down));
	float gl = dot(c, vec3(0.30, 0.45, 0.25)); c = mix(c, vec3(gl) * vec3(0.52, 0.62, 0.68) * mix(1.0, 0.72, y), (sea_gloom + bake * 0.000001) * 0.92);
	if (!AT_CUBEMAP_PASS) c = mix(c, c * vec3(0.40, 0.35, 0.39) + vec3(0.012, 0.0, 0.002) * (1.0 - sea_night), sea_tide * mix(1.0, 0.72, smoothstep(0.0, 0.5, y))); // 溺流黑潮: a lid of dark cloud down to the horizon
	if (!AT_CUBEMAP_PASS) c = mix(c, mix(vec3(0.296, 0.319, 0.330), vec3(0.0098, 0.0121, 0.0157), sea_night) * mix(vec3(1.0), vec3(1.06, 0.90, 0.84), sea_dusk) * (1.0 + 0.22 * smoothstep(0.0, 0.7, y)), sea_dead * mix(1.0, 0.90, smoothstep(0.1, 0.9, y))); // 死音盲區: white fog all the way up
	if (!AT_CUBEMAP_PASS) c = mix(c, mix(mix(vec3(0.150, 0.205, 0.165), vec3(0.060, 0.088, 0.078), smoothstep(0.0, 0.55, y)), mix(vec3(0.0150, 0.0300, 0.0235), vec3(0.0060, 0.0110, 0.0100), smoothstep(0.0, 0.5, y)), sea_night) * mix(vec3(1.0), vec3(1.25, 0.86, 0.66), sea_dusk), sea_toll); // 沉鐘海溝: a low green sky like the inside of an old bell
	COLOR = c;
}
