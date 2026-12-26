class_name Sea
## Sea state on the CPU: swell height for buoyancy, ground height, depth. Mirrors shaders/waves.gdshaderinc.
const WAVES: Array[Vector4] = [Vector4(0.80, 0.60, 31.0, 0.26), Vector4(0.98, -0.20, 19.0, 0.15), Vector4(0.45, 0.89, 11.3, 0.085), Vector4(-0.28, 0.96, 7.1, 0.046), Vector4(0.70, -0.71, 4.3, 0.026)]
const SIZE := 240.0
const N := 481
const LIMIT := 430.0 ## radius of the 0-200 m layer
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

## Water depth in metres: real terrain near the island, then a shelf sinking to 200 m at the layer limit.
static func depth(x: float, z: float) -> float:
	var r := sqrt(x * x + z * z); var near := -ground(x, z); var t := clampf((r - 90.0) / (LIMIT - 90.0), 0.0, 1.0)
	var far := lerpf(20.0, 200.0, pow(t, 1.15)) + sin(x * 0.021 + 1.3) * cos(z * 0.017) * 9.0 * (1.0 - t) * minf(t * 6.0, 1.0)
	return lerpf(near, far, smoothstep(84.0, 112.0, maxf(absf(x), absf(z))))

static func amp(x: float, z: float) -> float:
	return smoothstep(-0.4, 7.0, depth(x, z))

static func height(x: float, z: float) -> float:
	var y := 0.0; var a0 := amp(x, z)
	for w in WAVES:
		var k := TAU / w.z; var f := k * (w.x * x + w.y * z - sqrt(9.81 / k) * time); y += w.w * a0 * sin(f)
	return y
