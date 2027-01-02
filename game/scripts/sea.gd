class_name Sea
## Sea state on the CPU: swell height for buoyancy, ground height, depth. Mirrors shaders/waves.gdshaderinc.
const WAVES: Array[Vector4] = [Vector4(0.80, 0.60, 31.0, 0.26), Vector4(0.98, -0.20, 19.0, 0.15), Vector4(0.45, 0.89, 11.3, 0.085), Vector4(-0.28, 0.96, 7.1, 0.046), Vector4(0.70, -0.71, 4.3, 0.026)]
const SIZE := 240.0
const N := 481
const LIMIT := 430.0 ## radius where the 0-200 m layer ends
const SHELF := 1500.0 ## the second layer ends here, 1000 m deep
const TIDE := 2300.0 ## 溺流黑潮 ends here, 1800 m deep
const DEAD := 3700.0 ## 死音盲區 ends here, 3200 m deep
const EDGE := 4800.0 ## charted sea ends here: the bottom of 沉鐘海溝, 4200 m deep
static var time := 0.0
static var heights := PackedFloat32Array()
static var tex: ImageTexture

static func load_heights() -> void:
	if not heights.is_empty(): return
	heights = FileAccess.get_file_as_bytes("res://assets/terrain_h.bin").to_float32_array()
	var im := Image.create_from_data(N, N, false, Image.FORMAT_RF, heights.to_byte_array()); im.convert(Image.FORMAT_RH); tex = ImageTexture.create_from_image(im)

static func tick(dt: float) -> void:
	time = fmod(time + dt, 3600.0); RenderingServer.global_shader_parameter_set("sea_time", time)

static func ground(x: float, z: float) -> float:
	var u := clampf((x / SIZE + 0.5) * (N - 1), 0.0, N - 1.001); var v := clampf((z / SIZE + 0.5) * (N - 1), 0.0, N - 1.001)
	var i := int(u); var j := int(v); var fu := u - i; var fv := v - j; var k := j * N + i
	return lerpf(lerpf(heights[k], heights[k + 1], fu), lerpf(heights[k + N], heights[k + N + 1], fu), fv)

## Water depth in metres: real terrain near the island, a shelf sinking to 200 m at LIMIT, the slope down to 1000 m at SHELF, then 溺流黑潮 down to 1800 m, 死音盲區 down to 3200 m and 沉鐘海溝 down to 4200 m. Same formula in shaders/seabed.gdshaderinc.
static func depth(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z); var near := -ground(x, z); var t := clampf((r - 90.0) / (LIMIT - 90.0), 0.0, 1.0)
	var far := lerpf(20.0, 200.0, pow(t, 1.15)) + sin(x * 0.021 + 1.3) * cos(z * 0.017) * 9.0 * (1.0 - t) * minf(t * 6.0, 1.0)
	if r > LIMIT: var u := clampf((r - LIMIT) / (SHELF - LIMIT), 0.0, 1.0); far = 200.0 + 800.0 * pow(u, 0.9) + sin(x * 0.011) * cos(z * 0.013 + 0.7) * 46.0 * u * (1.0 - u) * 4.0
	if r > SHELF: var w := clampf((r - SHELF) / (TIDE - SHELF), 0.0, 1.0); far = 1000.0 + 800.0 * w + sin(x * 0.009 + 0.4) * cos(z * 0.010) * 60.0 * w * (1.0 - w) * 4.0
	if r > TIDE: var q := clampf((r - TIDE) / (DEAD - TIDE), 0.0, 1.0); far = 1800.0 + 1400.0 * q + sin(x * 0.007 + 1.1) * cos(z * 0.008 + 0.5) * 70.0 * q * (1.0 - q) * 4.0
	if r > DEAD: var g := clampf((r - DEAD) / (EDGE - DEAD), 0.0, 1.0); far = 3200.0 + 1000.0 * pow(g, 0.85) + sin(x * 0.008 + 0.3) * cos(z * 0.009 + 1.2) * 60.0 * g * (1.0 - g) * 4.0
	return lerpf(near, far, smoothstep(84.0, 112.0, maxf(absf(x), absf(z))))

static func amp(x: float, z: float) -> float:
	return smoothstep(-0.4, 7.0, depth(x, z)) * lerpf(1.0, 0.28, smoothstep(2260.0, 2500.0, sqrt(x * x + z * z)) * (1.0 - 0.6 * smoothstep(3650.0, 3900.0, sqrt(x * x + z * z)))) ## the sea lies dead still in 死音盲區

static func height(x: float, z: float) -> float:
	var y := 0.0; var a0 := amp(x, z)
	for w in WAVES:
		var k := TAU / w.z; var f := k * (w.x * x + w.y * z - sqrt(9.81 / k) * time); y += w.w * a0 * sin(f)
	return y

## Sea-bed height used underwater: depth plus dunes and ridges that fade out in the shallows.
static func floor_y(x: float, z: float) -> float:
	var d := depth(x, z); var k := smoothstep(5.0, 30.0, d); return -d + k * (sin(x * 0.11 + 1.3 * sin(z * 0.053)) * cos(z * 0.09 + 0.8 * sin(x * 0.041)) * 1.5 + sin(x * 0.031 + 2.0) * sin(z * 0.027) * 3.5)
