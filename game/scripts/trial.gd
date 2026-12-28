class_name Trial extends Node3D
## 提前渡劫 (設計稿 4): eat a 渡劫果, then stand through the lightning on the altar to force on a ring whose level is still out of reach.
## Every bolt shows a ring closing in on the body; a tap as it lands wards most of it off. The fruit decides how much the rest hurts.
signal over(win: bool)
var p: Player; var world: World
var ring := {}; var fruit := 0
var state := "eat" ## eat, storm, win, lose, end
var t := 0.0
var hp := 1.0 ## 護體
var ratio := 1.0 ## lightning against fruit; 1 = evenly matched
var total := 5; var struck := 0
var list: Array[Dictionary] = [] ## bolts still to come: at, dur, w, j (judged multiplier)
var res := {}
var col: Color; var rcol: Color
var ui: Control; var cv: Control; var title: Label; var sub: Label; var hint: Label; var white: ColorRect; var red: ColorRect
var vortex: MeshInstance3D; var ward: MeshInstance3D; var glow: OmniLight3D; var rain: CPUParticles3D; var held: Node3D; var pillar: MeshInstance3D
var _T := 0.0; var _shake := 0.0; var _hit := 1.0; var _amb := 1.5; var _done := false; var _shown := 1.0; var _said := ""
const AT := World.ALTAR + Vector3(0, 0.30, 0)
const PERFECT := 0.09 ## seconds around the moment the rings meet
const GOOD := 0.23
const EARLY := 0.45
const LATE := 0.11 ## a tap this late still counts
const HURT := {perfect = 0.12, good = 0.42, early = 0.78, miss = 1.0}
const LOAD := 1.9 ## with no taps and an evenly matched fruit the lightning is 1.9 times what the body can take

static func odds(g: int, lv: int, k: int, st := 0) -> Array: ## what the altar page says about a fruit: [text, colour]
	var x := Db.storm(g, lv, st) / float(Db.FRUITS[k].ward)
	return ["很穩，漏擋幾下也沒關係", Color("#1d8a6e")] if x <= 0.5 else (["夠用，每一下都要擋到", Color("#157a8c")] if x <= 1.0 else (["很危險，幾乎每一下都要完美", Color("#c0701c")] if x <= 2.2 else ["幾乎擋不住，換一顆更高級的吧", Ui.RED]))
func setup(pl: Player, r: Dictionary, k: int) -> void:
	p = pl; world = p.world; ring = r; fruit = k; var lv: int = Game.s.lv; ratio = Db.storm(r.g, lv, r.st) / float(Db.FRUITS[k].ward); total = Db.bolts(r.g, lv, r.st); col = Color(Db.FRUITS[k].c); rcol = Color(Db.RINGS[r.g - 1].a).lerp(Color(Db.RINGS[r.g - 1].b), 0.35); if r.g in [4, 15]: rcol = Color(Db.RINGS[r.g - 1].e)
	p.trial = self; p.velocity = Vector3.ZERO; p.run = false; p.global_position = AT; p.face = 0.0; p.rig.rotation.y = 0.0; p.rig.mode = "eat"; p.rig.speed = 0.0
	held = Mats.model("fruit%d" % (k + 1)); held.scale = Vector3.ONE * 0.24; p.rig.hand.add_child(held); held.position = Vector3(0, -0.05, -0.05)
	vortex = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(190, 190); vortex.mesh = pm; vortex.material_override = Mats.make("vortex", {noise_t = Mats.noise, col = rcol}); vortex.position = AT + Vector3(0, 40, 0); vortex.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(vortex)
	ward = MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1.30; sm.height = 2.60; sm.radial_segments = 40; sm.rings = 20; ward.mesh = sm; ward.material_override = Mats.make("ward", {noise_t = Mats.noise, col = col, k = 0.0}); ward.position = AT + Vector3(0, 0.95, 0); ward.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ward)
	glow = OmniLight3D.new(); glow.light_color = col.lightened(0.2); glow.omni_range = 6.5; glow.light_energy = 0.0; glow.position = AT + Vector3(0, 1.6, -0.9); add_child(glow)
	rain = Fx.parts("dot", [70, 120, 180][Quality.tier], 0.62, 0.022, [Color(0.75, 0.85, 1.0, 0.0), Color(0.75, 0.85, 1.0, 0.50), Color(0.75, 0.85, 1.0, 0.30)], {box = Vector3(7, 0.4, 7), dir = Vector3(0.12, -1, 0.05), spread = 1.5, v0 = 15.0, v1 = 19.0, aspect = 26.0}); rain.position = AT + Vector3(0, 7.5, 0); rain.emitting = false; add_child(rain)
	_plan(); _ui(); Sfx.music("storm"); Sfx.play("rumble", 0.8); _cam(0.0); _warm()
func _warm() -> void: ## draw everything once behind the black screen: the first bolt must not stall the frame the player is timing
	var q := Node3D.new(); add_child(q); var at := AT + Vector3(0, 1.0, 0.8); var b := MeshInstance3D.new(); b.mesh = bolt_mesh(at + Vector3(0, 1, 0), at, p.cam.global_position, 0.3, 1.0); b.material_override = Mats.make("bolt", {k = 1.0}); q.add_child(b)
	var c := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.height = 1.0; cm.cap_top = false; cm.cap_bottom = false; c.mesh = cm; c.material_override = Mats.make("ward", {noise_t = Mats.noise, k = 0.5}); c.position = at; q.add_child(c)
	for s: Dictionary in [{sphere = 0.5, spread = 180.0, g = Vector3(0, -7, 0)}]: var f := Fx.parts("spark", 8, 0.7, 0.16, [Color.WHITE, col, Color(col, 0.0)], s); f.position = at; q.add_child(f); f.emitting = true
	for r: Dictionary in Game.equipped() + [ring]: var x := RingFx.create(r.g, 0.6, true, r.st); x.position = at; q.add_child(x); x.setp("burst", 0.3); x.setp("fade", 0.5)
	for l in ["完美擋住了太早被劈中！", "渡劫成功失敗戴上換下個魚環剝離▸、"]: var t0 := _lab(l, 84, Color.WHITE, 0.4, 16); get_tree().create_timer(0.25).timeout.connect(t0.queue_free)
	rain.emitting = true; world.flash = 0.01; get_tree().create_timer(0.25).timeout.connect(q.queue_free)
func _plan() -> void:
	var at := 5.0; var dur := lerpf(1.30, 0.90, clampf((ring.g - 2) / 8.0, 0.0, 1.0)); var ws := 0.0
	for i in total:
		var pair: bool = ring.g >= 3 and (i == total - 1 or (ring.g >= 5 and i == total / 2)); if i > 0: at += 0.56 if pair else randf_range(1.35, 2.0) * dur + 0.25
		var w := 0.6 + 0.8 * i / maxf(total - 1, 1.0); ws += w; list.append({at = at, dur = dur, w = w, j = ""})
	for b in list: b.w /= ws
func _ui() -> void:
	var L := CanvasLayer.new(); L.layer = 4; add_child(L); ui = Control.new(); Ui.full(ui); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; L.add_child(ui)
	red = ColorRect.new(); red.material = Mats.make("ui_edge"); red.mouse_filter = Control.MOUSE_FILTER_IGNORE; red.visible = false; Ui.full(red); ui.add_child(red); cv = Control.new(); cv.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(cv); cv.draw.connect(_draw); ui.add_child(cv)
	title = _lab("", 120, Color.WHITE, 0.17, 18); sub = _lab("", 46, Ui.FOAM, 0.32, 12); hint = _lab("", 40, Ui.FOAM, 0.90, 12)
	white = ColorRect.new(); white.color = Color(0.86, 0.93, 1.0); white.modulate.a = 0.0; white.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(white); ui.add_child(white)
func _lab(s: String, fs: int, c: Color, y: float, o: int) -> Label:
	var l := Ui.shade(Ui.lab(s, fs, c, true), o); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.anchor_right = 1.0; l.anchor_top = y; l.anchor_bottom = y; l.offset_bottom = fs * 1.4; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; ui.add_child(l); return l

# ---- the storm
func _process(dt: float) -> void:
	_T += dt; t += dt; _shake = maxf(0.0, _shake - dt * 2.6); _hit = minf(1.0, _hit + dt * 1.7); _shown = lerpf(_shown, hp, 1.0 - exp(-dt * 9.0)); white.modulate.a = maxf(0.0, white.modulate.a - dt * 1.5)
	match state:
		"eat":
			world.storm = smoothstep(0.6, 3.4, t); if held and t > 1.35: held.queue_free(); held = null; Sfx.play("eat"); p.rig.mode = "brace"; _hit = 0.0; Sfx.play("ward", 0.6, 0.8)
			if t > 0.4: rain.emitting = t > 2.2
			if t > 3.4: _state("storm")
		"storm": _storm(dt)
		"win": world.storm = maxf(0.0, world.storm - dt * 0.55); rain.emitting = false
		"lose": world.storm = maxf(0.0, world.storm - dt * 0.35); rain.emitting = t < 1.0
	var up := smoothstep(1.35, 2.4, t) if state == "eat" else (1.0 if state == "storm" else maxf(0.0, 1.0 - t * 1.4)); var wm: ShaderMaterial = ward.material_override; wm.set_shader_parameter("k", up * (0.30 + 0.80 * _shown)); wm.set_shader_parameter("hit", _hit); glow.light_energy = up * (0.5 + 0.8 * _shown) + (1.0 - _hit) * 1.2
	var vm: ShaderMaterial = vortex.material_override; vm.set_shader_parameter("k", world.storm); vm.set_shader_parameter("flash", world.flash); vortex.visible = world.storm > 0.01; Sfx.loop("amb_storm", world.storm * 0.65)
	_cam(dt); cv.queue_redraw(); red.visible = state == "storm" and hp < 0.35; if red.visible: (red.material as ShaderMaterial).set_shader_parameter("k", (0.35 - hp) * 2.0 * (0.8 + 0.2 * sin(_T * 6.0)))
	if (state == "win" or state == "lose") and t > 3.6: hint.text = "點一下繼續"; hint.modulate.a = 0.6 + 0.4 * sin(_T * 4.0); if t > 14.0: _finish()
func _state(s: String) -> void: state = s; t = 0.0
func _storm(dt: float) -> void:
	_amb -= dt; if _amb < 0.0: _amb = randf_range(2.6, 4.2); var a := randf() * TAU; _flash_bolt(AT + Vector3(cos(a) * 60.0, 40.0, sin(a) * 60.0), AT + Vector3(cos(a + 0.3) * 75.0, -10.0, sin(a + 0.3) * 75.0), 0.5, 2.2); world.flash = maxf(world.flash, 0.30); Sfx.play("rumble", 0.45, randf_range(0.8, 1.1))
	hint.text = "光圈縮到身上的瞬間，點一下螢幕擋雷" if struck < 3 else ""
	for b in list.duplicate():
		var left: float = b.at - _T; if left <= b.dur and not b.has("on"): b.on = true; Sfx.play("charge", 0.55, 1.15 / b.dur)
		if (b.j != "" and left <= 0.0) or left <= -LATE: _strike(b); if state != "storm": return
	if list.is_empty() and t > 0.5: _win()
func tap() -> void:
	if state in ["win", "lose"]:
		if t > 1.6: _finish()
		return
	if state != "storm": return
	for b in list:
		var left: float = b.at - _T; if b.j != "" or left > EARLY: continue
		b.j = "perfect" if absf(left) <= PERFECT else ("good" if left <= GOOD else "early"); Sfx.play("tap", 0.8, 1.2 if b.j != "early" else 0.7); p.rig.kick = 1.0; if Game.settings.vibrate: Input.vibrate_handheld(14)
		return
func _strike(b: Dictionary) -> void:
	list.erase(b); struck += 1; var how: String = b.j if b.j != "" else "miss"; hp = maxf(0.0, hp - LOAD * ratio * b.w * HURT[how]); _hit = 0.0; var top := AT + Vector3(randf_range(-3, 3), 40.0, randf_range(1, 8)); var shell := AT + Vector3(0, 2.15, 0)
	if how in ["perfect", "good"]: # caught by the shell and thrown to the lightning rods
		_flash_bolt(top, shell, 1.0, 1.0); Sfx.play("ward", 1.0, 1.0 if how == "good" else 1.2)
		for i in (4 if how == "perfect" else 2): var a := PI * 0.25 + PI * 0.5 * ((i * 2 + struck) % 4 if how == "good" else i); _flash_bolt(shell - Vector3(0, 0.3, 0), World.ALTAR + Vector3(cos(a) * 2.8, 4.1, sin(a) * 2.8), 0.6, 0.45)
	else: _flash_bolt(top, AT + Vector3(0, 0.9, 0), 1.35, 1.3); _shake = 1.0; p.rig.kick = 1.0
	Sfx.play("thunder1" if struck % 2 else "thunder2", 1.0 if how != "perfect" else 0.7); world.flash = 1.0 if how == "miss" else 0.65; white.modulate.a = 0.34 if how == "miss" else 0.16; _shake = maxf(_shake, 0.45); if Game.settings.vibrate: Input.vibrate_handheld(240 if how == "miss" else 70)
	_pop({perfect = "完美！", good = "擋住了", early = "太早了", miss = "被劈中"}[how], {perfect = Color("#ffe27a"), good = Color("#a8f4ff"), early = Color("#ffb08a"), miss = Color("#ff7a5c")}[how]); var c := Fx.parts("spark", 26, 0.7, 0.16, [Color(1, 1, 1, 1), Color(col, 0.9), Color(col, 0.0)], {sphere = 0.5, v0 = 2.0, v1 = 5.0, spread = 180.0, g = Vector3(0, -7, 0), once = true}); add_child(c); c.global_position = shell; c.emitting = true; get_tree().create_timer(1.2).timeout.connect(c.queue_free)
	if hp <= 0.0: _lose()
func _flash_bolt(a: Vector3, b: Vector3, w: float, amp: float) -> void:
	var mi := MeshInstance3D.new(); mi.mesh = bolt_mesh(a, b, p.cam.global_position, w, amp); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := Mats.make("bolt", {col = Color(0.50, 0.72, 1.0).lerp(rcol, 0.45), k = 1.0}); mi.material_override = m; add_child(mi)
	var tw := mi.create_tween(); tw.tween_method(func(x: float) -> void: m.set_shader_parameter("k", (1.0 - x) * (1.0 - x) * (1.0 if x > 0.12 else 1.4)), 0.0, 1.0, 0.42); tw.tween_callback(mi.queue_free)
static func bolt_mesh(a: Vector3, b: Vector3, eye: Vector3, w: float, amp: float) -> ArrayMesh:
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var cl := PackedColorArray(); var ix := PackedInt32Array(); var runs := [[a, b, 1.0, 5]]; var n := 0; var L := a.distance_to(b)
	while n < runs.size() and n < 9:
		var q: Array = runs[n]; n += 1; var pts: Array[Vector3] = [q[0], q[1]]; var off: float = (q[0] as Vector3).distance_to(q[1]) * 0.105 * amp
		for k in q[3]:
			var o: Array[Vector3] = []; for i in pts.size() - 1: o.append(pts[i]); o.append((pts[i] + pts[i + 1]) * 0.5 + Vector3(randfn(0, 1), randfn(0, 0.35), randfn(0, 1)) * off * 0.55)
			o.append(pts[-1]); pts = o; off *= 0.52
		if n == 1: for k in 4: var i := randi_range(5, pts.size() - 9); var d := (pts[i + 4] - pts[i]).normalized() + Vector3(randf_range(-0.9, 0.9), randf_range(-0.2, 0.2), randf_range(-0.9, 0.9)); runs.append([pts[i], pts[i] + d * L * randf_range(0.08, 0.24), 0.45, 4])
		for i in pts.size():
			var tan := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); var dist := eye.distance_to(pts[i]); var s := tan.cross((eye - pts[i]).normalized()).normalized() * (0.16 + dist * 0.016) * w * lerpf(0.7, 1.0, q[2]); var al: float = q[2] * (1.0 - 0.8 * i / pts.size() if n > 1 else 1.0); v.append(pts[i] - s); v.append(pts[i] + s); uv.append(Vector2(0, 0)); uv.append(Vector2(1, 0)); cl.append(Color(1, 1, 1, al)); cl.append(Color(1, 1, 1, al))
			if i > 0: var j := v.size() - 4; ix.append_array([j, j + 1, j + 2, j + 1, j + 3, j + 2])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_COLOR] = cl; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

# ---- how it ends
func _win() -> void:
	_state("win"); hint.text = ""; res = Game.trial_win(ring); p.rig.mode = "cheer"; Sfx.music("calm"); Sfx.play("ascend"); if Game.settings.vibrate: Input.vibrate_handheld(400)
	title.text = "渡劫成功"; title.add_theme_color_override("font_color", Color("#fff0b8")); sub.text = "LV %d" % res.from; _slam(title); var l := [res.from, res.to]
	var tw := create_tween(); tw.tween_interval(0.9); tw.tween_method(func(x: float) -> void: sub.text = "LV %d  ▸  LV %d" % [l[0], int(round(x))], float(l[0]), float(l[1]), 1.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.tween_callback(func() -> void: Sfx.play("levelup"); sub.text = "LV %d  ▸  LV %d\n戴上了%s" % [l[0], l[1], Db.ring_name(ring.g, ring.st)] + ("" if res.off.is_empty() else "，換下%s" % Db.ring_name(res.off.g, res.off.st)))
	pillar = MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.5; cm.bottom_radius = 1.25; cm.height = 42.0; cm.cap_top = false; cm.cap_bottom = false; cm.radial_segments = 40; pillar.mesh = cm; var pmat := Mats.make("ward", {noise_t = Mats.noise, col = rcol.lerp(Color.WHITE, 0.35), k = 0.0}); pillar.material_override = pmat; pillar.position = AT + Vector3(0, 21, 0); add_child(pillar); var tp := create_tween(); tp.tween_method(func(x: float) -> void: pmat.set_shader_parameter("k", x), 0.0, 0.9, 0.5); tp.tween_interval(1.8); tp.tween_method(func(x: float) -> void: pmat.set_shader_parameter("k", x), 0.9, 0.0, 1.6)
	var r := RingFx.create(ring.g, 3.4, true, ring.st); add_child(r); r.position = AT + Vector3(0, 9, 0); r.setp("spin", 1.4); var tr := create_tween().set_parallel(); tr.tween_property(r, "position", AT + Vector3(0, 0.75, 0), 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); tr.tween_property(r, "scale", Vector3.ONE * 0.85, 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); tr.tween_method(func(x: float) -> void: r.setp("burst", x), 0.0, 1.0, 1.2).set_delay(1.45); tr.chain().tween_callback(func() -> void: r.setp("burst", 0.0); r.setp("spin", 0.2)); p.ring_show = 8.0
func _lose() -> void:
	_state("lose"); hint.text = ""; list.clear(); var gone := Game.trial_lose(ring); res = {gone = gone}; p.rig.mode = "kneel"; Sfx.music("calm"); Sfx.play("lost"); if Game.settings.vibrate: Input.vibrate_handheld(500)
	title.text = "渡劫失敗"; title.add_theme_color_override("font_color", Color("#ffb4a0")); _slam(title); var names: Array[String] = []
	for i in gone.size():
		var g: Dictionary = gone[i]; names.append(Db.ring_label(g)); var r := RingFx.create(g.g, 0.75, true, g.st); add_child(r); r.position = AT + Vector3(0, 0.35 + 0.22 * (i % 5), 0); var a := TAU * i / gone.size() + 0.6; var tr := create_tween(); tr.tween_interval(0.7 + i * 0.38); tr.tween_callback(func() -> void: Sfx.play("shatter", 0.9, randf_range(0.9, 1.15)); _burst(r.position, Color(Db.RINGS[g.g - 1].e))); tr.set_parallel(); tr.tween_property(r, "position", r.position + Vector3(cos(a) * 1.7, 1.5, sin(a) * 1.7), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); tr.tween_property(r, "rotation", Vector3(1.4, a, 0.8), 0.8); tr.tween_method(func(x: float) -> void: r.setp("fade", x), 1.0, 0.0, 0.8); tr.chain().tween_callback(r.queue_free)
	sub.text = "%d 個魚環被剝離了\n%s" % [gone.size(), "、".join(names)]
func _burst(at: Vector3, c: Color) -> void: var q := Fx.parts("spark", 30, 1.0, 0.13, [Color(1, 1, 1, 1), c, Color(c, 0.0)], {sphere = 0.7, v0 = 1.2, v1 = 3.6, spread = 180.0, g = Vector3(0, -4, 0), once = true}); add_child(q); q.position = at; q.emitting = true; get_tree().create_timer(1.6).timeout.connect(q.queue_free)
func _slam(l: Label) -> void: l.modulate.a = 0.0; l.pivot_offset = Vector2(ui.size.x * 0.5, 80); l.scale = Vector2.ONE * 1.7; var tw := create_tween().set_parallel(); tw.tween_property(l, "modulate:a", 1.0, 0.2); tw.tween_property(l, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _pop(s: String, c: Color) -> void:
	var l := _lab(s, 84, c, 0.0, 16); l.anchor_right = 0.0; l.autowrap_mode = TextServer.AUTOWRAP_OFF; l.size = Vector2(500, 110); l.pivot_offset = l.size * 0.5; l.position = _mid() + Vector2(-250 + (260 if struck % 2 else -260), -210); l.scale = Vector2.ONE * 0.5; var tw := l.create_tween(); tw.tween_property(l, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(0.35); tw.tween_property(l, "modulate:a", 0.0, 0.35); tw.tween_callback(l.queue_free)
func _finish() -> void:
	if _done: return
	_done = true; over.emit(state == "win")
func close() -> void: ## hand the island back
	world.storm = 0.0; world.flash = 0.0; p.trial = null; p._snap = true; p.yaw = PI; p.pitch = -0.15; p.rig.mode = "idle"; if held: held.queue_free()
	queue_free()

# ---- view and touch
func _mid() -> Vector2: return p.cam.unproject_position(AT + Vector3(0, 0.95, 0))
func _cam(dt: float) -> void:
	var near := 1.0 - smoothstep(1.2, 3.0, _T); var win := smoothstep(0.0, 2.0, t) if state == "win" else 0.0; var a := -PI * 0.5 + sin(_T * 0.23) * 0.16; var d := lerpf(lerpf(4.5, 2.5, near), 4.9, win); var j := Vector3(sin(_T * 47.0), cos(_T * 41.0), sin(_T * 37.0)) * 0.07 * _shake * _shake
	p.cam.global_position = AT + Vector3(cos(a) * d, lerpf(0.75, 1.25, near), sin(a) * d) + j; p.cam.look_at(AT + Vector3(0, lerpf(lerpf(1.95, 1.05, near), 1.75, win), 0) + j * 0.5); p.cam.fov = lerpf(66.0, 50.0, near)
func _input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_SPACE): tap()
func _draw() -> void:
	if hint.text != "": var hw := Ui.bold().get_string_size(hint.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 70.0; cv.draw_style_box(Ui.box(Color(0.01, 0.06, 0.11, 0.72), Color(0.85, 0.96, 1.0, 0.4), 2, 34, 0), Rect2(cv.size.x * 0.5 - hw * 0.5, hint.position.y - 6.0, hw, 68))
	if state != "storm" and not (state == "eat" and t > 2.4): return
	var w := 640.0; var x := cv.size.x * 0.5 - w * 0.5; var y := 74.0; var o := Color(0, 0.05, 0.10, 0.8); var c := col.lerp(Color.WHITE, 0.15) if hp > 0.35 else Color("#ff6a4c")
	cv.draw_style_box(Ui.box(Color(0.01, 0.06, 0.11, 0.75), Color(0.85, 0.96, 1.0, 0.8), 3, 15, 0), Rect2(x, y, w, 34)); if _shown > 0.02: cv.draw_style_box(Ui.box(c, Color.TRANSPARENT, 0, 10, 0), Rect2(x + 6, y + 6, (w - 12) * _shown, 22))
	for s: Array in [["護體", Vector2(x - 96, y + 32), 40], ["第 %d 道／共 %d 道" % [mini(struck + 1, total), total], Vector2(x + w * 0.5 - 125, y - 16), 34]]: cv.draw_string_outline(Ui.bold(), s[1], s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s[2], 10, o); cv.draw_string(Ui.bold(), s[1], s[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s[2], Ui.FOAM)
	var m := _mid(); var r0 := cv.size.y * 0.165; if state != "storm": return
	cv.draw_arc(m, r0, 0, TAU, 72, Color(0.9, 0.98, 1.0, 0.55), 4.0, true)
	for b in list:
		var left: float = b.at - _T; if left > b.dur or b.j != "": continue
		var u := clampf(left / b.dur, 0.0, 1.0); var hot := absf(left) <= GOOD; var k := Color("#ffe27a") if hot else Color(0.62, 0.86, 1.0); k.a = smoothstep(1.0, 0.75, u); var r := r0 * (1.0 + 1.9 * u); cv.draw_arc(m, r, 0, TAU, 96, Color(0, 0.04, 0.10, 0.45 * k.a), 20.0 if hot else 13.0, true); cv.draw_arc(m, r, 0, TAU, 96, k, 12.0 if hot else 7.0, true)
		for i in 4: var d := Vector2.from_angle(i * PI * 0.5 + _T * 1.5); cv.draw_colored_polygon(PackedVector2Array([m + d * (r - 4.0), m + d * (r + 34.0) + d.orthogonal() * 15.0, m + d * (r + 34.0) - d.orthogonal() * 15.0]), k)
