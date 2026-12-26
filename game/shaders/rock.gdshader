shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D tex_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D tex_n : filter_linear_mipmap, repeat_enable;
uniform float scale = 0.33; uniform vec3 tint = vec3(1.0); uniform float moss = 0.55; uniform float grey = 0.0; // carved stone: keeps the relief, drops the brown
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 b = pow(abs(normalize(wn)), vec3(5.0)); b /= b.x + b.y + b.z; vec3 q = wp * scale;
	vec4 a = texture(tex_a, q.zy) * b.x + texture(tex_a, q.xz) * b.y + texture(tex_a, q.xy) * b.z; vec3 n = texture(tex_n, q.zy).rgb * b.x + texture(tex_n, q.xz).rgb * b.y + texture(tex_n, q.xy).rgb * b.z;
	vec2 m = n.xy * 2.0 - 1.0; vec3 N = normalize(wn + (vec3(0.0, m.y, m.x) * b.x + vec3(m.x, 0.0, -m.y) * b.y + vec3(m.x, m.y, 0.0) * b.z) * 0.9);
	a.rgb = mix(a.rgb, vec3(0.20, 0.205, 0.21) + vec3(0.62, 0.61, 0.58) * dot(a.rgb, vec3(0.34)), grey); float ao = COLOR.a * mix(1.0, n.b, 0.8); float wet = 1.0 - smoothstep(0.15, 0.7, wp.y); vec3 al = a.rgb * COLOR.rgb * tint;
	al = mix(al, vec3(0.13, 0.20, 0.07), smoothstep(0.55, 0.95, wn.y) * smoothstep(0.8, 1.6, wp.y) * moss); al = mix(al, al * vec3(0.42, 0.46, 0.38), wet);
	ALBEDO = al * mix(0.6, 1.0, ao); AO = ao; AO_LIGHT_AFFECT = 0.35; ROUGHNESS = mix(0.88, 0.32, wet); SPECULAR = 0.4; NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
