// Gerstner swell shared by the sea surface (GPU) and buoyancy (scripts/sea.gd). Keep both in sync.
global uniform float sea_time;
const int WN = 5;
const vec4 WAVES[5] = { // dir.xy, wavelength, amplitude
	vec4(0.80, 0.60, 31.0, 0.26), vec4(0.98, -0.20, 19.0, 0.15), vec4(0.45, 0.89, 11.3, 0.085),
	vec4(-0.28, 0.96, 7.1, 0.046), vec4(0.70, -0.71, 4.3, 0.026) };
vec3 swell(vec2 p, float amp, out vec3 nrm) {
	vec3 o = vec3(0.0); vec2 g = vec2(0.0); float ny = 1.0;
	for (int i = 0; i < WN; i++) {
		float k = 6.2831853 / WAVES[i].z; float c = sqrt(9.81 / k); float a = WAVES[i].w * amp;
		float f = k * (dot(WAVES[i].xy, p) - c * sea_time); float s = sin(f), co = cos(f);
		o.xz += WAVES[i].xy * (a * 0.8 * co); o.y += a * s; g += WAVES[i].xy * (k * a * co); ny -= 0.8 * k * a * s;
	}
	nrm = normalize(vec3(-g.x, ny, -g.y)); return o;
}
