shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// 渡劫果 skin: COLOR.rgb paint, COLOR.a baked occlusion; light bleeds through the rim, embers glow where the paint is hot
uniform float rough = 0.30; uniform float ember = 0.0; uniform float inner = 0.22; uniform float tear = 0.0;
float h1(float n) { return fract(sin(n * 91.17) * 43758.5453); }
void vertex() {
	if (tear > 0.0) { // 故障色: horizontal slices jump sideways, small blocks blink out
		float s = floor(VERTEX.y * 15.0); float t = floor(TIME * 9.0); float k = step(0.80, h1(s * 1.7 + t * 3.1)); VERTEX.x += (h1(s + t) - 0.5) * 0.34 * k * tear; VERTEX.z += (h1(s * 2.0 + t) - 0.5) * 0.12 * k * tear; VERTEX *= 1.0 + 0.05 * step(0.94, h1(t));
	}
}
void fragment() {
	vec3 al = COLOR.rgb; float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float hot = ember * smoothstep(0.5, 0.9, al.r - al.b);
	if (tear > 0.0) { float t = floor(TIME * 11.0); float row = floor(FRAGCOORD.y / 5.0); float g = step(0.86, h1(row * 0.37 + t)); al = mix(al, al.gbr, g); al = mix(al, vec3(0.02, 0.85, 0.91), step(0.965, h1(row + t * 2.0))); EMISSION = al * (0.35 + 0.9 * g); }
	ALBEDO = al * mix(0.55, 1.0, COLOR.a); AO = COLOR.a; AO_LIGHT_AFFECT = 0.3; ROUGHNESS = rough; SPECULAR = 0.55;
	EMISSION += al * (pow(1.0 - nv, 2.2) * inner + 0.05) + al * hot * (1.1 + 0.5 * sin(TIME * 2.4));
}
