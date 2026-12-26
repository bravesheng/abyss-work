extends Node
## Keeps tablets smooth: picks a tier, then trades 3D resolution (never UI) against measured frame time.
signal changed
var tier := 2 ## 0 流暢, 1 平衡, 2 精緻
var auto := true
var scale3d := 1.0
var busy := false ## an opaque full-screen stage is up; do not judge frame time
var _dim := false
var _acc := 0.0; var _n := 0; var _cool := 4.0; var _good := 0
const CAP := [0.62, 0.78, 1.0]
const TARGET_PX := [1.35e6, 2.3e6, 3.7e6] ## shaded pixels per tier; dense tablet panels do not need native 3D res
func _ready() -> void:
	Engine.max_fps = 60 if OS.has_feature("mobile") else 0
	tier = default_tier(); if OS.is_debug_build(): RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), true)
	apply.call_deferred(); get_tree().root.size_changed.connect(apply)
func base_scale() -> float:
	var s := Vector2(get_tree().root.size); return minf(1.0, sqrt(TARGET_PX[tier] / maxf(s.x * s.y, 1.0)))
func apply() -> void:
	var v := get_tree().root; scale3d = base_scale(); v.scaling_3d_scale = scale3d * (0.5 if _dim else 1.0); v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][tier]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 3072][tier], true); _cool = 4.0; changed.emit()
func default_tier() -> int: ## start near what the GPU can hold; the frame-time governor corrects the rest
	if not OS.has_feature("mobile"): return 2
	var g := RenderingServer.get_video_adapter_name().to_lower(); var num := 0; var r := RegEx.create_from_string("(\\d{2,4})").search(g)
	if r: num = int(r.get_string(1))
	if "adreno" in g: return 0 if num < 620 else (1 if num < 730 else 2)
	if "immortalis" in g or "xclipse" in g or "apple" in g: return 2
	if "mali" in g: return (2 if num >= 710 else 1) if num >= 610 else (1 if num in [76, 77, 78] else 0)
	return 0 if OS.get_processor_count() <= 6 else 1
func reset() -> void: auto = true; set_tier(default_tier())
func settle() -> void: _cool = 3.0
func dim(on: bool) -> void: ## a page covers the scene: render the backdrop at low resolution
	_dim = on; get_tree().root.scaling_3d_scale = scale3d * 0.5 if on else scale3d; _cool = 2.0
func set_tier(t: int) -> void: tier = clampi(t, 0, 2); apply()
func _process(dt: float) -> void:
	if not auto or busy or _dim or get_tree().paused: return
	if _cool > 0.0: _cool -= dt; _acc = 0.0; _n = 0; return
	_acc += dt; _n += 1
	if _acc < 2.0: return
	var ms := _acc / _n * 1000.0
	if OS.is_debug_build(): print("FPS %.1f  gpu %.1f rcpu %.1f script %.1f  scale %.2f  tier %d  draws %d  tris %dk" % [1000.0 / ms, RenderingServer.viewport_get_measured_render_time_gpu(get_tree().root.get_viewport_rid()), RenderingServer.viewport_get_measured_render_time_cpu(get_tree().root.get_viewport_rid()), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, scale3d, tier, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	_acc = 0.0; _n = 0
	if ms > 27.0 and tier > 0: tier -= 1; apply(); _good = 0; _cool = 2.0
	elif ms > 18.6 and scale3d > 0.5:
		scale3d = maxf(0.5, scale3d * (0.92 if ms < 24.0 else 0.84)); get_tree().root.scaling_3d_scale = scale3d; _good = 0; _cool = 1.0
	elif ms > 21.0 and tier > 0: tier -= 1; apply(); _good = 0
	elif ms < 17.2 and scale3d < base_scale():
		_good += 1
		if _good >= 6: _good = 0; scale3d = minf(base_scale(), scale3d * 1.05); get_tree().root.scaling_3d_scale = scale3d
