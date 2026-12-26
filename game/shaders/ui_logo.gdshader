shader_type canvas_item;
uniform vec4 top : source_color = vec4(0.97, 1.0, 1.0, 1.0); uniform vec4 bot : source_color = vec4(0.42, 0.84, 0.93, 1.0);
void fragment() { float a = texture(TEXTURE, UV).a; float s = exp(-pow((UV.x - UV.y * 0.18 - fract(TIME * 0.11) * 2.2 + 0.5) * 9.0, 2.0)); vec3 c = mix(top.rgb, bot.rgb, smoothstep(0.15, 0.95, UV.y)); float sh = texture(TEXTURE, UV - vec2(0.004, 0.014)).a; float al = max(a, sh * 0.55); COLOR = vec4(mix(vec3(0.0, 0.05, 0.09), c + s * 0.35, a / max(al, 0.001)), al); }
