class_name Books
## The concrete pages of the work log.
static func fish_tex(sp: String) -> String: return "res://assets/textures/fish_%s.png" % sp
static func stat_line() -> String:
	var a: Array[String] = []
	for k: String in Db.STATS: var v := Game.stat(k); if v > 0.0: a.append("%s +%.1f%%" % [Db.STATS[k].name, v])
	return "　".join(a) if not a.is_empty() else "還沒有裝備魚環"
static func fish_items() -> Array:
	var out := []; var a: Array = Game.s.fish.duplicate(); a.reverse()
	for f: Dictionary in a: out.append({key = f.id, f = f, name = Db.FISH[f.sp].name, sub = "%.1f 公分" % f.cm, thumb = fish_tex(f.sp), ring = f.g if f.ring else 0})
	return out
static func ring_items() -> Array:
	var out := []; var a: Array = Game.s.rings.duplicate(); a.reverse(); a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return (x.id in Game.s.equip) and not (y.id in Game.s.equip))
	for r: Dictionary in a: out.append({key = r.id, r = r, name = Db.RINGS[r.g - 1].name, sub = "%s +%.1f%%" % [Db.STATS[Db.FISH[r.sp].stat].name, Db.ring_value(r)], ring = r.g, tag = "裝備中" if r.id in Game.s.equip else ""})
	return out
static func gear_lines(kind: String, i: int) -> Array:
	if kind == "rod": return [Db.RODS[i].desc, "拉力 ×%.2f" % Db.RODS[i].power]
	if kind == "boat": return [Db.BOATS[i].desc, "航速 %.0f 節" % (Db.BOATS[i].speed * 1.94)]
	return [Db.GEAR[i].desc]
static func gear_model(kind: String, i: int) -> String: return {rod = "rod%d" % (i + 1), boat = "boat%d" % (i + 1), gear = "mask"}[kind]

class Shop extends Book:
	func _init() -> void: title = "商人的攤位"; tabs = [["rod", "魚竿"], ["boat", "船隻"], ["gear", "潛水"], ["fish", "賣魚"], ["ring", "賣魚環"]]; cols = 3
	func owned(k: String, i: int) -> bool: return Game.s.gear.has(Db.GEAR[i].id) if k == "gear" else i in Game.s[k + "s"]
	func items() -> Array:
		var k: String = tabs[tab][0]
		if k == "fish": return Books.fish_items().map(func(d: Dictionary) -> Dictionary: d.sub = "%d 元" % Game.fish_total(d.f); return d)
		if k == "ring": return Books.ring_items().map(func(d: Dictionary) -> Dictionary: d.sub = "%d 元" % Db.ring_price(d.r); return d)
		var T: Array = {rod = Db.RODS, boat = Db.BOATS, gear = Db.GEAR}[k]; var out := []
		for i in T.size(): out.append({key = i, name = T[i].name, sub = "已持有" if owned(k, i) else "%d 元" % T[i].price, thumb = "res://assets/ui/th_%s.png" % Books.gear_model(k, i), tag = "使用中" if k != "gear" and Game.s[k] == i else ""})
		return out
	func empty_text() -> String: return "背包裡沒有魚可以賣，先出海釣幾隻吧" if tabs[tab][0] == "fish" else "還沒有剝離下來的魚環"
	func foot() -> Dictionary:
		if tabs[tab][0] != "fish": return {}
		var a: Array = Game.s.fish.filter(func(f: Dictionary) -> bool: return not f.ring); if a.size() < 2: return {}
		var n := 0
		for f: Dictionary in a: n += Game.fish_total(f)
		return {text = "已剝離魚環的魚有 %d 隻" % a.size(), btn = ["一次賣掉　%d 元" % n, "line", func() -> void:
			for f: Dictionary in a: Game.s.fish.erase(f)
			Game.s.money += n; Sfx.play("coin"); Game.changed.emit(); Game.save_game()]}
	func detail(it: Dictionary) -> Dictionary:
		var k: String = tabs[tab][0]
		if k == "fish":
			var f: Dictionary = it.f; var ls := ["魚身　%d 元" % Db.fish_price(f)]
			if f.ring: ls.append("魚環　%d 元" % (Game.fish_total(f) - Db.fish_price(f))); ls.append("連同魚環一起賣更值錢，也可以先剝離留著裝備。")
			var ac := [["賣出　%d 元" % Game.fish_total(f), "red", func() -> void: Game.sell_fish(f)]]; if f.ring: ac.append(["剝離魚環", "line", func() -> void: Sfx.play("peel"); Game.peel(f)])
			return {show = func(s: Showcase) -> void: s.fish(f.sp, f.g if f.ring else 0), sig = str(f.ring), name = Db.FISH[f.sp].name, sub = "%.1f 公分" % f.cm, lines = ls, acts = ac}
		if k == "ring": var r: Dictionary = it.r; return {show = func(s: Showcase) -> void: s.rings(r.g), name = Db.ring_label(r), sub = "裝備後%s +%.1f%%" % [Db.STATS[Db.FISH[r.sp].stat].name, Db.ring_value(r)], stamp = it.tag, lines = [Db.RINGS[r.g - 1].desc], acts = [["賣出　%d 元" % Db.ring_price(r), "red", func() -> void: Game.sell_ring(r)]]}
		var i: int = it.key; var T: Dictionary = {rod = Db.RODS, boat = Db.BOATS, gear = Db.GEAR}[k][i]; var own := owned(k, i); var use: bool = k != "gear" and Game.s[k] == i; var ac: Array
		if not own: ac = [["購買　%d 元" % T.price, "red", func() -> void: Game.buy(k, i)]]
		elif k == "gear" or use: ac = [["使用中" if use else "已配戴", "line", null, true]]
		else: ac = [["換成這個", "aqua", func() -> void: Game.s[k] = i; Game.changed.emit()]]
		return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, i)), name = T.name, sub = "", lines = Books.gear_lines(k, i), acts = ac}

class Bag extends Book:
	func _init() -> void: title = "背包"; tabs = [["fish", "魚"], ["ring", "魚環"], ["gear", "裝備"]]; cols = 3
	func items() -> Array:
		match tabs[tab][0]:
			"fish": return Books.fish_items()
			"ring": return Books.ring_items()
		var out := []
		for k: String in ["rod", "boat"]:
			for i: int in Game.s[k + "s"]: out.append({key = "%s%d" % [k, i], k = k, i = i, name = (Db.RODS if k == "rod" else Db.BOATS)[i].name, sub = "魚竿" if k == "rod" else "船隻", thumb = "res://assets/ui/th_%s.png" % Books.gear_model(k, i), tag = "使用中" if Game.s[k] == i else ""})
		if Game.s.gear.has("mask"): out.append({key = "mask", k = "gear", i = 0, name = "潛水鏡", sub = "潛水", thumb = "res://assets/ui/th_mask.png", tag = "使用中"})
		return out
	func empty_text() -> String: return ["還沒有釣到魚", "把釣到的魚按「剝離」，魚環就會收在這裡", "還沒有裝備，去跟商人買吧"][tab]
	func foot() -> Dictionary:
		var n := Db.STATS.keys().filter(func(k: String) -> bool: return Game.stat(k) > 0.0).size(); var b: Dictionary = Game.s.buff; var t := "魚環 %d／%d" % [Game.equipped().size(), Db.EQUIP_MAX]
		if not b.is_empty(): t += "　%s 剩 %d:%02d" % [b.name, int(b.left) / 60, int(b.left) % 60]
		t += ("\n" if n > 2 or not b.is_empty() else "　") + Books.stat_line()
		return {text = t}
	func detail(it: Dictionary) -> Dictionary:
		match tabs[tab][0]:
			"fish":
				var f: Dictionary = it.f; var D: Dictionary = Db.FISH[f.sp]; var ac := []; if f.ring: ac.append(["剝離魚環", "red", func() -> void: Sfx.play("peel"); Game.peel(f); Game.save_game(); Game.toast.emit("剝離成功，魚環收進背包了", "good")])
				return {show = func(s: Showcase) -> void: s.fish(f.sp, f.g if f.ring else 0), sig = str(f.ring), name = D.name, sub = "%.1f 公分　可賣 %d 元" % [f.cm, Game.fish_total(f)], stamp = "帶著魚環" if f.ring else "", lines = [D.desc, "拿到營火可以煮成「%s」。" % D.dish], acts = ac}
			"ring":
				var r: Dictionary = it.r; var on: bool = r.id in Game.s.equip; var S: Dictionary = Db.STATS[Db.FISH[r.sp].stat]
				return {show = func(s: Showcase) -> void: s.rings(r.g), name = Db.ring_label(r), sub = "第 %d 級　%s +%.1f%%" % [r.g, S.name, Db.ring_value(r)], stamp = it.tag, lines = [S.desc + "。", Db.RINGS[r.g - 1].desc], acts = [["卸下", "line", _eq.bind(r.id)] if on else ["裝備到身上", "red", _eq.bind(r.id)]]}
		var k: String = it.k; var i: int = it.i; var use: bool = k == "gear" or Game.s[k] == i
		return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, i)), name = it.name, sub = it.sub, lines = Books.gear_lines(k, i), acts = [["使用中", "line", null, true]] if use else [["換成這個", "aqua", func() -> void: Game.s[k] = i; Game.changed.emit(); Game.save_game()]]}
	func _eq(id: int) -> void:
		if Game.toggle_equip(id): Sfx.play("equip" if id in Game.s.equip else "click"); Game.save_game()

class Cook extends Book:
	func _init() -> void: title = "營火料理"; tabs = [["fish", "魚"]]; cols = 4
	func items() -> Array: return Books.fish_items().map(func(d: Dictionary) -> Dictionary: d.sub = Db.FISH[d.f.sp].dish; return d)
	func empty_text() -> String: return "沒有魚可以煮，先去釣幾隻回來"
	func foot() -> Dictionary: return {text = "" if Game.s.buff.is_empty() else "現在的效果：%s，剩 %d:%02d" % [Game.s.buff.name, int(Game.s.buff.left) / 60, int(Game.s.buff.left) % 60]}
	func detail(it: Dictionary) -> Dictionary:
		var f: Dictionary = it.f; var D: Dictionary = Db.FISH[f.sp]; var ls := ["吃下後 4 分鐘內，%s +%.1f%%。" % [Db.STATS[D.stat].name, D.sv * 2.2 * f.q]]; if f.ring: ls.append("魚環會先剝離，留在背包裡。")
		if not Game.s.buff.is_empty(): ls.append("會蓋掉現在的「%s」。" % Game.s.buff.name)
		return {show = func(s: Showcase) -> void: s.fish(f.sp, 0, false, true), name = D.dish, sub = "用掉 1 隻%s（%.1f 公分）" % [D.name, f.cm], lines = ls, acts = [["煮來吃", "red", _eat.bind(f)]]}
	func _eat(f: Dictionary) -> void:
		if f.ring: Game.peel(f)
		Sfx.play("cook"); Game.eat(f); get_tree().create_timer(0.9).timeout.connect(func() -> void: Sfx.play("eat")); Game.toast.emit("吃了「%s」，%s提升了" % [Game.s.buff.name, Db.STATS[Game.s.buff.stat].name], "good"); close()

class Codex extends Book:
	func _init() -> void: title = "圖鑑"; tabs = [["ring", "魚環"], ["fish", "魚"], ["rod", "釣竿"], ["boat", "船隻"]]; cols = 4
	func has(k: String, i: Variant) -> bool: return Game.codex[k].has(str(i))
	func items() -> Array:
		var out := []
		match tabs[tab][0]:
			"ring": for i in Db.RINGS.size(): out.append({key = i + 1, name = Db.RINGS[i].name if has("ring", i + 1) else "第 %d 級" % (i + 1), ring = i + 1, q = not has("ring", i + 1)})
			"fish": for s: String in Db.FISH_ORDER: out.append({key = s, name = Db.FISH[s].name if has("fish", s) else "? ? ?", thumb = Books.fish_tex(s), q = not has("fish", s)})
			"rod": for i in Db.RODS.size(): out.append({key = i, name = Db.RODS[i].name if has("rod", i) else "? ? ?", thumb = "res://assets/ui/th_rod%d.png" % (i + 1), q = not has("rod", i)})
			"boat": for i in Db.BOATS.size(): out.append({key = i, name = Db.BOATS[i].name if has("boat", i) else "? ? ?", thumb = "res://assets/ui/th_boat%d.png" % (i + 1), q = not has("boat", i)})
		return out
	func foot() -> Dictionary: var k: String = tabs[tab][0]; return {text = "已記錄 %d／%d" % [Game.codex[k].size(), {ring = 15, fish = Db.FISH.size(), rod = Db.RODS.size(), boat = Db.BOATS.size()}[k]]}
	func detail(it: Dictionary) -> Dictionary:
		var k: String = tabs[tab][0]; var ok: bool = not it.q; var key: Variant = it.key
		match k:
			"ring": var R: Dictionary = Db.RINGS[key - 1]; return {show = func(s: Showcase) -> void: s.rings(key), name = R.name, sub = "第 %d 級／共 15 級" % key, stamp = "" if ok else "傳聞", lines = [R.desc] + ([] if ok else ["還沒有取得過。更深的海層才有這種魚環。" if key > 1 else "釣到魚之後按「剝離」就能取得。"])}
			"fish":
				var D: Dictionary = Db.FISH[key]; if not ok: return {show = func(s: Showcase) -> void: s.fish(key, 0, true), name = "? ? ?", sub = "第一層　近海區 0～200 公尺", lines = ["水深 %d 公尺附近曾看到這個影子。" % (int(D.d[0] + (D.d[1] - D.d[0]) * 0.35) / 10 * 10)]}
				var ls := [D.desc]; if Game.active and Game.s.best.has(key): ls.append("最大紀錄　%.1f 公分" % Game.s.best[key])
				return {show = func(s: Showcase) -> void: s.fish(key, D.ring), name = D.name, sub = "水深 %d～%d 公尺　%s" % [D.d[0], D.d[1], Db.RINGS[D.ring - 1].name], lines = ls}
		var T: Dictionary = (Db.RODS if k == "rod" else Db.BOATS)[key]
		if not ok: return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, key)); s.darken(), name = "? ? ?", sub = "", lines = ["商人的攤位上應該買得到。"]}
		return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, key)), name = T.name, sub = "", lines = Books.gear_lines(k, key)}

## 存檔: thumbnail + text lines, one row per slot (設計稿 page 2)
class Saves extends Book:
	signal chosen(slot: int)
	var asking := 0
	func _init() -> void: title = "存檔"
	func build() -> void: pass
	func refresh() -> void:
		if _closing: return
		for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
		var rh := (area.y * (1.0 - TOP) - 90.0) / 3.0
		for i in range(1, Game.SLOTS + 1):
			var d := Game.slot_info(i); var row := Control.new(); row.set_meta("row", true); row.position = Vector2(area.x * 0.05, area.y * TOP + 36.0 + (i - 1) * rh); row.size = Vector2(area.x * 0.90, rh - 26.0); sheet.add_child(row); var th := rh - 34.0; var tw := th * 1.6
			var fr := Panel.new(); fr.add_theme_stylebox_override("panel", Ui.box(Color("#fffdf6"), Color("#d9ceb2"), 2, 6)); fr.size = Vector2(tw + 20, th + 8); row.add_child(fr)
			var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.position = Vector2(10, 10); t.size = Vector2(tw, th - 12); fr.add_child(t); var p := "user://save_%d.png" % i
			if FileAccess.file_exists(p): var im := Image.load_from_file(p); if im: t.texture = ImageTexture.create_from_image(im)
			if t.texture == null: t.texture = load("res://assets/ui/th_boat1.png") if not d.is_empty() else null
			var x := tw + 56.0; var hd := Ui.lab("第 %d 格" % i, 40, Ui.INK, true); hd.position = Vector2(x, 6); row.add_child(hd); var l1: String; var l2 := ""
			if d.is_empty(): l1 = "還沒有紀錄"
			else: l1 = "%d 元　釣到 %d 隻　魚環 %d 個" % [int(d.money), int(d.caught), d.rings.size()]; var dt := Time.get_datetime_dict_from_unix_time(int(d.stamp) + int(Time.get_time_zone_from_system().bias) * 60); l2 = "作業 %d 分鐘　%d/%d %02d:%02d" % [int(d.time / 60.0), dt.month, dt.day, dt.hour, dt.minute]
			var a := Ui.lab(l1, 32); a.position = Vector2(x, 72); row.add_child(a); var b := Ui.lab(l2, 27, Ui.INK2); b.position = Vector2(x, 122); row.add_child(b)
			var go_b := Ui.btn("開新遊戲" if d.is_empty() else "繼續作業", "line" if d.is_empty() else "red", func() -> void: chosen.emit(i)); go_b.custom_minimum_size = Vector2(250, 96); go_b.position = Vector2(row.size.x - 250.0, th * 0.5 - 44.0); row.add_child(go_b)
			if not d.is_empty(): var del := Ui.btn("確定刪除？" if asking == i else "刪除", "red" if asking == i else "line", _del.bind(i), 28); del.custom_minimum_size = Vector2(190, 84); del.position = Vector2(row.size.x - 462.0, th * 0.5 - 38.0); row.add_child(del)
	func _del(i: int) -> void:
		if asking == i: Game.erase(i); asking = 0; Game.toast.emit("第 %d 格已刪除" % i, "info")
		else: asking = i
		refresh()

## 暫停
class Pause extends Book:
	signal act(id: String)
	var in_game := true
	func _init() -> void: title = "暫停作業"
	func build() -> void: pass
	func refresh() -> void:
		if _closing: return
		for c in sheet.get_children(): if c.has_meta("row"): c.queue_free()
		var top := area.y * TOP + 40.0; var L := VBoxContainer.new(); L.set_meta("row", true); L.position = Vector2(area.x * 0.05, top); L.size = Vector2(area.x * 0.30, 0); L.add_theme_constant_override("separation", 22); sheet.add_child(L)
		for b: Array in ([["繼續", "red", "resume"], ["存檔", "line", "save"], ["圖鑑", "line", "codex"], ["回到標題", "line", "title"]] if in_game else [["回到標題", "red", "resume"]]): var bt := Ui.btn(b[0], b[1], func() -> void: if b[2] == "resume": close() else: act.emit(b[2]), 36); bt.custom_minimum_size.y = 112; L.add_child(bt)
		var R := VBoxContainer.new(); R.set_meta("row", true); R.position = Vector2(area.x * 0.42, top); R.size = Vector2(area.x * 0.53, 0); R.add_theme_constant_override("separation", 26); sheet.add_child(R)
		var qh := _row(R, "畫質"); var cur := int(Game.settings.tier)
		for q: Array in [[-1, "自動"], [0, "流暢"], [1, "平衡"], [2, "精緻"]]: var bt := Ui.btn(q[1], "ink" if cur == q[0] else "line", _tier.bind(q[0]), 28); bt.custom_minimum_size = Vector2(138, 76); qh.add_child(bt)
		for v: Array in [["music", "音樂"], ["sfx", "音效"]]: var s := Steps.new(); s.value = Game.settings[v[0]]; s.custom_minimum_size = Vector2(560, 60); s.changed.connect(func(x: float) -> void: Game.settings[v[0]] = x; Sfx.apply_volume(); Game.save_settings(); if v[0] == "sfx": Sfx.play("tap")); _row(R, v[1]).add_child(s)
		var vb := Ui.btn("開" if Game.settings.vibrate else "關", "ink" if Game.settings.vibrate else "line", func() -> void: Game.settings.vibrate = not Game.settings.vibrate; Game.save_settings(); Input.vibrate_handheld(60); refresh(), 28); vb.custom_minimum_size = Vector2(138, 76); _row(R, "震動").add_child(vb)
		for t: String in ["左半邊拖曳移動，右半邊拖曳轉動視角。", "在水深 6 公尺以上按「釣」下竿；出現紅色提示再按一次「釣」，然後連續點擊螢幕把魚拉上來。", "把魚環裝備在身上，力氣會變大，就能對付更大的魚。"]: var l := Ui.lab(t, 27, Ui.INK2); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = R.size.x; R.add_child(l)
	func _row(p: Node, n: String) -> HBoxContainer: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); h.custom_minimum_size.y = 80; p.add_child(h); var l := Ui.lab(n, 34, Ui.INK, true); l.custom_minimum_size.x = 130; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(l); return h
	func _tier(q: int) -> void:
		Game.settings.tier = q; Game.save_settings(); Quality.auto = q < 0
		if q >= 0: Quality.set_tier(q)
		else: Quality.reset()
		refresh()

class Steps extends Control: ## chunky volume bar
	signal changed(v: float)
	var value := 0.7
	func _draw() -> void:
		var n := 10; var w := (size.x - 9.0 * (n - 1)) / n; var h := minf(size.y, 56.0); var y := (size.y - h) * 0.5
		for i in n: draw_style_box(Ui.box(Ui.AQUA if value > (i + 0.5) / n else Color(Ui.INK2, 0.16), Color(Ui.INK, 0.5), 2, 7, 0), Rect2(i * (w + 9.0), y, w, h))
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			var v := clampf(ceilf(e.position.x / size.x * 10.0) / 10.0, 0.0, 1.0); if e.position.x < 8.0: v = 0.0
			if not is_equal_approx(v, value): value = v; changed.emit(v); queue_redraw()
			accept_event()
