shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, fog_disabled, shadows_disabled, depth_draw_never;
// Sun shafts hanging from the surface; upright quads turned to the camera
uniform float k = 0.2; uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; varying float seed; varying float far;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; vec3 v = CAMERA_POSITION_WORLD - o; v.y = 0.0; far = length(v); v /= max(far, 0.01); vec3 r = vec3(v.z, 0.0, -v.x); seed = fract(o.x * 0.137 + o.z * 0.311); vec3 w = o + r * VERTEX.x + vec3(0.30, 1.0, -0.12) * VERTEX.y; VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz; }
void fragment() { float x = UV.x; float n = texture(noise_t, vec2(x * 0.35 + seed + TIME * 0.012, seed * 3.0 + TIME * 0.018)).r * texture(noise_t, vec2(x * 0.9 - TIME * 0.017, seed)).g; float a = smoothstep(0.17, 0.50, n) * pow(sin(x * 3.14159), 1.6) * pow(1.0 - UV.y, 1.3) * smoothstep(0.0, 0.30, UV.y) * 1.6; ALBEDO = vec3(0.45, 0.85, 0.88) * a * k * smoothstep(5.0, 18.0, far) * smoothstep(34.0, 20.0, far); }
