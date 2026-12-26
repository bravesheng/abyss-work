shader_type sky;
uniform float k = 1.0;
void sky() { float y = EYEDIR.y; vec3 c = mix(vec3(0.03, 0.17, 0.25), vec3(0.004, 0.02, 0.04), smoothstep(0.1, -0.7, y)); c = mix(c, vec3(0.75, 1.25, 1.35), smoothstep(0.25, 1.0, y)); COLOR = c * k; }
