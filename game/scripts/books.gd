class_name Books
## The concrete pages of the work log.
static func fish_tex(sp: String) -> String: return "res://assets/textures/fish_%s.png" % sp
static func flesh(f: Dictionary) -> String: ## what makes this one worth more or less than usual
	var a: Array[String] = []; if f.get("mut", 0) > 0: a.append("%s：晚上抓到的，魚身價錢 ×%d。" % [Db.MUTS[f.mut].name, int(Db.MUTS[f.mut].mult)])
	if f.get("k", 1.0) < 1.0: a.append("離開水之後撕扯過自己，魚身只剩 %d%%。" % int(round(f.k * 100.0)))
	return "".join(a)
static func stat_line() -> String:
	var a: Array[String] = []
	for k: String in Db.STATS: var v := Game.stat(k); if v > 0.0: a.append("%s\u00a0+%.1f%%" % [Db.STATS[k].name, v])
	return "　".join(a) if not a.is_empty() else "還沒有裝備魚環"
static func fish_items() -> Array:
	var out := []; var a: Array = Game.s.fish.duplicate(); a.reverse()
	for f: Dictionary in a: out.append({key = f.id, f = f, name = Db.FISH[f.sp].name, sub = "%.1f 公分" % f.cm, thumb = fish_tex(f.sp), ring = f.g if f.ring else 0, tag = Db.MUTS[f.get("mut", 0)].name})
	return out
static func ring_items() -> Array:
	var out := []; var a: Array = Game.s.rings.duplicate(); a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: var ex: bool = x.id in Game.s.equip; var ey: bool = y.id in Game.s.equip; var kx: int = x.g * 10 + x.st; var ky: int = y.g * 10 + y.st; return ex if ex != ey else (kx > ky if kx != ky else x.id > y.id))
	for r: Dictionary in a: out.append({key = r.id, r = r, name = Db.RINGS[r.g - 1].name, sub = "%s +%.1f%%" % [Db.STATS[Db.FISH[r.sp].stat].name, Db.ring_value(r)], ring = r.g, st = r.st, tag = "裝備中" if r.id in Game.s.equip else ("" if Game.can_wear(r) else "要 LV %d" % Db.ring_lv(r.g))})
	return out
static func gear_lines(kind: String, i: int) -> Array:
	var d: Dictionary = Db.table(kind)[i]
	match kind:
		"rod": return [d.desc, "拉力 ×%.2f" % d.power]
		"boat": return [d.desc, "航速 %.0f 節，離島 %d 公尺內可以全速航行" % [d.speed * 1.94, int(d.range)]]
		"sub": return [d.desc, "耐壓 %d 公尺　航速 %.0f 節\n機械魚叉 ×%.2f　射程 %d 公尺" % [int(d.depth), d.speed * 1.94, d.power, int(d.reach)]]
		"fruit": return [d.desc, "抗雷 %d　渡劫前吃下" % d.ward]
		"spear": return [d.desc, "拉力 ×%.2f　射程 %d 公尺" % [d.power, int(d.reach)]]
	return [d.desc]
static func gear_model(kind: String, i: int) -> String: return "mask" if kind == "gear" else "%s%d" % [kind, i + 1]
static func gear_thumb(kind: String, i: int) -> String: return "res://assets/ui/th_%s.png" % gear_model(kind, i)
static func short(n: String) -> String: return n.replace("渡劫果", "").strip_edges()
static func lock(r: Dictionary) -> String: return "" if Game.can_wear(r) else "要 LV %d 才能穿戴，你現在 LV %d。" % [Db.ring_lv(r.g), Game.s.lv]
const KINDS := {fruit = "渡劫果", rod = "魚竿", boat = "船隻", sub = "潛水艇", spear = "魚叉", gear = "潛水"}

class Shop extends Book:
	func _init() -> void: title = "商人的攤位"; tabs = [["rod", "魚竿"], ["boat", "船隻"], ["dive", "潛水"], ["sub", "潛水艇"], ["fruit", "渡劫果"], ["fish", "賣魚"], ["ring", "賣魚環"]]; cols = 3
	func owned(k: String, i: int) -> bool: return Game.s.gear.has(Db.GEAR[i].id) if k == "gear" else i in Game.s[k + "s"]
	func items() -> Array:
		var k: String = tabs[tab][0]
		if k == "fish": return Books.fish_items().map(func(d: Dictionary) -> Dictionary: d.sub = "%s 元" % Db.cash(Game.fish_total(d.f)); return d)
		if k == "ring": return Books.ring_items().map(func(d: Dictionary) -> Dictionary: d.sub = "%s 元" % Db.cash(Db.ring_price(d.r)); return d)
		var out := []
		if k == "fruit":
			for i in Db.FRUITS.size(): var n: int = Game.s.stock[i]; out.append({key = "f%d" % i, k = k, i = i, name = Books.short(Db.FRUITS[i].name), sub = "%s 元" % Db.cash(Db.FRUITS[i].price) if n > 0 else "今天沒貨", thumb = Books.gear_thumb(k, i), tag = "剩 %d" % n if n > 0 else "", dim = n < 1})
			return out
		for kd: String in (["gear", "spear"] if k == "dive" else [k]):
			var T := Db.table(kd)
			for i in T.size(): out.append({key = "%s%d" % [kd, i], k = kd, i = i, name = T[i].name, sub = "已持有" if owned(kd, i) else "%s 元" % Db.cash(T[i].price), thumb = Books.gear_thumb(kd, i), tag = "使用中" if kd != "gear" and Game.s[kd] == i else ""})
		return out
	func empty_text() -> String: return "背包裡沒有魚可以賣，先出海釣幾隻吧" if tabs[tab][0] == "fish" else "還沒有剝離下來的魚環"
	func foot() -> Dictionary:
		if tabs[tab][0] == "fruit": return {text = "越高級的渡劫果越貴，也越難碰到。\n每天清晨 6 點換一批貨，現在是%s。" % Game.clock_text()}
		if tabs[tab][0] != "fish": return {}
		var a: Array = Game.s.fish.filter(func(f: Dictionary) -> bool: return not f.ring); if a.size() < 2: return {}
		var n := 0
		for f: Dictionary in a: n += Game.fish_total(f)
		return {text = "已剝離魚環的魚有 %d 隻" % a.size(), btn = ["一次賣掉　%s 元" % Db.cash(n), "line", func() -> void:
			for f: Dictionary in a: Game.s.fish.erase(f)
			Game.s.money += n; Sfx.play("coin"); Game.changed.emit(); Game.save_game()]}
	func detail(it: Dictionary) -> Dictionary:
		var k: String = tabs[tab][0]
		if k == "fish":
			var f: Dictionary = it.f; var ls := ["魚身　%s 元" % Db.cash(Db.fish_price(f))]; if Books.flesh(f) != "": ls.append(Books.flesh(f))
			if f.ring: ls.append("魚環　%s 元" % Db.cash(Game.fish_total(f) - Db.fish_price(f))); ls.append("連同魚環一起賣更值錢，也可以先剝離留著裝備。")
			var ac := [["賣出　%s 元" % Db.cash(Game.fish_total(f)), "red", func() -> void: Game.sell_fish(f)]]; if f.ring: ac.append(["剝離魚環", "line", func() -> void: Sfx.play("peel"); Game.peel(f)])
			return {show = func(s: Showcase) -> void: s.fish(f.sp, f.g if f.ring else 0, false, false, f.get("mut", 0)), sig = str(f.ring), name = Db.FISH[f.sp].name, sub = "%.1f 公分" % f.cm, lines = ls, acts = ac}
		if k == "ring": var r: Dictionary = it.r; return {show = func(s: Showcase) -> void: s.rings(r.g, r.st), name = Db.ring_label(r), sub = "裝備後%s +%.1f%%" % [Db.STATS[Db.FISH[r.sp].stat].name, Db.ring_value(r)], stamp = it.tag, lines = [Db.RINGS[r.g - 1].desc], acts = [["賣出　%s 元" % Db.cash(Db.ring_price(r)), "red", func() -> void: Game.sell_ring(r)]]}
		if k == "fruit":
			var j: int = it.i; var F: Dictionary = Db.FRUITS[j]; var n: int = Game.s.stock[j]
			return {show = func(s: Showcase) -> void: s.model("fruit%d" % (j + 1)), name = F.name, sub = "第 %d 級　抗雷 %d" % [j + 1, F.ward], lines = [F.desc, "今天還有 %d 顆，你有 %d 顆。" % [n, Game.s.fruits[j]] if n > 0 else "今天沒有這種渡劫果，明天清晨再來看看。你有 %d 顆。" % Game.s.fruits[j]], acts = [["購買　%s 元" % Db.cash(F.price) if n > 0 else "今天沒貨", "red", func() -> void: Game.buy("fruit", j), n < 1]]}
		k = it.k; var i: int = it.i; var T: Dictionary = Db.table(k)[i]; var own := owned(k, i); var use: bool = k != "gear" and Game.s[k] == i; var ac: Array
		if not own: ac = [["購買　%s 元" % Db.cash(T.price), "red", func() -> void: Game.buy(k, i)]]
		elif k == "gear" or use: ac = [["使用中" if use else "已配戴", "line", null, true]]
		else: ac = [["換成這個", "aqua", func() -> void: Game.s[k] = i; Game.changed.emit()]]
		return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, i)), name = T.name, sub = "", lines = Books.gear_lines(k, i), acts = ac}

class Bag extends Book:
	func _init() -> void: title = "背包"; tabs = [["fish", "魚"], ["ring", "魚環"], ["gear", "裝備"], ["fruit", "渡劫果"], ["mats", "材料"], ["item", "道具"]]; cols = 3; if Game.s.safe.lv > 0: tabs.append(["safe", "保險箱"])
	func items() -> Array:
		match tabs[tab][0]:
			"item": return Books.item_items()
			"safe": return Books.safe_items()
			"fish": return Books.fish_items()
			"ring": return Books.ring_items()
			"fruit": return Books.fruit_items()
			"mats": return Books.junk_items()
		var out := []
		for k: String in ["rod", "boat", "spear", "sub"]:
			for i: int in Game.s[k + "s"]: out.append({key = "%s%d" % [k, i], k = k, i = i, name = Db.table(k)[i].name, sub = Books.KINDS[k], thumb = Books.gear_thumb(k, i), tag = "使用中" if Game.s[k] == i else ""})
		if Game.s.gear.has("mask"): out.append({key = "mask", k = "gear", i = 0, name = "潛水鏡", sub = "潛水", thumb = "res://assets/ui/th_mask.png", tag = "使用中"})
		return out
	func empty_text() -> String: return ["還沒有釣到魚", "把釣到的魚按「剝離」，魚環就會收在這裡", "還沒有裝備，去跟商人買吧", "還沒有渡劫果，商人的攤位買得到", "用魚竿釣魚，偶爾會釣到垃圾或寶箱。\n垃圾可以分解成蓋房子的材料", "還沒有道具。\n第五層的海上商人賣很多奇怪的東西。", "保險箱是空的"][tab]
	func foot() -> Dictionary:
		var n := Db.STATS.keys().filter(func(k: String) -> bool: return Game.stat(k) > 0.0).size(); var b: Dictionary = Game.s.buff; var t := "魚環 %d／%d" % [Game.equipped().size(), Game.ring_max()]
		if not b.is_empty(): t += "　%s 剩 %d:%02d" % [b.name, int(b.left) / 60, int(b.left) % 60]
		t += ("\n" if n > 2 or not b.is_empty() or tab == 1 else "　") + Books.stat_line()
		if tab == 5: return {text = "福馬林罐 %d 個，還放得下 %d 個器官。\n沒放進罐子的器官 5 分鐘就會腐爛，爛掉之後旁邊的東西會不見。" % [Game.s.jars, Game.jar_room()]}
		if tab == 6: return {text = "第 %d 級：%s 元，%d 個%s以下的魚環。\n重生的時候，保險箱裡的東西不會消失。" % [Game.s.safe.lv, Db.cash(Db.safe_money(Game.s.safe.lv)), Db.SAFE_RINGS, Db.RINGS[mini(15, Db.safe_grade(Game.s.safe.lv)) - 1].name]}
		if tab == 3: return {text = "渡劫果要帶到小島最高處的渡劫臺，在渡劫前吃下。"}
		if tab == 4: return {text = "材料：" + (Db.mats_text(Game.s.mats) if Game.s.mats.values().any(func(q: int) -> bool: return q > 0) else "還沒有") + "\n拿到小島西邊的房子升級。", btn = ["全部分解", "red", _break_all, Game.s.junk.keys().all(func(k: String) -> bool: return Db.JUNK[k].has("keep"))]}
		if tab == 2: return {text = "LV %d　經驗 %d／%d　力氣 +%d%%\n愛心 %d／%d　耐壓 %d 公尺　最深 %d 公尺" % [Game.s.lv, Game.s.xp, Db.xp_need(Game.s.lv), int(round(Game.strength() * 100.0 - 100.0)), Game.s.hp, Game.max_hp(), int(Game.tolerance()), int(Game.s.deepest)]}
		if tab != 1: return {text = t}
		var spare: bool = Game.s.rings.any(func(r: Dictionary) -> bool: return r.id not in Game.s.equip and Game.can_merge(r) and Game.same_rings(r).filter(func(x: Dictionary) -> bool: return x.id not in Game.s.equip).size() >= 3)
		return {text = t, btns = [["全部合成", "line", _merge_all, not spare], ["裝備最佳", "red", _best, Game.s.rings.is_empty()]]}
	func detail(it: Dictionary) -> Dictionary:
		match tabs[tab][0]:
			"item": return Books.item_detail(it, self)
			"safe": return Books.safe_detail(it)
			"fish":
				var f: Dictionary = it.f; var D: Dictionary = Db.FISH[f.sp]; var ac := []; if f.ring: ac.append(["剝離魚環", "red", func() -> void: Sfx.play("peel"); Game.peel(f); Game.save_game(); Game.toast.emit("剝離成功，魚環收進背包了", "good")])
				return {show = func(s: Showcase) -> void: s.fish(f.sp, f.g if f.ring else 0, false, false, f.get("mut", 0)), sig = str(f.ring), name = D.name, sub = "%.1f 公分　可賣 %s 元" % [f.cm, Db.cash(Game.fish_total(f))], stamp = "帶著魚環" if f.ring else "", lines = [D.desc, Books.flesh(f) if Books.flesh(f) != "" else "拿到營火可以煮成「%s」。" % D.dish], acts = ac}
			"ring":
				var r: Dictionary = it.r; var on: bool = r.id in Game.s.equip; var S: Dictionary = Db.STATS[Db.FISH[r.sp].stat]
				var n := Game.same_rings(r).size(); var up: bool = r.st >= Db.STAR_MAX; var top: bool = up and r.g >= Db.RINGS.size(); var nx := "已經是最高等級了。" if top else "同級同星 %d／3 個，可合成「%s」。" % [mini(n, 3), Db.ring_name(r.g + 1 if up else r.g, 0 if up else r.st + 1)]
				return {show = func(s: Showcase) -> void: s.rings(r.g, r.st), name = Db.ring_label(r), sub = "第 %d 級　%s +%.1f%%" % [r.g, S.name, Db.ring_value(r)], stamp = it.tag, lines = [S.desc + "。" + nx, Db.RINGS[r.g - 1].desc if Game.can_wear(r) else Books.lock(r) + "想現在就戴，帶渡劫果到島頂的渡劫臺提前渡劫。"] + (["%s的%s還沒渡劫過，成功可以 +%d LV。" % [Db.stars(r.st), Db.RINGS[r.g - 1].name, Db.STAR_LV[r.st]]] if Game.star_open(r) else []), acts = [["卸下", "line", _eq.bind(r.id)] if on else ["裝備" if Game.can_wear(r) else "要 LV %d" % Db.ring_lv(r.g), "aqua", _eq.bind(r.id), not Game.can_wear(r)], ["合成", "red", _merge.bind(r), not Game.can_merge(r)]] + ([["放進保險箱", "line", func() -> void: if Game.safe_put(r): Sfx.play("equip"); Game.toast.emit("放進保險箱了", "good")]] if Game.safe_fits(r) else [])}
		if tabs[tab][0] == "mats": return Books.junk_detail(it)
		var k: String = it.k; var i: int = it.i; if k == "fruit": return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, i)), name = Db.FRUITS[i].name, sub = "第 %d 級　抗雷 %d　有 %d 顆" % [i + 1, Db.FRUITS[i].ward, Game.s.fruits[i]], lines = [Db.FRUITS[i].desc]}
		var use: bool = k == "gear" or Game.s[k] == i
		return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, i)), name = it.name, sub = it.sub, lines = Books.gear_lines(k, i), acts = [["使用中", "line", null, true]] if use else [["換成這個", "aqua", func() -> void: Game.s[k] = i; Game.changed.emit(); Game.save_game()]]}
	func _break_all() -> void: var got := Game.break_all(); if not got.is_empty(): Sfx.play("build", 0.8, 1.2); Game.toast.emit("分解完成：%s" % Db.mats_text(got), "good")
	func _merge(r: Dictionary) -> void:
		var n := Game.merge_rings(r); if n.is_empty(): return
		_merged(n, "合成「%s」，得到 %d 經驗" % [Db.ring_name(n.g, n.st), n.xp])
	func _merge_all() -> void:
		var lv0: int = Game.s.uid; var c := Game.merge_all(); if c == 0: return
		var best := {}
		for r: Dictionary in Game.s.rings: if r.id >= lv0 and (best.is_empty() or r.g * 10 + r.st > best.g * 10 + best.st): best = r
		_merged(best, "合成了 %d 次，最高是「%s」" % [c, Db.ring_name(best.g, best.st)])
	func _merged(n: Dictionary, msg: String) -> void: ## show the new ring and let it flare up
		pick(n.id); Sfx.play("merge"); Game.toast.emit(msg, "good"); if Game.settings.vibrate: Input.vibrate_handheld(120)
		var r := photo.ring; if r == null: return
		var k := r.scale; r.scale = k * 0.2; r.setp("spin", 3.0); var tw := r.create_tween().set_parallel(); tw.tween_property(r, "scale", k, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_method(func(q: float) -> void: r.setp("burst", q), 0.0, 1.0, 1.3).set_delay(0.75); tw.chain().tween_callback(func() -> void: r.setp("burst", 0.0); r.setp("spin", 0.12))
	func _best() -> void:
		var ch := Game.equip_best(); Sfx.play("equip"); sel = null; scroll.scroll_vertical = 0; refresh(); Game.toast.emit("已裝備最強的 %d 個魚環" % Game.s.equip.size() if ch else "現在就是最佳裝備了", "good")
	func _eq(id: int) -> void:
		if Game.toggle_equip(id): Sfx.play("equip" if id in Game.s.equip else "click"); Game.save_game()

static func fruit_items() -> Array:
	var out := []
	for i in Db.FRUITS.size(): if Game.s.fruits[i] > 0: out.append({key = "f%d" % i, k = "fruit", i = i, name = Books.short(Db.FRUITS[i].name), sub = "抗雷 %d" % Db.FRUITS[i].ward, thumb = Books.gear_thumb("fruit", i), tag = "%d 顆" % Game.s.fruits[i]})
	return out

## 材料: what the hook brought up besides fish, and what it was taken apart into
static func junk_items() -> Array:
	var out := []
	for k: String in Db.JUNK: if Game.s.junk.get(k, 0) > 0: out.append({key = "j_" + k, junk = k, name = Db.JUNK[k].name, sub = "收藏" if Db.JUNK[k].has("keep") else "可分解", thumb = "res://assets/ui/th_junk_%s.png" % k, tag = "%d 個" % Game.s.junk[k]})
	for m: String in Db.MATS: if Game.s.mats.get(m, 0) > 0: out.append({key = "m_" + m, mat = m, name = Db.MATS[m].name, sub = "材料", thumb = "res://assets/ui/th_mat_%s.png" % m, tag = "%d 份" % Game.s.mats[m]})
	return out
static func junk_detail(it: Dictionary) -> Dictionary:
	if it.has("mat"): var m: String = it.mat; return {show = func(s: Showcase) -> void: s.model("mat_" + m), name = Db.MATS[m].name, sub = "有 %d 份" % Game.s.mats[m], lines = [Db.MATS[m].desc, "蓋房子和升級房子用的材料。"]}
	var k: String = it.junk; var n: int = Game.s.junk[k]; var go := func(c: int) -> void: var got := Game.break_junk(k, c); Sfx.play("build", 0.8, 1.2); Game.toast.emit("分解完成：%s" % Db.mats_text(got), "good")
	if Db.JUNK[k].has("keep"): return {show = func(s: Showcase) -> void: s.model("junk_" + k), name = Db.JUNK[k].name, sub = "有 %d 個" % n, stamp = "收藏", lines = [Db.JUNK[k].desc, "不能分解。第五層的海上商人只收這個，獵魚公會今天一顆收 %s 元。" % Db.cash(Db.eye_rate(Game.s.day))]}
	return {show = func(s: Showcase) -> void: s.model("junk_" + k), name = Db.JUNK[k].name, sub = "有 %d 個" % n, lines = [Db.JUNK[k].desc, "每個可以分解成　%s" % Db.mats_text(Db.JUNK[k].mats)], acts = [["分解 1 個", "aqua", go.bind(1)], ["全部 %d 個" % n, "red", go.bind(n), n < 2]]}

## 房子: finished ones can be moved into again, the next one costs money and materials
class House extends Book:
	signal built
	signal rest
	func _init() -> void: title = "我的房子"; tabs = [["house", "房子"]]; cols = 4
	func items() -> Array:
		var h: int = Game.s.house; var out := []
		for i in Db.HOUSES.size(): out.append({key = i + 1, i = i + 1, name = Db.HOUSES[i].name if i <= h else "", thumb = "res://assets/ui/th_house%d.png" % (i + 1) if i <= h else "", tag = "現在的家" if i + 1 == Game.s.home else ("可以蓋" if i == h and Game.can_build() else ""), dim = i >= h, q = i > h})
		return out
	func foot() -> Dictionary: return {text = "愛心 %d／%d　材料：%s\n蓋過的房子隨時可以換著住，愛心不會變少。" % [Game.s.hp, Game.max_hp(), Db.mats_text(Game.s.mats) if Game.s.mats.values().any(func(q: int) -> bool: return q > 0) else "還沒有"]}
	func _ready() -> void: sel = Game.s.house + 1 if Game.can_build() else maxi(1, Game.s.home); super._ready()
	func cost(n: Dictionary) -> Array: ## have / need: money first, then two materials to a line
		var a: Array[String] = []; for k: String in n.mats: a.append("%s\u00a0%d/%d" % [Db.MATS[k].name, Game.s.mats.get(k, 0), n.mats[k]])
		var out := ["需要　%s 元" % Db.cash(n.price)]; for i in range(0, a.size(), 2): out.append("　".join(a.slice(i, i + 2)))
		return out
	func detail(it: Dictionary) -> Dictionary:
		var i: int = it.i; var h: int = Game.s.house
		if it.q: return {show = func(s: Showcase) -> void: s.unknown(), sig = "q", name = "？", sub = "", lines = ["先把前面的房子蓋好，才看得到這一間。"]}
		var D: Dictionary = Db.HOUSES[i - 1]; var ls := [D.desc]; var ac := []; var day := Game.is_day()
		if i == Game.s.home:
			ls.append("睡一覺可以補滿愛心，" + ("醒來是晚上，魚會變異。" if day else "醒來是清晨，商人和公會都會換新。")); ac = [["睡到晚上" if day else "睡到天亮", "aqua", func() -> void: rest.emit(), not Game.can_rest()]]
			if not Game.can_rest(): ls.append("才剛睡醒，還不睏。")
		elif i == h + 1: ac = [["蓋房子" if h == 0 else "升級", "red", func() -> void: built.emit(), not Game.can_build()]]; ls.append_array(cost(D) + (["蓋好後可以回家睡覺，把愛心補滿。"] if h == 0 else []))
		else: ls.append("已經蓋好了，想住的話隨時可以換回來。"); ac = [["換成這間", "aqua", _move.bind(i)]]
		return {show = func(s: Showcase) -> void: s.model("house%d" % i), name = D.name, sub = "第 %d 級／共 %d 級　愛心上限 %d 個" % [i, Db.HOUSES.size(), Db.HP + i - 1], stamp = "現在的家" if i == Game.s.home else "", lines = ls, acts = ac}
	func _move(i: int) -> void: Sfx.play("build", 0.8, 1.1); Game.move_in(i); Game.toast.emit("換成「%s」了" % Db.HOUSES[i - 1].name, "good")

## 獵魚公會: the board with today's jobs, and the ones taken
class Guild extends Book:
	func _init() -> void: title = "獵魚公會"; tabs = [["board", "任務板"], ["jobs", "進行中"], ["eyes", "收眼珠"]]; cols = 3
	func _ready() -> void:
		if Game.s.jobs.any(func(q: Dictionary) -> bool: return Game.job_ready(q)): tab = 1
		super._ready()
	func items() -> Array:
		if tab == 2: return [] if Game.eyes() < 1 else [{key = "eye", name = "人眼球", sub = "一顆 %s 元" % Db.cash(Db.eye_rate(Game.s.day)), thumb = "res://assets/ui/th_junk_eye.png", tag = "%d 個" % Game.eyes()}]
		var a: Array = (Game.s.board if tab == 0 else Game.s.jobs).duplicate(); if tab == 0: a.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.rank > y.rank if x.rank != y.rank else x.id < y.id)
		return a.map(func(q: Dictionary) -> Dictionary:
			var d := {key = q.id, q_ = q, name = _short(q), sub = "%s 元" % Db.cash(q.pay) if tab == 0 else "%d／%d" % [Game.job_have(q), q.n], tag = "%s 級" % Db.RANKS[q.rank - 1] if tab == 0 or not Game.job_ready(q) else "完成", tagc = Color(Db.RANK_C[q.rank - 1]) if tab == 0 or not Game.job_ready(q) else Ui.RED}
			match String(q.kind):
				"ring": d.ring = q.g; d.st = q.get("st", 0)
				"fish": d.thumb = Books.fish_tex(q.sp)
				"mut": d.thumb = Books.fish_tex("mackerel" if not q.has("ring") else "swallower")
				_: d.thumb = "res://assets/ui/th_junk_%s.png" % q.get("k", "drift")
			return d)
	func _short(q: Dictionary) -> String: return {ring = Db.ring_name(q.g, 0) if q.kind == "ring" else "", mut = "變異的魚", junk = Db.JUNK[q.k].name if q.has("k") else "垃圾"}.get(q.kind, Db.FISH[q.sp].name if q.has("sp") else "") + " ×%d" % q.n
	func empty_text() -> String: return "沒有眼珠可以賣。\n第四層以下才撿得到。" if tab == 2 else "今天的任務都接完了。\n明天清晨 6 點會貼出新的。" if tab == 0 else "還沒有接任務，先去任務板看看。"
	func foot() -> Dictionary:
		if tab == 2: return {text = "公會的價錢每天都不一樣，在 6K 到 9K 之間。\n海上商人那邊，一顆固定算 10K。"}
		var r: int = Game.s.rank; return {text = "公會等級　%s 級%s\n每天清晨換新任務，同時最多接 %d 個。" % [Db.RANKS[r - 1], "　再完成 %d 個 %s 級任務，開放 %s 級" % [Db.RANK_UP - Game.s.rank_n, Db.RANKS[r - 1], Db.RANKS[r]] if r < Db.RANKS.size() else "　最高等級", Db.JOBS_MAX]}
	func detail(it: Dictionary) -> Dictionary:
		if tab == 2: var p := Db.eye_rate(Game.s.day); return {show = func(s: Showcase) -> void: s.model("junk_eye"), name = "人眼球", sub = "今天一顆 %s 元，你有 %d 顆" % [Db.cash(p), Game.eyes()], lines = ["會長說，這些都會好好保存起來。他沒有說保存在哪裡。"], acts = [["賣 1 顆", "aqua", Game.sell_eyes.bind(1)], ["全部賣掉　%s 元" % Db.cash(p * Game.eyes()), "red", Game.sell_eyes.bind(Game.eyes())]]}
		var q: Dictionary = it.q_; var have := Game.job_have(q); var ok := Game.job_ready(q); var ls := []; var ac: Array
		match String(q.kind):
			"ring": ls.append("從背包交出沒有裝備的魚環，會先交最弱的。現在有 %d／%d 個。" % [have, q.n])
			"fish": var F: Dictionary = Db.FISH[q.sp]; ls.append("接下任務之後抓到的才算，魚可以自己留著。"); ls.append("在%s，水深 %d～%d 公尺。" % [Db.LAYERS[F.layer - 1].short, F.d[0], F.d[1]])
			"mut": ls.append("晚上 6 點半到清晨 6 點抓到的魚都會變異。")
			_: ls.append("用魚竿釣到，或潛水時撿到的都算。" + ("人眼球要到第四層以下才有。" if q.get("k", "") == "eye" else ""))
		if tab == 0: ac = [["接下任務", "red", _take.bind(q.id), Game.s.jobs.size() >= Db.JOBS_MAX]]
		else: ls.append("進度　%d／%d" % [have, q.n]); ac = [["交任務，領 %s 元" % Db.cash(q.pay) if ok else "還沒完成", "red", _done.bind(q.id), not ok], ["放棄", "line", _drop.bind(q.id)]]
		var sh := func(s: Showcase) -> void:
			match String(q.kind):
				"ring": s.rings(q.g, q.get("st", 0))
				"fish": s.fish(q.sp, Db.FISH[q.sp].ring)
				"mut": s.fish("mackerel" if not q.has("ring") else "swallower", 0, false, false, 1)
				_: s.model("junk_" + q.get("k", "drift"))
		return {show = sh, name = Db.job_text(q), sub = "報酬　%s 元　+%d 經驗" % [Db.cash(q.pay), 100 * q.rank * q.rank], stamp = "%s 級" % Db.RANKS[q.rank - 1], lines = ls, acts = ac}
	func _take(id: int) -> void: if Game.take_job(id): Sfx.play("stamp"); sel = null; refresh(); Game.toast.emit("接下任務了，完成後回來領獎", "good")
	var _sure := -1
	func pick(k: Variant) -> void: _sure = -1; super.pick(k)
	func _drop(id: int) -> void:
		if _sure != id: _sure = id; Game.toast.emit("再按一次「放棄」就會取消這個任務", "info"); return
		_sure = -1; sel = null; Game.drop_job(id)
	func _done(id: int) -> void:
		var r := Game.finish_job(id); if r.is_empty(): return
		sel = null; refresh(); Sfx.play("quest"); Sfx.play("coin"); Game.toast.emit("領到 %s 元，+%d 經驗" % [Db.cash(r.pay), r.xp], "good"); if r.up: Sfx.play("ascend", 0.7); Game.toast.emit("公會等級升到 %s 級，新的任務貼出來了" % Db.RANKS[Game.s.rank - 1], "good")

## 重生臺: what is lost and what stays, asked twice
class Reborn extends Book:
	signal go_on
	var sure := false
	func _init() -> void: title = "重生臺"; tabs = [["go", "重生"]]; cols = 3
	func pick(k: Variant) -> void: sure = false; super.pick(k)
	func items() -> Array:
		var s := Game.s; var ok := Game.can_reborn(); var out := [{key = "go", name = "重生", sub = "要 LV %d" % Game.reborn_need(), thumb = "res://assets/ui/th_reborn.png", tag = "可以重生" if ok else ""}]
		for q: Array in [["money", "錢", "%s 元" % Db.cash(s.money), "res://assets/ui/th_chest1.png", false], ["ring", "魚環", "%d 個" % s.rings.size(), "", false], ["fish", "魚", "%d 隻" % s.fish.size(), Books.fish_tex("mackerel"), false], ["tool", "工具", "剩 LV1 船和竿", "res://assets/ui/th_rod1.png", false], ["house", "房子", "全部留著", "res://assets/ui/th_house%d.png" % maxi(1, s.home), true], ["fruit", "渡劫果", "%d 顆" % s.fruits.reduce(func(a: int, b: int) -> int: return a + b, 0), "res://assets/ui/th_fruit1.png", true], ["mats", "材料", "全部留著", "res://assets/ui/th_mat_wood.png", true], ["aqua", "水族館", "已經有了" if s.aqua else "重生後可以蓋", "res://assets/ui/th_aqua.png", true], ["sushi", "壽司店", "全部留著" if s.shop.lv >= 0 else "3轉可以開", "res://assets/ui/th_sushi%d.png" % maxi(0, s.shop.lv), true], ["safe", "保險箱", "%d 個魚環" % s.safe.rings.size() if s.safe.lv > 0 else "海上商人有賣", "res://assets/ui/th_g_safe.png", true]]:
			var d := {key = q[0], name = q[1], sub = q[2], thumb = q[3], tag = "保留" if q[4] else "歸零", tagc = Color("#2f7f6f") if q[4] else Ui.RED}; if q[0] == "ring": d.ring = 5; d.erase("thumb")
			out.append(d)
		return out
	func foot() -> Dictionary: return {text = "你現在 %s。%s" % [Game.lv_text(), "重生後變成 %d轉 %d LV。" % [Game.s.turns + 1, maxi(1, Game.s.lv - Game.reborn_need())] if Game.can_reborn() else "還差 %d LV 才能重生。" % (Game.reborn_need() - Game.s.lv)]}
	func detail(_it: Dictionary) -> Dictionary:
		return {show = func(s: Showcase) -> void: s.model("reborn"), sig = "r", name = "重生", sub = "第 %d 次重生" % (Game.s.turns + 1), stamp = "", lines = ["扣掉 %d LV，頭上多一「轉」。錢、魚、魚環歸零，工具只剩小木船和竹製魚竿。" % Game.reborn_need(), "真的要重生嗎？拿不回來的東西先用掉。" if sure else "房子、渡劫果、材料都會留著，重生一次之後可以蓋水族館。"], acts = [["重生" if not sure else "確定重生", "aqua" if not sure else "red", _go, not Game.can_reborn()]]}
	func _go() -> void:
		if not sure: sure = true; Sfx.play("rumble", 0.6); refresh(); return
		go_on.emit()

## 水族館: first the building, then who lives in it
class Aqua extends Book:
	signal built
	func _init() -> void: title = "水族館"; cols = 3; tabs = [["tank", "水族館"], ["bag", "放魚進來"]] if Game.s.aqua else [["plan", "空地"]]
	func items() -> Array:
		if not Game.s.aqua: return [{key = "plan", name = "水族館", sub = "%s 元" % Db.cash(Db.AQUA_PRICE), thumb = "res://assets/ui/th_aqua.png", tag = "可以蓋" if Game.can_aqua() else ""}]
		if tab == 1: return Books.fish_items()
		return Game.s.tank.map(func(f: Dictionary) -> Dictionary: return {key = f.id, f = f, name = Db.FISH[f.sp].name, sub = "%.1f 公分" % f.cm, thumb = Books.fish_tex(f.sp), tag = Db.MUTS[f.get("mut", 0)].name})
	func empty_text() -> String: return "水裡還沒有魚。\n到「放魚進來」挑幾隻喜歡的。" if tab == 0 else "背包裡沒有魚，先出海抓幾隻回來。"
	func foot() -> Dictionary: return {text = "%d／%d 隻" % [Game.s.tank.size(), Db.TANK_MAX]} if Game.s.aqua else {}
	func detail(it: Dictionary) -> Dictionary:
		if not Game.s.aqua: return {show = func(s: Showcase) -> void: s.model("aqua"), name = "水族館", sub = "%s 元" % Db.cash(Db.AQUA_PRICE), lines = ["有一整面大玻璃的水族館，抓到的魚可以養在裡面給大家看。", "重生過一次，就可以在這裡蓋。" if Game.s.turns < 1 else "蓋好後，從碼頭那邊就看得到裡面的魚。"], acts = [["蓋水族館" if Game.s.turns > 0 else "要重生一次", "red", func() -> void: built.emit(), not Game.can_aqua()]]}
		var f: Dictionary = it.f; var D: Dictionary = Db.FISH[f.sp]; var ls := [D.desc]; var ac: Array
		if tab == 1: ls.append("魚環會先剝離，留在背包裡。" if f.ring else "放進去之後就不能再賣了。"); ac = [["放進水族館", "red", _in.bind(f), Game.s.tank.size() >= Db.TANK_MAX]]
		else: ac = [["放回大海", "line", _out.bind(f)]]
		return {show = func(s: Showcase) -> void: s.fish(f.sp, 0, false, false, f.get("mut", 0)), name = D.name, sub = "%.1f 公分" % f.cm, lines = ls, acts = ac}
	func _in(f: Dictionary) -> void: if Game.tank_in(f): Sfx.play("plop"); sel = null; refresh(); Game.toast.emit("%s搬進水族館了" % Db.FISH[f.sp].name, "good")
	var _sure := -1
	func pick(k: Variant) -> void: _sure = -1; super.pick(k)
	func _out(f: Dictionary) -> void:
		if _sure != f.id: _sure = f.id; Game.toast.emit("再按一次，牠就會游回大海", "info"); return
		_sure = -1; sel = null; Game.tank_out(f); Sfx.play("splash"); Game.toast.emit("%s游回大海了" % Db.FISH[f.sp].name, "info")

## 道具: organs, jars and the goods of 海上商人
static func item_items() -> Array:
	var out := []; var s := Game.s
	for k: String in ["cochlea", "ossicle"]:
		var bad: int = s.organs.filter(func(o: Dictionary) -> bool: return o.k == k and o.left <= 0.0).size(); var raw: Array = s.organs.filter(func(o: Dictionary) -> bool: return o.k == k and o.left > 0.0)
		if bad > 0: out.append({key = k + "_bad", organ = k, how = "bad", name = "爛掉的" + Db.JUNK[k].name, sub = "快丟掉", thumb = "res://assets/ui/th_junk_%s.png" % k, tag = "%d 個" % bad, dim = true})
		if not raw.is_empty(): var t: float = raw.map(func(o: Dictionary) -> float: return o.left).min(); out.append({key = k + "_raw", organ = k, how = "raw", name = Db.JUNK[k].name, sub = "剩 %d:%02d" % [int(t) / 60, int(t) % 60], thumb = "res://assets/ui/th_junk_%s.png" % k, tag = "%d 個" % raw.size()})
		if s.jarred.get(k, 0) > 0: out.append({key = k + "_jar", organ = k, how = "jar", name = Db.JUNK[k].name, sub = "在罐子裡", thumb = "res://assets/ui/th_junk_%s.png" % k, tag = "%d 個" % s.jarred[k], tagc = Color("#2f7f6f")})
	for q: Array in [["jar", s.jars, "可放 %d 個" % (s.jars * Db.JAR_ROOM)], ["charm", s.charms, "在船上用"], ["tonic", s.tonics, "喝下 5 分鐘"], ["belt", s.belts, "魚環最多 %d 個" % Game.ring_max()]]: if q[1] > 0: out.append({key = q[0], good = q[0], name = Game.good(q[0]).name, sub = q[2], thumb = "res://assets/ui/th_g_%s.png" % q[0], tag = "%d 個" % q[1]})
	return out
static func item_detail(it: Dictionary, page: Book) -> Dictionary:
	if it.has("organ"):
		var k: String = it.organ; var J: Dictionary = Db.JUNK[k]; var ls := [J.desc]; var ac := []
		match String(it.how):
			"jar": ls.append("泡在福馬林裡，不會腐爛。可以拿到壽司店用。")
			"raw": ls.append("沒有罐子的話，時間到就會爛掉，旁邊的魚和材料會開始不見。"); ac = [["放進罐子", "aqua", func() -> void: if Game.into_jars() > 0: Sfx.play("plop"), Game.jar_room() < 1], ["丟回海裡", "line", Game.toss.bind(k, false)]]
			"bad": ls = ["已經爛掉了。除了魚環，背包裡的東西會一樣一樣不見。"]; ac = [["丟回海裡", "red", func() -> void: Game.toss(k, true); Sfx.play("splash", 0.6)]]
		return {show = func(s: Showcase) -> void: s.model("junk_" + k), sig = it.how, name = it.name, sub = it.sub, lines = ls, acts = ac}
	var g := Game.good(it.good); var a := []
	match String(it.good):
		"charm": a = [["使用", "red", func() -> void: page.close(); page.closed.connect(func() -> void: Game.use_charm.emit())]]
		"tonic": a = [["喝下去", "red", func() -> void: if Game.drink(): Sfx.play("eat"); Game.toast.emit("5 分鐘內，經驗變兩倍", "good")]]
	return {show = func(s: Showcase) -> void: s.model("g_" + it.good), name = g.name, sub = it.sub, lines = [g.desc] + (["現在還剩 %d:%02d。" % [int(Game.s.xp2) / 60, int(Game.s.xp2) % 60]] if it.good == "tonic" and Game.s.xp2 > 0.0 else []), acts = a}
## 保險箱 in the bag: money and rings that outlive 重生
static func safe_items() -> Array:
	var S: Dictionary = Game.s.safe; var out := [{key = "money", money = true, name = "錢", sub = "%s／%s 元" % [Db.cash(S.money), Db.cash(Db.safe_money(S.lv))], thumb = "res://assets/ui/th_g_safe.png", tag = ""}]
	for r: Dictionary in S.rings: out.append({key = r.id, r = r, name = Db.RINGS[r.g - 1].name, sub = "%s +%.1f%%" % [Db.STATS[Db.FISH[r.sp].stat].name, Db.ring_value(r)], ring = r.g, st = r.st, tag = "在保險箱"})
	return out
static func safe_detail(it: Dictionary) -> Dictionary:
	var S: Dictionary = Game.s.safe
	if it.has("money"): return {show = func(s: Showcase) -> void: s.model("g_safe"), name = "保險箱", sub = "第 %d 級　裡面有 %s 元" % [S.lv, Db.cash(S.money)], lines = ["最多放 %s 元。魚環到「魚環」那一頁，按「放進保險箱」。" % Db.cash(Db.safe_money(S.lv)), "要升級，去找海上商人。"], acts = [["放到滿", "aqua", Game.safe_money.bind(Db.safe_money(S.lv)), S.money >= Db.safe_money(S.lv) or Game.s.money < 1], ["全部拿出來", "line", Game.safe_money.bind(-S.money), S.money < 1]]}
	var r: Dictionary = it.r; return {show = func(s: Showcase) -> void: s.rings(r.g, r.st), name = Db.ring_label(r), sub = it.sub, stamp = "在保險箱", lines = [Db.RINGS[r.g - 1].desc, "拿出來才能裝備。"], acts = [["拿出來", "aqua", func() -> void: Game.safe_take(r); Sfx.play("equip")]]}

## 海上商人: everything costs eyeballs, and there are never more than two of a kind
class Trader extends Book:
	var at := 0
	func _init() -> void: title = "海上商人"; tabs = [["good", "商品"]]; cols = 3
	func items() -> Array:
		return Db.GOODS.map(func(g: Dictionary) -> Dictionary:
			var n := Game.buy_left(at, g.id); var up: bool = g.id == "safe" and Game.s.safe.lv > 0; var top: bool = up and Game.s.safe.lv >= Db.SAFE_MAX or g.id == "belt" and Game.s.belts >= Db.BELT_MAX
			return {key = g.id, g = g, name = g.name if not up else "保險箱升級", sub = "已經最高級" if top else ("%s 元" % Db.cash(Db.safe_cost(Game.s.safe.lv)) if up else "%d 顆眼珠" % Game.good_price(g.id)), thumb = "res://assets/ui/th_g_%s.png" % g.id, tag = "" if top else ("剩 %d" % n if n > 0 else "賣完了"), tagc = Ui.RED if n > 0 else Ui.INK2, dim = n < 1 or top})
	func foot() -> Dictionary: return {text = "你有 %d 顆眼珠。一顆算 %s 元，只有升級保險箱可以付錢。\n每樣只賣 2 個，之後要等 10 分鐘，或去找別的商人。" % [Game.eyes(), Db.cash(Db.EYE_MONEY)]}
	func detail(it: Dictionary) -> Dictionary:
		var g: Dictionary = it.g; var id: String = g.id; var n := Game.buy_left(at, id); var ls := [g.desc]; var ac := []; var w := Game.buy_wait(at, id)
		if n < 1: ls.append("這裡賣完了，%d 分鐘後再來，或去找下一個商人。" % ceili(w / 60.0))
		if id == "safe" and Game.s.safe.lv > 0:
			var lv: int = Game.s.safe.lv; if lv >= Db.SAFE_MAX: return {show = func(s: Showcase) -> void: s.model("g_safe"), name = "保險箱", sub = "第 %d 級" % lv, stamp = "最高級", lines = ["商人搖搖頭，已經沒有更大的了。"]}
			var c := Db.safe_cost(lv); var e := ceili(c / float(Db.EYE_MONEY)); ls[0] = "升級後可以放 %s 元，和 3 個%s以下的魚環。" % [Db.cash(Db.safe_money(lv + 1)), Db.RINGS[mini(15, Db.safe_grade(lv + 1)) - 1].name]
			ac = [["付 %s 元" % Db.cash(c), "red", _up.bind(false), n < 1], ["付 %d 顆眼珠" % e, "aqua", _up.bind(true), n < 1]]; if e * Db.EYE_MONEY > c: ls.append("付眼珠的話，會找你 %s 元。" % Db.cash(e * Db.EYE_MONEY - c))
			return {show = func(s: Showcase) -> void: s.model("g_safe"), name = "保險箱升級", sub = "現在第 %d 級" % lv, lines = ls, acts = ac}
		if id == "belt" and Game.s.belts >= Db.BELT_MAX: return {show = func(s: Showcase) -> void: s.model("g_belt"), name = g.name, sub = "魚環最多 %d 個" % Game.ring_max(), stamp = "買滿了", lines = ["身上已經掛不下了。"]}
		var own: int = {jar = Game.s.jars, charm = Game.s.charms, tonic = Game.s.tonics, belt = Game.s.belts}.get(id, 0)
		return {show = func(s: Showcase) -> void: s.model("g_" + id), name = g.name, sub = "你有 %d 個" % own if id != "safe" else "還沒有保險箱", lines = ls, acts = [["%d 顆眼珠" % Game.good_price(id), "red", func() -> void: Game.buy_good(at, id), n < 1 or Game.eyes() < Game.good_price(id)]]}
	func _up(e: bool) -> void: if Game.safe_up(at, e): Game.toast.emit("保險箱升到第 %d 級了" % Game.s.safe.lv, "good")

## 壽司店: make plates out of fish and organs, and let the shop grow
class Sushi extends Book:
	signal built
	var organ := ""
	func _init() -> void: title = "壽司店"; cols = 3; tabs = [["make", "做壽司"], ["plates", "冰櫃"], ["shop", "店面"], ["staff", "員工"]] if Game.s.shop.lv >= 0 else [["plan", "空地"]]
	func _which() -> String: ## what goes on top: the one that was picked, else the best there is
		if organ != "" and Game.organ_have(organ) > 0: return organ
		for k: String in ["ossicle", "cochlea", "eye"]: if Game.organ_have(k) > 0: return k
		return ""
	func items() -> Array:
		match tabs[tab][0]:
			"make": var l := Game.sushi_fish(); return Books.fish_items().filter(func(d: Dictionary) -> bool: return d.f in l).map(func(d: Dictionary) -> Dictionary: d.sub = "%s 元 ×%d" % [Db.cash(Db.plate_pay(d.f, _which() if _which() != "" else "eye", Game.s.shop.lv)), Db.PLATES]; return d)
			"plates": var i := [0]; return Game.s.shop.plates.map(func(p: Dictionary) -> Dictionary: i[0] += 1; return {key = i[0], p = p, name = Db.FISH[p.sp].name, sub = "一盤 %s 元" % Db.cash(p.pay), thumb = Books.fish_tex(p.sp), tag = "%d 盤" % p.n})
			"staff": var out := []; for i in Db.staff_max(Game.s.shop.lv): var on: bool = i < Game.s.shop.staff; out.append({key = i, i = i, name = "%d 號師傅" % (i + 1), sub = "上班中" if on else "%s 元" % Db.cash(Db.staff_price(i)), thumb = "res://assets/ui/th_chef.png", tag = "上班中" if on else "", dim = not on}); return out
		var lv: int = Game.s.shop.lv; var out := []
		for i in Db.SUSHI.size(): out.append({key = i, i = i, name = Db.SUSHI[i].name if i <= lv + 1 else "", thumb = "res://assets/ui/th_sushi%d.png" % i if i <= lv + 1 else "", st = i if i <= lv + 1 else 0, tag = "現在的店" if i == lv else ("可以開" if i == lv + 1 and Game.can_shop() else ""), dim = i > lv, q = i > lv + 1})
		return out
	func empty_text() -> String: return "沒有可以做壽司的魚。\n要用紅環以上（不含紅環）的魚，金環、藍金環都可以。" if tabs[tab][0] == "make" else "冰櫃是空的。\n到「做壽司」切一條魚。"
	func foot() -> Dictionary:
		if Game.s.shop.lv < 0: return {}
		var S: Dictionary = Game.s.shop; var t := "冰櫃 %d／%d 盤　客人 %d 位　賣出 %d 盤" % [Game.plates(), Db.PLATES_MAX, Game.guests.size(), S.sold]; if tabs[tab][0] == "make": t = "器官：人眼球 %d　耳蝸 %d　聽小骨 %d\n一條魚配一個器官，做 %d 盤。" % [Game.organ_have("eye"), Game.organ_have("cochlea"), Game.organ_have("ossicle"), Db.PLATES]
		elif S.staff > 0: t += "\n師傅會自己上菜，錢先放在收銀機。"
		else: t += "\n客人坐下後，到吧檯按「上菜」。"
		return {text = t, btn = ["收銀機　%s 元" % Db.cash(S.till), "red", func() -> void: var n := Game.empty_till(); if n > 0: Game.toast.emit("收了 %s 元" % Db.cash(n), "good"), S.till < 1]}
	func detail(it: Dictionary) -> Dictionary:
		match tabs[tab][0]:
			"make":
				var f: Dictionary = it.f; var o := _which(); var ls := []; var n := Db.plate_pay(f, o, Game.s.shop.lv) if o != "" else 0
				if o == "": ls = ["還缺一個器官。耳蝸和聽小骨在第五層，要先泡進福馬林罐；人眼球也可以。"]
				else: ls = ["配上%s，一盤賣 %s 元，%d 盤一共 %s 元。" % [Db.JUNK[o].name, Db.cash(n), Db.PLATES, Db.cash(n * Db.PLATES)], "客人都說吃得出大海的味道。沒有人問是什麼。"]
				if f.ring: ls.append("魚環會先剝離，留在背包裡。")
				return {show = func(s: Showcase) -> void: s.plate(f.sp), sig = o, name = Db.FISH[f.sp].name + "壽司", sub = "用掉 1 隻%s（%.1f 公分）" % [Db.FISH[f.sp].name, f.cm], lines = ls, acts = [["做壽司", "red", _make.bind(f), o == ""], ["換配料", "line", _swap, o == ""]]}
			"plates": var p: Dictionary = it.p; return {show = func(s: Showcase) -> void: s.plate(p.sp), name = Db.FISH[p.sp].name + "壽司", sub = "還有 %d 盤" % p.n, lines = ["一盤 %s 元，配的是%s。" % [Db.cash(p.pay), Db.JUNK[p.o].name], "先做好的會先端出去。"]}
			"staff":
				var i: int = it.i; var on: bool = i < Game.s.shop.staff
				return {show = func(s: Showcase) -> void: s.model("chef"), name = it.name, sub = "上班中" if on else "%s 元" % Db.cash(Db.staff_price(i)), lines = ["站在吧檯後面，自己把做好的壽司端給客人。你出海的時候也會繼續。", "師傅越多，上菜越快。店每升一顆星，可以多請一位。"], acts = [["上班中", "line", null, true]] if on else [["請來上班", "red", func() -> void: if Game.hire(): Sfx.play("stamp"); Game.toast.emit("新的師傅來上班了", "good"), i != Game.s.shop.staff]]}
		if it.q: return {show = func(s: Showcase) -> void: s.unknown(), sig = "q", name = "？", sub = "", lines = ["先把前面的店開起來。"]}
		var j: int = it.i; var D: Dictionary = Db.SUSHI[j]; var lv: int = Game.s.shop.lv; var l2 := [D.desc]; var ac := []
		if j == lv + 1:
			ac = [["要 %d轉" % Db.SUSHI_TURNS if Game.s.turns < Db.SUSHI_TURNS else ("開店" if lv < 0 else "升級"), "red", func() -> void: built.emit(), not Game.can_shop()]]
			l2.append("用紅環以上的魚和器官做壽司，賣給客人賺錢。重生 %d 次就可以開。" % Db.SUSHI_TURNS if lv < 0 else "座位 %d 個，師傅最多 %d 位，每盤賣得更貴。" % [Db.seats(j), Db.staff_max(j)])
		return {show = func(s: Showcase) -> void: s.model("sushi%d" % j), name = D.name, sub = "%s 元" % Db.cash(D.price), stamp = "現在的店" if j == lv else "", lines = l2, acts = ac}
	func _swap() -> void: var a := ["ossicle", "cochlea", "eye"].filter(func(k: String) -> bool: return Game.organ_have(k) > 0); organ = a[(a.find(_which()) + 1) % a.size()]; refresh()
	func _make(f: Dictionary) -> void:
		var nm: String = Db.FISH[f.sp].name; if Game.make_sushi(f, _which()).is_empty(): return
		Sfx.play("serve"); Sfx.play("cook", 0.4, 1.3); sel = null; refresh(); Game.toast.emit("做好 %d 盤%s壽司" % [Db.PLATES, nm], "good")

## 渡劫臺: pick the ring to force on, then the fruit to eat
class Altar extends Book:
	signal begin(ring_id: int, fruit: int)
	var rid := -1
	var sure := false
	func _init() -> void: title = "渡劫臺"; tabs = [["ring", "選魚環"], ["fruit", "選渡劫果"]]; cols = 3
	func go(i: int) -> void:
		var r := _ring(); if r.is_empty(): i = 0
		else: rid = r.id
		sure = false; super.go(i); if i == 0 and rid >= 0: pick(rid)
	func pick(k: Variant) -> void:
		sure = false; if tab == 0: rid = int(k)
		super.pick(k)
	func _ring() -> Dictionary:
		if Game.trial_rings().is_empty(): return {}
		var r := Game.ring(rid); return r if Game.trial_ok(r) else _list().front().r
	func _list() -> Array: var ok := Game.trial_rings(); return Books.ring_items().filter(func(d: Dictionary) -> bool: return d.r in ok)
	func items() -> Array: return Books.fruit_items() if tab == 1 else _list()
	func empty_text() -> String: return "還沒有渡劫果。\n先去跟商人買一顆，再上來渡劫。" if tab == 1 else "現在沒有可以渡劫的魚環。\n\n黃環以上的魚環，LV 不夠可以提前渡劫；LV 剛好夠的，每一種也能渡劫一次。\n帶星的魚環也能渡劫：★ +3、★★ +5、★★★ +10 LV。"
	func foot() -> Dictionary: var r := _ring(); return {} if r.is_empty() else {text = "你現在 LV %d。要渡劫的魚環：%s（要 LV %d）" % [Game.s.lv, Db.ring_label(r), Db.ring_lv(r.g)] if tab == 1 else "LV 不夠的可以提前戴上，LV 夠的每一種能渡劫一次。\n帶星的每一種也能渡劫一次：★ +3、★★ +5、★★★ +10 LV。"}
	func detail(it: Dictionary) -> Dictionary:
		if tab == 0:
			var r: Dictionary = it.r; var need := Db.ring_lv(r.g); var lv: int = Game.s.lv
			return {show = func(s: Showcase) -> void: s.rings(r.g, r.st), name = Db.ring_label(r), sub = "要 LV %d，你現在 LV %d　雷劫強度 %d" % [need, lv, int(ceil(Db.storm(r.g, lv, r.st)))], lines = ["成功：LV %d%s = LV %d，魚環直接戴上。" % [lv, gain(r), lv + Game.trial_gain(r)], "失敗：身上的魚環連同這一個，隨機剝離一半，拿不回來。"], acts = [["下一步：選渡劫果", "aqua", func() -> void: rid = r.id; go(1)]]}
		var r := _ring(); var i: int = it.i; var F: Dictionary = Db.FRUITS[i]; var o := Trial.odds(r.g, Game.s.lv, i, r.st)
		return {show = func(s: Showcase) -> void: s.model("fruit%d" % (i + 1)), name = F.name, sub = "雷劫強度 %d　抗雷 %d　共 %d 道雷" % [int(ceil(Db.storm(r.g, Game.s.lv, r.st))), F.ward, Db.bolts(r.g, Game.s.lv, r.st)], lines = ["把握：%s。" % o[0], "失敗會失去身上一半的魚環。真的要現在渡劫嗎？" if sure else "雷落下的瞬間點一下螢幕，可以擋掉大部分的傷害。"], acts = [["吃下，開始渡劫" if not sure else "確定，開始渡劫", "aqua" if not sure else "red", _eat.bind(r.id, i)]]}
	func gain(r: Dictionary) -> String: ## how the new level adds up
		var need := Db.ring_lv(r.g); var lv: int = Game.s.lv; var t := ""; if Game.grade_open(r): t += " + %d" % need + (" + %d" % (need - lv) if need > lv else "")
		return t + (" + %d（%s）" % [Db.STAR_LV[r.st], Db.stars(r.st)] if Game.star_open(r) else "")
	func _eat(id: int, i: int) -> void:
		if not sure: sure = true; Sfx.play("rumble", 0.6); refresh(); return
		begin.emit(id, i)

class Cook extends Book:
	func _init() -> void: title = "營火料理"; tabs = [["fish", "魚"]]; cols = 4
	func items() -> Array: return Books.fish_items().map(func(d: Dictionary) -> Dictionary: d.sub = Db.FISH[d.f.sp].dish; return d)
	func empty_text() -> String: return "沒有魚可以煮，先去釣幾隻回來"
	func foot() -> Dictionary: return {text = "" if Game.s.buff.is_empty() else "現在的效果：%s，剩 %d:%02d" % [Game.s.buff.name, int(Game.s.buff.left) / 60, int(Game.s.buff.left) % 60]}
	func detail(it: Dictionary) -> Dictionary:
		var f: Dictionary = it.f; var D: Dictionary = Db.FISH[f.sp]; var ls := ["吃下後 4 分鐘內，%s +%.1f%%。" % [Db.STATS[D.stat].name, D.sv * 2.2 * f.q]]; if f.ring: ls.append("魚環會先剝離，留在背包裡。")
		if Game.s.hp < Game.max_hp(): ls.append("補 2 個愛心（現在 %d／%d）。" % [Game.s.hp, Game.max_hp()])
		if not Game.s.buff.is_empty(): ls.append("會蓋掉現在的「%s」。" % Game.s.buff.name)
		return {show = func(s: Showcase) -> void: s.fish(f.sp, 0, false, true, f.get("mut", 0)), name = D.dish, sub = "用掉 1 隻%s（%.1f 公分）" % [D.name, f.cm], lines = ls, acts = [["煮來吃", "red", _eat.bind(f)]]}
	func _eat(f: Dictionary) -> void:
		if f.ring: Game.peel(f)
		Sfx.play("cook"); Game.eat(f); get_tree().create_timer(0.9).timeout.connect(func() -> void: Sfx.play("eat")); Game.toast.emit("吃了「%s」，%s提升了" % [Game.s.buff.name, Db.STATS[Game.s.buff.stat].name], "good"); close()

## 圖鑑: only collected things can be read, everything else is just "?" (設計稿 page 3)
class Codex extends Book:
	func _init() -> void: title = "圖鑑"; tabs = [["ring", "魚環"], ["fish", "魚"], ["rod", "釣竿"], ["boat", "船隻"], ["spear", "潛水"], ["sub", "潛水艇"], ["fruit", "渡劫果"]]; cols = 4
	func has(k: String, i: Variant) -> bool: return Game.codex[k].has(str(i))
	func items() -> Array:
		var out := []; var k: String = tabs[tab][0]
		match k:
			"ring": for i in Db.RINGS.size(): out.append({key = i + 1, k = k, name = Db.RINGS[i].name, ring = i + 1, st = _stars(i + 1), q = not has("ring", i + 1)})
			"fish": for s: String in Db.FISH_ORDER: out.append({key = s, k = k, name = Db.FISH[s].name, thumb = Books.fish_tex(s), q = not has("fish", s)})
			_:
				if k == "spear": out.append({key = "mask", k = "gear", i = 0, name = Db.GEAR[0].name, thumb = Books.gear_thumb("gear", 0), q = not has("gear", "mask")})
				var T := Db.table(k)
				for i in T.size(): out.append({key = i, k = k, i = i, name = Books.short(T[i].name) if k == "fruit" else T[i].name, thumb = Books.gear_thumb(k, i), q = not has(k, i)})
		for d: Dictionary in out: if d.q: d.name = ""; d.erase("thumb"); d.erase("ring"); d.erase("st")
		return out
	func _stars(g: int) -> int:
		for i in range(Db.STAR_MAX, 0, -1): if has("ring", "%ds%d" % [g, i]): return i
		return 0
	func foot() -> Dictionary: var l := items(); return {text = "已收集 %d／%d" % [l.filter(func(d: Dictionary) -> bool: return not d.q).size(), l.size()]}
	func detail(it: Dictionary) -> Dictionary:
		if it.q: return {show = func(s: Showcase) -> void: s.unknown(), sig = "q", name = "？", sub = "", lines = ["還沒有收集到。"]}
		var k: String = it.k; var key: Variant = it.key
		match k:
			"ring": var R: Dictionary = Db.RINGS[key - 1]; var st := _stars(key); return {show = func(s: Showcase) -> void: s.rings(key, st), name = R.name, sub = "第 %d 級／共 15 級　要 LV %d%s" % [key, Db.ring_lv(key), "　最高 " + Db.stars(st) if st > 0 else ""], lines = [R.desc, "3 個同級同星的魚環可以合成一顆星，三顆星再合成就升一級。"]}
			"fish":
				var D: Dictionary = Db.FISH[key]; var ls := [D.desc]; if Game.active and Game.s.best.has(key): ls.append("最大紀錄　%.1f 公分" % Game.s.best[key])
				return {show = func(s: Showcase) -> void: s.fish(key, D.ring), name = D.name, sub = "%s　水深 %d～%d 公尺　%s" % [Db.LAYERS[D.layer - 1].short, D.d[0], D.d[1], Db.RINGS[D.ring - 1].name], lines = ls}
		return {show = func(s: Showcase) -> void: s.model(Books.gear_model(k, it.i)), name = Db.table(k)[it.i].name, sub = Books.KINDS[k], lines = Books.gear_lines(k, it.i)}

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
			var x := tw + 56.0; var hd := Ui.lab("第 %d 格%s" % [i, "　" + Net.name_of(i) if Net.name_of(i) != "" else ""], 40, Ui.INK, true); hd.position = Vector2(x, 6); row.add_child(hd); var l1: String; var l2 := ""
			if d.is_empty(): l1 = "還沒有紀錄"
			else: l1 = "%sLV %d　%s 元　抓到 %d 隻　魚環 %d 個" % ["%d轉 " % int(d.turns) if int(d.get("turns", 0)) > 0 else "", int(d.get("lv", 1)), Db.cash(int(d.money)), int(d.caught), d.rings.size()]; var dt := Time.get_datetime_dict_from_unix_time(int(d.stamp) + int(Time.get_time_zone_from_system().bias) * 60); l2 = "作業 %d 分鐘　%d/%d %02d:%02d" % [int(d.time / 60.0), dt.month, dt.day, dt.hour, dt.minute]
			var a := Ui.lab(l1, 32); a.position = Vector2(x, 72); row.add_child(a); var b := Ui.lab(l2, 27, Ui.INK2); b.position = Vector2(x, 122); row.add_child(b)
			var go_b := Ui.btn("開新遊戲" if d.is_empty() else "繼續作業", "line" if d.is_empty() else "red", func() -> void: chosen.emit(i)); go_b.custom_minimum_size = Vector2(250, 96); go_b.position = Vector2(row.size.x - 250.0, th * 0.5 - 44.0); row.add_child(go_b)
			if not d.is_empty(): var del := Ui.btn("確定刪除？" if asking == i else "刪除", "red" if asking == i else "line", _del.bind(i), 28); del.custom_minimum_size = Vector2(190, 84); del.position = Vector2(row.size.x - 462.0, th * 0.5 - 38.0); row.add_child(del)
	func _del(i: int) -> void:
		if asking == i: var nm := Net.name_of(i); Game.erase(i); asking = 0; Game.toast.emit("第 %d 格已刪除" % i + ("，雲端的存檔還在，用名字和密碼登入就會回來" if nm != "" else ""), "info")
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
		var ver := Ui.lab(Ui.version(), 27, Ui.INK2); ver.name = "version"; ver.set_meta("row", true); ver.position = Vector2(area.x * 0.05 + 4.0, area.y - 92.0); sheet.add_child(ver)
		var R := VBoxContainer.new(); R.set_meta("row", true); R.position = Vector2(area.x * 0.42, top); R.size = Vector2(area.x * 0.53, 0); R.add_theme_constant_override("separation", 26); sheet.add_child(R)
		var qh := _row(R, "畫質"); var cur := int(Game.settings.tier)
		for q: Array in [[-1, "自動"], [0, "流暢"], [1, "平衡"], [2, "精緻"]]: var bt := Ui.btn(q[1], "ink" if cur == q[0] else "line", _tier.bind(q[0]), 28); bt.custom_minimum_size = Vector2(138, 76); qh.add_child(bt)
		for v: Array in [["music", "音樂"], ["sfx", "音效"]]: var s := Steps.new(); s.value = Game.settings[v[0]]; s.custom_minimum_size = Vector2(560, 60); s.changed.connect(func(x: float) -> void: Game.settings[v[0]] = x; Sfx.apply_volume(); Game.save_settings(); if v[0] == "sfx": Sfx.play("tap")); _row(R, v[1]).add_child(s)
		var vb := Ui.btn("開" if Game.settings.vibrate else "關", "ink" if Game.settings.vibrate else "line", func() -> void: Game.settings.vibrate = not Game.settings.vibrate; Game.save_settings(); Input.vibrate_handheld(60); refresh(), 28); vb.custom_minimum_size = Vector2(138, 76); _row(R, "震動").add_child(vb)
		if not in_game: _me(R); return
		var tips := VBoxContainer.new(); tips.add_theme_constant_override("separation", 9); R.add_child(tips)
		for t: String in ["左半邊拖曳移動，右半邊拖曳轉動視角。", "按「釣」下竿，出現紅色提示再按一次，然後連續點擊螢幕把魚拉上來。", "買了潛水鏡，按「潛」下潛，用魚叉抓魚；200 公尺以下要搭潛水艇。", "同級同星的魚環 3 個可以合成，身上最多裝備 %d 個。" % Game.ring_max(), "高級魚環有 LV 限制；想提前戴上，帶渡劫果到渡劫臺。", "紅環以上的魚會咬人：外圈縮到白線時按「閃」。", "垃圾分解成材料，拿到小島西邊蓋房子。", "獵魚公會在小島西北邊，接任務可以賺錢；LV %d 能在那裡重生。" % Game.reborn_need(), "第五層的器官要泡進福馬林罐，不然會爛掉；海上商人只收人眼球。"]: var l := Ui.lab(t, 26, Ui.INK2); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = R.size.x; tips.add_child(l)
	func _me(R: VBoxContainer) -> void: ## 名字, 密碼, LV and 徽章 of the save that 開始 opens
		var i := Net.slot; var d := Game.slot_info(i); R.move_child(_title_row(R, "第 %d 格存檔" % i), 0); var at := 1
		if Net.named():
			var a := _row(R, "名字"); var n := Ui.lab(Net.my_name(), 40, Ui.RED, true); n.custom_minimum_size.x = 430; n.size_flags_vertical = Control.SIZE_SHRINK_CENTER; a.add_child(n); a.add_child(_small("改名字", "line", func() -> void: act.emit("rename"))); R.move_child(a, at); at += 1
			var b := _row(R, "密碼"); var s := Ui.lab("＊＊＊＊", 34, Ui.INK, true); s.custom_minimum_size.x = 430; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; b.add_child(s); b.add_child(_small("改密碼", "line", func() -> void: act.emit("password"))); R.move_child(b, at); at += 1
		else:
			var a := _row(R, "名字"); a.add_child(_small("取名字", "red", func() -> void: act.emit("new"))); a.add_child(_small("我有名字了，登入", "aqua", func() -> void: act.emit("login"))); R.move_child(a, at); at += 1
		var c := _row(R, "等級"); var l := Ui.lab("還沒開始" if d.is_empty() else "%sLV %d" % ["%d轉 " % int(d.get("turns", 0)) if int(d.get("turns", 0)) > 0 else "", int(d.get("lv", 1))], 36, Ui.INK, true); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.add_child(l); if Net.badge() > 0: c.add_child(Online.badge(Net.badge(), 28))
		R.move_child(c, at)
	func _title_row(R: VBoxContainer, t: String) -> Control: var l := Ui.lab(t, 28, Ui.INK2); R.add_child(l); return l
	func _small(t: String, k: String, cb: Callable) -> Button: var b := Ui.btn(t, k, cb, 28); b.custom_minimum_size = Vector2(160, 76); return b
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
