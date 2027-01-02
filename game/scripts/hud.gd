class_name Hud extends Control
## In-game overlay. Touches are tracked per finger here, because Controls only ever see the first one.
signal want(id: String)
var player: Player
var world: World
var locked := false: set = _lock
var b_fish: RoundBtn; var b_jump: RoundBtn; var b_run: RoundBtn; var b_pause: RoundBtn; var b_bag: RoundBtn; var b_dive: RoundBtn; var b_sub: RoundBtn; var b_home: RoundBtn; var b_dodge: RoundBtn; var b_mate: RoundBtn; var b_charm: RoundBtn; var _charm := 0.0; var _mail: Control; var hearts: Control; var _hurt := 0.0; var _home := 0.0; var clock: Control; var _ck := ""
var btns: Array[RoundBtn] = []
var pill: PanelContainer; var pill_l: Label; var ctx := {}
var tug: ColorRect; var tug_box: Control; var tug_fish: Label; var tug_hint: Label
var edge: ColorRect; var bang: Label; var bite := false
var chart: ColorRect; var marks: Control
var money: Label; var depth: Label; var buff: Label; var step: Label; var step_box: PanelContainer; var tip: Label
var lv: Control; var gauge: Control; var cross: Control
var _touch := {} ## finger -> role
var _s0 := Vector2.ZERO; var _s1 := Vector2.ZERO; var _stick := -1; var _look := Vector2.ZERO; var _jump := false; var _money := -1; var _k := 0.0; var _surge := 0.0; var _flow := 0.0; var _pad: Control; var _hist := ""
const R := 125.0

func setup(p: Player, w: World) -> void:
	player = p; world = w; Ui.full(self); mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS
	edge = ColorRect.new(); edge.material = Mats.make("ui_edge"); edge.mouse_filter = Control.MOUSE_FILTER_IGNORE; edge.visible = false; Ui.full(edge); add_child(edge)
	_pad = Control.new(); _pad.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(_pad); add_child(_pad); _pad.draw.connect(_draw_pad)
	b_fish = _b("釣", 132); b_jump = _b("跳", 88); b_run = _b("跑", 88); b_pause = _b("", 62); b_bag = _b("背包", 62, 30); b_dive = _b("潛", 88); b_sub = _b("艇", 88); b_dive.visible = false; b_sub.visible = false; b_home = _b("回島", 62, 30); b_home.visible = false; b_mate = _b("友", 62, 34); b_mate.visible = false; b_charm = _b("符", 62, 34); b_charm.visible = false; Net.friends_changed.connect(_post); b_dodge = _b("閃", 118); b_dodge.visible = false; clock = _canvas(_draw_clock); hearts = _canvas(_draw_hearts); Game.bitten.connect(func(_n: int) -> void: _hurt = 1.0)
	cross = _canvas(_draw_cross); gauge = _canvas(_draw_gauge)
	chart = ColorRect.new(); chart.size = Vector2(236, 236); chart.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(chart)
	var ct := TextureRect.new(); ct.texture = Fx.soft("dot"); ct.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ct.size = chart.size; ct.material = Mats.make("ui_chart", {height_tex = Sea.tex}); ct.mouse_filter = Control.MOUSE_FILTER_IGNORE; ct.name = "T"; chart.color = Color.TRANSPARENT; chart.add_child(ct)
	marks = Control.new(); marks.size = chart.size; marks.mouse_filter = Control.MOUSE_FILTER_IGNORE; marks.draw.connect(_draw_marks); chart.add_child(marks)
	lv = _canvas(_draw_lv); Game.xp_gained.connect(func(_n: int) -> void: lv.queue_redraw()); money = Ui.shade(Ui.lab("", 46, Color("#fff3c4"), true)); add_child(money); depth = Ui.shade(Ui.lab("", 30, Ui.FOAM)); add_child(depth); buff = Ui.shade(Ui.lab("", 26, Color("#ffd9a8"))); add_child(buff)
	step_box = PanelContainer.new(); var sb := Ui.box(Color(Ui.PAPER, 0.93), Color(Ui.INK, 0.35), 2, 8, 30); sb.shadow_color = Color(0, 0.05, 0.08, 0.35); sb.shadow_size = 10; sb.shadow_offset = Vector2(0, 5); step_box.add_theme_stylebox_override("panel", sb); step_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(step_box); step = Ui.lab("", 30, Ui.INK, true); step_box.add_child(step)
	pill = PanelContainer.new(); var ps := Ui.box(Ui.PAPER, Ui.INK, 4, 46, 58); ps.shadow_color = Color(0, 0.05, 0.08, 0.4); ps.shadow_size = 14; ps.shadow_offset = Vector2(0, 6); ps.content_margin_top = 18; ps.content_margin_bottom = 18; pill.add_theme_stylebox_override("panel", ps); pill.mouse_filter = Control.MOUSE_FILTER_IGNORE; pill_l = Ui.lab("", 38, Ui.INK, true); pill.add_child(pill_l); add_child(pill); pill.visible = false
	tug_box = Control.new(); tug_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(tug_box); tug = ColorRect.new(); tug.size = Vector2(900, 78); tug.position = Vector2(-450, -39); tug.material = Mats.make("ui_tug", {size = Vector2(900, 78)}); tug.mouse_filter = Control.MOUSE_FILTER_IGNORE; tug_box.add_child(tug); tug_box.visible = false
	var ml := Ui.shade(Ui.lab("我", 50, Color("#ffb3c6"), true), 10); ml.position = Vector2(-525, -38); tug_box.add_child(ml); tug_fish = Ui.shade(Ui.lab("魚", 50, Color("#ffc58a"), true), 10); tug_fish.position = Vector2(468, -38); tug_box.add_child(tug_fish)
	tug_hint = Ui.shade(Ui.lab("", 48, Color.WHITE, true), 12); tug_hint.size = Vector2(900, 60); tug_hint.position = Vector2(-450, -122); tug_hint.pivot_offset = Vector2(450, 30); tug_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tug_box.add_child(tug_hint)
	bang = Ui.shade(Ui.lab("！", 190, Color("#ff3a26"), true), 26, Color(1, 0.96, 0.9, 0.95)); bang.size = Vector2(200, 220); bang.pivot_offset = Vector2(100, 200); bang.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; bang.visible = false; add_child(bang)
	tip = Ui.shade(Ui.lab("", 34, Ui.FOAM, true), 9); tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; add_child(tip)
	player.fishing.landed.connect(func(_f: Dictionary) -> void: _release()); world.layer_changed.connect(func(i: int) -> void: if player.dive == null: banner(Db.LAYERS[i].name, "水深 %d～%d 公尺" % [Db.LAYERS[i].a, Db.LAYERS[i].b])); Game.changed.connect(_texts); resized.connect(_place); _texts(); _place.call_deferred()
func _b(t: String, r: float, fs := 0) -> RoundBtn: var b := RoundBtn.new(t, r, fs); add_child(b); btns.append(b); return b
func _canvas(f: Callable) -> Control: var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(c); c.draw.connect(f); add_child(c); return c
func _place() -> void:
	var v := size; b_fish.at(Vector2(v.x - 335, v.y - 215)); b_jump.at(Vector2(v.x - 125, v.y - 165)); b_run.at(Vector2(v.x - 150, v.y - 372)); b_pause.at(Vector2(v.x - 92, 92)); b_bag.at(Vector2(v.x - 238, 92)); b_mate.at(Vector2(v.x - 384, 92)); b_home.at(Vector2(v.x - 530, 92)); b_charm.at(Vector2(v.x - 92, 238)); b_dodge.at(Vector2(255, v.y - 250))
	chart.position = Vector2(28, 28); money.position = Vector2(284, 78); depth.position = Vector2(286, 140); buff.position = Vector2(286, 224); tug_box.position = Vector2(v.x * 0.5, v.y - 105); (edge.material as ShaderMaterial).set_shader_parameter("aspect", v.x / v.y); tip.size = Vector2(v.x, 50); tip.position = Vector2(0, v.y - 120)
func _texts() -> void:
	lv.queue_redraw(); money.text = "%s 元" % Db.cash(Game.s.money); var t := Game.step_text(); if t != step.text: step.text = t
	if _money >= 0 and Game.s.money > _money: money.pivot_offset = Vector2(0, 30); var tw := create_tween(); tw.tween_property(money, "scale", Vector2.ONE * 1.25, 0.08); tw.tween_property(money, "scale", Vector2.ONE, 0.25)
	_money = Game.s.money

func _post() -> void: ## a number on 友 when somebody asked or wrote
	if _mail: _mail.queue_free(); _mail = null
	if Net.mail() > 0: _mail = Online.dot(Net.mail()); b_mate.add_child(_mail); _mail.position = Vector2(84, -6)
# ---- API used by the player, fishing and diving
func job() -> Variant: return player.dive if player.dive else player.fishing ## whoever owns the current 比力氣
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
var _ban: Array[Label] = []
func telling() -> bool: return _ban.any(func(l: Variant) -> bool: return is_instance_valid(l)) ## a big line is on the screen
func banner(t: String, sub: String) -> void:
	for l in _ban: if is_instance_valid(l): l.queue_free() # one at a time
	_ban.clear()
	var a := Ui.shade(Ui.lab(t, 88, Color.WHITE, true), 16); var b := Ui.shade(Ui.lab(sub, 38, Ui.FOAM), 10); var y := size.y * 0.30
	for l: Label in [a, b]: l.size = Vector2(size.x, 110); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.position = Vector2(0, y); y += 118.0; l.modulate.a = 0.0; add_child(l); _ban.append(l); var tw := l.create_tween(); tw.tween_property(l, "modulate:a", 1.0, 0.6); tw.tween_interval(2.4); tw.tween_property(l, "modulate:a", 0.0, 0.9); tw.tween_callback(l.queue_free)
func ink() -> void: ## 複眼烏賊: the cloud settles into a face right in front of you
	var k := size.y * 0.95; var q := Ui.tex("res://assets/textures/ink_face.png", Vector2.ZERO); q.size = Vector2.ONE * k; q.pivot_offset = q.size * 0.5; q.position = size * 0.5 - q.size * 0.5 + Vector2(randf_range(-0.18, 0.18) * size.x, -size.y * 0.04); q.modulate = Color(0.0, 0.0, 0.015, 0.0); q.scale = Vector2.ONE * 0.35; q.rotation = randf_range(-0.12, 0.12); add_child(q); move_child(q, 1); Sfx.play("ink", 0.8)
	var hz := Ui.tex("res://assets/textures/ink_face.png", Vector2.ZERO, TextureRect.STRETCH_SCALE); hz.texture = Fx.soft("dot"); hz.size = q.size * 1.9; hz.position = -q.size * 0.45; hz.show_behind_parent = true; hz.modulate = Color(1, 1, 1, 0.0); q.self_modulate = q.modulate; q.modulate = Color(1, 1, 1, 0.0); q.self_modulate.a = 1.0; hz.self_modulate = Color(0.42, 0.38, 0.54, 0.85); hz.modulate.a = 1.0; q.add_child(hz)
	var tw := q.create_tween().set_parallel(); tw.tween_property(q, "scale", Vector2.ONE * 1.12, 2.0).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT); tw.tween_property(q, "modulate:a", 0.90, 0.35); tw.tween_property(q, "modulate:a", 0.0, 1.0).set_delay(1.0); tw.chain().tween_callback(q.queue_free)
func _lock(v: bool) -> void: locked = v; if v: _release()
func _release() -> void:
	_touch.clear(); _stick = -1; _look = Vector2.ZERO; _jump = false; if pill: pill.modulate = Color.WHITE
	for b in btns: b.held = false

# ---- touch
func _input(e: InputEvent) -> void:
	if locked or not is_visible_in_tree(): return
	if e is InputEventScreenTouch:
		if e.pressed: _down(e.index, e.position)
		elif e.canceled: _drop(e.index)
		else: _up(e.index, e.position)
	elif e is InputEventScreenDrag:
		var role: String = _touch.get(e.index, "")
		if role == "stick":
			_s1 = e.position; var d := _s1 - _s0; if d.length() > R * 1.35: _s0 = _s1 - d.normalized() * R * 1.35
		elif role == "look" and e.relative.length() < 400.0: _look += e.relative
	elif e is InputEventKey and e.pressed and not e.echo: _key(e.keycode)
func _notification(w: int) -> void: ## leaving the app swallows the finger-up events
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_APPLICATION_PAUSED: _release()
func _drop(i: int) -> void: ## forget a finger without pressing anything
	var role: String = _touch.get(i, ""); _touch.erase(i)
	if role == "pill": pill.modulate = Color.WHITE
	elif role.begins_with("b"): btns[int(role.substr(1))].held = false
	if not _touch.values().has("stick"): _stick = -1
func _down(i: int, p: Vector2) -> void:
	_drop(i) # a lost finger-up must not leave the stick or a button stuck
	for b in btns:
		if b.hit(p): b.held = true; _touch[i] = "b%d" % btns.find(b); if b == b_fish: _fish_btn()
		if b.hit(p) and b == b_dodge: job().dodge()
		if b.hit(p) and b == b_jump: _jump = true
		if b.hit(p): return
	if job().state == "fight": job().tap(); _k = 1.0; _touch[i] = "tap"; return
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
		if b == b_run and player.dive == null: player.run = not player.run; Sfx.play("click")
		elif b == b_dive: Sfx.play("click"); want.emit("dive")
		elif b == b_sub: Sfx.play("click"); want.emit("sub")
		elif b == b_home: # asked twice, it sits next to the bag
			Sfx.play("click"); if _home > 0.0: _home = 0.0; want.emit("home")
			else: _home = 4.0; Game.toast.emit("再按一次「回島」，直接回到小島碼頭", "info")
		elif b == b_charm:
			Sfx.play("click"); if _charm > 0.0: _charm = 0.0; want.emit("charm")
			else: _charm = 4.0; Game.toast.emit("再按一次「符」，往船頭方向瞬移 500～1000 公尺", "info")
		elif b == b_mate: Sfx.play("click"); want.emit("friends")
		elif b == b_pause: Sfx.play("click"); want.emit("pause")
		elif b == b_bag: Sfx.play("click"); want.emit("bag")
func _fish_btn() -> void:
	if job().state == "fight": job().tap(); _k = 1.0
	elif player.dive: player.dive.press_btn()
	else: player.fishing.press()
func _act() -> void: Sfx.play("click"); player.act(ctx.id)
func _key(k: int) -> void:
	match k:
		KEY_SPACE: if job().state == "fight": job().tap(); _k = 1.0
		else: _jump = true
		KEY_F: _fish_btn()
		KEY_Q: if job().state == "fight": job().dodge()
		KEY_E: if not ctx.is_empty(): _act()
		KEY_SHIFT: player.run = not player.run
		KEY_B: want.emit("bag")
		KEY_T: want.emit("friends")
		KEY_G: if player.can_dive(): want.emit("dive")
		KEY_H: if player.can_dive() and player.aboard and not Game.s.subs.is_empty(): want.emit("sub")

func _name(b: RoundBtn, t: String) -> void: if b.text.text != t: b.text.text = t
func _process(dt: float) -> void:
	if not visible or player == null: return
	var dv := player.dive; var f: Variant = job(); var fight: bool = f.state == "fight"; var idle: bool = f.state == "idle"; ctx = {} if locked else player.context(); pill.visible = not ctx.is_empty()
	if pill.visible: if pill_l.text != ctx.text: pill_l.text = ctx.text; pill.reset_size()
	if pill.visible: pill.position = Vector2(size.x * 0.5 - pill.size.x * 0.5, size.y - 190.0)
	step_box.visible = idle and dv == null; step_box.reset_size(); step_box.position = Vector2(size.x * 0.5 - step_box.size.x * 0.5, 34); b_bag.visible = idle; lv.visible = idle
	_name(b_fish, "叉" if dv else "釣"); _name(b_jump, "浮" if dv else "跳"); _name(b_run, "潛" if dv else "跑"); b_jump.visible = idle and (dv != null or not player.aboard); b_run.visible = b_jump.visible; b_run.on = 1.0 if player.run and dv == null else 0.0
	var spot := player.can_dive(); b_dive.visible = spot; b_sub.visible = spot and player.aboard and not Game.s.subs.is_empty()
	if spot: b_dive.at(b_run.center() if player.aboard else Vector2(size.x - 566, size.y - 150)); b_sub.at(b_jump.center()); b_dive.modulate.a = 1.0 if player.dive_ok(-1) == "" else 0.5; b_sub.modulate.a = 1.0 if player.dive_ok(0) == "" else 0.5
	_hurt = maxf(0.0, _hurt - dt * 1.4); b_dodge.visible = fight and f.tug.danger; if b_dodge.visible: var hot: bool = f.tug.hit_in > 0.0; var ok: bool = hot and f.tug.hit_in <= Tug.SAFE; b_dodge.glow = 1.0 if ok else 0.0; b_dodge.modulate.a = 0.45 if f.tug.cool > 0.0 else 1.0; b_dodge.tint(Color("#fff0b0") if ok else (Color("#ff9a7a") if hot else Color(0.80, 0.94, 1.0)), Color(0.85, 0.42, 0.04, 0.92) if ok else (Color(0.55, 0.06, 0.05, 0.85) if hot else Color(0.02, 0.10, 0.15, 0.62)))
	hearts.visible = (idle and (Game.s.hearts or Game.s.hp < Game.max_hp())) or b_dodge.visible; if hearts.visible: hearts.queue_redraw()
	_home = maxf(0.0, _home - dt); b_home.visible = idle and player.away(); b_home.glow = 1.0 if _home > 0.0 else 0.0; if not b_home.visible: _home = 0.0
	_charm = maxf(0.0, _charm - dt); b_mate.visible = idle and Net.named(); b_home.at(Vector2(size.x - (530.0 if Net.named() else 384.0), 92)); b_charm.visible = idle and dv == null and player.aboard and Game.s.charms > 0; b_charm.glow = 1.0 if _charm > 0.0 else 0.0
	var ck := Game.clock_text(); clock.visible = idle; if ck != _ck: _ck = ck; clock.queue_redraw()
	var can: bool = dv.armed() if dv else (player.aboard and Game.s.rod >= 0 and player.boat != null and Sea.depth(player.boat.position.x, player.boat.position.z) >= Fishing.MIN_DEPTH); b_fish.modulate.a = lerpf(b_fish.modulate.a, 1.0 if can or not idle else 0.55, 1.0 - exp(-dt * 8.0)); if dv: b_fish.glow = 1.0 if idle and not dv.aim.is_empty() else 0.0
	elif not bite: b_fish.glow = 0.0
	depth.text = _place_text(dv); buff.text = "%s　%d:%02d" % [Game.s.buff.name, int(Game.s.buff.left) / 60, int(Game.s.buff.left) % 60] if not Game.s.buff.is_empty() else ""; if Game.s.xp2 > 0.0: buff.text += ("\n" if buff.text != "" else "") + "雙倍經驗　%d:%02d" % [int(Game.s.xp2) / 60, int(Game.s.xp2) % 60]
	if Game.rotten() > 0: buff.text += ("\n" if buff.text != "" else "") + "背包裡有東西爛掉了！"
	buff.position.y = depth.position.y + depth.get_minimum_size().y + 4.0; money.visible = idle; depth.visible = idle; buff.visible = idle
	tip.text = "" if dv and (dv.age > 9.0 or not idle) else (("按住「潛」往下、「浮」往上，準心對到生物就按「叉」" if dv.age < 5.0 else "游到垃圾或寶箱旁邊，會自動撿起來") if dv else ("等魚上鉤……再按一次「釣」可以收竿" if f.state == "wait" else ("有魚上鉤！快按「釣」" if f.state == "bite" else ""))); tip.position.y = size.y - (272.0 if dv else 120.0)
	tug_box.visible = fight; cross.visible = dv != null; gauge.visible = dv != null; if dv: cross.queue_redraw(); gauge.queue_redraw()
	if fight:
		_k = maxf(0.0, _k - dt * 7.0); _surge = lerpf(_surge, 1.0 if f.surge > 0.0 else 0.0, 1.0 - exp(-dt * 12.0)); _flow += dt * (0.4 + _k * 2.4); var m: ShaderMaterial = tug.material; m.set_shader_parameter("me", clampf(f.me, 0, 1)); m.set_shader_parameter("surge", _surge); m.set_shader_parameter("kick", _k); m.set_shader_parameter("flow", _flow); tug_fish.text = Db.FISH[f.sp].name if Db.FISH.has(f.sp) else "？"
		var bite_: bool = f.tug.hit_in > 0.0; tug_hint.text = ("快按「閃」！" if f.tug.hit_in <= Tug.SAFE else "牠要咬過來了……") if bite_ else "沉甸甸的……好像不是魚" if not Db.FISH.has(f.sp) else "%s在衝刺，頂住！" % Db.FISH[f.sp].name if f.surge > 0.0 else ("力氣差太多了，拚命點！" if f.tug.edge() > 1.5 else "連續點擊螢幕！"); tug_hint.scale = Vector2.ONE * (1.0 + 0.05 * sin(f.t * 14.0) + _k * 0.06); tug_hint.add_theme_color_override("font_color", Color("#ff7a5c") if bite_ else (Color("#ffb08a") if f.surge > 0.0 else Color.WHITE))
	if bite: (edge.material as ShaderMaterial).set_shader_parameter("k", minf(1.0, f.t * 6.0)); var p := player.cam.unproject_position(f.bob.global_position + Vector3(0, 0.45, 0)); bang.position = p - Vector2(100, 210); bang.scale = Vector2.ONE * (minf(1.0, f.t * 7.0) + 0.10 * absf(sin(f.t * 13.0))); bang.rotation = sin(f.t * 22.0) * 0.06
	else: var pk: float = smoothstep(0.3, 1.0, dv.press) * (0.8 + 0.2 * sin(dv.age * 6.0)) if dv else 0.0; pk = maxf(pk, _hurt * 1.5); edge.visible = pk > 0.01; if edge.visible: (edge.material as ShaderMaterial).set_shader_parameter("k", pk)
	var pp := player.global_position; var far := smoothstep(300.0, 1300.0, Vector2(pp.x, pp.z).length()); var want_z := 230.0 if dv else (lerpf(340.0, 900.0, far) if player.aboard else 170.0); var z: float = lerpf(marks.get_meta("z", want_z), want_z, 1.0 - exp(-dt * 2.0)); marks.set_meta("z", z); var cm: ShaderMaterial = chart.get_node("T").material; cm.set_shader_parameter("center", Vector2(pp.x, pp.z)); cm.set_shader_parameter("span", z); var bl := smoothstep(1790.0, 1870.0, dv.depth()) * (1.0 - smoothstep(3170.0, 3260.0, dv.depth())) if dv else world.dead; marks.set_meta("blind", bl); cm.set_shader_parameter("blind", bl); chart.visible = idle; marks.queue_redraw(); _pad.queue_redraw()
func _place_text(dv: Dive) -> String:
	if dv: return "%s　海底 %d 公尺" % [Db.LAYERS[Db.layer_of(dv.depth())].short, int(-Sea.floor_y(dv.pos.x, dv.pos.z))]
	if not player.aboard: return "小島渡劫臺" if player.near(World.ALTAR, 5.0) else ("獵魚公會" if player.near(World.GUILD, 6.5) else ("水族館" if world._aq > 0 and player.near(World.AQUA, 7.5) else ("壽司店" if world._su >= 0 and player.near(World.SUSHI, 6.5) else ("%s的島" % Crew.host_name() if Crew.visiting() else "近海區小島"))))
	return "%s　水深 %d 公尺" % [Db.LAYERS[world.layer].short, int(Sea.depth(player.global_position.x, player.global_position.z))] + ("\n離岸太遠，航速剩 %d%%" % int(player.boat.pace * 100.0) if player.boat.pace < 0.97 else "")
func _draw_lv() -> void: ## 人物等級
	var t := Game.lv_text(); var k := clampf(Game.s.xp / float(Db.xp_need(Game.s.lv)), 0.0, 1.0); var w := Ui.bold().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x; var x := 286.0 + w + 18.0
	lv.draw_string_outline(Ui.bold(), Vector2(286, 66), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 9, Color(0, 0.07, 0.11, 0.75)); lv.draw_string(Ui.bold(), Vector2(286, 66), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#a8f4ff"))
	lv.draw_style_box(Ui.box(Color(0.01, 0.08, 0.12, 0.72), Color(0.85, 0.96, 1.0, 0.75), 2, 9, 0), Rect2(x, 44, 210, 18)); if k > 0.03: lv.draw_style_box(Ui.box(Color("#5fe0f2"), Color.TRANSPARENT, 0, 6, 0), Rect2(x + 4, 48, 202.0 * k, 10))
func _draw_clock() -> void: ## sun or moon with the time of day, under the chart
	var h: float = Game.s.clock; var c := Vector2(62, 300); var o := Color(0, 0.07, 0.11, 0.75); clock.draw_style_box(Ui.box(Color(0.01, 0.08, 0.12, 0.62), Color(0.85, 0.96, 1.0, 0.45), 2, 26, 0), Rect2(30, 274, 232, 52))
	if h >= 5.0 and h < 19.0:
		var k := Color("#ffd45a") if h >= 7.0 and h < 17.5 else Color("#ff9a4a"); clock.draw_circle(c, 10.0, k, true, -1, true); for i in 8: var d := Vector2.from_angle(i * PI * 0.25); clock.draw_line(c + d * 13.5, c + d * 18.5, k, 3.0, true)
	else:
		clock.draw_circle(c, 14.5, Color("#dfe9ff"), true, -1, true)
		for q: Array in [[Vector2(-5, -3), 3.2], [Vector2(3, 5), 2.5], [Vector2(4, -5), 1.8]]: clock.draw_circle(c + q[0], q[1], Color("#a9b8d8"), true, -1, true)
	clock.draw_string_outline(Ui.bold(), Vector2(92, 310), _ck, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, 7, o); clock.draw_string(Ui.bold(), Vector2(92, 310), _ck, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Ui.FOAM)
static func heart(c: Vector2, r: float) -> PackedVector2Array:
	var p := PackedVector2Array(); for i in 28: var a := TAU * i / 28.0; p.append(c + Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) * r / 16.0)
	return p
func _draw_hearts() -> void: ## 愛心: under the clock, or above the bar while something bites back. Around 閃 a ring closes in on the moment to press
	var n := Game.max_hp(); var hp: int = Game.s.hp; var fight: bool = b_dodge.visible; var st := 50.0 if fight else 42.0; var r := 19.0 if fight else 16.0; var at := Vector2(size.x * 0.5 - (n - 1) * st * 0.5, size.y - 268.0) if fight else Vector2(54, 358)
	for i in n:
		var c := at + Vector2(i * st, 0); var k := r * (1.0 + (0.5 * _hurt if i == hp else 0.0)); hearts.draw_colored_polygon(heart(c, k + 5.0), Color(0, 0.05, 0.08, 0.72)); hearts.draw_colored_polygon(heart(c, k), Color("#ff4a5e") if i < hp else (Color("#ffffff") if i == hp and _hurt > 0.55 else Color(0.35, 0.42, 0.46, 0.75)))
		if i < hp: hearts.draw_circle(c + Vector2(-k * 0.42, -k * 0.34), k * 0.17, Color(1, 1, 1, 0.75), true, -1, true)
	if not fight or job().tug == null: return
	var tg: Tug = job().tug; if tg.boss(): for i in int(Db.FISH[tg.sp].boss): var q := Vector2(size.x * 0.5 + (i - (int(Db.FISH[tg.sp].boss) - 1) * 0.5) * 44.0, size.y - 318.0); var on := i < tg.segs; var dm := PackedVector2Array([q + Vector2(0, -15), q + Vector2(12, 0), q + Vector2(0, 15), q + Vector2(-12, 0)]); hearts.draw_colored_polygon(dm, Color("#ff5a3c") if on else Color(0.2, 0.25, 0.28, 0.8)); dm.append(dm[0]); hearts.draw_polyline(dm, Color.WHITE, 2.5, true)
	if tg.hit_in > 0.0: var c := b_dodge.center(); var u := clampf(tg.hit_in / Tug.WARN, 0.0, 1.0); var ok := tg.hit_in <= Tug.SAFE; hearts.draw_arc(c, b_dodge.r * (1.0 + 1.5 * u), 0.0, TAU, 64, Color("#ffe27a") if ok else Color("#ff5a3c"), 11.0 if ok else 7.0, true); hearts.draw_arc(c, b_dodge.r * (1.0 + 1.5 * Tug.SAFE / Tug.WARN), 0.0, TAU, 64, Color(1, 1, 1, 0.45), 3.0, true)
func _draw_gauge() -> void: ## 水壓: how deep we are against what the body or the hull can take
	var dv := player.dive; if dv == null or dv.state != "idle": return
	var w := 520.0; var x := size.x * 0.5 - w * 0.5 + 50.0; var y := 62.0; var u := clampf(dv.depth() / (dv.limit * 1.25), 0.0, 1.0); var over: bool = dv.depth() > dv.limit; var c := Color("#5fe0f2") if not over else Color("#ff5a3c"); var o := Color(0, 0.07, 0.11, 0.8)
	gauge.draw_style_box(Ui.box(Color(0.01, 0.07, 0.11, 0.72), Color(0.85, 0.96, 1.0, 0.75), 2, 12, 0), Rect2(x, y, w, 24)); if u > 0.02: gauge.draw_style_box(Ui.box(c, Color.TRANSPARENT, 0, 8, 0), Rect2(x + 5, y + 5, (w - 10) * u, 14))
	var lx := x + 5 + (w - 10) / 1.25; gauge.draw_line(Vector2(lx, y - 8), Vector2(lx, y + 32), Color("#ff8a5c"), 4.0)
	for s: Array in [["深度 %d 公尺" % int(dv.depth()), x, Ui.FOAM], ["耐壓 %d 公尺" % int(dv.limit), lx - 92.0, Color("#ffc58a")]]: gauge.draw_string_outline(Ui.bold(), Vector2(s[1], y - 14), s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 27, 8, o); gauge.draw_string(Ui.bold(), Vector2(s[1], y - 14), s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 27, s[2])
	if dv.press > 0.02: var q := "水壓 %d%%" % int(dv.press * 100.0); gauge.draw_style_box(Ui.box(Color(0.01, 0.07, 0.11, 0.72), Color("#ff8a5c"), 2, 10, 0), Rect2(x, y + 44, w, 18)); gauge.draw_style_box(Ui.box(Color("#ff5a3c"), Color.TRANSPARENT, 0, 7, 0), Rect2(x + 4, y + 48, maxf((w - 8) * dv.press, 12.0), 10)); gauge.draw_string_outline(Ui.bold(), Vector2(x + w + 16, y + 62), q, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, 8, o); gauge.draw_string(Ui.bold(), Vector2(x + w + 16, y + 62), q, HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("#ffb08a"))
func _draw_cross() -> void:
	var dv := player.dive; if dv == null or dv.state != "idle" or not dv.armed(): return
	var c := size * 0.5; var on := not dv.aim.is_empty(); var col := Color(1.0, 0.86, 0.42, 0.95) if on else Color(0.88, 0.98, 1.0, 0.6); cross.draw_circle(c, 5.0, col, true, -1, true)
	for i in 4: var d := Vector2.from_angle(i * PI * 0.5); cross.draw_line(c + d * 20.0, c + d * 36.0, Color(0, 0.05, 0.08, 0.5), 7.0, true); cross.draw_line(c + d * 20.0, c + d * 36.0, col, 3.5, true)
	if on:
		var q := player.cam.unproject_position(dv.aim.pos); var r := clampf(620.0 * dv.aim.sc / player.cam.global_position.distance_to(dv.aim.pos), 44.0, 230.0); var a := dv.age * 1.4
		for i in 4: cross.draw_arc(q, r, a + i * PI * 0.5, a + i * PI * 0.5 + 0.9, 14, col, 4.0, true)
		var t: String = Db.info(dv.aim.sp).name if dv.aim.has("item") or Game.s.best.has(dv.aim.sp) else "？？？"; var tw := Ui.bold().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x; var at := q + Vector2(-tw * 0.5, r + 42.0); cross.draw_string_outline(Ui.bold(), at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 9, Color(0, 0.06, 0.1, 0.8)); cross.draw_string(Ui.bold(), at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#fff3c4"))
func _draw_pad() -> void:
	if job().state != "idle": return
	var on := _stick >= 0; var c := _s0 if on else Vector2(250, size.y - 235); var a := 0.75 if on else 0.30; var k := c + (_s1 - _s0).limit_length(R) if on else c
	_pad.draw_circle(c, R + 22, Color(0.02, 0.10, 0.15, a * 0.38), true, -1, true); _pad.draw_circle(c, R + 22, Color(0.85, 0.96, 1.0, a * 0.8), false, 3.0, true); _pad.draw_circle(k, 58, Color(0.88, 0.97, 1.0, a * 0.72), true, -1, true); _pad.draw_circle(k, 47, Color(0.02, 0.16, 0.22, a * 0.5), false, 3.0, true)
func _draw_marks() -> void:
	var c := marks.size * 0.5; var rad := c.x * 0.86; var z: float = marks.get_meta("z", 300.0); var pp := player.global_position; var sc := marks.size.x / z
	var put := func(w: Vector3) -> Vector2: return (Vector2(w.x - pp.x, w.z - pp.z) * sc).limit_length(rad)
	if Game.s.gear.get("mask", false) and marks.get_meta("blind", 0.0) < 0.5: # in 死音盲區 the sounder shows nothing
		for s: Dictionary in player.fishing.shoals: var q: Vector2 = put.call(s.node.position); if q.length() < rad - 1.0: marks.draw_circle(c + q, 5.0, Color("#ffe27a"), true, -1, true)
	for b in world.buoys: var q: Vector2 = put.call(b.position); if q.length() < rad - 1.0: marks.draw_circle(c + q, 5.0, Ui.RED, true, -1, true)
	var h: Vector2 = c + put.call(Vector3(0, 0, World.DOCK_Z + 8.0)); marks.draw_circle(h, 11.0, Ui.PAPER, true, -1, true); marks.draw_circle(h, 11.0, Ui.INK, false, 2.5, true); marks.draw_rect(Rect2(h - Vector2(4, 4), Vector2(8, 8)), Ui.INK)
	if world._built > 0: var ho: Vector2 = put.call(World.HOUSE); if ho.length() < rad - 1.0: ho += c; var hp := PackedVector2Array([ho + Vector2(-9, 8), ho + Vector2(-9, -2), ho + Vector2(0, -11), ho + Vector2(9, -2), ho + Vector2(9, 8)]); marks.draw_colored_polygon(hp, Color("#ffcf7a")); hp.append(hp[0]); marks.draw_polyline(hp, Ui.INK, 2.5, true)
	var lu := player.fishing.lure; if lu and lu.state != "none": var lp: Vector2 = c + put.call(lu.position); marks.draw_circle(lp, 8.0 + 2.5 * sin(Sea.time * 5.0), Color("#ff5a5a") if lu.state == "trap" else Color("#f4fbff"), true, -1, true); marks.draw_circle(lp, 13.0, Color(1, 1, 1, 0.6), false, 2.0, true)
	for q: Array in [[World.GUILD, "會", Color("#ffd98a"), true], [World.AQUA, "館", Color("#9fe8ff"), world._aq > 0], [World.SUSHI, "壽", Color("#ffb0a0"), world._su >= 0]]: var gp: Vector2 = put.call(q[0]); if q[3] and gp.length() < rad - 8.0: gp += c; marks.draw_circle(gp, 13.0, q[2], true, -1, true); marks.draw_circle(gp, 13.0, Ui.INK, false, 2.0, true); marks.draw_string(Ui.bold(), gp + Vector2(-9, 7), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Ui.INK)
	var al: Vector2 = put.call(World.ALTAR); if al.length() < rad - 1.0: al += c; marks.draw_colored_polygon(PackedVector2Array([al + Vector2(0, -10), al + Vector2(8, 0), al + Vector2(0, 10), al + Vector2(-8, 0)]), Color("#7feaff")); marks.draw_polyline(PackedVector2Array([al + Vector2(0, -10), al + Vector2(8, 0), al + Vector2(0, 10), al + Vector2(-8, 0), al + Vector2(0, -10)]), Ui.INK, 2.5, true)
	if world.trench and Vector2(pp.x, pp.z).length() > Sea.DEAD - 200.0 and marks.get_meta("blind", 0.0) < 0.5: # merchants and bell towers, the nearest ones stay on the rim
		for i in Trench.SELLERS: var w := Trench.seller_at(i); if w.distance_to(Vector3(pp.x, 0, pp.z)) < 900.0: var q: Vector2 = c + put.call(w); marks.draw_circle(q, 12.0, Color("#8affb0"), true, -1, true); marks.draw_circle(q, 12.0, Ui.INK, false, 2.0, true); marks.draw_string(Ui.bold(), q + Vector2(-9, 7), "商", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Ui.INK)
		for i in Trench.TOWERS: var w := Trench.tower_at(i); if w.distance_to(Vector3(pp.x, 0, pp.z)) < 900.0: var q: Vector2 = c + put.call(w); marks.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -12), q + Vector2(9, 9), q + Vector2(-9, 9)]), Color("#ffb04a") if world.trench.left > 0.0 and world.trench.ringing == i else Color("#c9a24a")); marks.draw_circle(q + Vector2(0, 10), 3.5, Ui.INK, true, -1, true)
	if player.boat and (not player.aboard or player.dive): var q: Vector2 = c + put.call(player.boat.position); marks.draw_circle(q, 6.0, Ui.AQUA, true, -1, true); marks.draw_circle(q, 6.0, Ui.PAPER, false, 2.0, true)
	for id: int in Crew.mates: var m: Mate = Crew.mates[id]; if is_instance_valid(m) and m._seen: var q: Vector2 = c + put.call(m.at()); marks.draw_circle(q, 13.0, Color("#8affb8"), true, -1, true); marks.draw_circle(q, 13.0, Ui.INK, false, 2.0, true); marks.draw_string(Ui.bold(), q + Vector2(-9, 7), str(m.info.name).left(1), HORIZONTAL_ALIGNMENT_CENTER, 18, 17, Ui.INK)
	var a := player.dive._face if player.dive else (player.boat.yaw if player.aboard else player.face); var f := Vector2(-sin(a), -cos(a)); var s := Vector2(-f.y, f.x); var tri := PackedVector2Array([c + f * 17.0, c - f * 11.0 + s * 11.0, c - f * 5.0, c - f * 11.0 - s * 11.0]); marks.draw_colored_polygon(tri, Color("#ff5a3c")); tri.append(tri[0]); marks.draw_polyline(tri, Color.WHITE, 2.5, true)
