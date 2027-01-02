shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled, ambient_light_disabled, skip_vertex_transform;
#include "waves.gdshaderinc"
uniform sampler2D height_tex : filter_linear, repeat_disable; // island height, metres
uniform sampler2D nrm_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D foam_tex : filter_linear_mipmap, repeat_enable;
uniform float tsize = 240.0;
global uniform vec3 sky_sun; global uniform vec3 sky_moon; global uniform float sea_night; global uniform float sea_dusk;
uniform vec3 c_shallow : source_color = vec3(0.10, 0.80, 0.76);
uniform vec3 c_mid : source_color = vec3(0.02, 0.40, 0.52);
uniform vec3 c_deep : source_color = vec3(0.010, 0.115, 0.23);
uniform vec4 hulls[2]; // x, z, yaw, half length (0 = none)
uniform float hull_beam = 0.7;
uniform float hull_speed = 0.0;
uniform float gloom = 0.0;
uniform float dead = 0.0; // 死音盲區: a flat dark mirror under white fog
uniform float toll = 0.0; // 沉鐘海溝: verdigris black with rust in it
uniform float tide = 0.0; // 溺流黑潮: ink with dull red streaks
varying vec3 wpos; varying float vdepth; varying float crest; varying vec3 wnrm;
float ground(vec2 p) {
	vec2 uv = p / tsize + 0.5; float h = textureLod(height_tex, clamp(uv, 0.002, 0.998), 0.0).r;
	float r = length(p); return mix(h, -30.0 - r * 0.1, smoothstep(96.0, 117.0, max(abs(p.x), abs(p.y))));
}
vec3 sky_at(float y) { // same ramp as sky.gdshader, widened because every pixel averages many ripples
	vec3 c = mix(vec3(0.50, 0.72, 0.84), vec3(0.085, 0.36, 0.74), smoothstep(-0.04, 0.42, y)); c = mix(c, vec3(0.016, 0.115, 0.46), smoothstep(0.25, 0.95, y)); c = mix(c, mix(vec3(0.52, 0.25, 0.20), vec3(0.07, 0.075, 0.20), smoothstep(0.0, 0.6, y)), sea_dusk * mix(0.80, 0.35, gloom)); c = mix(c, mix(vec3(0.055, 0.105, 0.175), vec3(0.020, 0.045, 0.105), smoothstep(0.0, 0.6, y)), sea_night); return mix(c, vec3(dot(c, vec3(0.30, 0.45, 0.25))) * vec3(0.55, 0.66, 0.72), gloom * mix(0.9, 0.35, sea_night));
}
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float d = -ground(w.xz); vdepth = d;
	float a = smoothstep(-0.4, 7.0, d) * mix(1.0, 0.28, smoothstep(2260.0, 2500.0, length(w.xz)) * (1.0 - 0.6 * smoothstep(3650.0, 3900.0, length(w.xz)))); float dist = length(w.xz - CAMERA_POSITION_WORLD.xz);
	vec3 n; vec3 o = swell(w.xz, a * mix(1.0, 0.55, smoothstep(150.0, 700.0, dist)), n);
	o.y += (1.0 - a) * 0.055 * sin(sea_time * 0.9 + d * 1.6); // gentle wash on the beach
	w += o; crest = o.y; wnrm = n; wpos = w; VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
void fragment() {
	vec2 p = wpos.xz; float t = sea_time; float dist = length(wpos - CAMERA_POSITION_WORLD);
	float d = max(wpos.y - ground(p), 0.0); vec3 sun_dir = normalize(sea_night > 0.5 ? sky_moon : sky_sun); float day = mix(1.0, 0.15, sea_night);
	// three drifting normal layers, fading the fine ones with distance to keep glitter stable
	vec2 n1 = texture(nrm_tex, p * 0.19 + vec2(0.030, 0.019) * t).xy * 2.0 - 1.0;
	vec2 n2 = texture(nrm_tex, vec2(p.y, -p.x) * 0.043 + vec2(-0.011, 0.012) * t).xy * 2.0 - 1.0;
	vec2 n3 = texture(nrm_tex, p * 0.0131 + vec2(0.004, -0.003) * t).xy * 2.0 - 1.0;
	float near = exp(-dist * 0.018);
	vec2 n0 = texture(nrm_tex, vec2(-p.y, p.x) * 0.57 + vec2(0.07, -0.05) * t).xy * 2.0 - 1.0; // capillary ripples close to the eye
	vec2 dn = n1 * (0.08 + 0.72 * near) + n2 * 0.48 + n3 * 0.46 + n0 * 0.80 * near * near; dn *= mix(0.35, 1.0, smoothstep(0.0, 2.5, d)) * mix(1.0, 0.45, smoothstep(60.0, 500.0, dist));
	vec3 n = normalize(wnrm + vec3(dn.x, 0.0, -dn.y) * 0.44);
	vec3 V = normalize(CAMERA_POSITION_WORLD - wpos);
	// facets turned away from the eye would mirror below the horizon: lift them smoothly so each keeps its own piece of sky
	vec3 R = reflect(-V, n); float ci = dot(n, V); R.y = 0.5 * (R.y + sqrt(R.y * R.y + 0.06)); n = normalize(V + normalize(R));
	float nv = clamp(dot(n, V), 0.02, 1.0); float fr = 0.02 + 0.36 * pow(1.0 - clamp(ci, 0.0, 1.0), 2.6) * smoothstep(-0.55, 0.30, ci); // rough-sea Fresnel; backs of ripples fade out behind their own crest
	// body colour: Beer-Lambert style ramp from lagoon to open sea
	float pathl = d * mix(1.0, 1.7, 1.0 - nv);
	vec3 body = mix(c_shallow, c_mid, 1.0 - exp(-pathl * 0.17)); body = mix(body, c_deep, 1.0 - exp(-max(pathl - 2.5, 0.0) * 0.075));
	// light through crests
	float back = pow(clamp(dot(-V, normalize(sun_dir + vec3(0.0, -0.25, 0.0))), 0.0, 1.0), 3.0);
	vec3 sss = vec3(0.05, 0.46, 0.40) * (max(crest + 0.16, 0.0) * (0.55 + 1.6 * back)) * smoothstep(1.0, 8.0, d);
	// foam: shoreline sets rolling in, crest flecks, hull ring
	vec3 f1 = texture(foam_tex, p * 0.21 + dn * 0.05 + vec2(0.01, 0.02) * t).rgb; vec3 f2 = texture(foam_tex, p * 0.083 - vec2(0.012, 0.004) * t).rgb;
	float lace = f1.r * 0.75 + f2.r * 0.55; float wob = (f2.g - 0.5) * 0.9;
	float edge = 1.0 - smoothstep(0.0, 0.22, d);
	float ph = d * 1.55 + wob * 1.3 - 0.0; float band = 0.5 + 0.5 * sin(ph * 6.2831 * 0.55 + t * 0.85); band = pow(band, 5.0) * (1.0 - smoothstep(0.25, 2.3, d));
	float foam = max(edge * 0.95, clamp(band * (0.35 + lace * 1.5), 0.0, 1.0));
	float inside = 0.0;
	foam = max(foam, smoothstep(0.30, 0.52, crest + wob * 0.12) * lace * 0.75 * near);
	for (int i = 0; i < 2; i++) if (hulls[i].w > 0.0) {
		vec2 q = p - hulls[i].xy; float c = cos(hulls[i].z), s = sin(hulls[i].z); q = vec2(c * q.x - s * q.y, s * q.x + c * q.y);
		float L = hulls[i].w; float ht = clamp(0.5 - q.y / (2.0 * L), 0.0, 1.0); float hw = hull_beam * (ht > 0.35 ? 1.0 - pow((ht - 0.35) / 0.65, 2.2) : 0.72 + 0.28 * pow(ht / 0.35, 0.8)); // same outline as m_boats.py hull_fn
		float hd = max(abs(q.x) - hw * 0.94, abs(q.y) - L); inside = max(inside, 1.0 - smoothstep(-0.05, -0.02, hd));
		foam = max(foam, smoothstep(0.42 + wob * 0.25, 0.0, hd) * (0.30 + lace) * 0.8);
		if (i == 0 && hull_speed > 0.3) { // V wake
			float b = q.y - L * 0.2; float w = 0.35 + b * 0.30; float arms = exp(-pow((abs(q.x) - w) / (0.22 + b * 0.035), 2.0));
			float core = exp(-pow(q.x / (0.35 + b * 0.06), 2.0)) * 0.8;
			foam = max(foam, step(0.0, b) * (arms + core) * exp(-b * 0.085) * (0.25 + lace * 1.1) * min(hull_speed * 0.22, 1.0));
		}
	}
	foam = clamp(foam, 0.0, 1.0);
	float shade = 0.55 + 0.45 * clamp(dot(n, sun_dir), 0.0, 1.0);
	body = mix(body, body * vec3(0.55, 0.50, 0.52), gloom); sss *= 1.0 - gloom * 0.6; body = mix(body, body * vec3(0.92, 0.50, 0.52), sea_dusk) * day; sss *= mix(vec3(1.0), vec3(1.5, 0.75, 0.55), sea_dusk) * day;
	float sky_k = 1.0;
	if (tide > 0.0) {
		vec2 sp = p * 0.0045 + vec2(0.0035, -0.0022) * t; vec2 wq = texture(nrm_tex, sp * 0.7).xy - 0.5; float st = texture(foam_tex, sp + wq * 0.55).g; st = smoothstep(0.52, 0.86, st) * mix(1.0, 0.55, sea_night);
		body = mix(body, vec3(0.004, 0.006, 0.011) + vec3(0.008, 0.007, 0.014) * sea_night + vec3(0.085, 0.006, 0.010) * st, tide); sss = mix(sss, vec3(0.10, 0.012, 0.016) * max(crest + 0.10, 0.0) * day, tide); sky_k = mix(1.0, mix(0.50, 0.95, sea_night), tide); foam *= 1.0 - 0.35 * tide;
	}
	if (dead > 0.0) { body = mix(body, vec3(0.016, 0.019, 0.021) * mix(1.0, 0.4, sea_night), dead); sss *= 1.0 - dead; foam *= 1.0 - 0.8 * dead; sky_k = mix(sky_k, 0.95, dead); }
	if (toll > 0.0) {
		vec2 sp = p * 0.0052 + vec2(-0.0024, 0.0031) * t; vec2 wq = texture(nrm_tex, sp * 0.6).xy - 0.5; float st = texture(foam_tex, sp + wq * 0.6).g; st = smoothstep(0.50, 0.84, st);
		body = mix(body, mix(vec3(0.008, 0.030, 0.022), vec3(0.004, 0.011, 0.009), sea_night) + vec3(0.125, 0.016, 0.008) * st * mix(1.0, 0.40, sea_night), toll); sss = mix(sss, vec3(0.03, 0.10, 0.065) * max(crest + 0.10, 0.0) * day, toll); foam *= 1.0 - 0.45 * toll; sky_k = mix(sky_k, 0.92, toll);
	}
	vec3 emi = (body * shade + sss) * (1.0 - fr) * 0.94 + mix(sky_at(R.y), mix(vec3(0.27, 0.29, 0.30), vec3(0.011, 0.0135, 0.0170), sea_night), dead) * (1.0 - toll) * fr * sky_k + mix(vec3(0.125, 0.165, 0.135), vec3(0.013, 0.027, 0.021), sea_night) * toll * fr * sky_k;
	ALBEDO = mix(vec3(0.0), vec3(0.92, 0.97, 0.98), foam);
	EMISSION = emi * (1.0 - foam) + mix(vec3(0.42, 0.52, 0.56), vec3(0.50, 0.36, 0.34), sea_dusk) * mix(1.0, 0.09, sea_night) * foam;
	ROUGHNESS = mix(mix(0.11, 0.22, smoothstep(20.0, 420.0, dist)), 0.75, foam); METALLIC = 0.0; SPECULAR = mix(0.55, 0.2, foam);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALPHA = (1.0 - inside) * clamp(max(1.0 - exp(-pathl * 0.80), max(fr * 1.3, foam)), 0.0, 1.0) * smoothstep(0.0, 0.05, d + foam * 0.03);
}
