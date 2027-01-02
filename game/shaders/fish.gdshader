shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// COLOR.r body(1)/fin(0), COLOR.g seen side(1)/underside(0)
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D tex_n : filter_linear_mipmap, repeat_disable;
uniform float wag = 0.06; uniform float wag_speed = 6.0; uniform float phase = 0.0; uniform float under_pale = 0.0; uniform float flat_body = 0.0;
uniform float shine = 1.0; uniform vec3 irid : source_color = vec3(0.45, 0.85, 1.0); uniform vec3 rim : source_color = vec3(0.6, 0.9, 1.0); uniform float rim_k = 0.25; uniform float cooked = 0.0; uniform float silhouette = 0.0;
uniform float glow_k = 0.0; uniform float pulse = 0.0; uniform float camo = 0.0; uniform float see = 0.0; // second layer: lamp mask in tex_n.b, rock disguise, glassy body
uniform float flap = 0.0; // rays beat their wings
uniform float dim = 1.0; uniform float dull = 0.0; uniform float mut = 0.0; uniform vec3 mut_col : source_color = vec3(0.36, 1.0, 0.78); // night mutation: glowing veins and lumps
varying vec3 vx; varying vec3 vy;
void vertex() {
	vx = MODELVIEW_NORMAL_MATRIX * vec3(1.0, 0.0, 0.0); vy = MODELVIEW_NORMAL_MATRIX * vec3(0.0, 1.0, 0.0);
	if (mut > 0.0) { float b = sin(VERTEX.x * 27.0 + phase) * sin(VERTEX.y * 31.0 + 1.3) * sin(VERTEX.x * 11.0 - VERTEX.y * 17.0 + phase); VERTEX += NORMAL * max(b, 0.0) * 0.030 * mut * COLOR.r; }
	float x = VERTEX.x + 0.5; float a = wag * (0.12 + 0.88 * x * x); float s = sin(x * 5.2 - TIME * wag_speed + phase);
	VERTEX.z += flap * pow(abs(VERTEX.y) * 2.2, 1.7) * sin(TIME * 2.1 - x * 2.4 + phase); VERTEX.z += a * s; float dz = a * 5.2 * cos(x * 5.2 - TIME * wag_speed + phase); NORMAL = normalize(NORMAL + vec3(-dz * NORMAL.z, 0.0, 0.0));
}
void fragment() {
	vec4 t = texture(tex, UV); vec3 al = t.rgb; float body = COLOR.r;
	vec2 m = texture(tex_n, UV).xy * 2.0 - 1.0; 
	vec3 n = normalize(NORMAL + (normalize(vx) * m.x + normalize(vy) * m.y) * 0.85); float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	al = mix(al, mix(vec3(0.90, 0.87, 0.80), al, 0.18), under_pale * (1.0 - smoothstep(0.2, 0.8, COLOR.g)));
	float sil = pow(1.0 - nv, 2.5); al += irid * sil * 0.22 * body * shine; al = mix(al, al * vec3(1.0, 0.62, 0.36), cooked);
	al = mix(al, vec3(0.30, 0.27, 0.24) * (0.45 + dot(t.rgb, vec3(0.6))), camo); al = mix(al, vec3(0.004, 0.02, 0.035), silhouette);
	al *= dim; ALBEDO = al; ROUGHNESS = mix(0.45, 0.24, body * shine); METALLIC = 0.22 * body * shine * (1.0 - silhouette); SPECULAR = 0.6 * (1.0 - silhouette * 0.8) * (1.0 - dull); NORMAL = n; EMISSION = rim * pow(1.0 - nv, 3.0) * rim_k + al * 0.05;
	float g = texture(tex_n, UV).b * glow_k * (1.0 - silhouette) * (1.0 - camo) * (1.0 - cooked); g *= 1.0 - pulse * (0.5 + 0.5 * sin(TIME * 2.3 + phase)); EMISSION += (t.rgb * 1.2 + t.rgb * t.rgb) * g + irid * see * body * (0.05 + 0.30 * pow(1.0 - nv, 1.5)) * (1.0 - silhouette) * (1.0 - cooked);
	if (mut > 0.0) {
		vec2 q = UV * vec2(8.0, 4.5); q += 0.40 * vec2(sin(q.y * 2.7 + phase), sin(q.x * 2.1)); float v = abs(sin(q.x * 1.9 + sin(q.y * 2.3) * 1.6) + sin(q.y * 2.6 + sin(q.x * 1.3 + phase) * 1.9)); float ve = (1.0 - smoothstep(0.02, 0.26, v)) * (0.35 + 0.65 * body);
		float k = mut * (1.0 - silhouette) * (1.0 - cooked) * (1.0 - camo); ALBEDO = mix(al, al * (0.35 + 0.95 * mut_col), 0.55 * k); EMISSION += mut_col * k * (ve * (0.75 + 0.35 * sin(TIME * 1.7 + phase + UV.x * 7.0)) + 0.16 * pow(1.0 - nv, 2.0));
	}
	BACKLIGHT = al * (1.0 - body) * 0.7; ALPHA = t.a; ALPHA_SCISSOR_THRESHOLD = 0.42;
}
