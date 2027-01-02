class_name Book extends Control
## One page layout shared by shop, bag, cooking and codex: divider tabs, a grid of cards, and a specimen photo with notes.
signal closed
var title := "作業日誌"
var tabs: Array = [] ## [[id, 顯示名稱], ...]
var tab := 0
var sel: Variant = null
var cols := 4
var sheet: Control
var area: Vector2 ## inner page size
var tab_box: VBoxContainer
var grid: GridContainer
var scroll: ScrollContainer
var empty: Label
var photo: Showcase
var photo_box: PanelContainer
var side: VBoxContainer
var notes: VBoxContainer
var acts: HBoxContainer
var foot_l: Label
var foot_b: HBoxContainer
var money_l: Label
var title_l: Label
var scale_k := Vector2.ONE ## smaller pages for short messages
var _shown := ""
var _closing := false
const TOP := 0.118

# ---- overridden by each page
func items() -> Array: return []
func detail(_it: Dictionary) -> Dictionary: return {}
func foot() -> Dictionary: return {}
func empty_text() -> String: return "這一頁還是空的"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Ui.full(self); mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new(); dim.color = Color(0.0, 0.035, 0.06, 0.62); Ui.full(dim); add_child(dim); dim.modulate.a = 0.0; create_tween().tween_property(dim, "modulate:a", 1.0, 0.18)
	var v := get_viewport_rect().size; var h := minf(v.y - 70.0, 1130.0); var w := minf(v.x - 110.0, h * 1.68); w *= scale_k.x; h *= scale_k.y; area = Vector2(w, h)
	sheet = Control.new(); sheet.size = area; sheet.position = (v - area) * 0.5; sheet.pivot_offset = area * 0.5; add_child(sheet)
	var sh := Panel.new(); var sb := Ui.box(Ui.PAPER, Color.TRANSPARENT, 0, 14); sb.shadow_color = Color(0, 0.02, 0.04, 0.5); sb.shadow_size = 34; sb.shadow_offset = Vector2(0, 16); sh.add_theme_stylebox_override("panel", sb); Ui.full(sh); sheet.add_child(sh)
	var pp := Ui.tex("res://assets/ui/paper.png", Vector2.ZERO, TextureRect.STRETCH_SCALE); Ui.full(pp); sheet.add_child(pp)
	title_l = Ui.lab(title, 46, Ui.INK, true); title_l.position = Vector2(w * 0.045, h * TOP - 84.0); sheet.add_child(title_l)
	money_l = Ui.lab("", 34, Ui.INK, true); money_l.size = Vector2(420, 50); money_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; money_l.position = Vector2(w - 590.0, h * TOP - 74.0); sheet.add_child(money_l)
	var x := Ui.btn("✕", "line", close, 36); x.custom_minimum_size = Vector2(92, 76); x.position = Vector2(w - 128.0, h * TOP - 92.0); sheet.add_child(x)
	build(); Game.changed.connect(refresh); refresh()
	sheet.position.y += 70.0; sheet.rotation = -0.012; var tw := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(sheet, "position:y", sheet.position.y - 70.0, 0.32); tw.tween_property(sheet, "rotation", 0.0, 0.32); Sfx.play("page")

func build() -> void:
	var w := area.x; var h := area.y; var top := h * TOP + 26.0; var fh := 86.0; var has_tabs := tabs.size() > 1; var tx := w * 0.035; var tw := 196.0 if has_tabs else 0.0
	if has_tabs:
		tab_box = VBoxContainer.new(); tab_box.position = Vector2(tx, top); tab_box.size = Vector2(tw, 0); tab_box.add_theme_constant_override("separation", 16); sheet.add_child(tab_box)
		for i in tabs.size(): var b := Ui.btn(tabs[i][1], "line", go.bind(i), 34); b.custom_minimum_size = Vector2(tw, 112); tab_box.add_child(b)
	var dx := w * 0.625; var gx := tx + (tw + 26.0 if has_tabs else 10.0)
	scroll = ScrollContainer.new(); scroll.position = Vector2(gx, top); scroll.size = Vector2(dx - gx - 26.0, h - top - fh - 34.0); scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; scroll.scroll_deadzone = 14; sheet.add_child(scroll)
	grid = GridContainer.new(); grid.add_theme_constant_override("h_separation", 14); grid.add_theme_constant_override("v_separation", 14); grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(grid)
	empty = Ui.lab("", 30, Ui.INK2); empty.position = Vector2(gx, top + 120.0); empty.size = Vector2(dx - gx - 26.0, 200); empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sheet.add_child(empty)
	side = VBoxContainer.new(); side.position = Vector2(dx, top - 4.0); side.size = Vector2(w * 0.94 - dx + 12.0, h - top - 30.0); side.add_theme_constant_override("separation", 12); sheet.add_child(side)
	photo_box = PanelContainer.new(); var ps := Ui.box(Color("#fffdf6"), Color("#d9ceb2"), 2, 6, 14); ps.content_margin_top = 14; ps.content_margin_bottom = 14; ps.shadow_color = Color(0.2, 0.15, 0.05, 0.22); ps.shadow_size = 10; ps.shadow_offset = Vector2(2, 6); photo_box.add_theme_stylebox_override("panel", ps); side.add_child(photo_box)
	photo = Showcase.new(); photo.custom_minimum_size = Vector2(0, h * 0.375); photo_box.add_child(photo)
	notes = VBoxContainer.new(); notes.size_flags_vertical = Control.SIZE_EXPAND_FILL; notes.add_theme_constant_override("separation", 6); side.add_child(notes)
	acts = HBoxContainer.new(); acts.add_theme_constant_override("separation", 16); side.add_child(acts)
	foot_l = Ui.lab("", 25, Ui.INK2); foot_l.add_theme_constant_override("line_spacing", 0); foot_l.position = Vector2(gx, h - fh - 16.0); foot_l.size = Vector2(dx - gx - 26.0, fh); foot_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; foot_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; sheet.add_child(foot_l)
	foot_b = HBoxContainer.new(); foot_b.position = Vector2(gx, h - fh - 16.0); foot_b.size = Vector2(dx - gx - 26.0, fh); foot_b.alignment = BoxContainer.ALIGNMENT_END; foot_b.add_theme_constant_override("separation", 12); foot_b.mouse_filter = Control.MOUSE_FILTER_IGNORE; sheet.add_child(foot_b)

func go(i: int) -> void: tab = i; sel = null; scroll.scroll_vertical = 0; refresh()
func pick(k: Variant) -> void: sel = k; refresh()

func refresh() -> void:
	if _closing: return
	money_l.text = "%s 元" % Db.cash(Game.s.money) if Game.active else ""
	if tab_box:
		for i in tab_box.get_child_count():
			var b: Button = tab_box.get_child(i); var on := i == tab; var st := Ui.box(Ui.INK if on else Color(Ui.PAPER2, 0.85), Ui.INK, 3, 10, 12)
			for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, st)
			for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, Ui.PAPER if on else Ui.INK)
	var list := items(); Ui.clear(grid); grid.columns = cols; var cw := (scroll.size.x - 14.0 * (cols - 1) - 10.0) / cols; var cur := {}
	for it: Dictionary in list:
		if sel != null and str(it.key) == str(sel): cur = it
	if cur.is_empty() and not list.is_empty(): cur = list[0]; sel = cur.key
	for it: Dictionary in list: grid.add_child(_card(it, cw, not cur.is_empty() and str(it.key) == str(cur.key)))
	empty.text = empty_text() if list.is_empty() else ""; side.visible = not list.is_empty()
	var f := foot(); foot_l.text = f.get("text", ""); Ui.clear(foot_b)
	for q: Array in f.get("btns", [f.btn] if f.has("btn") else []): var b := Ui.btn(q[0], q[1], q[2] if q[2] is Callable else func() -> void: pass, 28); b.disabled = q.size() > 3 and q[3]; foot_b.add_child(b)
	foot_l.add_theme_font_size_override("font_size", 22 if foot_b.get_child_count() > 1 else 25); foot_l.size.x = scroll.size.x - (foot_b.get_combined_minimum_size().x + 18.0 if foot_b.get_child_count() > 0 else 0.0)
	if cur.is_empty(): return
	var d := detail(cur); var sig := "%d/%s/%s" % [tab, cur.key, d.get("sig", "")]
	if sig != _shown: _shown = sig; (d.show as Callable).call(photo)
	Ui.clear(notes); var nl := HBoxContainer.new(); nl.add_theme_constant_override("separation", 16); notes.add_child(nl); nl.add_child(Ui.lab(d.name, 42, Ui.INK, true))
	if d.get("stamp", "") != "": var st := PanelContainer.new(); st.add_theme_stylebox_override("panel", Ui.box(Color(Ui.RED, 0.0), Ui.RED, 3, 8, 12)); st.add_child(Ui.lab(d.stamp, 24, Ui.RED, true)); st.size_flags_vertical = Control.SIZE_SHRINK_CENTER; nl.add_child(st)
	if d.get("sub", "") != "": notes.add_child(Ui.lab(d.sub, 26, Ui.INK2))
	for t: String in d.get("lines", []): var l := Ui.lab(t, 28); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = side.size.x - 8.0; notes.add_child(l)
	Ui.clear(acts)
	for a: Array in d.get("acts", []):
		var b := Ui.btn(a[0], a[1], a[2] if a[2] is Callable else func() -> void: pass, 32); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size = Vector2(0, 96); b.disabled = a.size() > 3 and a[3]; acts.add_child(b)

func _card(it: Dictionary, w: float, on: bool) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(w, w * 1.16 if it.get("sub", "") != "" else w * 1.02); b.focus_mode = Control.FOCUS_NONE; b.mouse_filter = Control.MOUSE_FILTER_PASS; b.clip_contents = true
	var q: bool = it.get("q", false); var st := Ui.box(Color("#fffaf0") if not q else Color(Ui.PAPER2, 0.7), Ui.RED if on else Color(Ui.INK, 0.45 if not q else 0.28), 5 if on else 2, 12, 4)
	for k in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(k, st)
	b.pressed.connect(func() -> void: Sfx.play("click"); pick(it.key)); var th := w * 0.70
	if q: var l := Ui.lab("?", int(w * 0.42), Color(Ui.INK2, 0.55), true); l.size = Vector2(w, th); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; b.add_child(l)
	else:
		if it.get("ring", 0) > 0: var bgp := Panel.new(); bgp.add_theme_stylebox_override("panel", Ui.box(Color("#0a2c3b"), Color.TRANSPARENT, 0, 9)); bgp.position = Vector2(7, 7); bgp.size = Vector2(w - 14, th); bgp.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(bgp); var r := Ui.tex("res://assets/ui/ring_%02d.png" % it.ring, Vector2.ZERO); r.position = Vector2(9, 9); r.size = Vector2(w - 18, th - 4); b.add_child(r)
		if it.get("thumb", "") != "": var t := Ui.tex(it.thumb, Vector2.ZERO); var m := w * (0.09 if it.get("ring", 0) == 0 else 0.20); t.position = Vector2(m, m * 0.7); t.size = Vector2(w - m * 2, th - m * 0.7 + 4); b.add_child(t)
	var nm := Ui.lab(it.name, 26 if w > 185 else 22, Ui.INK if not q else Ui.INK2, true); nm.position = Vector2(0, th + 8); nm.size = Vector2(w, 36); nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(nm)
	if it.get("sub", "") != "": var sl := Ui.lab(it.sub, 22, Ui.INK2); sl.position = Vector2(0, th + 44); sl.size = Vector2(w, 30); sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(sl)
	if it.get("st", 0) > 0: b.add_child(star_row(it.st, Vector2(w * 0.5, th - 12.0), w * 0.085))
	if it.get("dim", false): for c in b.get_children(): c.modulate.a = 0.38
	if it.get("tag", "") != "": var tg := PanelContainer.new(); tg.add_theme_stylebox_override("panel", Ui.box(it.get("tagc", Ui.RED), Color.TRANSPARENT, 0, 6, 9)); tg.add_child(Ui.lab(it.tag, 19, Ui.PAPER, true)); tg.position = Vector2(8, 8); tg.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(tg)
	return b

static func star_row(n: int, c: Vector2, r: float, dim := 0) -> Control: ## n gold stars centred on c, then dim hollow ones
	var o := Control.new(); o.mouse_filter = Control.MOUSE_FILTER_IGNORE; o.position = c; o.draw.connect(func() -> void:
		for i in n + dim:
			var x := (i - (n + dim - 1) * 0.5) * r * 2.15; var p := PackedVector2Array(); var q := PackedVector2Array()
			for k in 10: var d := Vector2.from_angle(-PI * 0.5 + k * PI / 5.0); var s := 1.0 if k % 2 == 0 else 0.47; p.append(Vector2(x, 0) + d * r * s * 1.34); q.append(Vector2(x, 0) + d * r * s)
			o.draw_colored_polygon(p, Color(0.10, 0.05, 0.0, 0.85 if i < n else 0.25)); o.draw_colored_polygon(q, Color("#ffcf3a") if i < n else Color(Ui.PAPER2, 0.9)))
	return o

func close() -> void:
	if _closing: return
	_closing = true; Sfx.play("page"); var tw := create_tween().set_parallel(); tw.tween_property(self, "modulate:a", 0.0, 0.14); tw.tween_property(sheet, "position:y", sheet.position.y + 40.0, 0.14); await tw.finished; closed.emit(); queue_free()
