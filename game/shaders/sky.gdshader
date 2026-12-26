shader_type sky;
uniform vec3 sun_dir = vec3(0.7, 0.6, 0.35); uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 zenith : source_color = vec3(0.10, 0.33, 0.70); uniform vec3 mid : source_color = vec3(0.30, 0.62, 0.88); uniform vec3 horizon : source_color = vec3(0.78, 0.90, 0.95); uniform vec3 below : source_color = vec3(0.10, 0.35, 0.44);
uniform vec3 bounce : source_color = vec3(0.80, 0.74, 0.60); uniform float cloud_rot = 0.0; global uniform float sea_gloom; uniform float bake = 0.0; // touching "bake" refreshes the sky light; the visible sky follows sea_gloom by itself
void sky() {
	vec3 d = EYEDIR; float down = max(-d.y, 0.0); if (AT_CUBEMAP_PASS) d.y = abs(d.y); float y = d.y; /* mirrored for reflections and bounce light */ float s = max(dot(d, sun_dir), 0.0);
	vec3 c = mix(horizon, mid, smoothstep(0.0, 0.26, y)); c = mix(c, zenith, smoothstep(0.12, 0.85, y));
	c += vec3(1.0, 0.86, 0.62) * (pow(s, 9.0) * 0.16 + pow(s, 90.0) * 0.35) ; c = mix(c, below, smoothstep(0.0, -0.10, y));
	if (y > 0.0) { vec2 uv = vec2(atan(d.z, d.x) / 6.2831853 + 0.5 + cloud_rot, 1.0 - asin(clamp(y, 0.0, 1.0)) / 1.5707963); vec4 k = textureLod(clouds, uv, AT_CUBEMAP_PASS ? 3.0 : 0.0); float a = k.a * smoothstep(0.0, 0.05, y); c = mix(c, mix(horizon * 0.96, k.rgb * 1.18, smoothstep(0.0, 0.16, y)), a); s *= 1.0 - a; }
	if (!AT_CUBEMAP_PASS) c += vec3(1.0, 0.93, 0.80) * smoothstep(0.99955, 0.99985, s) * 6.0;
	if (AT_CUBEMAP_PASS) c = mix(c, bounce, smoothstep(0.05, 0.7, down));
	float gl = dot(c, vec3(0.30, 0.45, 0.25)); c = mix(c, vec3(gl) * vec3(0.52, 0.62, 0.68) * mix(1.0, 0.72, y), (sea_gloom + bake * 0.000001) * 0.92);
	COLOR = c;
}
