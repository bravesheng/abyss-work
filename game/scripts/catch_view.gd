class_name CatchView extends Control
## 釣到之後: fish with its ring, 名字 bottom left, round 收 / 剝離 on the right, then 剝離成功 with the ring set beside the fish.
signal done
var fish := {}
var show: Showcase
var b1: RoundBtn; var b2: RoundBtn
var head: VBoxContainer; var ok: Label; var okx: Label; var white: ColorRect
var ring := {}
func setup(f: Dictionary) -> void:
	fish = f; Ui.full(self); process_mode = Node.PROCESS_MODE_ALWAYS; mouse_filter = Control.MOUSE_FILTER_STOP
	show = Showcase.new(); Ui.full(show); add_child(show); show.fish(f.sp, f.g if f.ring else 0); show.cam.position = Vector3(0.10, 0.30, 3.45); show.cam.look_at(Vector3(0.10, -0.02, 0)); show.bg.set_shader_parameter("rays", 0.75)
	head = VBoxContainer.new(); head.add_theme_constant_override("separation", 2); head.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(head); var tags := HBoxContainer.new(); tags.add_theme_constant_override("separation", 14); head.add_child(tags)
	for t: Array in [["新發現", f.get("new", false)], ["+%d 經驗" % f.get("xp", 0), f.get("xp", 0) > 0], ["最大紀錄", f.get("record", false) and not f.get("new", false)]]:
		if t[1]: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.box(Ui.RED, Color.TRANSPARENT, 0, 8, 16)); p.add_child(Ui.lab(t[0], 30, Ui.PAPER, true)); tags.add_child(p)
	head.add_child(Ui.shade(Ui.lab(Db.FISH[f.sp].name, 104, Color.WHITE, true), 14)); head.add_child(Ui.shade(Ui.lab("%.1f 公分　%s" % [f.cm, Db.RINGS[f.g - 1].name], 40, Ui.FOAM), 8))
	ok = Ui.shade(Ui.lab("剝離成功", 104, Color("#fff6d8"), true), 16); ok.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ok.modulate.a = 0.0; add_child(ok); okx = Ui.shade(Ui.lab("", 42, Ui.FOAM, true), 10); okx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; okx.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); okx.offset_top = 0.0; okx.offset_bottom = 56.0; ok.add_child(okx)
	b1 = RoundBtn.new("收", 104, 0, true); b2 = RoundBtn.new("剝離", 138, 0, true); add_child(b1); add_child(b2); b1.tapped.connect(_b1); b2.tapped.connect(_b2)
	white = ColorRect.new(); white.color = Color(0.85, 1, 1); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; Ui.full(white); add_child(white); create_tween().tween_property(white, "modulate:a", 0.0, 0.45)
	resized.connect(_place); _place.call_deferred(); Sfx.play("record" if f.get("new", false) else "catch")
	show.pivot.scale = Vector3.ONE * 0.6; create_tween().tween_property(show.pivot, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _place() -> void:
	var v := size; b1.at(Vector2(v.x - 250, v.y * 0.36)); b2.at(Vector2(v.x - 300, v.y * 0.64)); head.reset_size(); head.position = Vector2(96, v.y - head.size.y - 84.0); ok.size = Vector2(v.x, 130); ok.position = Vector2(0, v.y * 0.76); ok.pivot_offset = ok.size * 0.5
func _b1() -> void:
	if not ring.is_empty(): Game.toggle_equip(ring.id); Sfx.play("equip"); Game.toast.emit("%s裝備完成，%s +%.1f%%" % [Db.RINGS[ring.g - 1].name, Db.STATS[Db.FISH[ring.sp].stat].name, Db.ring_value(ring)], "good"); Game.save_game()
	_leave()
func _b2() -> void:
	if ring.is_empty(): _peel()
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
func _leave() -> void: b1.enabled = false; b2.enabled = false; done.emit()
