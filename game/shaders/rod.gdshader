shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform vec3 bend = vec3(0.0); // tip offset in rod space, metres
uniform float len = 2.3; uniform float rough = 0.4; uniform float metal = 0.0;
void vertex() { float t = clamp((-VERTEX.z - 0.45) / (len - 0.45), 0.0, 1.0); VERTEX += bend * t * t * (0.55 + 0.45 * t); }
void fragment() { ALBEDO = COLOR.rgb * mix(0.65, 1.0, COLOR.a); ROUGHNESS = rough; METALLIC = metal; }
