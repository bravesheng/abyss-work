class_name Ui
## Look of the waterproof work log: cream paper, navy ink, coral stamp, sea-glass accents.
const INK := Color("#12303c")
const INK2 := Color("#55707a")
const PAPER := Color("#f7f0de")
const PAPER2 := Color("#ece1c8")
const RED := Color("#c8432f")
const AQUA := Color("#157a8c")
const FOAM := Color("#e6f8fb")
const PINK := Color("#ff6f94")
const ORANGE := Color("#ff9a3c")
static var _bold: FontVariation
static func font() -> Font: return load("res://assets/fonts/NotoSansCJK.woff2")
static func bold() -> Font:
	if _bold == null: _bold = FontVariation.new(); _bold.base_font = font(); _bold.variation_embolden = 0.75
	return _bold
static func version() -> String: return "版本 " + str(ProjectSettings.get_setting("application/config/version", "")) ## same number Android shows
static func lab(text: String, size := 30, col := INK, heavy := false) -> Label:
	var l := Label.new(); l.text = text; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if heavy: l.add_theme_font_override("font", bold())
	return l
static func shade(l: Label, px := 8, col := Color(0.0, 0.07, 0.11, 0.75)) -> Label: ## keeps text readable over bright sea
	l.add_theme_color_override("font_outline_color", col); l.add_theme_constant_override("outline_size", px); return l
static func box(bg: Color, border := Color.TRANSPARENT, bw := 0, rad := 10, pad := 20) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = border; s.set_border_width_all(bw); s.set_corner_radius_all(rad); s.content_margin_left = pad; s.content_margin_right = pad; s.content_margin_top = pad * 0.4; s.content_margin_bottom = pad * 0.4; s.anti_aliasing_size = 1.2; return s
static func btn(text: String, kind: String, cb: Callable, size := 32) -> Button: ## kind: ink, line, red, aqua, paper
	var b := Button.new(); b.text = text; b.custom_minimum_size = Vector2(150, 84); b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", size); b.add_theme_font_override("font", bold())
	var bg: Color = {ink = INK, line = Color(1, 1, 1, 0.0), red = RED, aqua = AQUA, paper = PAPER}[kind]; var fg: Color = INK if kind in ["line", "paper"] else PAPER; var br: Color = INK if kind in ["line", "paper"] else bg.darkened(0.25)
	b.add_theme_stylebox_override("normal", box(bg, br, 3, 12, 28)); b.add_theme_stylebox_override("hover", box(bg, br, 3, 12, 28)); b.add_theme_stylebox_override("pressed", box(bg.darkened(0.18) if kind != "line" else Color(INK, 0.16), br, 3, 12, 28)); b.add_theme_stylebox_override("disabled", box(Color(INK2, 0.16), Color(INK2, 0.35), 3, 12, 28))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, fg)
	b.add_theme_color_override("font_disabled_color", Color(INK2, 0.75)); b.pressed.connect(func() -> void: Sfx.play("click"); cb.call()); return b
static func shade3(text: String, size := 72) -> Label3D: ## words that float in the world
	var t := Label3D.new(); t.text = text; t.font = bold(); t.font_size = size; t.outline_size = 22; t.pixel_size = 0.0028; t.billboard = BaseMaterial3D.BILLBOARD_ENABLED; t.modulate = Color("#fff3c4"); t.outline_modulate = Color(0.02, 0.09, 0.13, 0.9); return t
static func full(c: Control) -> Control: c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); return c
static func tex(path: String, size: Vector2, mode := TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var t := TextureRect.new(); t.texture = load(path); t.custom_minimum_size = size; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = mode; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t
static func gap(h: float) -> Control: var c := Control.new(); c.custom_minimum_size = Vector2(h, h); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
static func clear(n: Node) -> void:
	for c in n.get_children(): n.remove_child(c); c.queue_free()
