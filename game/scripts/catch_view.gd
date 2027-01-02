class_name CatchView extends Control
## 釣到之後: fish with its ring, 名字 bottom left, round 收 / 剝離 on the right, then 剝離成功 with the ring set beside the fish.
signal done
var fish := {}
var show: Showcase
var b1: RoundBtn; var b2: RoundBtn
var head: VBoxContainer; var ok: Label; var okx: Label; var white: ColorRect
var ring := {}
var kind := "fish" ## fish, junk or chest
var sub_l: Label; var left := 1.0 ## 美人魚: how much of her is still whole
var _tear := 0.0; var _slap := 0.0
func setup(f: Dictionary) -> void:
	fish = f; kind = "junk" if f.has("junk") else ("chest" if f.has("chest") else "fish"); Ui.full(self); process_mode = Node.PROCESS_MODE_ALWAYS; mouse_filter = Control.MOUSE_FILTER_STOP; var mut: int = f.get("mut", 0)
	show = Showcase.new(); Ui.full(show); add_child(show); var nm := ""; var line2 := ""
	match kind:
		"junk": show.model("junk_" + f.junk); nm = Db.JUNK[f.junk].name; line2 = Db.JUNK[f.junk].desc + ("" if not f.has("organ") else ("\n泡進福馬林罐了，不會腐爛。" if f.jar else "\n沒有福馬林罐，5 分鐘後就會爛掉。"))
		"chest": show.model("chest%d" % f.chest if not f.get("coffin", false) else "coffin"); var c: Dictionary = Db.CHESTS[f.chest - 1] if not f.get("coffin", false) else Db.COFFIN; nm = c.name; line2 = c.desc
		_: show.fish(f.sp, f.g if f.ring else 0, false, false, mut); nm = Db.FISH[f.sp].name; line2 = "%.1f 公分　%s" % [f.cm, Db.RINGS[f.g - 1].name]
	show.cam.position = Vector3(0.10, 0.30, 3.45); show.cam.look_at(Vector3(0.10, -0.02, 0)); show.bg.set_shader_parameter("rays", 0.75)
	head = VBoxContainer.new(); head.add_theme_constant_override("separation", 2); head.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(head); var tags := HBoxContainer.new(); tags.add_theme_constant_override("separation", 14); head.add_child(tags)
	for t: Array in [["魔王", kind == "fish" and Db.FISH[f.sp].has("boss"), Color("#7a0f14")], [Db.mut_tag(mut), mut > 0, Color(Db.MUTS[mut].c).darkened(0.55)], ["新發現", f.get("new", false), Ui.RED], ["跨級", f.get("cross", false), Color("#7148ab")], ["+%d 經驗" % f.get("xp", 0), f.get("xp", 0) > 0, Ui.RED], ["最大紀錄", f.get("record", false) and not f.get("new", false), Ui.RED]]:
		if t[1]: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.box(t[2], Color.TRANSPARENT, 0, 8, 16)); p.add_child(Ui.lab(t[0], 30, Ui.PAPER, true)); tags.add_child(p)
	sub_l = Ui.shade(Ui.lab(line2, 40, Ui.FOAM), 8); head.add_child(Ui.shade(Ui.lab(nm, 104, Color.WHITE, true), 14)); head.add_child(sub_l)
	ok = Ui.shade(Ui.lab("剝離成功", 104, Color("#fff6d8"), true), 16); ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ok.modulate.a = 0.0; add_child(ok); okx = Ui.shade(Ui.lab("", 42, Ui.FOAM, true), 10); okx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; okx.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); okx.offset_top = 0.0; okx.offset_bottom = 56.0; ok.add_child(okx)
	b1 = RoundBtn.new("收", 104, 0, true); b2 = RoundBtn.new({fish = "剝離", junk = "分解", chest = "收下"}[kind], 138, 0, true); add_child(b1); add_child(b2); b1.tapped.connect(_b1); b2.tapped.connect(_b2); if kind == "junk" and Db.JUNK[f.junk].has("keep"): b2.visible = false; b2.enabled = false
	if kind == "chest": b1.visible = false; b1.enabled = false; b2.enabled = false; b2.modulate.a = 0.0; _open()
	white = ColorRect.new(); white.color = Color(0.85, 1, 1); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(white); add_child(white); create_tween().tween_property(white, "modulate:a", 0.0, 0.45)
	if kind == "fish" and f.sp == "voice": _laugh()
	resized.connect(_place); _place.call_deferred(); Sfx.play("record" if f.get("new", false) else ("clank" if f.get("junk", "") in ["can", "tire"] else "catch"))
	show.pivot.scale = Vector3.ONE * 0.6; create_tween().tween_property(show.pivot, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _laugh() -> void: ## 借音鰩 goes on with the voices of others
	await get_tree().create_timer(1.2).timeout; while is_inside_tree() and ring.is_empty(): Sfx.play("shriek" if randf() < 0.5 else "clown", 0.7); await get_tree().create_timer(randf_range(4.5, 7.0)).timeout
func _place() -> void:
	var v := size; b1.at(Vector2(v.x - 250, v.y * 0.36)); b2.at(Vector2(v.x - 300, v.y * 0.64)); head.reset_size(); head.position = Vector2(96, v.y - head.size.y - 84.0); ok.size = Vector2(v.x, 130); ok.position = Vector2(0, v.y * 0.76); ok.pivot_offset = ok.size * 0.5
func _b1() -> void:
	if not ring.is_empty(): Game.toggle_equip(ring.id); Sfx.play("equip"); Game.toast.emit("%s裝備完成，%s +%.1f%%" % [Db.RINGS[ring.g - 1].name, Db.STATS[Db.FISH[ring.sp].stat].name, Db.ring_value(ring)], "good"); Game.save_game()
	_leave()
func _b2() -> void:
	if kind == "junk" and ok.modulate.a < 0.01: _break()
	elif kind != "fish": _leave()
	elif ring.is_empty(): _peel()
	else: _leave()
func _peel() -> void:
	ring = Game.peel(fish); if ring.is_empty(): return
	okx.text = "%s　+%d 經驗%s" % [Db.RINGS[ring.g - 1].name, ring.xp, "" if Game.can_wear(ring) else "　要 LV %d 才能穿戴" % Db.ring_lv(ring.g)]; Game.save_game(); b1.enabled = false; b2.enabled = false; Sfx.play("peel"); show.hold = true; var r := show.ring; var tw := create_tween().set_parallel()
	for b in [b1, b2]: tw.tween_property(b, "modulate:a", 0.0, 0.2)
	tw.tween_property(head, "modulate:a", 0.0, 0.3); tw.tween_property(show, "yaw", 0.0, 0.5); tw.tween_method(func(k: float) -> void: r.setp("burst", k), 0.0, 1.0, 0.85); tw.tween_property(r, "scale", Vector3.ONE * 0.76, 0.7).set_trans(Tween.TRANS_CUBIC); tw.tween_property(show.item, "scale", show.item.scale * 0.82, 0.7); r.setp("spin", 1.6)
	tw.chain().tween_callback(func() -> void: white.modulate.a = 0.55; if Game.settings.vibrate: Input.vibrate_handheld(60)); tw.chain().tween_property(white, "modulate:a", 0.0, 0.5); tw.tween_property(r, "position", Vector3(0.62, 0.10, 0), 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(r, "rotation", Vector3(1.25, 0, 0.0), 0.75); tw.tween_property(r, "scale", Vector3.ONE * 0.40, 0.75); tw.tween_property(show.item, "position", Vector3(-0.55, 0.08, 0), 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ok.scale = Vector2.ONE * 1.5; tw.tween_property(ok, "modulate:a", 1.0, 0.25); tw.tween_property(ok, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await tw.finished; r.setp("spin", 0.12); r.setp("burst", 0.0); var full: bool = Game.s.equip.size() >= Db.EQUIP_MAX or not Game.can_wear(ring); b1.text.text = "裝備"; b1.text.add_theme_font_size_override("font_size", 46); b2.text.text = "收下"; var t2 := create_tween().set_parallel(); if not full: t2.tween_property(b1, "modulate:a", 1.0, 0.2); b1.enabled = true
	t2.tween_property(b2, "modulate:a", 1.0, 0.2); b2.enabled = true
func _process(dt: float) -> void: ## 美人魚: 離開水會撕扯自己
	if kind != "fish" or fish.sp != "mermaid" or not ring.is_empty() or not b1.enabled or show.item == null: return
	_tear += dt; _slap -= dt; var k := smoothstep(0.7, 1.6, _tear); show.item.rotation = Vector3(sin(_tear * 13.0) * 0.16, sin(_tear * 9.0) * 0.13, sin(_tear * 17.0) * 0.10) * k; left = 1.0 - 0.5 * clampf((_tear - 1.2) / 8.0, 0.0, 1.0); fish.k = snappedf(left, 0.01)
	sub_l.text = "離開水之後，牠一直在撕扯自己！　魚身剩 %d%%" % int(round(left * 100.0)); sub_l.add_theme_color_override("font_color", Color("#ffb08a"))
	if _slap < 0.0 and _tear > 0.9:
		_slap = randf_range(0.55, 0.95); Sfx.play("thrash", 0.8, randf_range(0.85, 1.1)); if randf() < 0.3: Sfx.play("cry2", 0.35, 1.25)
		var c := Fx.parts("drop", 14, 1.3, 0.05, [Color(0.55, 0.75, 0.70, 0.95), Color(0.35, 0.50, 0.46, 0.0)], {add = false, sphere = 0.28, v0 = 0.6, v1 = 1.7, spread = 90.0, g = Vector3(0, -1.6, 0), once = true}); show.pivot.add_child(c); c.emitting = true; get_tree().create_timer(1.6).timeout.connect(c.queue_free)
func _done(title: String, text: String) -> void: ## the big line for 分解 and 寶箱
	ok.text = title; okx.text = text; ok.scale = Vector2.ONE * 1.5; var tw := create_tween().set_parallel(); tw.tween_property(head, "modulate:a", 0.0, 0.25); tw.tween_property(ok, "modulate:a", 1.0, 0.25); tw.tween_property(ok, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _break() -> void: ## 分解
	var got := Game.break_junk(fish.junk); b1.enabled = false; b2.enabled = false; Sfx.play("build", 0.8, 1.3); white.modulate.a = 0.4; create_tween().tween_property(white, "modulate:a", 0.0, 0.4); create_tween().tween_property(b1, "modulate:a", 0.0, 0.2); var x := 0; var old := show.item; old.visible = false; _done("分解完成", Db.mats_text(got))
	for m: String in got: var n := Mats.unit("mat_" + m); show.pivot.add_child(n); n.position = Vector3((x - (got.size() - 1) * 0.5) * 0.95, 0.06, 0); n.rotation = Vector3(0.35, 0.5, 0); n.scale = Vector3.ONE * 0.05; var tw := n.create_tween(); tw.tween_property(n, "scale", Vector3.ONE * 0.72, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); x += 1
	await get_tree().create_timer(0.5).timeout; b2.text.text = "收下"; b2.enabled = true
func _open() -> void: ## 寶箱
	await get_tree().create_timer(0.75).timeout; if not is_inside_tree(): return
	Sfx.play("chest"); var lid := show.item.find_child("Lid", true, false); if lid: lid.create_tween().tween_property(lid, "rotation:x", 1.75, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.5).timeout; if not is_inside_tree(): return
	var l := OmniLight3D.new(); l.light_color = Color("#ffd070"); l.light_energy = 3.0; l.omni_range = 2.6; l.position = Vector3(0, 0.35, 0.1); show.pivot.add_child(l); var c := Fx.parts("spark", 30, 1.7, 0.10, [Color(1, 0.9, 0.5, 1), Color(1, 0.75, 0.2, 0)], {sphere = 0.25, v0 = 0.5, v1 = 1.5, spread = 45.0, g = Vector3(0, -0.5, 0), once = true}); show.pivot.add_child(c); c.emitting = true
	var a := "%s 元" % Db.cash(fish.money); if fish.fruit >= 0: a += "　%s" % Db.FRUITS[fish.fruit].name
	_done(Db.CHESTS[fish.chest - 1].name if not fish.get("coffin", false) else Db.COFFIN.name, a + "　" + Db.mats_text(fish.mats)); Sfx.play("coin"); if Game.settings.vibrate: Input.vibrate_handheld(120)
	b2.enabled = true; create_tween().tween_property(b2, "modulate:a", 1.0, 0.25)
func _leave() -> void: b1.enabled = false; b2.enabled = false; done.emit()
