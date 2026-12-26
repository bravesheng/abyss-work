shader_type canvas_item;
// red bite warning around the screen edge
uniform vec4 col : source_color = vec4(1.0, 0.10, 0.06, 1.0); uniform float k = 0.0; uniform float aspect = 1.6;
void fragment() { vec2 e = min(UV, 1.0 - UV) * vec2(aspect, 1.0); float d = min(e.x, e.y); float a = pow(1.0 - smoothstep(0.0, 0.26, d), 2.0); COLOR = vec4(col.rgb, a * k * (0.62 + 0.38 * sin(TIME * 15.0))); }
