shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
global uniform float sea_time;
uniform float sway = 0.12; uniform float small = 0.0; uniform vec3 player = vec3(0.0, -99.0, 0.0); uniform float fade = 0.0;
varying float vfade;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 o = MODEL_MATRIX[3].xyz; float t = sea_time;
	if (small > 0.5) { // grass & flowers: bend from the root, part around the player
		float h = clamp(VERTEX.y * 2.4, 0.0, 1.0); h *= h; float g = sin(t * 1.7 + w.x * 0.45 + w.z * 0.31) + 0.5 * sin(t * 3.1 + w.x * 1.3); w.xz += vec2(0.8, 0.45) * g * sway * h;
		vec2 dv = w.xz - player.xz; float r = length(dv); w.xz += dv / max(r, 0.01) * 0.32 * h * smoothstep(0.75, 0.1, r) * step(abs(w.y - player.y), 1.5);
	} else { // palms: whole-crown sway plus leaflet flutter (UV = along frond, along leaflet)
		float h = VERTEX.y * 0.16; float g = sin(t * 0.8 + o.x * 0.7) + 0.45 * sin(t * 1.7 + o.z); w.xz += vec2(0.8, 0.5) * g * sway * h * h * 0.8;
		w.y += sin(t * 1.9 + w.x * 1.1 + w.z * 0.9) * sway * 0.7 * UV.x * UV.x; w += vec3(0.4, 1.0, 0.3) * sin(t * 6.0 + UV.x * 22.0 + o.x) * 0.018 * UV.y;
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	if (small > 0.5) NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.75));
}
void fragment() {
	vec3 al = COLOR.rgb; float ao = COLOR.a; ALBEDO = al * mix(0.55, 1.0, ao); AO = ao; ROUGHNESS = 0.55; SPECULAR = 0.3; BACKLIGHT = al * vec3(0.75, 0.85, 0.25) * 0.8;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
