shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// The surface seen from below: a bright window straight up, a dark mirror around it
global uniform float sea_time; global uniform float sea_night; global uniform float sea_dusk; global uniform vec3 sky_sun; global uniform vec3 sky_moon;
uniform sampler2D nrm_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec3 water : source_color = vec3(0.02, 0.35, 0.45); 
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wp.y += 0.22 * sin(wp.x * 0.33 + sea_time * 1.1) + 0.15 * sin(wp.z * 0.47 - sea_time * 0.9); VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz; vec2 a = texture(nrm_tex, p * 0.075 + vec2(0.02, 0.013) * sea_time).xy * 2.0 - 1.0; vec2 b = texture(nrm_tex, vec2(p.y, -p.x) * 0.031 - vec2(0.008, 0.011) * sea_time).xy * 2.0 - 1.0; vec2 r = a * 0.6 + b * 0.8;
	vec3 V = normalize(wp - CAMERA_POSITION_WORLD); float c = V.y + dot(r, V.xz) * 0.40 + r.x * 0.07; float win = smoothstep(0.55, 0.86, c);
	vec3 dir = normalize(V + vec3(r.x, 0.0, r.y) * 0.45); vec3 sun_dir = normalize(sea_night > 0.5 ? sky_moon : sky_sun); float s = pow(max(dot(dir, normalize(sun_dir + vec3(0.0, 0.9, 0.0))), 0.0), 60.0);
	vec3 sky = mix(vec3(0.30, 0.72, 0.80), vec3(0.72, 0.96, 1.0), smoothstep(0.6, 1.0, c)); sky = mix(sky, vec3(0.86, 0.60, 0.50), sea_dusk * 0.6); sky = mix(sky, vec3(0.035, 0.085, 0.130), sea_night); vec3 mir = water * (0.75 + 0.8 * max(r.y, 0.0)); ALBEDO = mix(mir, sky, win) + vec3(1.0, 0.95, 0.8) * s * mix(1.6, 0.35, sea_night);
}
