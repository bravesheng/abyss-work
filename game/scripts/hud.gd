class_name Hud extends Control
## In-game overlay. Touches are tracked per finger here, because Controls only ever see the first one.
signal want(id: String)
var player: Player
var world: World
var locked := false: set = _lock
var b_fish: RoundBtn; var b_jump: RoundBtn; var b_run: RoundBtn; var b_pause: RoundBtn; var b_bag: RoundBtn
var btns: Array[RoundBtn] = []
var pill: PanelContainer; var pill_l: Label; var ctx := {}
var tug: ColorRect; var tug_box: Control; var tug_fish: Label; var tug_hint: Label
var edge: ColorRect; var bang: Label; var bite := false
var chart: ColorRect; var marks: Control
var money: Label; var depth: Label; var buff: Label; var step: Label; var step_box: PanelContainer; var tip: Label
var _touch := {} ## finger -> role
var _s0 := Vector2.ZERO; var _s1 := Vector2.ZERO; var _stick := -1; var _look := Vector2.ZERO; var _jump := false; var _money := -1; var _k := 0.0; var _surge := 0.0; var _flow := 0.0; var _pad: Control; var _hist := ""
const R := 125.0

func setup(p: Player, w: World) -> void:
	player = p; world = w; Ui.full(self); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS
	edge = ColorRect.new(); edge.material = Mats.make("ui_edge"); edge.mouse_filter = Control.MOUSE_FILTER_IGNORE; edge.visible = false; Ui.full(edge); add_child(edge)
	_pad = Control.new(); _pad.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(_pad); add_child(_pad); _pad.draw.connect(_draw_pad)
	b_fish = _b("釣", 132); b_jump = _b("跳", 88); b_run = _b("跑", 88); b_pause = _b("", 62); b_bag = _b("背包", 62, 30)
	chart = ColorRect.new(); chart.size = Vector2(236, 236); chart.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(chart)
	var ct := TextureRect.new(); ct.texture = world.chart(); ct.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ct.size = chart.size; ct.material = Mats.make("ui_chart"); ct.mouse_filter = Control.MOUSE_FILTER_IGNORE; ct.name = "T"; chart.color = Color.TRANSPARENT; chart.add_child(ct)
	marks = Control.new(); marks.size = chart.size; marks.mouse_filter = Control.MOUSE_FILTER_IGNORE; marks.draw.connect(_draw_marks); chart.add_child(marks)
	money = Ui.shade(Ui.lab("", 46, Color("#fff3c4"), true)); add_child(money); depth = Ui.shade(Ui.lab("", 30, Ui.FOAM)); add_child(depth); buff = Ui.shade(Ui.lab("", 26, Color("#ffd9a8"))); add_child(buff)
	step_box = PanelContainer.new(); var sb := Ui.box(Color(Ui.PAPER, 0.93), Color(Ui.INK, 0.35), 2, 8, 30); sb.shadow_color = Color(0, 0.05, 0.08, 0.35); sb.shadow_size = 10; sb.shadow_offset = Vector2(0, 5); step_box.add_theme_stylebox_override("panel", sb); step_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(step_box); step = Ui.lab("", 30, Ui.INK, true); step_box.add_child(step)
	pill = PanelContainer.new(); var ps := Ui.box(Ui.PAPER, Ui.INK, 4, 46, 58); ps.shadow_color = Color(0, 0.05, 0.08, 0.4); ps.shadow_size = 14; ps.shadow_offset = Vector2(0, 6); ps.content_margin_top = 18; ps.content_margin_bottom = 18; pill.add_theme_stylebox_override("panel", ps); pill.mouse_filter = Control.MOUSE_FILTER_IGNORE; pill_l = Ui.lab("", 38, Ui.INK, true); pill.add_child(pill_l); add_child(pill); pill.visible = false
	tug_box = Control.new(); tug_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(tug_box); tug = ColorRect.new(); tug.size = Vector2(900, 78); tug.position = Vector2(-450, -39); tug.material = Mats.make("ui_tug", {size = Vector2(900, 78)}); tug.mouse_filter = Control.MOUSE_FILTER_IGNORE; tug_box.add_child(tug); tug_box.visible = false
	var ml := Ui.shade(Ui.lab("我", 50, Color("#ffb3c6"), true), 10); ml.position = Vector2(-525, -38); tug_box.add_child(ml); tug_fish = Ui.shade(Ui.lab("魚", 50, Color("#ffc58a"), true), 10); tug_fish.position = Vector2(468, -38); tug_box.add_child(tug_fish)
	tug_hint = Ui.shade(Ui.lab("", 48, Color.WHITE, true), 12); tug_hint.size = Vector2(900, 60); tug_hint.position = Vector2(-450, -122); tug_hint.pivot_offset = Vector2(450, 30); tug_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tug_box.add_child(tug_hint)
	bang = Ui.shade(Ui.lab("！", 190, Color("#ff3a26"), true), 26, Color(1, 0.96, 0.9, 0.95)); bang.size = Vector2(200, 220); bang.pivot_offset = Vector2(100, 200); bang.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; bang.visible = false; add_child(bang)
	tip = Ui.shade(Ui.lab("", 34, Ui.FOAM, true), 9); tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; add_child(tip)
	player.fishing.landed.connect(func(_f: Dictionary) -> void: _release()); Game.changed.connect(_texts); resized.connect(_place); _texts(); _place.call_deferred()
func _b(t: String, r: float, fs := 0) -> RoundBtn: var b := RoundBtn.new(t, r, fs); add_child(b); btns.append(b); return b
func _place() -> void:
	var v := size; b_fish.at(Vector2(v.x - 335, v.y - 215)); b_jump.at(Vector2(v.x - 125, v.y - 165)); b_run.at(Vector2(v.x - 150, v.y - 372)); b_pause.at(Vector2(v.x - 92, 92)); b_bag.at(Vector2(v.x - 238, 92))
	chart.position = Vector2(28, 28); money.position = Vector2(284, 34); depth.position = Vector2(286, 96); buff.position = Vector2(286, 142); tug_box.position = Vector2(v.x * 0.5, v.y - 105); (edge.material as ShaderMaterial).set_shader_parameter("aspect", v.x / v.y); tip.size = Vector2(v.x, 50); tip.position = Vector2(0, v.y - 120)
func _texts() -> void:
	money.text = "%d 元" % Game.s.money; var t := Game.step_text(); if t != step.text: step.text = t
	if _money >= 0 and Game.s.money > _money: money.pivot_offset = Vector2(0, 30); var tw := create_tween(); tw.tween_property(money, "scale", Vector2.ONE * 1.25, 0.08); tw.tween_property(money, "scale", Vector2.ONE, 0.25)
	_money = Game.s.money

# ---- API used by the player and fishing
func stick() -> Vector2:
	if locked: return Vector2.ZERO
	var k := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") if _stick < 0 else ((_s1 - _s0) / R).limit_length(1.0); return k if k.length() > 0.1 else Vector2.ZERO
func take_look() -> Vector2: var l := _look; _look = Vector2.ZERO; return l
func take_jump() -> bool: var j := _jump; _jump = false; return j
func open_panel(id: String) -> void: want.emit(id)
func alert(on: bool) -> void: bite = on; edge.visible = on; bang.visible = on; b_fish.tint(Color("#ffd2c8") if on else Color(0.80, 0.94, 1.0), Color(0.78, 0.10, 0.06, 0.9) if on else Color(0.02, 0.10, 0.15, 0.62)); b_fish.glow = 1.0 if on else 0.0
func pop(t: String) -> void:
	var l := Ui.shade(Ui.lab(t, 76, Color("#ffe27a"), true), 16); l.size = Vector2(500, 100); l.pivot_offset = l.size * 0.5; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.position = Vector2(size.x * 0.5 - 250 + randf_range(-140, 140), size.y * 0.60); l.scale = Vector2.ONE * 0.4; add_child(l)
	var tw := create_tween(); tw.tween_property(l, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(l, "position:y", l.position.y - 90.0, 0.5); tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5); tw.tween_callback(l.queue_free)
func banner(t: String, sub: String) -> void:
	var a := Ui.shade(Ui.lab(t, 88, Color.WHITE, true), 16); var b := Ui.shade(Ui.lab(sub, 38, Ui.FOAM), 10); var y := size.y * 0.30
	for l: Label in [a, b]: l.size = Vector2(size.x, 110); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.position = Vector2(0, y); y += 118.0; l.modulate.a = 0.0; add_child(l); var tw := create_tween(); tw.tween_property(l, "modulate:a", 1.0, 0.6); tw.tween_interval(2.4); tw.tween_property(l, "modulate:a", 0.0, 0.9); tw.tween_callback(l.queue_free)
func _lock(v: bool) -> void: locked = v; if v: _release()
func _release() -> void: _touch.clear(); _stick = -1; _look = Vector2.ZERO; _jump = false; for b in btns: b.held = false

# ---- touch
func _input(e: InputEvent) -> void:
	if locked or not is_visible_in_tree(): return
	if e is InputEventScreenTouch:
		if e.pressed: _down(e.index, e.position)
		else: _up(e.index, e.position)
	elif e is InputEventScreenDrag:
		var role: String = _touch.get(e.index, "")
		if role == "stick":
			_s1 = e.position; var d := _s1 - _s0; if d.length() > R * 1.35: _s0 = _s1 - d.normalized() * R * 1.35
		elif role == "look": _look += e.relative
	elif e is InputEventKey and e.pressed and not e.echo: _key(e.keycode)
func _down(i: int, p: Vector2) -> void:
	for b in btns:
		if b.hit(p): b.held = true; _touch[i] = "b%d" % btns.find(b); if b == b_fish: _fish_btn() 
		if b.hit(p) and b == b_jump: _jump = true
		if b.hit(p): return
	if player.fishing.state == "fight": player.fishing.tap(); _k = 1.0; _touch[i] = "tap"; return
	if pill.visible and Rect2(pill.position, pill.size).grow(18).has_point(p): _touch[i] = "pill"; pill.modulate = Color(0.85, 0.85, 0.85); return
	if p.x < size.x * 0.44 and _stick < 0: _stick = i; _s0 = p; _s1 = p; _touch[i] = "stick"
	else: _touch[i] = "look"
func _up(i: int, p: Vector2) -> void:
	var role: String = _touch.get(i, ""); _touch.erase(i)
	if role == "stick": _stick = -1
	elif role == "pill":
		pill.modulate = Color.WHITE
		if not ctx.is_empty(): _act()
	elif role.begins_with("b"):
		var b := btns[int(role.substr(1))]; b.held = false; if p.distance_to(b.center()) > b.r * 1.5: return
		if b == b_run: player.run = not player.run; Sfx.play("click")
		elif b == b_pause: Sfx.play("click"); want.emit("pause")
		elif b == b_bag: Sfx.play("click"); want.emit("bag")
func _fish_btn() -> void:
	if player.fishing.state == "fight": player.fishing.tap(); _k = 1.0
	else: player.fishing.press()
func _act() -> void: Sfx.play("click"); player.act(ctx.id)
func _key(k: int) -> void:
	match k:
		KEY_SPACE: if player.fishing.state == "fight": player.fishing.tap(); _k = 1.0
		else: _jump = true
		KEY_F: _fish_btn()
		KEY_E: if not ctx.is_empty(): _act()
		KEY_SHIFT: player.run = not player.run
		KEY_B: want.emit("bag")

func _process(dt: float) -> void:
	if not visible or player == null: return
	var f := player.fishing; var fight := f.state == "fight"; var idle := f.state == "idle"; ctx = {} if locked else player.context(); pill.visible = not ctx.is_empty()
	if pill.visible: if pill_l.text != ctx.text: pill_l.text = ctx.text; pill.reset_size()
	if pill.visible: pill.position = Vector2(size.x * 0.5 - pill.size.x * 0.5, size.y - 190.0)
	step_box.visible = idle; step_box.reset_size(); step_box.position = Vector2(size.x * 0.5 - step_box.size.x * 0.5, 34); b_jump.visible = idle and not player.aboard; b_run.visible = idle and not player.aboard; b_bag.visible = idle; b_run.on = 1.0 if player.run else 0.0
	var can: bool = player.aboard and Game.s.rod >= 0 and player.boat != null and Sea.depth(player.boat.position.x, player.boat.position.z) >= Fishing.MIN_DEPTH; b_fish.modulate.a = lerpf(b_fish.modulate.a, 1.0 if can or not idle else 0.55, 1.0 - exp(-dt * 8.0))
	depth.text = "水深 %d 公尺" % int(Sea.depth(player.global_position.x, player.global_position.z)) if player.aboard else "近海區小島"; buff.text = "%s　%d:%02d" % [Game.s.buff.name, int(Game.s.buff.left) / 60, int(Game.s.buff.left) % 60] if not Game.s.buff.is_empty() else ""
	tip.text = "等魚上鉤……再按一次「釣」可以收竿" if f.state == "wait" else ("有魚上鉤！快按「釣」" if f.state == "bite" else "")
	tug_box.visible = fight
	if fight:
		_k = maxf(0.0, _k - dt * 7.0); _surge = lerpf(_surge, 1.0 if f.surge > 0.0 else 0.0, 1.0 - exp(-dt * 12.0)); _flow += dt * (0.4 + _k * 2.4); var m: ShaderMaterial = tug.material; m.set_shader_parameter("me", clampf(f.me, 0, 1)); m.set_shader_parameter("surge", _surge); m.set_shader_parameter("kick", _k); m.set_shader_parameter("flow", _flow); tug_fish.text = Db.FISH[f.sp].name
		tug_hint.text = "%s在衝刺，頂住！" % Db.FISH[f.sp].name if f.surge > 0.0 else "連續點擊螢幕！"; tug_hint.scale = Vector2.ONE * (1.0 + 0.05 * sin(f.t * 14.0) + _k * 0.06); tug_hint.add_theme_color_override("font_color", Color("#ffb08a") if f.surge > 0.0 else Color.WHITE)
	if bite: (edge.material as ShaderMaterial).set_shader_parameter("k", minf(1.0, f.t * 6.0)); var p := player.cam.unproject_position(f.bob.global_position + Vector3(0, 0.45, 0)); bang.position = p - Vector2(100, 210); bang.scale = Vector2.ONE * (minf(1.0, f.t * 7.0) + 0.10 * absf(sin(f.t * 13.0))); bang.rotation = sin(f.t * 22.0) * 0.06
	var pp := player.global_position; var zm := 0.36 if player.aboard else 0.18; var cm: ShaderMaterial = chart.get_node("T").material; var z: float = lerpf(marks.get_meta("z", zm), zm, 1.0 - exp(-dt * 2.0)); marks.set_meta("z", z); cm.set_shader_parameter("center", Vector2(pp.x, pp.z) / World.CHART + Vector2(0.5, 0.5)); cm.set_shader_parameter("zoom", z); chart.visible = idle; marks.queue_redraw(); _pad.queue_redraw()
func _draw_pad() -> void:
	if not player.fishing.state == "idle": return
	var on := _stick >= 0; var c := _s0 if on else Vector2(250, size.y - 235); var a := 0.75 if on else 0.30; var k := c + (_s1 - _s0).limit_length(R) if on else c
	_pad.draw_circle(c, R + 22, Color(0.02, 0.10, 0.15, a * 0.38), true, -1, true); _pad.draw_circle(c, R + 22, Color(0.85, 0.96, 1.0, a * 0.8), false, 3.0, true); _pad.draw_circle(k, 58, Color(0.88, 0.97, 1.0, a * 0.72), true, -1, true); _pad.draw_circle(k, 47, Color(0.02, 0.16, 0.22, a * 0.5), false, 3.0, true)
func _draw_marks() -> void:
	var c := marks.size * 0.5; var rad := c.x * 0.86; var z: float = marks.get_meta("z", 0.3); var pp := player.global_position; var sc := marks.size.x / (World.CHART * z)
	var put := func(w: Vector3) -> Vector2: return (Vector2(w.x - pp.x, w.z - pp.z) * sc).limit_length(rad)
	if Game.s.gear.get("mask", false):
		for s: Dictionary in player.fishing.shoals: var q: Vector2 = put.call(s.node.position); if q.length() < rad - 1.0: marks.draw_circle(c + q, 5.0, Color("#ffe27a"), true, -1, true)
	for b in world.buoys: var q: Vector2 = put.call(b.position); if q.length() < rad - 1.0: marks.draw_circle(c + q, 5.0, Ui.RED, true, -1, true)
	var h: Vector2 = c + put.call(Vector3(0, 0, World.DOCK_Z + 8.0)); marks.draw_circle(h, 11.0, Ui.PAPER, true, -1, true); marks.draw_circle(h, 11.0, Ui.INK, false, 2.5, true); marks.draw_rect(Rect2(h - Vector2(4, 4), Vector2(8, 8)), Ui.INK)
	if player.boat and not player.aboard: var q: Vector2 = c + put.call(player.boat.position); marks.draw_circle(q, 6.0, Ui.AQUA, true, -1, true); marks.draw_circle(q, 6.0, Ui.PAPER, false, 2.0, true)
	var a := player.boat.yaw if player.aboard else player.face; var f := Vector2(-sin(a), -cos(a)); var s := Vector2(-f.y, f.x); var tri := PackedVector2Array([c + f * 17.0, c - f * 11.0 + s * 11.0, c - f * 5.0, c - f * 11.0 - s * 11.0]); marks.draw_colored_polygon(tri, Color("#ff5a3c")); tri.append(tri[0]); marks.draw_polyline(tri, Color.WHITE, 2.5, true)
