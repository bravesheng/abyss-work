shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
// COLOR.rgb = paint, COLOR.a = baked ambient occlusion
uniform sampler2D tex_a : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_n : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float tex_mix = 0.0; uniform float nrm = 0.0; uniform float rough = 0.6; uniform float metal = 0.0; uniform float spec = 0.4;
uniform vec3 tint : source_color = vec3(1.0); uniform float emit = 0.0; uniform float dim = 1.0; uniform float wet_below = -100.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 t = texture(tex_a, UV).rgb; float l = dot(t, vec3(0.333));
	vec3 al = COLOR.rgb * tint * mix(vec3(1.0), t / vec3(0.40, 0.25, 0.145), tex_mix * 0.9); float ao = COLOR.a;
	float wet = 1.0 - smoothstep(wet_below, wet_below + 0.35, wp.y); al *= mix(1.0, 0.5, wet);
	ALBEDO = (al * mix(0.62, 1.0, ao)) * dim; AO = ao; AO_LIGHT_AFFECT = 0.35; ROUGHNESS = mix(rough + tex_mix * (0.5 - l) * 0.3, 0.3, wet); METALLIC = metal; SPECULAR = spec;
	if (nrm > 0.0) { NORMAL_MAP = texture(tex_n, UV).rgb; NORMAL_MAP_DEPTH = nrm; }
	EMISSION = COLOR.rgb * tint * emit;
}
