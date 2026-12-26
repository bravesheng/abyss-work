class_name RoundBtn extends ColorRect
## 圓形按鈕 drawn as a small 魚環. In the HUD it is hit-tested by hand (multi-touch); in panels it is a normal control.
signal tapped
var r := 90.0
var m: ShaderMaterial
var text: Label
var gui := false
var enabled := true
var press := 0.0
var held := false
var glow := 0.0
var on := 0.0
var bars := false
func _init(t: String, radius: float, fs := 0, as_gui := false) -> void:
	r = radius; gui = as_gui; size = Vector2.ONE * r * 2.0; pivot_offset = Vector2.ONE * r; m = Mats.make("ui_ring"); material = m; mouse_filter = Control.MOUSE_FILTER_STOP if gui else Control.MOUSE_FILTER_IGNORE
	text = Ui.shade(Ui.lab(t, fs if fs > 0 else int(r * (0.72 if t.length() == 1 else 0.44)), Color("#f4fdff"), true), 6); text.size = size; text.position.y = -r * 0.03; text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; add_child(text)
	if t == "": bars = true; var p := Control.new(); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size = size; p.draw.connect(func() -> void: for sx: float in [-0.2, 0.2]: p.draw_style_box(Ui.box(Color("#f4fdff"), Color.TRANSPARENT, 0, 5, 0), Rect2(r + sx * r - r * 0.085, r * 0.69, r * 0.17, r * 0.62))); add_child(p)
func at(c: Vector2) -> RoundBtn: position = c - Vector2.ONE * r; return self
func center() -> Vector2: return position + Vector2.ONE * r
func hit(p: Vector2) -> bool: return visible and enabled and p.distance_to(center()) < r * 1.08
func tint(c: Color, d := Color(0.02, 0.10, 0.15, 0.62)) -> void: m.set_shader_parameter("col", c); m.set_shader_parameter("disc", d)
func _process(dt: float) -> void:
	press = lerpf(press, 1.0 if held else 0.0, 1.0 - exp(-dt * (40.0 if held else 11.0))); m.set_shader_parameter("press", press); m.set_shader_parameter("glow", glow); m.set_shader_parameter("on", on); scale = Vector2.ONE * (1.0 - press * 0.06 + glow * 0.05 * sin(Time.get_ticks_msec() * 0.012))
func _gui_input(e: InputEvent) -> void:
	if not gui or not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT: return
	if e.pressed: held = enabled and e.position.distance_to(Vector2.ONE * r) < r
	else:
		if held and enabled: Sfx.play("click"); tapped.emit()
		held = false
	accept_event()
